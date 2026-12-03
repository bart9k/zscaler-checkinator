import SwiftUI

struct AboutView: View {
    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.1.1"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ZscalerCheckinator")
                            .font(.title2)
                            .bold()
                        Text("Verze \(version)")
                            .foregroundStyle(.secondary)
                    }
                }

                section("Co to dělá") {
                    Text("Hlídá, jestli na tomhle Macu běží Zscaler a jestli skutečně tuneluje provoz, a ukazuje to barevnou ikonou v menu bar liště.")
                }

                section("Stavy ikony") {
                    VStack(alignment: .leading, spacing: 6) {
                        stateRow(.red, "Zscaler běží a tunel je potvrzeně aktivní → sleduje tě")
                        stateRow(.yellow, "Zscaler běží, ale tunel NENÍ potvrzeně aktivní → nejisté")
                        stateRow(.green, "Zscaler neběží → nesleduje")
                    }
                }

                section("Jak to dělá") {
                    Text("Každých 5 sekund kontroluje proces appky Zscaler (tray), jeho pozaďové komponenty (ZscalerService, ZscalerTunnel) a vlastní servisní log Zscaleru, kde si ověří, jestli je tunel skutečně aktivní – podle toho se řídí barva ikony. Každých 15 sekund navíc zkouší HTTPS dotaz na interní web jako doplňkovou informaci. Pokud je web dostupný, ale tunel potvrzeně aktivní není, appka tě upozorní, že jsi na interní síti jinou cestou (kabel, firemní WiFi) – ne přes Zscaler. Po kliknutí na ikonu uvidíš rozpad všech komponent jednotlivě.")
                }

                section("Nastavení") {
                    Text("Adresu testovaného webu nastavíš v menu → Nastavení…")
                }

                section("Ovládání") {
                    Text("Podrž ⌘ (Cmd) a ikonu v liště přetáhni na jinou pozici, třeba vedle baterky.")
                }

                Divider()

                VStack(alignment: .leading, spacing: 6) {
                    Text("Vytvořeno pomocí Claude. Používání na vlastní odpovědnost.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Link("github.com/bart9k/zscaler-checkinator",
                         destination: URL(string: "https://github.com/bart9k/zscaler-checkinator")!)
                        .font(.footnote)
                }
            }
            .padding(20)
        }
        .frame(width: 440, height: 520)
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            content()
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func stateRow(_ color: Color, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            RoundedRectangle(cornerRadius: 3)
                .fill(color)
                .frame(width: 14, height: 14)
            Text(text)
        }
    }
}
