import AppKit
import ServiceManagement

enum AutostartManager {
    // A plain login item. Unlike SMAppService.agent, it doesn't need a
    // signature with a Team Identifier, so the app can stay ad-hoc signed.
    private static let service = SMAppService.mainApp

    // Used up to 2.0.0. Its plist stays in the bundle so it can be unregistered.
    private static let legacyAgent = SMAppService.agent(plistName: "io.github.bart9k.zscalercheckinator.plist")

    /// Moves autostart from the old launch agent to the login item.
    static func migrateLegacyAgent() {
        let wasEnabled = legacyAgent.status == .enabled
        guard wasEnabled || legacyAgent.status == .requiresApproval else { return }
        do {
            if wasEnabled, service.status != .enabled {
                try service.register()
            }
            try legacyAgent.unregister()
        } catch {
            print("Autostart migration failed: \(error)")
        }
    }

    static var isEnabled: Bool {
        service.status == .enabled
    }

    // true when the user previously disabled this item in System Settings →
    // Login Items. macOS then refuses to let the app silently re-enable it
    // (anti-abuse protection) — the user has to flip it back on there.
    static var requiresApproval: Bool {
        service.status == .requiresApproval
    }

    @discardableResult
    static func setEnabled(_ enabled: Bool) -> Bool {
        // Don't attempt register()/unregister() when macOS requires the user
        // to approve this in System Settings first — direct them there instead.
        if service.status == .requiresApproval {
            return false
        }
        do {
            if enabled {
                if service.status != .enabled {
                    try service.register()
                }
            } else {
                try service.unregister()
            }
            return true
        } catch {
            print("Autostart toggle failed: \(error)")
            return false
        }
    }

    static func openSystemSettingsLoginItems() {
        SMAppService.openSystemSettingsLoginItems()
    }

    // SMAppService.status doesn't update live when the user changes Login
    // Items in System Settings — a restart forces a fresh read.
    static func restartApp() {
        relaunchDetached()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            NSApplication.shared.terminate(nil)
        }
    }

    private static func relaunchDetached() {
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        config.environment = ["ZC_SKIP_SINGLE_INSTANCE": "1"]
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config, completionHandler: nil)
    }
}
