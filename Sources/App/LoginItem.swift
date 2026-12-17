import ServiceManagement

// Состояние из системных настроек. Своего флага «автозапуск» в UserDefaults нет.
protocol LoginService {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}
extension SMAppService: LoginService {}

struct LoginItem {
    let service: LoginService
    private(set) var status: SMAppService.Status
    private(set) var failed = false

    init(service: LoginService = SMAppService.mainApp) {
        self.service = service
        self.status = service.status
    }

    mutating func refresh() {
        let current = service.status
        if status != current { failed = false }
        status = current
    }

    mutating func set(_ enabled: Bool) {
        refresh()
        failed = false
        do {
            if enabled && status != .enabled && status != .requiresApproval {
                try service.register()
            } else if !enabled && (status == .enabled || status == .requiresApproval) {
                try service.unregister()
            }
        } catch { failed = true }
        status = service.status
        if (status == .enabled) == enabled && (enabled || status == .notRegistered) {
            failed = false
        } else if status != .requiresApproval { failed = true }
    }
}
