import SwiftUI

/// Available theme modes for the app
enum ThemeMode: String, CaseIterable, Identifiable {
    case light
    case dark
    case auto
    
    var id: String { rawValue }
    
    var label: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        case .auto: "Auto"
        }
    }
    
    var icon: String {
        switch self {
        case .light: "sun.max.fill"
        case .dark: "moon.fill"
        case .auto: "circle.lefthalf.filled"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .light: .light
        case .dark: .dark
        case .auto: nil
        }
    }
}
