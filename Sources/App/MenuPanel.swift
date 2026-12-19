import AppKit

// У панели один владелец, включая закрытие. Клик по кнопке строки меню
// не должен одновременно считаться кликом снаружи.
final class MenuPanel: NSObject, NSPopoverDelegate {
    private let popover = NSPopover()
    private weak var button: NSStatusBarButton?
    private var local: Any?
    private var outside: Any?
    private var menus = Set<ObjectIdentifier>()
    var requestingPermission: () -> Bool = { false }
    var onDismiss: (() -> Void)?
    private var shownAt: TimeInterval = 0
    var isShown: Bool { popover.isShown }

    init(button: NSStatusBarButton, content: NSViewController) {
        self.button = button
        super.init()
        popover.behavior = .applicationDefined
        popover.animates = false
        popover.delegate = self
        popover.contentViewController = content
        let center = NotificationCenter.default
        center.addObserver(self,selector:#selector(beginTracking),name:NSMenu.didBeginTrackingNotification,object:nil)
        center.addObserver(self,selector:#selector(endTracking),name:NSMenu.didEndTrackingNotification,object:nil)
        center.addObserver(self,selector:#selector(deactivated),name:NSApplication.didResignActiveNotification,object:nil)
        NSWorkspace.shared.notificationCenter.addObserver(self,selector:#selector(hide),name:NSWorkspace.willSleepNotification,object:nil)
    }

    @objc private func beginTracking(_ note: Notification) {
        if isShown, let menu = note.object as? NSMenu { menus.insert(ObjectIdentifier(menu)) }
    }
    @objc private func endTracking(_ note: Notification) {
        if let menu = note.object as? NSMenu { menus.remove(ObjectIdentifier(menu)) }
    }
    private var overButton: Bool {
        guard let button, let window = button.window else { return false }
        let rect = window.convertToScreen(button.convert(button.bounds,to:nil))
        return rect.contains(NSEvent.mouseLocation)
    }
    @objc private func deactivated(_ note: Notification) {
        guard isShown, !requestingPermission(), !overButton, menus.isEmpty else { return }
        dismiss()
    }
    @objc private func hide(_ note: Notification) { dismiss() }

    func show() {
        guard let button, !isShown else { return }
        if !NSApp.isActive { NSApp.activate() }
        popover.show(relativeTo:button.bounds,of:button,preferredEdge:.minY)
        guard isShown else { return }
        popover.contentViewController?.view.window?.makeKey()
        shownAt = ProcessInfo.processInfo.systemUptime
        let opened = shownAt
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown,.rightMouseDown,.otherMouseDown]
        outside = NSEvent.addGlobalMonitorForEvents(matching:clicks) { [weak self] event in
            guard let self, self.shownAt == opened, event.timestamp >= opened,
                  self.menus.isEmpty, !self.overButton, !self.requestingPermission() else { return }
            self.dismiss()
        }
        local = NSEvent.addLocalMonitorForEvents(matching:clicks.union(.keyDown)) { [weak self] event in
            guard let self, self.shownAt == opened, self.menus.isEmpty else { return event }
            let window = self.popover.contentViewController?.view.window
            if event.type == .keyDown {
                if event.keyCode == 53, event.window === window {
                    self.dismiss()
                    return nil
                }
            } else if event.window !== self.button?.window && event.window !== window &&
                      event.window?.parent !== window && !self.overButton {
                self.dismiss()
            }
            return event
        }
    }

    func dismiss() {
        stopWatching()
        if isShown { onDismiss?(); popover.close() }
    }
    func popoverDidClose(_ notification: Notification) {
        if !isShown { stopWatching(); onDismiss?() }
    }
    private func stopWatching() {
        shownAt = 0
        if let local { NSEvent.removeMonitor(local); self.local = nil }
        if let outside { NSEvent.removeMonitor(outside); self.outside = nil }
        menus.removeAll()
    }
    deinit {
        stopWatching()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        NotificationCenter.default.removeObserver(self)
    }
}
