import ServiceManagement
import Testing
import VaultCore

@Suite struct LoginItemTests {
    private enum Failure: Error { case denied }

    private final class Item: LoginItem {
        var status: SMAppService.Status = .notRegistered
        var registeredStatus: SMAppService.Status = .enabled
        var fail = false
        var calls: [String] = []

        func register() throws {
            calls.append("register")
            if fail { throw Failure.denied }
            status = registeredStatus
        }

        func unregister() throws {
            calls.append("unregister")
            if fail { throw Failure.denied }
            status = .notRegistered
        }

        func approve() { calls.append("settings") }
    }

    @Test func repeatedRequestsRespectSystemStatus() throws {
        let item = Item()
        for enabled in [false, true, true, false] {
            try item.setEnabled(enabled, requestApproval: item.approve)
            #expect((item.status == .enabled) == enabled)
        }
        #expect(item.calls == ["register", "unregister"])
    }

    @Test func approvalAfterRegistrationAndAfterRevocation() throws {
        let item = Item()
        item.registeredStatus = .requiresApproval
        try item.setEnabled(true, requestApproval: item.approve)
        #expect(item.calls == ["register", "settings"])
        item.status = .enabled
        try item.setEnabled(false, requestApproval: item.approve)
        item.status = .requiresApproval
        try item.setEnabled(true, requestApproval: item.approve)
        #expect(item.calls == ["register", "settings", "unregister", "settings"])
    }

    @Test func registrationErrorsReachTheCaller() {
        let item = Item()
        item.fail = true
        #expect(throws: Failure.denied) { try item.setEnabled(true, requestApproval: item.approve) }
        item.status = .enabled
        #expect(throws: Failure.denied) { try item.setEnabled(false, requestApproval: item.approve) }
        #expect(item.calls == ["register", "unregister"])
    }
}
