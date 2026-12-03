import SwiftUI
import UserNotifications

/// Le jour de l'anniversaire : la mascotte danse avec un chapeau de fête, des
/// confettis tombent, un petit mot attend dans le panneau et une notification
/// le souhaite le matin. La date se règle dans Réglages › Général.
enum Birthday {
    /// Heure à partir de laquelle la notification du matin part.
    static let morningHour = 8

    /// Petits mots, un par an (tiré d'après l'année : le même toute la
    /// journée, un autre l'an prochain).
    private static let messages = [
        "Aujourd'hui, c'est toi la vedette. Je danse pour toi !",
        "Une année de plus, et toujours aussi géniale. Profite de chaque minute !",
        "Je t'ai gardé la plus belle part du bento. Belle journée à toi !",
        "Que cette nouvelle année t'apporte plein de belles surprises.",
        "Aujourd'hui, on fait une pause pour te fêter. Tu le mérites !",
        "Je n'ai pas de bougies, mais j'ai un chapeau. Joyeuse fête !",
    ]

    static func title(name: String) -> String {
        name.isEmpty ? "Joyeux anniversaire ! 🎂" : "Joyeux anniversaire \(name) ! 🎂"
    }

    static func message(year: Int) -> String {
        messages[((year % messages.count) + messages.count) % messages.count]
    }

    static func daysIn(month: Int) -> Int {
        switch month {
        case 2: return 29
        case 4, 6, 9, 11: return 30
        default: return 31
        }
    }

    static func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        let names = formatter.standaloneMonthSymbols ?? []
        guard names.indices.contains(month - 1) else { return "\(month)" }
        return names[month - 1].capitalized
    }
}

/// Notification du matin. La permission est demandée quand on active la fête.
enum BirthdayNotifications {
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func post(name: String, year: Int) {
        let content = UNMutableNotificationContent()
        content.title = Birthday.title(name: name)
        content.body = Birthday.message(year: year)
        content.sound = .default
        let request = UNNotificationRequest(identifier: "bento-birthday-\(year)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
}

/// Le petit mot, posé en bas du panneau d'accueil. Une croix le range pour
/// la journée.
struct BirthdayBanner: View {
    let name: String
    let year: Int
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("🎁").font(.system(size: 20))
            VStack(alignment: .leading, spacing: 2) {
                Text(Birthday.title(name: name))
                    .font(.otterTitle)
                    .foregroundStyle(Otter.textPrimary)
                Text(Birthday.message(year: year))
                    .font(.otterMeta)
                    .foregroundStyle(Otter.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(Otter.textTertiary)
                    .frame(width: 16, height: 16)
                    .background(Circle().fill(Otter.tileFill))
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("Ranger le petit mot")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: Otter.Radius.large, style: .continuous)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: Otter.Radius.large, style: .continuous)
                        .stroke(Otter.accent.opacity(0.5), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
    }
}
