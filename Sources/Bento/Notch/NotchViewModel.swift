import SwiftUI
import AppKit
import Combine

/// Agrège les providers et l'état d'affichage. Pas de logique métier ici :
/// chaque module fait son travail, le view model relaie.
@MainActor
final class NotchViewModel: ObservableObject {
    /// Panneau ouvert sous la mascotte de la barre des menus.
    @Published var isExpanded = false
    @Published var otterMood: OtterMood = .idle
    /// Dernier événement ponctuel joué par la mascotte.
    @Published var otterEvent: OtterEventToken?
    @Published var selectedTab: NotchTab = .home
    /// Pendant le Live, un onglet affiché « par-dessus » la barre d'outils —
    /// le presse-papier ouvert par son raccourci. Effacé à la fermeture.
    @Published var liveDetour: NotchTab?
    /// C'est le jour J (ou l'aperçu « Voir la fête » des Réglages).
    @Published private(set) var isBirthday = false
    /// Le petit mot d'anniversaire est affiché sur l'accueil.
    @Published private(set) var birthdayBannerVisible = false

    /// Taille du panneau. Partagée entre la vue et le contrôleur, qui pose la
    /// fenêtre : les deux DOIVENT voir la même géométrie.
    ///
    /// Budget vertical au pire cas — barre d'onglets 30, tuiles du haut 132 (le
    /// mini calendrier à 6 semaines commande), tuile du bas 38, écarts 17,
    /// marges haut/bas 24. Soit 241 : les 7 pt restants sont la marge.
    /// La bulle des rendez-vous du jour, en haut de l'accueil, s'y ajoute :
    /// une rangée par rendez-vous (`extraEventsHeight`).
    var expandedSize: CGSize {
        // En Live, le panneau ne montre que la barre d'outils : plus large,
        // bien moins haut, pour couvrir le moins possible de l'écran partagé.
        if live.isActive && liveDetour == nil {
            return CGSize(width: 560, height: 116)
        }
        return CGSize(width: 420, height: 248 + extraEventsHeight)
    }

    /// Hauteur d'une rangée de rendez-vous (18) et de son écart (7).
    private static let eventRowHeight: CGFloat = 25
    /// Marges de la bulle (2 × 8, moins l'écart de la dernière rangée), plus
    /// l'écart de 8 qui la sépare du reste, et 1 pt de marge.
    private static let eventsTileChrome: CGFloat = 18

    /// Place de la bulle des rendez-vous du jour : au moins une rangée (vide,
    /// elle dit « Aucun rendez-vous »). Ne dépend pas de l'onglet : le panneau
    /// ne change pas de taille quand on passe d'un onglet à l'autre.
    @Published private(set) var extraEventsHeight: CGFloat = 0

    private func updateExtraEventsHeight() {
        let rows = max(1, min(calendar.todayEvents.count, OtterStatusPanel.maxTodayEvents))
        let height: CGFloat = settings.isHomeItemVisible(.nextEvent)
            ? CGFloat(rows) * Self.eventRowHeight + Self.eventsTileChrome : 0
        if height != extraEventsHeight { extraEventsHeight = height }
    }

    let settings: OtterSettings
    /// Mode présentateur.
    let live: LiveController
    let battery = BatteryMonitor()
    let inbox = ClaudeCodeInbox()
    let calendar = CalendarProvider()
    let shelf = ShelfModel()
    /// Notes à cocher et réveils de l'onglet Pense-bête.
    let memos = MemoStore()
    /// Construit dans `init` : il lit ses durées dans les réglages.
    let pomodoro: PomodoroTimer
    let clipboard = ClipboardManager()
    let screenshot = ScreenshotWatcher()
    let memory = MemoryMonitor()
    /// Relevé CPU / thermique de l'onglet Moniteur. Ne tourne que pendant que
    /// l'onglet est affiché (voir `MonitorPanel`).
    let systemMonitor = SystemMonitor()
    /// Relevé de fond (une fois par minute) des apps et pages qui pèsent sur
    /// le Mac, pour l'onglet Historique du moniteur.
    let usageHistory = UsageHistory()
    /// Fenêtre détaillée du moniteur, créée à la première ouverture.
    private lazy var monitorWindow = MonitorWindowController(
        monitor: systemMonitor, memory: memory, battery: battery,
        history: usageHistory, settings: settings
    )

