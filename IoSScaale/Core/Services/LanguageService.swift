import Foundation

enum AppLanguage: String, CaseIterable {
    case french  = "fr"
    case english = "en"
}

@Observable
final class LanguageService {
    var current: AppLanguage

    private let key = "app_language"

    init() {
        let saved = UserDefaults.standard.string(forKey: "app_language") ?? "fr"
        current = AppLanguage(rawValue: saved) ?? .french
    }

    func set(_ language: AppLanguage) {
        current = language
        UserDefaults.standard.set(language.rawValue, forKey: key)
    }
}
