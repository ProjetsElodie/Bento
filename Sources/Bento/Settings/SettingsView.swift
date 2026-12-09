import SwiftUI

/// Page des réglages, dans l'ordre du sommaire.
enum SettingsTab: Hashable, CaseIterable, Identifiable {
    case general, features, shortcuts, ai, appearance, clipboard, screenshots, monitor, permissions, focus, update, about

    var id: Self { self }

    var title: String {
        switch self {
        case .general: return "Général"
        case .features: return "Fonctionnalités"
        case .shortcuts: return "Raccourcis et barre"
        case .ai: return "Assistants IA"
        case .appearance: return "Apparence"
        case .clipboard: return "Presse-papier"
        case .screenshots: return "Captures d'écran"
        case .monitor: return "Moniteur"
        case .permissions: return "Autorisations"
        case .focus: return "Concentration"
        case .update: return "Mise à jour"
        case .about: return "À propos"
        }
    }

    var icon: String {
        switch self {
        case .general: return "gearshape"
        case .features: return "switch.2"
        case .shortcuts: return "bolt.fill"
        case .ai: return "brain"
        case .appearance: return "paintpalette"
        case .clipboard: return "doc.on.clipboard"
        case .screenshots: return "camera.viewfinder"
        case .monitor: return "gauge.with.dots.needle.33percent"
        case .permissions: return "lock.shield"
        case .focus: return "moon.fill"
        case .update: return "arrow.down.circle"
        case .about: return "info.circle"
        }
    }
}

/// Qui commande l'onglet ouvert. Vit en dehors de la vue, dans l'AppDelegate :
/// « Rechercher les mises à jour… » doit POUVOIR ouvrir les réglages sur
/// l'onglet Mise à jour, et un `@State` interne à la vue ne se pilote pas de
/// l'extérieur. C'est ce qui manquait : le menu lançait bien la vérification,
/// mais la fenêtre s'ouvrait sur Général et la version disponible restait
/// invisible, deux clics plus loin.
@MainActor
final class SettingsRouter: ObservableObject {
    @Published var tab: SettingsTab = .general
}

/// Fenêtre de réglages (⌘,). Simple pour l'instant, s'étoffe avec les modules.
struct SettingsView: View {
    @EnvironmentObject var settings: OtterSettings
    @EnvironmentObject var router: SettingsRouter
    @ObservedObject var updater: Updater
    @State private var launchAtLogin = LaunchAtLogin.isEnabled
    @State private var launchAtLoginError: String?
    @State private var launchAtLoginNeedsApproval = LaunchAtLogin.needsApproval
    @State private var floatingThumbnail = SystemScreenshotSettings.floatingThumbnailEnabled

