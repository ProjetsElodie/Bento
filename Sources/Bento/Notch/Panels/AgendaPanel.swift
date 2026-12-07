import SwiftUI
import AppKit

/// Panneau Agenda : mini calendrier navigable à gauche, prochains RDV à
/// droite. Les évènements terminés sortent de la liste (fenêtre
/// glissante rechargée par le provider).
struct AgendaPanel: View {
    @ObservedObject var calendar: CalendarProvider
    /// Réveils posés sur les rendez-vous.
    let memos: MemoStore

    var body: some View {
        Group {
            if !calendar.hasAccess {
                OtterTile(horizontalPadding: 12, verticalPadding: 10) {
                    permissionHint
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                // Deux modules côte à côte plutôt qu'un filet vertical : le
                // calendrier et la journée sont deux objets, pas deux moitiés.
                HStack(alignment: .top, spacing: 8) {
                    OtterTile {
                        MiniCalendarView(calendar: calendar)
                            .frame(maxHeight: .infinity, alignment: .top)
                    }
                    OtterTile {
                        list
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder
    private var list: some View {
        VStack(alignment: .leading, spacing: 7) {
            if let browsed = calendar.browsedDate {
                // Jour choisi dans le mini calendrier : sa journée entière
                // remplace la liste « à venir ».
                browsedHeader(browsed)
                if calendar.browsedEvents.isEmpty {
                    Text("Rien ce jour-là")
                        .font(.otterLabel)
                        .foregroundStyle(Otter.textTertiary)
                } else {
                    ForEach(calendar.browsedEvents.prefix(4)) { event in
                        eventRow(event)
                    }
                }
            } else if calendar.events.isEmpty {
                OtterEmptyState(
                    icon: "checkmark.circle",
                    title: "Rien de prévu",
                    subtitle: "Profites-en."
                )
            } else {
                sectionHeader("À venir")
                // Cinq RDV : la place des deux rappels d'avant leur revient.
                ForEach(calendar.events.prefix(5)) { event in
                    eventRow(event)
                }
            }
        }
    }

    /// Titre de section, en petites capitales discrètes.
    private func sectionHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.otterMicro)
            .tracking(0.6)
            .foregroundStyle(Otter.textTertiary)
    }

    private var permissionHint: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                OtterIconBadge(icon: "calendar.badge.exclamationmark", tint: Otter.warning)
                // La couleur vit dans la pastille, pas dans le texte : sur un
                // matériau translucide, de l'orange sur fond changeant se lit
                // moins bien que du blanc franc (règle de vibrance).
                Text("Agenda non autorisé")
                    .font(.otterBody)
                    .foregroundStyle(Otter.textPrimary)
            }
            Text("Bento a besoin de l'accès Calendrier pour afficher ta journée.")
                .font(.otterMeta)
                .foregroundStyle(Otter.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            OtterActionLink(title: "Autoriser", icon: "lock.open", tint: Otter.warning) {
                calendar.requestAccess()
            }
        }
    }

    /// En-tête du jour consulté : « Mar. 6 oct. » + croix pour revenir aux
    /// prochains RDV.
    private func browsedHeader(_ date: Date) -> some View {
        HStack(spacing: 6) {
            Text(Self.dayFormatter.string(from: date).capitalized)
                .font(.otterMicro)
                .tracking(0.6)
                .foregroundStyle(Otter.accent)
            Spacer(minLength: 4)
            Button {
                calendar.browse(nil)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(Otter.textTertiary)
                    .frame(width: 14, height: 14)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Revenir aux prochains rendez-vous")
        }
    }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "fr_FR")
        f.dateFormat = "EEE d MMM"
        return f
    }()


    /// Cliquable si un lien de visio est associé : l'ouvre directement.
    private func eventRow(_ event: AgendaEvent) -> some View {
        let hasCall = event.meetingURL != nil
        let content = HStack(spacing: 7) {
            // Pastille de la couleur du calendrier : reconnaître « boulot » de
            // « perso » d'un coup d'œil, ce qu'une icône grise uniforme ne
            // permettait pas.
            Group {
                if hasCall {
                    Image(systemName: "video.fill")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(Otter.accent)
                } else {
                    Circle()
                        .fill(event.color)
                        .frame(width: 7, height: 7)
                        .shadow(color: event.color.opacity(0.6), radius: 3)
                }
            }
            .frame(width: Otter.iconColumn)

            Text(event.title)
                .font(.otterBody)
                .foregroundStyle(Otter.textPrimary)
                .lineLimit(1)
            Spacer(minLength: 6)
            EventAlarmBadge(event: event, store: memos)
            // « Toute la journée » : pas d'heure, le nom seul suffit.
            if !event.isAllDay {
                Text(event.timeText)
                    .font(.otterMeta)
                    .foregroundStyle(Otter.textSecondary)
            }
        }

        // Un clic : réveil avant le rendez-vous, ou visio s'il y a un lien.
        return EventAlarmMenu(event: event, store: memos) { content }
    }
}
