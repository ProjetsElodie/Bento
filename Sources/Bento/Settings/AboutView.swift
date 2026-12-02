import SwiftUI
import AppKit

/// Guide de l'app : raccourcis, fonctionnement, fonctionnalités, permissions.
/// Affiché dans la fenêtre « À propos » (menu de la loutre) et dans l'onglet
/// À propos des réglages.
struct AboutView: View {
    private static var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "dev"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header

                section("Comment ça marche", icon: "menubar.rectangle") {
                    row("cursorarrow.click", "Clic sur la mascotte (barre des menus)", "Le panneau s'ouvre juste en dessous, sur l'onglet laissé la dernière fois. Un clic ailleurs, ou un nouveau clic sur la mascotte, le referme. Clic droit : ce menu.")
                    row("face.smiling", "La mascotte est un indicateur vivant", "Elle danse quand la musique joue, stresse quand la RAM sature, se cache batterie faible, met son casque pendant un Pomodoro, regarde l'heure quand un RDV approche, passe le chiffon pendant le nettoyage, s'allonge sous la lune la nuit. Elle réagit aussi dans l'instant : flash quand tu prends une capture, liste cochée quand tu approuves Claude Code, elle attrape les fichiers déposés sur l'étagère.")
                }

                section("Raccourcis", icon: "keyboard") {
                    row("option", "⌥V — Presse-papier", "Depuis n'importe quel champ de texte : l'historique s'ouvre sans voler le focus, clique un item (texte ou capture) → collé directement. Modifiable dans les réglages.")
                    row("command", "⌘, — Réglages", "Depuis la fenêtre de réglages ouverte.")
                    row("square.and.arrow.down", "Glisser un fichier sur la mascotte", "Ouvre le panneau sur l'Étagère pour le déposer (puis AirDrop ou glisser ailleurs).")
                }

                section("Fonctionnalités", icon: "sparkles") {
                    row("doc.on.clipboard", "Presse-papier", "Historique des 30 derniers éléments copiés. Chaque capture d'écran y entre automatiquement — ⌥V, clic, collée.")
                    row("camera.viewfinder", "Captures", "Chaque capture part directement dans le presse-papier (⌘⇧4 puis ⌘V). Notification en bas à droite de l'écran, onglet dédié avec la dernière en grand et les précédentes en bande, glisser-déposer vers une autre app.")
                    row("calendar", "Agenda", "Mini calendrier navigable (clic sur un jour → ses réunions), prochains RDV, lien visio cliquable, rappels à cocher.")
                    row("music.note", "Musique", "Spotify / Apple Music : titre, contrôles, la mascotte danse en rythme.")
                    row("memorychip", "Système", "RAM (pression colorée), batterie et temps restant.")
                    row("moon.fill", "Concentration (Pomodoro)", "Session de travail puis pause, durées réglables. Une session met le Mac en Concentration, peut couper la musique, et la coupe à la fin ou dès que tu mets en pause. macOS n'autorisant aucune app à toucher la Concentration, ça passe par un raccourci de l'app Raccourcis — le menu se règle dans Réglages › Concentration.")
                    row("keyboard", "Nettoyage clavier", "Petite icône 🧹 de l'accueil : verrouille TOUTES les frappes pour nettoyer, le panneau reste ouvert, seul le clic Déverrouiller libère.")
                    row("camera.fill", "Miroir", "La caméra en petit, pour se recoiffer avant une visio.")
                    row("terminal.fill", "Inbox Claude Code", "Une demande de validation Claude Code apparaît dans le panneau, approuve ou refuse d'un clic (~/.bento/inbox).")
                }

                section("Installation et mise à jour", icon: "arrow.down.circle") {
                    row("externaldrive.fill.badge.plus", "Installeur .dmg", "Ouvre le .dmg, glisse Bento sur Applications. Si tu la lances d'ailleurs, elle propose de s'y installer toute seule au premier lancement.")
                    row("arrow.down.circle", "Depuis l'app", "Réglages › Mise à jour : Bento télécharge la nouvelle version, remplace l'app à sa place et redémarre. Pas de zip, pas de quarantaine Gatekeeper, pas de spctl.")
                    row("lock.shield", "Et les permissions ?", "Elles ne survivent que si les builds sont signées avec une identité stable — l'onglet Mise à jour le dit franchement. Voir docs/SIGNING.md.")
                }

                section("Permissions — le mode d'emploi", icon: "lock.shield") {
                    row("folder.badge.questionmark", "D'abord : /Applications", "Lancée d'ailleurs (Téléchargements…), macOS change l'identité de l'app à chaque lancement : les permissions cochées ne s'appliquent JAMAIS. Le diagnostic des réglages le signale.")
                    row("figure.wave", "Accessibilité", "Pour le collage automatique au clic (⌘V simulé).")
                    row("keyboard.badge.ellipsis", "Surveillance des saisies", "Pour le verrouillage clavier du mode nettoyage.")
                    row("calendar.badge.checkmark", "Calendrier et Rappels", "Pour l'onglet Agenda.")
                    row("gearshape.arrow.triangle.2.circlepath", "Automatisation", "Pour lire l'état de Spotify / Apple Music.")
                    row("arrow.clockwise", "Après avoir coché : relancer l'app", "Une permission n'est lue qu'au lancement. Et après une mise à jour (signature ad-hoc), macOS peut re-décocher : − puis + dans le panneau concerné.")
                }

                Text("Open source (MIT) — github.com/ProjetsElodie/Bento")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 4)
            }
            .padding(16)
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text("Bento")
                    .font(.title2.weight(.semibold))
                Text("Version \(Self.version) — tout rangé au même endroit, avec une mascotte de compagnie")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func section(_ title: String, icon: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.primary.opacity(0.05)))
    }

    private func row(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .frame(width: 16)
                .foregroundStyle(.secondary)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.caption.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Fenêtre « À propos » indépendante, ouverte depuis le menu de la loutre.
@MainActor
final class AboutWindowController {
    private var window: NSWindow?

    func show() {
        let win = window ?? makeWindow()
        window = win
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let host = NSHostingView(rootView: AboutView())
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 470, height: 560),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        win.title = "À propos de Bento"
        win.contentView = host
        win.isReleasedWhenClosed = false
        win.center()
        return win
    }
}
