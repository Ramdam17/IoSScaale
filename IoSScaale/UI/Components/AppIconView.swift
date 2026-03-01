import SwiftUI

/// Icon design used both as a preview and to generate AppIcon PNGs.
/// Run AppIconExportTests/testExportIcons() once to write the files to Assets.xcassets.
struct AppIconView: View {
    enum Variant { case light, dark, tinted }
    let variant: Variant

    var body: some View {
        ZStack {
            background
            Image(systemName: "circle.lefthalf.filled.righthalf.striped.horizontal")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .padding(150)
                .foregroundStyle(symbolColor)
        }
    }

    @ViewBuilder
    private var background: some View {
        switch variant {
        case .light:
            LinearGradient(
                colors: [Color(hex: "F5F5F7"), Color(hex: "E8E8ED")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .dark:
            LinearGradient(
                colors: [Color(hex: "1A1A2E"), Color(hex: "16213E")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .tinted:
            Color(hex: "5B7C99")
        }
    }

    private var symbolColor: Color {
        switch variant {
        case .light, .dark: Color(hex: "5B7C99")
        case .tinted: .white
        }
    }
}

#Preview("Light", traits: .fixedLayout(width: 300, height: 300)) {
    AppIconView(variant: .light)
}

#Preview("Dark", traits: .fixedLayout(width: 300, height: 300)) {
    AppIconView(variant: .dark)
}

#Preview("Tinted", traits: .fixedLayout(width: 300, height: 300)) {
    AppIconView(variant: .tinted)
}
