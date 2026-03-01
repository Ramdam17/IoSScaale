import SwiftUI

/// Sober adaptive gradient background for all screens
struct GradientBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [Color(hex: "1A1A2E"), Color(hex: "16213E")]
                        : [Color(hex: "F5F5F7"), Color(hex: "E8E8ED")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
    }
}

extension View {
    /// Apply a sober gradient background
    func gradientBackground() -> some View {
        modifier(GradientBackground())
    }
}
