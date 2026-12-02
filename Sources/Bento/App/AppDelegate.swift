import AppKit
import Combine

/// Monte la mascotte de la barre des menus, son panneau, et garde les providers
/// en vie. Tout ici tourne sur le thread principal (AppKit, NSPanel) :
/// @MainActor lève l'ambiguïté d'isolation d'acteur avec le contrôleur du panneau.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let settings: OtterSettings
    let updater = Updater()
    /// Onglet sur lequel s'ouvrent les réglages (voir `SettingsRouter`).
    let settingsRouter = SettingsRouter()
    private var panelController: MenuBarPanelController?
    private var clipboardWindow: ClipboardWindowController?
    private var aboutWindow: AboutWindowController?
    /// Créée à la demande, mais gardée : la fenêtre doit survivre à sa fermeture.
    private lazy var settingsWindow = SettingsWindowController(
        settings: settings,
        router: settingsRouter,
        updater: updater
    )
    private var statusItem: NSStatusItem?
    private var statusMenu: NSMenu?
    /// L'entrée de menu des mises à jour, gardée pour changer son libellé quand
    /// une version est disponible.
    private var updateMenuItem: NSMenuItem?
    private var cancellables = Set<AnyCancellable>()
    /// Flèche et séparateur pour plier la barre des menus.
    private lazy var menuBarManager = MenuBarManager(settings: settings)

    override init() {
        // Avant de lire les réglages : au premier lancement, ceux
        // d'OtterIsland sont recopiés pour que rien ne soit perdu.
        LegacyMigration.runIfNeeded()
        settings = OtterSettings()
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Agent : ni Dock ni menu principal.
        NSApp.setActivationPolicy(.accessory)

        // Le panneau descend de la mascotte : on lui donne de quoi la retrouver.
        let controller = MenuBarPanelController(settings: settings) { [weak self] in
            guard let button = self?.statusItem?.button, let window = button.window else { return nil }
            return window.convertToScreen(button.convert(button.bounds, to: nil))
        }
        panelController = controller
        clipboardWindow = ClipboardWindowController(clipboard: controller.viewModel.clipboard)

        setupStatusItem()
        // Après la mascotte : la flèche et le séparateur viennent se placer à sa gauche.
        menuBarManager.start()
        NotificationCenter.default.addObserver(forName: .otterToggleMenuBar, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.menuBarManager.toggle() }
        }

        // Proposition d'installation dans /Applications, au premier lancement
        // seulement. Après la mise en place de la mascotte : la boîte de
        // dialogue est modale, elle bloquerait le reste du lancement.
        DispatchQueue.main.async {
            AppInstall.promptToInstallIfNeeded()
        }

        // Un seul appel GitHub au lancement. Le résultat ne doit PAS dormir dans
        // l'onglet Mise à jour : personne n'y va pour vérifier. Une pastille sur
        // la mascotte et le libellé du menu portent la nouvelle jusqu'à la barre
        // des menus, là où l'utilisateur regarde.
        updater.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] state in self?.showUpdateAvailability(state) }
            .store(in: &cancellables)

        // Témoin du Live : un point rouge devant la mascotte de la barre des
        // menus, là où il ne recouvre rien.
        controller.viewModel.live.$isActive
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] active in
                self?.isLive = active
                self?.refreshStatusTitle()
            }
            .store(in: &cancellables)

        if settings.autoCheckUpdates {
            updater.check()
        }

        // Repositionner quand l'agencement d'écran change (résolution, écran externe).
        // Une page des réglages demandée depuis l'île (« Choisir les assistants »…).
        NotificationCenter.default.addObserver(
            forName: .otterOpenSettings, object: nil, queue: .main
        ) { [weak self] note in
            guard let tab = note.object as? SettingsTab else { return }
            MainActor.assumeIsolated { self?.settingsWindow.show(tab: tab) }
        }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    /// Mascotte de la barre de menus. Clic GAUCHE : le panneau s'ouvre (ou se
    /// ferme) juste en dessous. Clic DROIT : le menu complet
    /// (presse-papier en fenêtre, à propos, réglages, quitter). On n'assigne
    /// PAS `item.menu`, sinon il s'ouvrirait sur les deux clics et le clic
    /// gauche perdrait son raccourci.
    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(named: "mascotte-icone")
        item.button?.imagePosition = .imageOnly
        item.button?.target = self
        item.button?.action = #selector(statusItemClicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        if let button = item.button {
            let drop = StatusItemDropView(frame: button.bounds)
            drop.autoresizingMask = [.width, .height]
            drop.onDragEnter = { [weak self] in
                guard let viewModel = self?.panelController?.viewModel else { return }
                viewModel.selectedTab = .shelf
                viewModel.setExpanded(true)
            }
            drop.onDrop = { [weak self] urls in
                self?.panelController?.viewModel.shelf.add(urls)
            }
            button.addSubview(drop)
        }

        let menu = NSMenu()
        menu.addItem(withTitle: "Presse-papier…", action: #selector(openClipboardWindow), keyEquivalent: "")
        menu.addItem(withTitle: "Démarrer / arrêter le Live (⌃⌥L)", action: #selector(toggleLive), keyEquivalent: "")
        menu.addItem(withTitle: "Personnaliser le Live…", action: #selector(customizeLive), keyEquivalent: "")
        menu.addItem(withTitle: "À propos de Bento…", action: #selector(openAbout), keyEquivalent: "")
        updateMenuItem = menu.addItem(
            withTitle: "Rechercher les mises à jour…",
            action: #selector(openUpdates),
            keyEquivalent: ""
        )
        menu.addItem(.separator())
        menu.addItem(withTitle: "Réglages Bento…", action: #selector(openSettings), keyEquivalent: ",")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quitter Bento", action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        for menuItem in menu.items where menuItem.action != #selector(NSApp.terminate(_:)) {
            menuItem.target = self
        }
        statusMenu = menu
        statusItem = item
    }

    @objc private func statusItemClicked() {
        guard let event = NSApp.currentEvent else { return }
        if event.type == .rightMouseUp {
            if let button = statusItem?.button, let menu = statusMenu {
                menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.maxY + 4), in: button)
            }
        } else {
            // Clic gauche : le panneau, sur l'onglet laissé la dernière fois.
            panelController?.toggle()
        }
    }

    @objc private func openAbout() {
        if aboutWindow == nil { aboutWindow = AboutWindowController() }
        aboutWindow?.show()
    }

    /// Ouvre les réglages SUR l'onglet Mise à jour, avec une vérification
    /// fraîche. L'onglet est choisi AVANT l'ouverture : la fenêtre de réglages
    /// n'existe pas encore la première fois, elle lit l'onglet à sa création.
    /// Sans ça, « Rechercher les mises à jour… » atterrissait sur Général et
    /// ne proposait donc jamais rien.
    @objc private func openUpdates() {
        updater.check()
        settingsWindow.show(tab: .update)
    }

    /// Porte l'état de la mise à jour jusqu'à la barre des menus : pastille
    /// orange sur la mascotte et libellé qui nomme la version, plutôt qu'un
    /// résultat qui n'existe que si on pense à ouvrir le bon onglet.
    private func showUpdateAvailability(_ state: Updater.State) {
        if case .available(let release) = state {
            updateMenuItem?.title = "Mettre à jour vers \(release.version)…"
            updateAvailable = true
        } else {
            updateMenuItem?.title = "Rechercher les mises à jour…"
            updateAvailable = false
        }
        refreshStatusTitle()
    }

    private var isLive = false
    private var updateAvailable = false

    /// La mascotte, précédée de « ● » pendant le Live, suivie de « • » si une
    /// mise à jour attend. Le bouton n'a qu'un texte : le point du Live passe
    /// à gauche de l'image, celui de la mise à jour à droite.
    private func refreshStatusTitle() {
        guard let button = statusItem?.button else { return }
        let title = NSMutableAttributedString()
        if isLive {
            title.append(NSAttributedString(string: "●", attributes: [.foregroundColor: NSColor.systemRed]))
            button.imagePosition = .imageTrailing
        } else if updateAvailable {
            title.append(NSAttributedString(string: "•", attributes: [.foregroundColor: NSColor.systemOrange]))
            button.imagePosition = .imageLeading
        } else {
            button.imagePosition = .imageOnly
        }
        button.attributedTitle = title
    }

    /// Les réglages ouvrent notre propre fenêtre (voir `SettingsWindowController`
    /// pour le détail) : `showSettingsWindow:` ne trouvait personne pour lui
    /// répondre dans une app agent, et échouait sans un mot.
    @objc private func openSettings() {
        settingsWindow.show(tab: .general)
    }

    /// Accès fiable au presse-papier depuis le menu, indépendant du raccourci
    /// clavier global (qui peut échouer si la combinaison est déjà prise).
    @objc private func openClipboardWindow() {
        clipboardWindow?.show()
    }

    @objc private func toggleLive() {
        panelController?.viewModel.live.toggle()
    }

    @objc private func customizeLive() {
        panelController?.viewModel.live.openCustomization()
    }

    @objc private func screenParametersChanged() {
        panelController?.reposition()
    }

    func applicationWillTerminate(_ notification: Notification) {
        panelController?.viewModel.usageHistory.save()
        // Rendre la Concentration et la souris dans l'état où on les a trouvées.
        panelController?.viewModel.live.stop(waitForFocus: true)
        NotificationCenter.default.removeObserver(self)
    }
}
