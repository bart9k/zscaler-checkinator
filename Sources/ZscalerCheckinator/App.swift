import SwiftUI
import AppKit

@main
struct ZscalerCheckinatorApp: App {
    @StateObject private var configStore: ConfigStore
    @StateObject private var monitor: ZscalerMonitor
    @Environment(\.openWindow) private var openWindow

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
        let store = ConfigStore()
        _configStore = StateObject(wrappedValue: store)
        _monitor = StateObject(wrappedValue: ZscalerMonitor(configStore: store))
    }

    var body: some Scene {
        MenuBarExtra {
            Text(summaryText)
            Divider()
            Text("\(dot(monitor.trayRunning)) Zscaler (tray)")
            Text("\(dot(monitor.serviceRunning)) ZscalerService")
            Text("\(dot(monitor.tunnelRunning)) ZscalerTunnel")
            Divider()
            Text("\(check(monitor.webReachable)) Web (\(monitor.webCheckHost))")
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
