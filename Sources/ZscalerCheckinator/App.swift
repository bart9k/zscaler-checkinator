import SwiftUI
import AppKit

@main
struct ZscalerCheckinatorApp: App {
    @StateObject private var monitor = ZscalerMonitor()

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        MenuBarExtra {
            Text(summaryText)
            Divider()
            Text("Zscaler (tray) \(dot(monitor.trayRunning))")
            Text("ZscalerService \(dot(monitor.serviceRunning))")
            Text("ZscalerTunnel \(dot(monitor.tunnelRunning))")
            Divider()
            Text("Web (\(monitor.webCheckHost)) \(check(monitor.webReachable))")
            Divider()
            Button("O appce") {
                showAbout()
            }
            Divider()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Image(nsImage: StatusIcons.icon(for: monitor.state))
        }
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

    private func showAbout() {
        let alert = NSAlert()
        alert.alertStyle = .informational
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        alert.messageText = "ZscalerCheckinator \(version)"
        alert.informativeText = """
        Co to dělá:
        Hlídá, jestli na tomhle Macu běží Zscaler a jestli skutečně tuneluje provoz, a ukazuje to barevnou ikonou v menu bar liště.

        Jak to dělá:
        Každých 5 sekund se zkontroluje, jestli běží proces appky Zscaler (tray) a jeho pozaďové komponenty (ZscalerService, ZscalerTunnel). Každých 15 sekund appka navíc zkusí HTTPS dotaz na interní web (adresa se čte z lokálního configu ~/.config/zscalercheckinator/config.json, který NENÍ v gitu) – pokud web odpoví, provoz jde přes tunel.

        Co znamená ikona:
        • Červený čtverec = Zscaler běží a web je dostupný → sleduje tě
        • Žlutý čtverec = Zscaler běží, ale web NENÍ dostupný → neví se jistě / nesleduje
        • Zelený čtverec = Zscaler neběží → nesleduje

        Po kliknutí na ikonu uvidíš i rozpad jednotlivých komponent (🟢 běží / 🔴 neběží) a dostupnost webu (✅/❌).

        Appka běží na pozadí bez ikony v Docku a startuje automaticky při přihlášení (LaunchAgent io.github.bart9k.zscalercheckinator).

        Přesun ikony v liště:
        Podrž ⌘ (Cmd) a ikonu přetáhni na jinou pozici v menu bar liště, třeba hned vedle baterky.

        Vytvořeno pomocí Claude. Používání na vlastní odpovědnost.
        """
        alert.addButton(withTitle: "OK")
        alert.accessoryView = makeLinkView(
            title: "github.com/bart9k/zscaler-checkinator",
            url: "https://github.com/bart9k/zscaler-checkinator"
        )
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    private func makeLinkView(title: String, url: String) -> NSTextView {
        let attributed = NSMutableAttributedString(string: title)
        let range = NSRange(location: 0, length: attributed.length)
        attributed.addAttributes([
            .link: url,
            .font: NSFont.systemFont(ofSize: NSFont.systemFontSize)
        ], range: range)

        let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 340, height: 18))
        textView.isEditable = false
        textView.isSelectable = true
        textView.drawsBackground = false
        textView.textContainerInset = .zero
        textView.textContainer?.lineFragmentPadding = 0
        textView.linkTextAttributes = [
            .foregroundColor: NSColor.linkColor,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        textView.textStorage?.setAttributedString(attributed)
        return textView
    }
}

private enum StatusIcons {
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
