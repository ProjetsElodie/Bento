import AppKit

/// Fenêtre transparente du panneau, posée sous la mascotte de la barre des
/// menus. Elle ne devient jamais key/main pour ne pas voler le focus à l'app
/// active : le presse-papier doit coller là où l'on était.
final class MenuBarPanel: NSPanel {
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

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
