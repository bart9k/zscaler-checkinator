import Foundation

struct AppConfig: Codable {
    let webCheckURL: String
}

/// Loaded from / saved to ~/.config/zscalercheckinator/config.json, which is
/// NOT committed to git (reveals internal infra). See config.example.json.
final class ConfigStore: ObservableObject {
    @Published var webCheckURL: String

    let configPath: String
    private let configURL: URL

    init() {
        let path = (NSHomeDirectory() as NSString)
            .appendingPathComponent(".config/zscalercheckinator/config.json")
        configPath = path
        configURL = URL(fileURLWithPath: path)

        if let data = FileManager.default.contents(atPath: path),
           let config = try? JSONDecoder().decode(AppConfig.self, from: data) {
            webCheckURL = config.webCheckURL
        } else {
            webCheckURL = "https://example.com"
        }
    }

    func save(webCheckURL: String) {
        self.webCheckURL = webCheckURL
        let config = AppConfig(webCheckURL: webCheckURL)
        guard let data = try? JSONEncoder().encode(config) else { return }
        try? FileManager.default.createDirectory(
            at: configURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try? data.write(to: configURL)
    }
}
