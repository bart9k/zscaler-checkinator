import Foundation

struct AppConfig: Decodable {
    let webCheckURL: String
}

enum ConfigLoader {
    /// Loaded from ~/.config/zscalercheckinator/config.json, which is NOT committed to git.
    /// See config.example.json in the repo for the expected format.
    static func load() -> AppConfig {
        let path = (NSHomeDirectory() as NSString)
            .appendingPathComponent(".config/zscalercheckinator/config.json")
        if let data = FileManager.default.contents(atPath: path),
           let config = try? JSONDecoder().decode(AppConfig.self, from: data) {
            return config
        }
        return AppConfig(webCheckURL: "https://example.com")
    }
}
