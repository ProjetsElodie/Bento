import AppKit
import SwiftUI
import Combine

/// Le panneau de Bento, accroché sous la mascotte de la barre des menus.
///
/// `NotchViewModel.isExpanded` reste la seule vérité « ouvert / fermé » : un
/// clic sur la mascotte, le raccourci du presse-papier ou un réveil du
/// Pense-bête la changent, et ce contrôleur montre ou cache la fenêtre en
/// conséquence. Il se referme au clic en dehors, comme un menu.
@MainActor
final class MenuBarPanelController {
    private let settings: OtterSettings
    let viewModel: NotchViewModel
    /// Cadre écran de la mascotte, d'où le panneau descend.
    private let anchorFrame: () -> NSRect?
    private var window: MenuBarPanel?
    private var clipboardHotKey: HotKey?
    /// Notification de capture en bas à droite de l'écran.
    private let screenshotToast: ScreenshotToastController
    /// Clic dans une autre app pendant que le panneau est ouvert : on le ferme.
    private var outsideClickMonitor: Any?
    private var cancellables = Set<AnyCancellable>()

    /// Écart entre la barre des menus et le haut du panneau.
    private let gap: CGFloat = 6
    /// Marge minimale au bord de l'écran.
    private let screenMargin: CGFloat = 8

    init(settings: OtterSettings, anchorFrame: @escaping () -> NSRect?) {
        self.settings = settings
        self.anchorFrame = anchorFrame
        let viewModel = NotchViewModel(settings: settings)
        self.viewModel = viewModel
        self.screenshotToast = ScreenshotToastController(viewModel: viewModel, settings: settings)
        if settings.clipboardEnabled {
            installClipboardHotKey()
        }

        viewModel.$isExpanded
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] expanded in
                if expanded { self?.show() } else { self?.hide() }
            }
            .store(in: &cancellables)
        // Le Live change la taille du panneau (barre d'outils plus large et
        // moins haute) : on le recale.
        // Les rendez-vous du jour font grandir l'accueil.
        Publishers.Merge3(
            viewModel.live.$isActive.map { _ in () },
            viewModel.$liveDetour.map { _ in () },
            viewModel.$extraEventsHeight.removeDuplicates().map { _ in () }
        )
        .receive(on: RunLoop.main)
        .sink { [weak self] in self?.reposition() }
        .store(in: &cancellables)
        // Le clavier n'est prêté au panneau que sur le Pense-bête.
        viewModel.$selectedTab
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] tab in self?.updateKeyAllowance(for: tab) }
            .store(in: &cancellables)
    }

    /// Sur le Pense-bête, un clic dans la zone de saisie rend le panneau key.
    /// En quittant l'onglet, on lâche le clavier : le panneau se cache puis
    /// réapparaît aussitôt, ce qui rend la saisie à l'app d'où l'on vient.
    private func updateKeyAllowance(for tab: NotchTab) {
        let allows = tab == .memos
        guard let window else { return }
        window.allowsKey = allows
        if !allows, window.isKeyWindow, window.isVisible {
            window.orderOut(nil)
            window.orderFrontRegardless()
        }
    }

    /// Clic sur la mascotte : ouvre ou ferme.
    func toggle() {
        viewModel.setExpanded(!viewModel.isExpanded)
    }

    /// Recale le panneau ouvert (changement d'écran, de résolution…).
    func reposition() {
        guard let window, window.isVisible else { return }
        window.setFrame(frame(), display: true)
    }

    private func installClipboardHotKey() {
        let hotKey = HotKey(
            keyCode: UInt32(settings.clipboardHotKeyCode),
            modifiers: UInt32(settings.clipboardHotKeyModifiers)
        ) { [weak viewModel] in
            MainActor.assumeIsolated {
                viewModel?.openClipboard()
            }
        }
        clipboardHotKey = hotKey
        settings.clipboardHotKeyRegistrationFailed = !hotKey.isRegistered
    }

    private func show() {
        let win = window ?? makeWindow()
        window = win
        win.allowsKey = viewModel.selectedTab == .memos
        win.setFrame(frame(), display: true)
        // Ombre de la fenêtre, qui suit la forme arrondie du verre. Le réglage
        // Apparence › Ombre portée la coupe à 0.
        win.hasShadow = OtterAppearance.shared.effectiveShadow > 0
        win.alphaValue = 0
        win.orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            win.animator().alphaValue = 1
        }
        startOutsideClickMonitor()
    }

    private func hide() {
        stopOutsideClickMonitor()
        guard let win = window, win.isVisible else { return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.12
            win.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                // Rouvert entre-temps : on ne cache pas.
                guard self?.viewModel.isExpanded == false else { return }
                win.orderOut(nil)
            }
        })
    }

    /// Les moniteurs globaux ne voient que les clics destinés aux AUTRES apps :
    /// un clic dans le panneau ou sur la mascotte n'y passe pas, et c'est voulu.
    private func startOutsideClickMonitor() {
        guard outsideClickMonitor == nil else { return }
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.viewModel.setExpanded(false)
            }
        }
    }

    private func stopOutsideClickMonitor() {
        if let monitor = outsideClickMonitor {
            NSEvent.removeMonitor(monitor)
            outsideClickMonitor = nil
        }
    }

    /// Sous la mascotte, centré sur elle, sans sortir de l'écran.
    private func frame() -> NSRect {
        let size = viewModel.expandedSize
        let anchor = anchorFrame()
        let screen = anchor.flatMap { rect in
            NSScreen.screens.first { $0.frame.intersects(rect) }
        } ?? NSScreen.main ?? NSScreen.screens.first
        guard let screen else { return NSRect(origin: .zero, size: size) }
        let visible = screen.visibleFrame
        let midX = anchor?.midX ?? visible.maxX - size.width / 2
        let x = min(max(midX - size.width / 2, visible.minX + screenMargin),
                    visible.maxX - size.width - screenMargin)
        let y = visible.maxY - gap - size.height
        return NSRect(x: x, y: y, width: size.width, height: size.height)
    }

    private func makeWindow() -> MenuBarPanel {
        let win = MenuBarPanel()
        let root = MenuBarPanelView(viewModel: viewModel)
            .environmentObject(settings)
        let host = NSHostingView(rootView: root)
        host.autoresizingMask = [.width, .height]
        win.contentView = host
        return win
    }
}
