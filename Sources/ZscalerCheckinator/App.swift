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
            Text(monitor.isRunning ? "Běží" : "Neběží")
            Divider()
            Button("O appce") {
                showAbout()
            }
            Divider()
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Image(nsImage: monitor.isRunning ? StatusIcons.red : StatusIcons.green)
        }
    }

    private func showAbout() {
        let alert = NSAlert()
        alert.alertStyle = .informational
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        alert.messageText = "ZscalerCheckinator \(version)"
        alert.informativeText = """
        Co to dělá:
        Hlídá, jestli na tomhle Macu běží Zscaler, a ukazuje to barevnou ikonou v menu bar liště.

        Jak to dělá:
        Každých 5 sekund se zkontroluje, jestli běží proces appky Zscaler (bundle identifier com.zscaler.zscaler, cesta /Applications/Zscaler/Zscaler.app). Nic jiného se nekontroluje – appka neví, jestli je síťový tunel skutečně aktivní, jen jestli samotná appka Zscaler běží.

        Co znamená ikona:
        • Červený čtverec = Zscaler běží (jsi "sledovaný")
        • Zelený čtverec = Zscaler neběží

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
    static let green = makeIcon(color: .systemGreen)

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

final class ZscalerMonitor: ObservableObject {
    @Published private(set) var isRunning: Bool = false

    private var timer: Timer?
    private let bundleIdentifier = "com.zscaler.zscaler"

    init() {
        checkStatus()
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] _ in
            self?.checkStatus()
        }
    }

    private func checkStatus() {
        let running = !NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier).isEmpty
        if running != isRunning {
            isRunning = running
        }
    }
}
