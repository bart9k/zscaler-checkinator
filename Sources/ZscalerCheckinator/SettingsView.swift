import AppKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject var configStore: ConfigStore
    let monitor: ZscalerMonitor

    @State private var urlText: String = ""
    @State private var justSaved = false
    @State private var autostartEnabled = AutostartManager.isEnabled
    @State private var autostartNeedsApproval = AutostartManager.requiresApproval

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nastavení")
                .font(.title2)
                .bold()

            Text("Adresa interního webu, kterou appka testuje, aby poznala, že provoz skutečně jde přes Zscaler tunel (např. interní GitLab, intranet apod.).")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            TextField("https://...", text: $urlText)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Uložit") {
                    configStore.save(webCheckURL: urlText)
                    monitor.recheckNow()
                    justSaved = true
                }
                .disabled(urlText.isEmpty)

                if justSaved {
                    Text("Uloženo ✓")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            Toggle("Spouštět při přihlášení", isOn: $autostartEnabled)
                .disabled(autostartNeedsApproval)
                .onChange(of: autostartEnabled) { newValue in
                    AutostartManager.setEnabled(newValue)
                    autostartEnabled = AutostartManager.isEnabled
                    autostartNeedsApproval = AutostartManager.requiresApproval
                }

            if autostartNeedsApproval {
                VStack(alignment: .leading, spacing: 4) {
                    Text("macOS to vyžaduje potvrdit v Nastavení systému → Přihlašovací položky.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Otevřít Nastavení systému…") {
                        AutostartManager.openSystemSettingsLoginItems()
                    }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Appka si stav ze systému nenačte vždy hned sama — pokud něco změníš v Nastavení systému a tady se to neprojeví, appku restartuj.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Restartovat appku") {
                    AutostartManager.restartApp()
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                Text("Konfigurační soubor")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text((configStore.configPath as NSString).abbreviatingWithTildeInPath)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .padding(20)
        .frame(width: 420)
        .onAppear {
            urlText = configStore.webCheckURL
            justSaved = false
            autostartEnabled = AutostartManager.isEnabled
            autostartNeedsApproval = AutostartManager.requiresApproval
        }
        .onChange(of: urlText) { _ in
            justSaved = false
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            // Catches coming back from System Settings → Login Items, where
            // SMAppService.status wouldn't otherwise refresh on its own.
            autostartEnabled = AutostartManager.isEnabled
            autostartNeedsApproval = AutostartManager.requiresApproval
        }
    }
}
