import ServiceManagement

public protocol LoginItem {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}

extension SMAppService: LoginItem {}

public extension LoginItem {
    func setEnabled(_ enabled: Bool, requestApproval: () -> Void) throws {
        // A denied item is already registered. Only the user can restore consent.
        let current = status
        guard enabled != (current == .enabled) else { return }
        if !enabled {
            try unregister()
            return
        }
        if current != .requiresApproval {
            try register()
        }
        if status == .requiresApproval { requestApproval() }
    }
}
