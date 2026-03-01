import SwiftUI

/// A sober card with subtle glass effect for the main menu and other cards
struct SoberCardView<Content: View>: View {
    let content: Content
    var isHighlighted: Bool
    
    init(isHighlighted: Bool = false, @ViewBuilder content: () -> Content) {
        self.content = content()
        self.isHighlighted = isHighlighted
    }
    
    var body: some View {
        content
            .padding(LayoutConstants.cardPadding)
            .background(
                RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                    .fill(.ultraThinMaterial)
                    .shadow(
                        color: .black.opacity(0.08),
                        radius: isHighlighted ? 12 : 6,
                        x: 0,
                        y: isHighlighted ? 4 : 2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                    .stroke(
                        isHighlighted ? ColorPalette.accent.opacity(0.4) : ColorPalette.border,
                        lineWidth: 1
                    )
            )
    }
}

#Preview {
    HStack(spacing: 20) {
        SoberCardView {
            VStack {
                Image(systemName: "eye")
                    .font(.largeTitle)
                Text("View")
            }
            .frame(width: 200, height: 200)
        }
        
        SoberCardView(isHighlighted: true) {
            VStack {
                Image(systemName: "record.circle")
                    .font(.largeTitle)
                Text("Record")
            }
            .frame(width: 200, height: 200)
        }
    }
    .padding()
}
