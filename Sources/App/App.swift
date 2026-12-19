import AppKit
import SwiftUI

@main
final class App: NSObject, NSApplicationDelegate {
    static func main() {
        // Проверка установленной копии без открытия панели и подключения к наушникам.
        if CommandLine.arguments.dropFirst() == ["--login-item-status"] {
            switch LoginItem().status {
            case .enabled: print("enabled")
            case .notRegistered: print("notRegistered")
            case .requiresApproval: print("requiresApproval")
            case .notFound: print("notFound")
            @unknown default: print("unknown")
            }
            return
        }
        let app = NSApplication.shared
        let delegate = App()
        app.setActivationPolicy(.accessory)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
    lazy var model: XMDialModel = {
        let prefs = Preferences()
        if !prefs.defaults.bool(forKey:"migration.060") {
            let local = "local.\(NSUserName()).xm6relay"
            prefs.migrateLegacy(prefs.defaults.persistentDomain(forName:local) ?? [:])
        }
        return XMDialModel(preferences:prefs)
    }()
    private var item: NSStatusItem!
    private var panel: MenuPanel?
    func applicationDidFinishLaunching(_ notification: Notification) {
        if NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "").count > 1 {
            NSApp.terminate(nil); return
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let icon = NSImage(named:"MenuTemplate") ?? NSImage(systemSymbolName:"headphones",accessibilityDescription:"XMDial")
        icon?.size = NSSize(width:18,height:18)
        icon?.isTemplate = true
        item.button?.image = icon
        item.button?.setAccessibilityLabel("XMDial")
        guard let button = item.button else { return }
        button.sendAction(on:.leftMouseDown)
        button.action = #selector(toggle)
        item.button?.target = self
        // Содержимое NSStatusItem неизменно. Ответы Sony обновляют только панель.
        item.button?.toolTip = "XMDial"
        panel = MenuPanel(button:button,content:NSHostingController(rootView:Panel(model:model)))
        let calibration = model.spatial.calibration
        panel?.requestingPermission = { calibration.phase == .permission }
        panel?.onDismiss = { calibration.cancel() }
        model.start()
    }
    @objc func toggle() {
        guard let panel else { return }
        if panel.isShown { panel.dismiss() }
        else { openPanel() }
    }
    private func openPanel() {
        guard let panel, !panel.isShown else { return }
        model.sony.refreshCharge()
        panel.show()
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openPanel()
        return true
    }
    func applicationWillTerminate(_ notification: Notification) { model.spatial.shutdown(); model.sony.stop(); model.monitor.stop() }
}
