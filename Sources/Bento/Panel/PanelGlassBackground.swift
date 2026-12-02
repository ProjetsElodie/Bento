import SwiftUI

/// Fond du panneau : Liquid Glass natif (macOS 26+), teinté sombre.
///
/// La teinte reste légère : le matériau ne se lit comme du VERRE que si le
/// fond d'écran continue de vivre à travers. Le contraste du texte blanc est
/// tenu par un voile dégradé, plus dense en haut (là où tombent les onglets)
/// que vers le bas, plutôt que par un aplat noir qui éteindrait le matériau.
/// Par-dessus, le liseré spéculaire partagé (`SpecularRim`) donne la tranche
/// « goutte d'eau ».
struct PanelGlassBackground: View {
    let cornerRadius: CGFloat

    /// « Réduire la transparence » : repli en noir quasi opaque, sans matériau.
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    /// Observé directement : la teinte et l'opacité du verre se règlent en
    /// direct depuis Réglages › Apparence.
    @ObservedObject private var appearance = OtterAppearance.shared

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    private var scrim: LinearGradient {
        LinearGradient(
            colors: [
                .black.opacity(min(0.9, 0.30 * appearance.effectiveReadability)),
                .black.opacity(min(0.9, 0.16 * appearance.effectiveReadability)),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var body: some View {
        Group {
            if reduceTransparency {
                shape.fill(Color.black.opacity(0.96))
            } else {
                Color.clear
                    .liquidGlassBackground(in: shape, tint: Otter.glassTint)
                    .overlay(shape.fill(scrim))
            }
        }
        .overlay(SpecularRim(shape: shape, strength: appearance.effectiveRim))
    }
}
