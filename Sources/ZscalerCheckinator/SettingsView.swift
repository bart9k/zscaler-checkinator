import SwiftUI

struct SettingsView: View {
    @ObservedObject var configStore: ConfigStore
    let monitor: ZscalerMonitor

    @State private var urlText: String = ""
    @State private var justSaved = false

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

            VStack(alignment: .leading, spacing: 4) {
                Text("Konfigurační soubor")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(configStore.configPath)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
            }
        }
        .padding(20)
        .frame(width: 420)
        .onAppear {
            urlText = configStore.webCheckURL
            justSaved = false
        }
        .onChange(of: urlText) { _ in
            justSaved = false
        }
    }
}
