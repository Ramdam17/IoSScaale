import SwiftUI

enum ColorPalette {
    // MARK: - Primary (monochrome)
    static let background = Color("Background")
    static let surface = Color("Surface")
    static let surfaceSecondary = Color("SurfaceSecondary")
    
    // MARK: - Text
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")
    static let textTertiary = Color("TextTertiary")
    
    // MARK: - Accent (sober blue-gray)
    static let accent = Color(hex: "5B7C99")
    static let accentLight = Color(hex: "7A9BB5")
    static let accentDark = Color(hex: "3D5A73")
    
    // MARK: - Circles
    static let circleSelf = Color(hex: "6B7B8D")
    static let circleOther = Color(hex: "9BA5AF")
    
    // MARK: - Semantic
    static let destructive = Color(hex: "C0392B")
    static let success = Color(hex: "27AE60")
    static let warning = Color(hex: "F39C12")
    
    // MARK: - Separators & borders
    static let separator = Color.gray.opacity(0.2)
    static let border = Color.gray.opacity(0.3)
    
    // MARK: - Adaptive colors (light/dark aware)
    static let cardBackground = Color(.systemBackground).opacity(0.8)
    static let cardBackgroundElevated = Color(.secondarySystemBackground).opacity(0.9)
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
