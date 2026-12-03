import SwiftUI

/// Contenu du panneau : rangée des onglets (mascotte, bouton Live, onglets) et
/// l'onglet choisi. Pendant un Live, la barre d'outils du présentateur prend
/// sa place.
struct IslandContentView: View {
    @ObservedObject var viewModel: NotchViewModel
    @EnvironmentObject var settings: OtterSettings

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 9) {
                if viewModel.live.isActive, viewModel.liveDetour != nil {
                    HStack {
                        OtterActionLink(title: "Barre Live", icon: "chevron.left", tint: Otter.textSecondary) {
                            viewModel.liveDetour = nil
                        }
                        Spacer(minLength: 0)
                    }
                    panel
                } else if viewModel.live.isActive {
                    LiveToolbar(live: viewModel.live, style: viewModel.live.style)
                } else {
                    HStack(spacing: 8) {
                        // La mascotte loge dans la rangée des onglets, où il
                        // reste ~95 pt libres, plutôt que de prendre une
                        // colonne entière au panneau.
                        if settings.otterEnabled {
                            OtterSceneView(mood: viewModel.otterMood, event: viewModel.otterEvent)
                                .frame(width: OtterSceneHolder.side, height: OtterSceneHolder.side)
                                .padding(.vertical, -3) // déborde un peu sur l'écart, sans grandir la rangée
                        }
                        liveButton
                        Spacer(minLength: 0)
                        NotchTabBar(
                            selection: $viewModel.selectedTab,
                            maxSlots: tabSlots,
                            // Pastille sur l'onglet IA : des demandes y attendent,
                            // sans qu'elles prennent la place du reste de l'île.
                            badges: viewModel.inbox.requests.isEmpty ? [] : [.ai]
                        )
                    }
                    panel
                        // Le petit mot d'anniversaire, posé sur l'accueil.
                        .overlay(alignment: .bottom) {
                            if viewModel.selectedTab == .home, viewModel.birthdayBannerVisible {
                                BirthdayBanner(
                                    name: settings.displayFirstName,
                                    year: Calendar.current.component(.year, from: Date()),
                                    onClose: { viewModel.dismissBirthdayBanner() }
                                )
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: viewModel.birthdayBannerVisible)
                }
            }
            // Pas de Spacer ici : la colonne de contenu et un Spacer sont tous
            // deux flexibles, le HStack leur partageait donc la largeur et le
            // Spacer en volait une dizaine de points. Résultat, « Batterie » se
            // tronquait alors que la rangée tient largement (143 pt mesurés).
            // Les panneaux sont déjà en maxWidth: .infinity : ils occupent la
            // place, ce qui est exactement ce qu'on veut.
        }
        .padding(.horizontal, 16)
        .padding(.top, MenuBarPanelView.topPadding)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Cases d'onglets qui tiennent dans la rangée du haut, après la mascotte et
    /// le bouton Live. Au-delà, la barre pagine avec une flèche ›, plutôt que
    /// d'écraser le bouton Live (il passait sur deux lignes, « Li / ve »).
    private var tabSlots: Int {
        let content = viewModel.expandedSize.width - 32          // marges de la carte
        let otter: CGFloat = settings.otterEnabled ? OtterSceneHolder.side + 8 : 0
        let live: CGFloat = 54 + 8                                 // bouton Live + écart
        let available = content - otter - live - 8 - NotchTabBar.railPadding
        return max(3, Int(available / NotchTabBar.slotWidth))
    }

    /// Lance le mode présentateur. À gauche de la barre d'onglets, à part :
    /// c'est une action, pas un onglet.
    private var liveButton: some View {
        Button {
            viewModel.live.start()
        } label: {
            HStack(spacing: 4) {
                Circle().fill(Color.red).frame(width: 6, height: 6)
                Text("Live").font(.system(size: 10.5, weight: .semibold))
            }
            .foregroundStyle(Otter.textPrimary)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Capsule().fill(Otter.ink(0.08)))
            // Jamais sur deux lignes, quelle que soit la place laissée.
            .fixedSize()
        }
        .buttonStyle(OtterPressStyle(scale: 0.93))
        .help("Mode présentateur : dessin, effets de curseur, touches, masquage (⌃⌥L)")
    }

    @ViewBuilder
    private var panel: some View {
        switch viewModel.selectedTab {
        case .home:
            OtterStatusPanel(
                battery: viewModel.battery,
                pomodoro: viewModel.pomodoro,
                calendar: viewModel.calendar,
                nowPlaying: viewModel.nowPlaying,
                memory: viewModel.memory,
                memos: viewModel.memos,
                showBattery: settings.showBattery,
                onOpenMirror: { viewModel.selectedTab = .mirror },
                onOpenAgenda: { viewModel.selectedTab = .agenda },
                onShowAllShortcuts: { viewModel.selectedTab = .shortcuts },
                onAddShortcuts: { viewModel.openSettings(.shortcuts) }
            )
        case .music:
            MusicPanel(provider: viewModel.nowPlaying, volume: viewModel.volume)
        case .agenda:
            AgendaPanel(calendar: viewModel.calendar, memos: viewModel.memos)
        case .memos:
            MemosPanel(store: viewModel.memos)
        case .shelf:
            ShelfPanel(shelf: viewModel.shelf)
        case .clipboard:
            ClipboardPanel(clipboard: viewModel.clipboard) { item in
                viewModel.pasteFromClipboard(item)
            }
        case .monitor:
            MonitorPanel(
                monitor: viewModel.systemMonitor,
                memory: viewModel.memory,
                battery: viewModel.battery,
                history: viewModel.usageHistory,
                showBattery: settings.showBattery,
                onOpenWindow: { viewModel.openMonitorWindow() }
            )
        case .shortcuts:
            ShortcutsPanel(
                store: QuickShortcutStore.shared,
                onOpenSettings: { viewModel.openSettings(.shortcuts) },
                onToggleMenuBar: { NotificationCenter.default.post(name: .otterToggleMenuBar, object: nil) }
            )
        case .ai:
            AIPanel(monitor: viewModel.aiUsage, inbox: viewModel.inbox, onOpenSettings: { viewModel.openSettings(.ai) })
        case .mirror:
            MirrorPanel { withEffects in viewModel.openMirrorWindow(withEffects: withEffects) }
        case .screenshots:
            ScreenshotsPanel(screenshot: viewModel.screenshot) { url in
                viewModel.copyScreenshot(url)
            }
        }
    }
}