    /// Aperçu transitoire de la dernière capture d'écran, effacé automatiquement.
    @Published var screenshotPreview: ScreenshotWatcher.Shot?
    private var screenshotClearTimer: Timer?

    /// Seuil de batterie sous lequel la loutre s'inquiète.
    private let lowBatteryThreshold = 15
    /// Délai d'inactivité avant que la loutre s'endorme.
    private let sleepDelay: TimeInterval = 30
    private var sleepTimer: Timer?
    private var isSleepy = false
    private var cancellables = Set<AnyCancellable>()
    /// Vérifie une fois par minute si l'on a changé de jour (minuit, réveil
    /// du Mac) : l'anniversaire commence et finit tout seul.
    private var birthdayTimer: Timer?
    /// Fin de l'aperçu « Voir la fête ».
    private var birthdayPreviewUntil: Date?

    init(settings: OtterSettings) {
        self.settings = settings
        self.live = LiveController(settings: settings)
        self.pomodoro = PomodoroTimer(settings: settings)
        self.aiUsage = AIUsageMonitor(settings: settings)
        wirePomodoro()
        // L'inbox reçoit aussi les notifications des assistants suivis : on la
        // démarre dès qu'un assistant est activé, sans attendre un relancement.
        if settings.claudeCodeInboxEnabled || !settings.enabledAssistants.isEmpty {
            inbox.start()
        }
        Publishers.CombineLatest(settings.$aiClaudeCodeEnabled, settings.$aiCodexEnabled)
            .dropFirst()
            .filter { $0 || $1 }
            .sink { [weak self] _, _ in self?.inbox.start() }
            .store(in: &cancellables)
        calendar.start()
        memory.start()
        if settings.clipboardEnabled {
            clipboard.start()
        }
        if settings.screenshotPreviewEnabled {
            screenshot.start()
        }
        usageHistory.recordPageTitles = settings.monitorRecordPageTitles
        if settings.monitorHistoryEnabled {
            usageHistory.start()
        }
        // Réglages appliqués à chaud : pas besoin de relancer l'app pour
        // couper l'historique ou l'enregistrement des pages.
        settings.$monitorHistoryEnabled
            .dropFirst()
            .removeDuplicates()
            .sink { [weak self] enabled in
                if enabled { self?.usageHistory.start() } else { self?.usageHistory.stop() }
            }
            .store(in: &cancellables)
        settings.$monitorRecordPageTitles
            .dropFirst()
            .sink { [weak self] enabled in self?.usageHistory.recordPageTitles = enabled }
            .store(in: &cancellables)
        wireMood()
        wireCelebrations()
        wireMemos()
        wireBirthday()
        wireAppointmentsOpening()
        wireInboxBadge()
        wireScreenshot()


        // L'île change de taille et de contenu avec le Live : elle doit
        // l'entendre à travers le view model.
        live.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
        live.$isActive
            .removeDuplicates()
            .sink { [weak self] _ in self?.liveDetour = nil }
            .store(in: &cancellables)

        // La pression mémoire pilote l'humeur (loutre essoufflée en full RAM).
        memory.$pressure
            .removeDuplicates()
            .sink { [weak self] _ in self?.recomputeMood() }
            .store(in: &cancellables)

        // L'agenda se recharge toutes les minutes : c'est ce relevé qui fait
        // basculer la loutre en « RDV imminent » sans minuterie supplémentaire,
        // et qui la fait passer en humeur de nuit au fil des heures.
        calendar.$events
            .sink { [weak self] _ in self?.recomputeMood() }
            .store(in: &cancellables)
        Publishers.CombineLatest(calendar.$todayEvents, settings.$hiddenHomeItems)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in self?.updateExtraEventsHeight() }
            .store(in: &cancellables)

