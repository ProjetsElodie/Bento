import Foundation

/// Onglets de la carte étendue.
/// Ordre = priorité d'usage : presse-papier et captures juste après l'accueil
/// (ce sont les onglets les plus utilisés).
///
/// L'onglet d'accueil s'appelait « Loutre » et portait une patte : il était
/// nommé d'après sa décoration, pas d'après son contenu. Il regroupe les
/// indicateurs, le calendrier et le lecteur — c'est un accueil.
enum NotchTab: String, CaseIterable, Identifiable {
    case home
    case clipboard
    case screenshots
    case monitor
    case agenda
    case memos
    case shelf
    case shortcuts
    case ai

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .home: return "square.grid.2x2.fill"
        case .monitor: return "gauge.with.dots.needle.50percent"
        case .agenda: return "calendar"
        case .memos: return "checklist"
        case .shelf: return "tray.full.fill"
        case .clipboard: return "doc.on.clipboard"
        case .screenshots: return "camera.viewfinder"
        case .ai: return "brain"
        case .shortcuts: return "bolt.fill"
        }
    }

    var title: String {
        switch self {
        case .home: return "Accueil"
        case .monitor: return "Moniteur"
        case .agenda: return "Agenda"
        case .memos: return "Pense-bête"
        case .shelf: return "Étagère"
        case .clipboard: return "Presse-papier"
        case .screenshots: return "Captures"
        case .ai: return "Assistants IA"
        case .shortcuts: return "Raccourcis"
        }
    }
}

/// Éléments de l'accueil qu'on peut afficher ou masquer
/// (Réglages › Fonctionnalités). La batterie garde son réglage historique,
/// `showBattery`.
enum HomeItem: String, CaseIterable, Identifiable {
    case memory, nextEvent, pomodoro, calendar, shortcuts

    var id: String { rawValue }

    var title: String {
        switch self {
        case .memory: return "Mémoire (RAM)"
        case .nextEvent: return "Prochain rendez-vous"
        case .pomodoro: return "Pomodoro"
        case .calendar: return "Mini calendrier"
        case .shortcuts: return "Raccourcis"
        }
    }

    var icon: String {
        switch self {
        case .memory: return "memorychip"
        case .nextEvent: return "calendar.badge.clock"
        case .pomodoro: return "timer"
        case .calendar: return "calendar"
        case .shortcuts: return "bolt.fill"
        }
    }
}
