import SwiftUI

/// Displays a static pair of circles (Moi / L'autre) with a given overlap level.
/// Used as a selectable option in the measurement view.
struct StaticCirclePairView: View {
    let overlapLevel: OverlapLevel
    let isSelected: Bool
    let diameter: CGFloat
    let language: AppLanguage

    init(overlapLevel: OverlapLevel,
         isSelected: Bool = false,
         diameter: CGFloat = 80,
         language: AppLanguage = .french) {
        self.overlapLevel = overlapLevel
        self.isSelected = isSelected
        self.diameter = diameter
        self.language = language
    }

    /// Calculate the horizontal offset between circle centers based on overlap
    /// When offset = diameter → circles touch; offset < diameter → overlap; offset > diameter → gap
    private var circleOffset: CGFloat {
        let overlap = overlapLevel.overlapFraction
        // Formula: offset = diameter * (1 - overlapFraction)
        // Examples: 0.0 → D (touching), 0.25 → 0.75D (25% overlap), -0.15 → 1.15D (15% gap)
        return diameter * (1 - overlap)
    }

    /// Total width of the pair
    private var totalWidth: CGFloat {
        diameter + circleOffset
    }

    private var selfText: String  { language == .french ? "Moi"     : "Self" }
    private var otherText: String { language == .french ? "L'autre" : "Other" }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            // Circles
            ZStack {
                // "Moi/Self" circle (left)
                Circle()
                    .fill(ColorPalette.circleSelf.opacity(0.7))
                    .stroke(ColorPalette.circleSelf, lineWidth: 2)
                    .frame(width: diameter, height: diameter)
                    .offset(x: -circleOffset / 2)
                    .overlay(
                        Text(selfText)
                            .font(Typography.caption2)
                            .foregroundStyle(.white)
                            .offset(x: -circleOffset / 2)
                    )

                // "L'autre/Other" circle (right)
                Circle()
                    .fill(ColorPalette.circleOther.opacity(0.7))
                    .stroke(ColorPalette.circleOther, lineWidth: 2)
                    .frame(width: diameter, height: diameter)
                    .offset(x: circleOffset / 2)
                    .overlay(
                        Text(otherText)
                            .font(Typography.caption2)
                            .foregroundStyle(.white)
                            .offset(x: circleOffset / 2)
                    )
            }
            .frame(width: totalWidth + Spacing.md, height: diameter)
            .compositingGroup()

            // Localized label
            Text(overlapLevel.localizedLabel(for: language))
                .font(Typography.caption)
                .foregroundStyle(isSelected ? ColorPalette.accent : .secondary)
        }
        .padding(Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                .fill(isSelected ? ColorPalette.accent.opacity(0.1) : Color.clear)
                .stroke(
                    isSelected ? ColorPalette.accent : Color.clear,
                    lineWidth: 2
                )
        )
        .scaleEffect(isSelected ? LayoutConstants.circleSelectedScale : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .accessibilityLabel(overlapLevel.localizedLabel(for: language))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack(spacing: 20) {
        StaticCirclePairView(overlapLevel: .separated, isSelected: false, language: .french)
        StaticCirclePairView(overlapLevel: .touching, isSelected: true, language: .french)
        StaticCirclePairView(overlapLevel: .lightOverlap, isSelected: false, language: .english)
    }
    .padding()
}
