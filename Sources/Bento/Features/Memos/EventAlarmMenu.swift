import SwiftUI
import AppKit

/// Un clic sur un rendez-vous ouvre ce petit menu : régler un réveil avant
/// (15 min proposé en premier), le retirer, ou rejoindre la visio.
/// Le réveil rejoint le Pense-bête, où il se voit et se supprime comme une note.
struct EventAlarmMenu<Label: View>: View {
    let event: AgendaEvent
    @ObservedObject var store: MemoStore
    @ViewBuilder var label: Label

    /// Délai proposé en premier.
    static var defaultMinutes: Int { 15 }
    private let otherChoices = [5, 30, 60]

    var body: some View {
        Menu {
            if let url = event.meetingURL {
                Button("Rejoindre la visio") { NSWorkspace.shared.open(url) }
                Divider()
            }
            choice(Self.defaultMinutes, title: "Me prévenir 15 min avant")
            Menu("Autre délai") {
                ForEach(otherChoices, id: \.self) { minutes in
                    choice(minutes, title: Self.delayText(minutes) + " avant")
                }
                choice(0, title: "À l'heure du rendez-vous")
            }
            if let current = store.alarm(for: event), let alarm = current.alarm {
                Divider()
                Button("Retirer le réveil de \(alarm.formatted(date: .omitted, time: .shortened))") {
                    store.removeAlarm(for: event)
                }
            }
        } label: {
            label.contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .help(store.alarm(for: event) == nil
              ? "Ajouter un réveil avant ce rendez-vous"
              : "Réveil réglé : cliquer pour le changer")
    }

    @ViewBuilder
    private func choice(_ minutes: Int, title: String) -> some View {
        let date = event.start.addingTimeInterval(TimeInterval(-minutes * 60))
        let isCurrent = store.alarm(for: event)?.alarm == date
        // Un Toggle, pas un Button avec Label : dans un menu macOS, c'est lui
        // qui affiche la coche ✓ du délai déjà choisi.
        Toggle(title, isOn: Binding(
            get: { isCurrent },
            set: { on in
                if on {
                    store.setAlarm(for: event, minutesBefore: minutes)
                } else {
                    store.removeAlarm(for: event)
                }
            }
        ))
        // Trop tard pour ce délai : l'heure du réveil est déjà passée.
        .disabled(date <= Date())
    }

    static func delayText(_ minutes: Int) -> String {
        minutes >= 60 ? "\(minutes / 60) h" : "\(minutes) min"
    }
}

/// Petite cloche à côté de l'heure d'un rendez-vous qui a son réveil.
struct EventAlarmBadge: View {
    let event: AgendaEvent
    @ObservedObject var store: MemoStore

    var body: some View {
        if store.alarm(for: event)?.hasPendingAlarm == true {
            Image(systemName: "bell.fill")
                .font(.system(size: 8, weight: .semibold))
                .foregroundStyle(Otter.accent)
        }
    }
}
