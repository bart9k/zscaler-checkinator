import AppKit
import Foundation

enum WatchState {
    case watching      // tray running + tunnel confirmed active (per Zscaler's own log)
    case notWatching   // tray running + tunnel NOT confirmed active
    case notRunning    // tray not running at all
}

final class ZscalerMonitor: ObservableObject {
    @Published private(set) var trayRunning = false
    @Published private(set) var serviceRunning = false
    @Published private(set) var tunnelProcessRunning = false
    @Published private(set) var tunnelLogActive = false
    @Published private(set) var webReachable = false

    var state: WatchState {
        if !trayRunning { return .notRunning }
        return tunnelLogActive ? .watching : .notWatching
    }

    /// True when the internal web is reachable despite the tunnel not being confirmed
    /// active — i.e. access is coming from somewhere other than Zscaler (LAN, WiFi, ...).
    var isOnInternalNetwork: Bool {
        webReachable && !(trayRunning && tunnelLogActive)
    }

    /// Human-readable explanation shown alongside `isOnInternalNetwork`, or nil when not applicable.
    var internalNetworkNote: String? {
        guard isOnInternalNetwork else { return nil }
        if !trayRunning {
            return "📶 Jsi na interní síti (Zscaler neběží, přístup jde jinak)"
        } else {
            return "📶 Jsi na interní síti (tunel neběží, přístup jde jinak)"
        }
    }

    var webCheckHost: String {
        URL(string: configStore.webCheckURL)?.host ?? "web"
    }

    private let configStore: ConfigStore
    private let trayBundleIdentifier = "com.zscaler.zscaler"
    private let zscalerLogDirectory = "/Library/Application Support/Zscaler"
    private var tick = 0
    private var timer: Timer?

    init(configStore: ConfigStore) {
        self.configStore = configStore
        recheckNow()
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.tickCheck()
        }
    }

    func recheckNow() {
        checkProcesses()
        checkWeb()
    }

    private func tickCheck() {
        checkProcesses()
        tick += 1
        if tick % 3 == 0 {
            checkWeb()
        }
    }

    private func checkProcesses() {
        let tray = !NSRunningApplication.runningApplications(withBundleIdentifier: trayBundleIdentifier).isEmpty
        let service = Self.isProcessRunning(name: "ZscalerService")
        let tunnelProcess = Self.isProcessRunning(name: "ZscalerTunnel")
        let tunnelLog = tunnelActivePerLog()

        if tray != trayRunning { trayRunning = tray }
        if service != serviceRunning { serviceRunning = service }
        if tunnelProcess != tunnelProcessRunning { tunnelProcessRunning = tunnelProcess }
        if tunnelLog != tunnelLogActive { tunnelLogActive = tunnelLog }
    }

    private func checkWeb() {
        guard let url = URL(string: configStore.webCheckURL) else {
            webReachable = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 3
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let task = URLSession.shared.dataTask(with: request) { [weak self] _, response, error in
            let reachable = error == nil && response is HTTPURLResponse
            DispatchQueue.main.async {
                self?.webReachable = reachable
            }
        }
        task.resume()
    }

    private static func isProcessRunning(name: String) -> Bool {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        task.arguments = ["-x", name]
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        do {
            try task.run()
            task.waitUntilExit()
            return task.terminationStatus == 0
        } catch {
            return false
        }
    }

    /// Finds the newest `ZSAService_*.log` written by Zscaler's own service and reads whether
    /// its most recent "ZSTunnel running" / "ZSTunnel not running" line says the tunnel is up.
    /// Zscaler only logs this line occasionally (not every tick), so when the scanned tail has
    /// no such line at all, the previous known reading is kept instead of assuming "not running".
    private func tunnelActivePerLog() -> Bool {
        guard let logURL = Self.latestServiceLogURL(in: zscalerLogDirectory) else { return tunnelLogActive }
        return Self.lastTunnelState(in: logURL) ?? tunnelLogActive
    }

    private static func latestServiceLogURL(in directory: String) -> URL? {
        let dirURL = URL(fileURLWithPath: directory)
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: dirURL,
            includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return nil }

        let logs = entries.filter {
            $0.lastPathComponent.hasPrefix("ZSAService_") && $0.pathExtension == "log"
        }

        return logs.max { a, b in
            let da = (try? a.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            let db = (try? b.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
            return da < db
        }
    }

    private static func lastTunnelState(in url: URL) -> Bool? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }

        let tailSize: UInt64 = 1_048_576
        guard let fileSize = try? handle.seekToEnd() else { return nil }
        let readSize = min(tailSize, fileSize)
        guard (try? handle.seek(toOffset: fileSize - readSize)) != nil,
              let data = try? handle.readToEnd(),
              let text = String(data: data, encoding: .utf8) else { return nil }

        for line in text.split(separator: "\n").reversed() {
            if line.contains("ZSTunnel running") { return true }
            if line.contains("ZSTunnel not running") { return false }
        }
        return nil
    }
}