    /// Sommaire à gauche, page à droite, comme les Réglages Système. Les
    /// onglets en haut ne tenaient plus dans la largeur : macOS en cachait la
    /// moitié derrière un bouton « » ».
    var body: some View {
        HStack(spacing: 0) {
            List(selection: tabSelection) {
                ForEach(SettingsTab.allCases) { tab in
                    Label(tab.title, systemImage: tab.icon)
                        .tag(tab)
                }
            }
            .listStyle(.sidebar)
            .frame(width: 190)

            Divider()

            page(router.tab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 680, idealWidth: 720, minHeight: 460, idealHeight: 560)
    }

    /// `List` veut une sélection optionnelle ; le routeur, lui, a toujours une page.
    private var tabSelection: Binding<SettingsTab?> {
        Binding(
            get: { router.tab },
            set: { if let tab = $0 { router.tab = tab } }
        )
    }

    @ViewBuilder
    private func page(_ tab: SettingsTab) -> some View {
        switch tab {
        case .general: general
        case .features: FeaturesSettingsView()
        case .shortcuts: ShortcutsSettingsView()
        case .ai: AISettingsView()
        case .appearance: AppearanceSettingsView()
        case .clipboard: clipboard
        case .screenshots: screenshots
        case .monitor: monitor
        case .permissions: PermissionsSettingsView()
        case .focus: FocusSettingsView()
        case .update: UpdateSettingsView(updater: updater)
        case .about: about
        }
    }

    private var general: some View {
        Form {
            Section("Démarrage") {
                Toggle("Lancer au démarrage", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in
                        launchAtLoginError = LaunchAtLogin.set(enabled)
                        launchAtLogin = LaunchAtLogin.isEnabled // resynchronise avec le vrai statut
                        launchAtLoginNeedsApproval = LaunchAtLogin.needsApproval
                    }
                if let error = launchAtLoginError {
                    caption(error, color: .red)
                } else if launchAtLoginNeedsApproval {
                    caption("Approuve Bento dans Réglages Système › Général › Éléments de connexion.", color: .orange)
                }
                Toggle("Ouvrir le panneau s'il y a un rendez-vous aujourd'hui", isOn: $settings.openOnAppointments)
                caption("Une fois par jour, dès que Bento est prête (au démarrage du Mac, 7 h passées) et que ton agenda a un rendez-vous pas encore terminé. Sans rendez-vous, le panneau reste fermé.", color: .secondary)
            }

            Section {
                Toggle("Fêter mon anniversaire", isOn: Binding(
                    get: { settings.birthdayMonth > 0 },
                    set: { on in
                        if on {
                            // 1er janvier, pas aujourd'hui : sinon la fête
                            // démarrerait avant qu'on ait choisi sa vraie date.
                            settings.birthdayMonth = 1
                            settings.birthdayDay = 1
                            BirthdayNotifications.requestAuthorization()
                        } else {
                            settings.birthdayMonth = 0
                            settings.birthdayDay = 0
                        }
                    }
                ))
                if settings.birthdayMonth > 0 {
                    LabeledContent("Date") {
                        HStack(spacing: 6) {
                            Picker("Jour", selection: $settings.birthdayDay) {
                                ForEach(1...Birthday.daysIn(month: settings.birthdayMonth), id: \.self) { day in
                                    Text("\(day)").tag(day)
                                }
                            }
                            .labelsHidden()
                            .fixedSize()
                            Picker("Mois", selection: $settings.birthdayMonth) {
                                ForEach(1...12, id: \.self) { month in
                                    Text(Birthday.monthName(month)).tag(month)
                                }
                            }
                            .labelsHidden()
                            .fixedSize()
                        }
                    }
                    .onChange(of: settings.birthdayMonth) { _, month in
                        settings.birthdayDay = min(settings.birthdayDay, Birthday.daysIn(month: month))
                    }
                    TextField("Prénom", text: $settings.firstName, prompt: Text(settings.displayFirstName))
                    Button("Voir la fête") {
                        NotificationCenter.default.post(name: .bentoBirthdayPreview, object: nil)
                    }
                }
            } header: {
                Text("Anniversaire")
            } footer: {
                caption("Le jour J, la mascotte danse avec un chapeau de fête, des confettis tombent et un petit mot t'attend dans le panneau. Une notification te le souhaite le matin. La date reste sur ton Mac, sans l'année. « Voir la fête » la montre quelques secondes, pour essayer.")
            }


        }
        .formStyle(.grouped)
    }

    private var clipboard: some View {
        Form {
            Section {
                Toggle("Presse-papier (raccourci global)", isOn: $settings.clipboardEnabled)
                LabeledContent("Raccourci d'ouverture") {
                    ShortcutRecorderView(
                        keyCode: $settings.clipboardHotKeyCode,
                        modifiers: $settings.clipboardHotKeyModifiers
                    )
                }
                caption("⌥V par défaut : ouvre l'historique depuis n'importe quel champ de texte, clique un item (texte ou capture d'écran) pour le coller. Clique pour enregistrer une nouvelle combinaison. Redémarre Bento après changement.")
                if settings.clipboardHotKeyRegistrationFailed {
                    caption("Cette combinaison n'a pas pu être enregistrée (déjà prise par une autre app ou le système) — la frappe passe telle quelle. Choisis-en une autre.", color: .red)
                }
                Button("Autoriser l'Accessibilité (collage auto)") {
                    Paster.ensureAccessibility()
                }
            }

        }
        .formStyle(.grouped)
    }

    private var screenshots: some View {
        Form {
            Section {
                Toggle("Notification des captures d'écran (en bas à droite)", isOn: $settings.screenshotPreviewEnabled)
                toggle("Copier la capture dans le presse-papier",
                       "⌘⇧4 puis ⌘V directement : `screencapture` n'écrit que sur le disque, Bento met la capture dans le presse-papier. Redémarre Bento après changement de l'aperçu.",
                       isOn: $settings.screenshotAutoCopy)
                // LA cause du « ça met très longtemps » : tant que la vignette Apple
                // est à l'écran, le fichier n'existe pas encore sur le disque.
                Toggle("Vignette flottante de macOS", isOn: floatingThumbnailBinding)
                caption(floatingThumbnail
                        ? "Active : après ⌘⇧4, macOS garde la capture ~5 s le temps d'afficher sa vignette en bas à droite, et n'écrit le fichier qu'ensuite. Tant qu'elle est là, AUCUNE app ne peut voir la capture — d'où l'attente avant qu'elle arrive dans le presse-papier. Décoche pour que ce soit immédiat : la notification de Bento la remplace (clic pour modifier, glisser, copier)."
                        : "Désactivée : la capture est écrite tout de suite, la notification et le presse-papier suivent dans la foulée. S'applique dès la prochaine capture.",
                        color: floatingThumbnail ? .orange : .secondary)
            }

        }
        .formStyle(.grouped)
    }

    private var monitor: some View {
        Form {
            Section {
                Toggle("Suivre ce qui ralentit le Mac au fil des jours", isOn: $settings.monitorHistoryEnabled)
                Toggle("Noter les pages web lors des emballements", isOn: $settings.monitorRecordPageTitles)
                    .disabled(!settings.monitorHistoryEnabled)
            } footer: {
                caption("Un relevé par minute, gardé 14 jours, uniquement sur ce Mac. Alimente l'onglet Historique et le diagnostic du Moniteur.")
            }
        }
        .formStyle(.grouped)
    }


    /// Interrupteur avec son explication en sous-titre. Dans un formulaire
    /// groupé, macOS l'affiche sous le titre et la fait passer à la ligne ; en
    /// rangée séparée, l'ancienne mise en page la tronquait au bord droit.
    private func toggle(_ title: String, _ detail: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(title)
            Text(detail)
        }
    }

    /// Texte d'aide : petit, secondaire, et qui passe TOUJOURS à la ligne au
    /// lieu de finir en « … ».
    private func caption(_ text: String, color: Color = .secondary) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Miroir de la préférence système `com.apple.screencapture show-thumbnail`.
    /// Le @State local sert uniquement à rafraîchir la vue : la vérité reste
    /// dans les préférences de macOS, relues à l'ouverture des réglages.
    private var floatingThumbnailBinding: Binding<Bool> {
        Binding(
            get: { floatingThumbnail },
            set: { enabled in
                SystemScreenshotSettings.setFloatingThumbnail(enabled)
                floatingThumbnail = enabled
            }
        )
    }


    private var about: some View {
        // Guide complet (raccourcis, fonctionnement, permissions) — le même que
        // la fenêtre « À propos » du menu de la mascotte.
        AboutView()
    }
}
