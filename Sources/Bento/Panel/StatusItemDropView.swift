import AppKit

/// Zone de dépôt posée sur la mascotte de la barre des menus : un fichier
/// glissé dessus ouvre le panneau sur l'Étagère, et y atterrit s'il est lâché
/// là. Elle remplace le dépôt sur l'encoche.
///
/// Transparente aux clics (`hitTest` renvoie nil) : le clic gauche et le clic
/// droit continuent d'arriver au bouton. AppKit choisit la cible d'un
/// glisser-déposer d'après les types enregistrés, pas d'après `hitTest`.
final class StatusItemDropView: NSView {
    /// Le glisser vient d'arriver sur la mascotte.
    var onDragEnter: () -> Void = {}
    /// Fichiers lâchés sur la mascotte.
    var onDrop: ([URL]) -> Void = { _ in }

    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes([.fileURL])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) non supporté")
    }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        onDragEnter()
        return .copy
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let urls = sender.draggingPasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL] ?? []
        guard !urls.isEmpty else { return false }
        onDrop(urls)
        return true
    }
}
