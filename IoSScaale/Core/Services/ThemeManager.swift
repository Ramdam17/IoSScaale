import SwiftUI

/// Manages the app's theme (Dark/Light/Auto)
@Observable
final class ThemeManager {
    var themeMode: ThemeMode {
        didSet {
            StorageService.themeMode = themeMode.rawValue
        }
    }

    var colorScheme: ColorScheme? {
        themeMode.colorScheme
    }

    init() {
        let stored = StorageService.themeMode
        self.themeMode = ThemeMode(rawValue: stored) ?? .auto
    }
}
