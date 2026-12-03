import SwiftUI
import AppKit

@main
struct ZscalerCheckinatorApp: App {
    @StateObject private var configStore: ConfigStore
    @StateObject private var monitor: ZscalerMonitor
    @Environment(\.openWindow) private var openWindow

    init() {
        // Skipped for the detached replacement AutostartManager spawns right
        // before unregistering autostart (see relaunchDetached()) — at that
        // moment the old instance is still briefly alive.
        let skipSingleInstanceCheck = ProcessInfo.processInfo.environment["ZC_SKIP_SINGLE_INSTANCE"] == "1"
        if !skipSingleInstanceCheck, let bundleID = Bundle.main.bundleIdentifier {
            let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
                .filter { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }
            if !others.isEmpty {
                exit(0)
            }
        }

        NSApplication.shared.setActivationPolicy(.accessory)
        let store = ConfigStore()
        _configStore = StateObject(wrappedValue: store)
        _monitor = StateObject(wrappedValue: ZscalerMonitor(configStore: store))
    }

    var body: some Scene {
        MenuBarExtra {
            infoRow(summaryText)
            Divider()
            infoRow("\(dot(monitor.trayRunning)) Zscaler (tray)")
            infoRow("\(dot(monitor.serviceRunning)) ZscalerService")
            infoRow("\(dot(monitor.tunnelProcessRunning)) ZscalerTunnel (proces)")
            infoRow("\(check(monitor.tunnelLogActive)) Tunel aktivní (log)")
            Divider()
            infoRow("\(check(monitor.webReachable)) Web (\(monitor.webCheckHost))")
            if let note = monitor.internalNetworkNote {
                infoRow(note)
            }
            Divider()
            Button("Nastavení…") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "settings")
            }
            Button("O appce") {
                NSApp.activate(ignoringOtherApps: true)
                openWindow(id: "about")
            }
            Divider()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Image(nsImage: StatusIcons.icon(for: monitor.state))
        }

        Window("Nastavení", id: "settings") {
            SettingsView(configStore: configStore, monitor: monitor)
        }
        .windowResizability(.contentSize)

        Window("O appce", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
    }

    private var summaryText: String {
        switch monitor.state {
        case .watching: return "Běží a sleduje"
        case .notWatching: return "Běží, nesleduje"
        case .notRunning: return "Neběží"
        }
    }

    private func dot(_ running: Bool) -> String { running ? "🟢" : "🔴" }
    private func check(_ ok: Bool) -> String { ok ? "✅" : "❌" }

    // Plain Text() rows render dimmed/gray in MenuBarExtra (AppKit treats
    // non-actionable items as disabled). A no-op Button keeps full contrast.
    private func infoRow(_ text: String) -> some View {
        Button(text) {}
    }
}

enum StatusIcons {
    static let red = makeIcon(color: .systemRed)
    static let yellow = makeIcon(color: .systemYellow)
    static let green = makeIcon(color: .systemGreen)

    static func icon(for state: WatchState) -> NSImage {
        switch state {
        case .watching: return red
        case .notWatching: return yellow
        case .notRunning: return green
        }
    }

    static func makeIcon(color: NSColor) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            let path = NSBezierPath(roundedRect: rect, xRadius: 3, yRadius: 3)
            color.setFill()
            path.fill()

            let text = "Z" as NSString
            let font = NSFont.boldSystemFont(ofSize: 12)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.white
            ]
            let textSize = text.size(withAttributes: attrs)
            let textRect = NSRect(
                x: (rect.width - textSize.width) / 2,
                y: (rect.height - textSize.height) / 2 - 1,
                width: textSize.width,
                height: textSize.height
            )
            text.draw(in: textRect, withAttributes: attrs)

            return true
        }
        image.isTemplate = false
        return image
    }
}
