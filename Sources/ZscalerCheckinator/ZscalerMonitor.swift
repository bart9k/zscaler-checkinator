import AppKit
import Foundation

enum WatchState {
    case watching      // tray running + web reachable
    case notWatching   // tray running + web NOT reachable
    case notRunning    // tray not running at all
}

final class ZscalerMonitor: ObservableObject {
    @Published private(set) var trayRunning = false
    @Published private(set) var serviceRunning = false
    @Published private(set) var tunnelRunning = false
    @Published private(set) var webReachable = false

    var state: WatchState {
        if !trayRunning { return .notRunning }
        return webReachable ? .watching : .notWatching
    }

    var webCheckHost: String {
        URL(string: configStore.webCheckURL)?.host ?? "web"
    }

    private let configStore: ConfigStore
    private let trayBundleIdentifier = "com.zscaler.zscaler"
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
        let tunnel = Self.isProcessRunning(name: "ZscalerTunnel")

        if tray != trayRunning { trayRunning = tray }
        if service != serviceRunning { serviceRunning = service }
        if tunnel != tunnelRunning { tunnelRunning = tunnel }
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
}
