import AppKit

/// Fenêtre transparente du panneau, posée sous la mascotte de la barre des
/// menus. Elle ne devient jamais main, et key seulement quand `allowsKey` le
/// permet (onglet Pense-bête, pour écrire) : ailleurs, le presse-papier doit
/// coller là où l'on était. Le panneau reste non activant : l'app d'où l'on
/// vient garde la main, même pendant qu'on tape une note.
final class MenuBarPanel: NSPanel {
    /// Autorise la saisie au clavier. Le contrôleur l'allume sur l'onglet
    /// Pense-bête et l'éteint partout ailleurs.
    var allowsKey = false

    init() {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isMovable = false
        backgroundColor = .clear
        isOpaque = false
        // L'ombre suit la forme arrondie du contenu (zones transparentes exclues).
        hasShadow = true
        hidesOnDeactivate = false
    }

    override var canBecomeKey: Bool { allowsKey }
    override var canBecomeMain: Bool { false }
}
