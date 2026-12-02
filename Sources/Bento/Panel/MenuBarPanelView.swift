import SwiftUI

/// Vue racine du panneau qui s'ouvre sous la mascotte de la barre des menus.
struct MenuBarPanelView: View {
    @ObservedObject var viewModel: NotchViewModel
    @EnvironmentObject var settings: OtterSettings
    /// Palette personnalisée (Réglages › Apparence). Les vues lisent
    /// `Otter.accent` sans l'observer : le panneau se reconstruit à chaque
    /// changement de palette pour que tout reprenne la nouvelle couleur.
    @ObservedObject private var appearance = OtterAppearance.shared

    /// Marge au-dessus de la rangée des onglets.
    static let topPadding: CGFloat = 12

    var body: some View {
        ZStack(alignment: .top) {
            PanelGlassBackground(cornerRadius: CGFloat(appearance.effectiveCornerRadius))
            IslandContentView(viewModel: viewModel)
        }
        .frame(width: viewModel.expandedSize.width, height: viewModel.expandedSize.height)
        .id(appearance.revision)
        // Un fichier lâché sur le panneau atterrit sur l'Étagère.
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            viewModel.selectedTab = .shelf
            return viewModel.shelf.handleDrop(providers)
        }
        // Onglet masqué depuis les réglages : on retombe sur le premier visible.
        .onChange(of: settings.visibleTabs) { _, _ in
            if !settings.visibleTabs.contains(viewModel.selectedTab), let first = settings.visibleTabs.first {
                viewModel.selectedTab = first
            }
        }
    }
}