        // Un fichier atterrit sur l'étagère : elle l'attrape au vol. Comparaison
        // sur le nombre d'items pour ne réagir qu'aux AJOUTS — un retrait ne
        // mérite pas de fête.
        shelf.$items
            .scan((0, false)) { previous, items in (items.count, items.count > previous.0) }
            .filter(\.1)
            .sink { [weak self] _ in
                self?.otterEvent = OtterEventToken(event: .caught)
            }
            .store(in: &cancellables)
    }

    /// Tokens et sessions des assistants IA suivis (onglet IA).
    let aiUsage: AIUsageMonitor

    /// Ouvre une page des réglages (la fenêtre appartient à l'AppDelegate).
    func openSettings(_ tab: SettingsTab) {
        setExpanded(false)
        NotificationCenter.default.post(name: .otterOpenSettings, object: tab)
    }

    /// Ouvre le moniteur détaillé. La carte de l'encoche reste lisible d'un
    /// coup d'œil ; tout ce qui demande de la place vit dans cette fenêtre.
    func openMonitorWindow() {
        monitorWindow.show()
    }

    /// Recalcule l'humeur à chaque signal de contexte et relance la minuterie de sommeil.
    private func wireMood() {
        let core = Publishers.CombineLatest4(
            battery.$isCharging,
            battery.$percentage,
            inbox.$requests.map { !$0.isEmpty }.removeDuplicates(),
            $isExpanded
        )
        core
            .sink { [weak self] _ in
                guard let self else { return }
                self.resetSleepTimer()
                self.recomputeMood()
            }
            .store(in: &cancellables)
    }

    /// Branche le Pomodoro sur le reste du monde : Concentration système et
    /// humeur de la loutre. Le minuteur ne connaît aucun de ces
    /// modules — il se contente de dire « ça commence » et « ça se termine ».
    private func wirePomodoro() {
        pomodoro.onWorkStart = { [weak self] in
            guard let self else { return }
            FocusMode.trigger(self.settings.pomodoroFocusShortcutOn)
            self.recomputeMood()
        }
        pomodoro.onWorkEnd = { [weak self] completed in
            guard let self else { return }
            FocusMode.trigger(self.settings.pomodoroFocusShortcutOff)
            if completed {
                self.otterEvent = OtterEventToken(event: .pomodoroDone)
            }
            self.recomputeMood()
        }
        // La rangée Pomodoro de l'accueil lit `phase` et `remaining` à travers
        // le view model : sans republication, la jauge resterait figée.
        pomodoro.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    /// Des demandes en attente rendent l'onglet Assistants IA visible.
    private func wireInboxBadge() {
        inbox.$requests
            .map { !$0.isEmpty }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] has in self?.settings.inboxHasPending = has }
            .store(in: &cancellables)
    }

    /// Un réveil sonne : la mascotte réagit et le panneau s'ouvre sur le
    /// Pense-bête, pour voir de quoi il s'agit (sauf pendant un Live, où l'on
    /// ne couvre pas l'écran partagé).
    private func wireMemos() {
        memos.onAlarm = { [weak self] _ in
            guard let self else { return }
            self.otterEvent = OtterEventToken(event: .alarm)
            guard !self.live.isActive, self.settings.isTabVisible(.memos) else { return }
            self.selectedTab = .memos
            self.setExpanded(true)
        }
    }

    // MARK: Anniversaire

    private func wireBirthday() {
        checkBirthday()
        let timer = Timer(timeInterval: 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.checkBirthday() }
        }
        timer.tolerance = 10
        RunLoop.main.add(timer, forMode: .common)
        birthdayTimer = timer
        Publishers.CombineLatest(settings.$birthdayMonth, settings.$birthdayDay)
            .dropFirst()
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _ in self?.checkBirthday() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: .bentoBirthdayPreview)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.previewBirthday() }
            .store(in: &cancellables)
    }

    private enum BirthdayKeys {
        /// Jour (« 2026-12-03 ») de la dernière notification envoyée : une
        /// seule le jour J. Par jour et pas par an : une date réglée par
        /// erreur sur aujourd'hui ne prive pas du vrai jour.
        static let notifiedDay = "birthdayNotifiedDay"
        /// Jour où le petit mot a été rangé.
        static let dismissedDay = "birthdayBannerDismissedDay"
        /// Jour où le panneau s'est ouvert tout seul pour la fête : une fois.
        static let openedDay = "birthdayPanelOpenedDay"
        /// Jour où le panneau s'est ouvert tout seul pour un rendez-vous.
        static let appointmentsOpenedDay = "appointmentsPanelOpenedDay"
    }

    private static func dayStamp(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    // MARK: Rendez-vous du jour

    /// Une fois par jour, le panneau s'ouvre tout seul s'il y a un rendez-vous
    /// dans la journée : en l'ouvrant, on sait tout de suite ce qui t'attend.
    /// Sans rendez-vous, il reste fermé. Le relevé de l'agenda revient chaque
    /// minute : le premier qui trouve des rendez-vous ouvre le panneau, ce
    /// qui couvre le démarrage du Mac comme son réveil plus tard dans la journée.
    private func wireAppointmentsOpening() {
        calendar.$todayEvents
            .receive(on: RunLoop.main)
            .sink { [weak self] events in self?.openForAppointments(events) }
            .store(in: &cancellables)
    }

    private func openForAppointments(_ events: [AgendaEvent]) {
        let now = Date()
        let defaults = UserDefaults.standard
        let stamp = Self.dayStamp(now)
        guard settings.openOnAppointments, !events.isEmpty,
              Calendar.current.component(.hour, from: now) >= 7,
              defaults.string(forKey: BirthdayKeys.appointmentsOpenedDay) != stamp
        else { return }
        // Pendant un Live, on ne couvre pas l'écran partagé : ce sera au
        // relevé suivant, une fois le Live fini.
        guard !live.isActive else { return }
        defaults.set(stamp, forKey: BirthdayKeys.appointmentsOpenedDay)
        // Petit délai : au lancement, la fenêtre du panneau n'est pas encore
        // prête à s'ouvrir.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }
            self.selectedTab = .home
            self.setExpanded(true)
        }
    }

    private func checkBirthday() {
        let now = Date()
        let calendar = Calendar.current
        let year = calendar.component(.year, from: now)
        let defaults = UserDefaults.standard
        let today = settings.isBirthday(on: now)
        let previewing = (birthdayPreviewUntil ?? .distantPast) > now

        let stamp = Self.dayStamp(now)
        if today, calendar.component(.hour, from: now) >= Birthday.morningHour,
           defaults.string(forKey: BirthdayKeys.notifiedDay) != stamp {
            defaults.set(stamp, forKey: BirthdayKeys.notifiedDay)
            BirthdayNotifications.post(name: settings.displayFirstName, year: year)
        }
        // Le panneau s'ouvre tout seul une fois dans la journée, au démarrage
        // du Mac ou à l'heure du matin : sinon la fête ne se voit que si l'on
        // pense à cliquer sur la mascotte. Pas pendant un Live, où l'on ne
        // couvre pas l'écran partagé : ce sera au relevé suivant.
        if today, calendar.component(.hour, from: now) >= Birthday.morningHour,
           !live.isActive,
           defaults.string(forKey: BirthdayKeys.openedDay) != stamp {
            defaults.set(stamp, forKey: BirthdayKeys.openedDay)
            // Petit délai : au lancement, la fenêtre du panneau n'est pas
            // encore prête à s'ouvrir.
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                guard let self else { return }
                self.selectedTab = .home
                self.setExpanded(true)
            }
        }

        let active = today || previewing
        if active != isBirthday {
            isBirthday = active
            recomputeMood()
        }
        let dismissed = defaults.string(forKey: BirthdayKeys.dismissedDay) == stamp
        birthdayBannerVisible = previewing || (today && !dismissed)
    }

    /// « Voir la fête » : 15 secondes d'anniversaire, panneau ouvert sur
    /// l'accueil, sans toucher à la notification ni au petit mot du vrai jour.
    func previewBirthday() {
        birthdayPreviewUntil = Date().addingTimeInterval(15)
        checkBirthday()
        selectedTab = .home
        setExpanded(true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.5) { [weak self] in
            self?.birthdayPreviewUntil = nil
            self?.checkBirthday()
        }
    }

    /// La croix du petit mot : rangé pour la journée.
    func dismissBirthdayBanner() {
        if (birthdayPreviewUntil ?? .distantPast) <= Date() {
            UserDefaults.standard.set(Self.dayStamp(Date()), forKey: BirthdayKeys.dismissedDay)
        }
        birthdayBannerVisible = false
    }

    /// Une approbation d'action Claude Code déclenche la petite fête.
    private func wireCelebrations() {
        inbox.decisions
            .filter { $0 } // seulement les « approuvé »
            .sink { [weak self] _ in
                self?.otterEvent = OtterEventToken(event: .celebrate)
            }
            .store(in: &cancellables)
    }


    /// Affiche un aperçu à chaque nouvelle capture d'écran détectée, effacé après 5 s.
    private func wireScreenshot() {
        screenshot.$latest
            .compactMap { $0 }
            .sink { [weak self] shot in
                self?.showScreenshot(shot)
            }
            .store(in: &cancellables)
    }

    private func showScreenshot(_ shot: ScreenshotWatcher.Shot) {
        // Chaque capture entre aussi dans l'historique du presse-papier : ⌥V
        // depuis un champ de texte → clic sur la capture → collée, sans passer
        // par « copier » manuellement.
        if settings.clipboardEnabled {
            clipboard.addScreenshot(at: shot.url)
        }
        // …et surtout, elle part DIRECTEMENT dans le presse-papier système :
        // `screencapture` n'écrit que sur le disque, donc ⌘V juste après une
        // capture collait encore le contenu précédent.
        if settings.screenshotAutoCopy {
            clipboard.copyFile(at: shot.url)
        }
        // Flash d'appareil photo côté loutre : la capture vient d'être prise,
        // elle doit se voir dans la seconde, pas seulement dans une carte.
        otterEvent = OtterEventToken(event: .snapshot)
        screenshotPreview = shot
        scheduleScreenshotClear(after: 5)
    }

    private func scheduleScreenshotClear(after delay: TimeInterval) {
        screenshotClearTimer?.invalidate()
        screenshotClearTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                withAnimation(.easeOut(duration: 0.2)) { self?.screenshotPreview = nil }
            }
        }
    }

    /// Le pointeur sur la notification la garde affichée ; en le retirant, elle
    /// repart pour quelques secondes au lieu de disparaître sous la souris.
    func holdScreenshotPreview(_ hovering: Bool) {
        guard screenshotPreview != nil else { return }
        if hovering {
            screenshotClearTimer?.invalidate()
        } else {
            scheduleScreenshotClear(after: 3)
        }
    }

    /// Ouvre la capture dans l'éditeur — Aperçu, explicitement, et non l'app
    /// par défaut des images : c'est lui qui porte les outils d'annotation, et
    /// un clic sur la notification doit mener à la retouche, comme sur la
    /// vignette de macOS. Repli sur l'app par défaut si Aperçu est introuvable.
    func openScreenshotPreview() {
        guard let shot = screenshotPreview else { return }
        let workspace = NSWorkspace.shared
        if let preview = workspace.urlForApplication(withBundleIdentifier: "com.apple.Preview") {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = true
            workspace.open([shot.url], withApplicationAt: preview, configuration: configuration)
        } else {
            workspace.open(shot.url)
        }
        dismissScreenshotPreview()
    }

    /// Remet une capture de l'historique dans le presse-papier (bouton Copier
    /// de l'onglet Captures).
    func copyScreenshot(_ url: URL) {
        clipboard.copyFile(at: url)
    }

    func dismissScreenshotPreview() {
        screenshotClearTimer?.invalidate()
        withAnimation(.easeOut(duration: 0.2)) { screenshotPreview = nil }
    }

    /// Ordre de priorité, du plus urgent au plus ambiant. Les ALERTES passent
    /// devant tout : une batterie à 8 % doit se voir même en pleine session de
    /// concentration. Vient ensuite ce que l'utilisateur a explicitement lancé
    /// (Pomodoro), puis ce qui approche (un RDV), puis l'ambiance (charge,
    /// nuit, inactivité).
    private func recomputeMood() {
        let lowBattery = battery.percentage <= lowBatteryThreshold && !battery.isCharging

        let mood: OtterMood
        if inbox.pending != nil {
            mood = .curious
        } else if lowBattery {
            mood = .worried
        } else if memory.pressure != .normal {
            // RAM saturée : elle s'essouffle (prioritaire sur le jeu/la nage,
            // c'est un signal d'alerte, pas une ambiance).
            mood = .overloaded
        } else if pomodoro.isRunning && pomodoro.phase == .work {
            // Passe devant l'ouverture de l'encoche : pendant une session, le
            // seul message qui compte est « tu es en train de bosser ».
            mood = .focused
        } else if meetingIsImminent {
            mood = .meetingSoon
        } else if isBirthday {
            // Toute la journée, sauf alerte ou rendez-vous imminent.
            mood = .birthday
        } else if isExpanded {
            mood = .playful
        } else if battery.isCharging {
            mood = .happy
        } else if isSleepy {
            mood = .sleepy
        } else if isNight {
            mood = .night
        } else {
            mood = .idle
        }

        guard mood != otterMood else { return }
        otterMood = mood
    }

    /// Un rendez-vous commence dans moins de 5 minutes (et n'a pas déjà
    /// commencé). C'est la fenêtre où un rappel sert encore à quelque chose.
    private var meetingIsImminent: Bool {
        // On cherche parmi TOUS les rendez-vous du jour, pas seulement le
        // premier de la liste : un évènement « toute la journée » (minuit) ou
        // un autre déjà en cours passait devant et cachait le suivant, et la
        // liste des 24 h n'en garde que 5.
        let now = Date()
        return (calendar.events + calendar.todayEvents).contains {
            !$0.isAllDay && $0.start > now && $0.start.timeIntervalSince(now) <= 5 * 60
        }
    }

    /// Entre 22 h et 6 h. Sert d'ambiance par défaut à la place de `.idle` :
    /// la loutre n'a pas la même tête à 3 h du matin qu'à 10 h.
    private var isNight: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour >= 22 || hour < 6
    }

    private func resetSleepTimer() {
        isSleepy = false
        sleepTimer?.invalidate()
        sleepTimer = Timer.scheduledTimer(withTimeInterval: sleepDelay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.isSleepy = true
                self?.recomputeMood()
            }
        }
    }


    func setExpanded(_ expanded: Bool) {
        // Valeurs que ship Apple pour un tiroir / une feuille (« Designing
        // Fluid Interfaces ») : amortissement 0,8 et réponse 0,3 s. L'île EST
        // un tiroir. Le réglage d'avant (0,68 / 0,40) rebondissait plus et
        // arrivait plus tard : le dépassement se voyait comme un effet, là où
        // celui-ci se ressent comme une matière qui se pose.
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isExpanded = expanded
        }
        if !expanded { liveDetour = nil }
    }

    /// Ouvre le presse-papier dans l'encoche (appelé par le raccourci global).
    func openClipboard() {
        selectedTab = .clipboard
        // En Live, le presse-papier passe devant la barre d'outils : son
        // raccourci doit marcher partout, présentation comprise.
        if live.isActive { liveDetour = .clipboard }
        setExpanded(true)
    }

    /// Colle l'item choisi : on le remet dans le presse-papier, on ferme, puis on
    /// simule Cmd+V dans l'app active — le panneau ne prend jamais le focus, le
    /// champ de texte de l'utilisateur est donc resté actif.
    func pasteFromClipboard(_ item: ClipboardItem) {
        clipboard.restore(item)
        setExpanded(false)
        guard Paster.hasAccessibility else {
            // Sans permission, Paster.paste() échouait EN SILENCE et l'utilisateur
            // devait faire ⌘V à la main sans comprendre pourquoi. On déclenche la
            // demande système ; l'item est déjà dans le presse-papier en attendant.
            Paster.ensureAccessibility()
            return
        }
        // 0.25 s : le temps que l'animation de repli rende la main à l'app active.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            Paster.paste()
        }
    }
}
