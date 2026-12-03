import AppKit
import ServiceManagement

enum AutostartManager {
    private static let service = SMAppService.agent(plistName: "io.github.bart9k.zscalercheckinator.plist")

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
                // This app is normally launched BY the very launchd job we're
                // about to unregister, so unregister() kills this process
                // immediately afterwards. Spawn a detached, independent copy
                // first so the app keeps running instead of appearing to crash.
                relaunchDetached()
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
        // launchd kills the job's whole process group when the job is torn
        // down, so a plain fork/exec (same group) would die right along with
        // it. NSWorkspace launches through Launch Services, which always
        // starts the app in its own fresh process group/session — the same
        // way Finder or `open` would — so it survives the teardown.
        let config = NSWorkspace.OpenConfiguration()
        config.createsNewApplicationInstance = true
        config.environment = ["ZC_SKIP_SINGLE_INSTANCE": "1"]
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config, completionHandler: nil)
    }
}
