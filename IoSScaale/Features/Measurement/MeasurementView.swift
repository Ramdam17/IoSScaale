import SwiftUI

/// Measurement view: displays 5 circle pair options for selection
struct MeasurementView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LanguageService.self) private var lang

    let onSave: (Int) -> Void

    @State private var selectedLevel: OverlapLevel?
    @State private var showNoSelectionAlert = false
    @State private var alertDismissTask: Task<Void, Never>?

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Top bar — Cancel only
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "chevron.left")
                            Text(lang.s.cancelButton)
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)

                // Instruction text
                Text(lang.s.measurementInstruction)
                    .font(Typography.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.md)

                Spacer()

                // 5 circle options (vertical layout - reversed to match reference image)
                VStack(spacing: Spacing.md) {
                    ForEach(OverlapLevel.allCases.reversed()) { level in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                if selectedLevel == level {
                                    selectedLevel = nil
                                } else {
                                    selectedLevel = level
                                }
                            }
                        } label: {
                            StaticCirclePairView(
                                overlapLevel: level,
                                isSelected: selectedLevel == level,
                                diameter: circleDiameter(for: geometry),
                                language: lang.current
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Spacing.xl)

                Spacer()

                // Save button
                Button {
                    saveMeasurement()
                } label: {
                    HStack(spacing: Spacing.sm) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                        Text(lang.s.saveMeasurement)
                            .font(Typography.headline)
                    }
                    .frame(maxWidth: 300)
                    .frame(height: LayoutConstants.buttonHeight)
                    .background(
                        RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                            .fill(selectedLevel != nil ? ColorPalette.accent : ColorPalette.accent.opacity(0.4))
                    )
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .padding(.bottom, Spacing.xl)
            }
        }
        .gradientBackground()
        .overlay {
            // No-selection popup overlay
            if showNoSelectionAlert {
                noSelectionPopup
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: showNoSelectionAlert)
    }

    // MARK: - Circle sizing

    private func circleDiameter(for geometry: GeometryProxy) -> CGFloat {
        let topBarHeight: CGFloat = 80
        let bottomBarHeight: CGFloat = 100
        let availableHeight = geometry.size.height - topBarHeight - bottomBarHeight - (Spacing.xl * 2)
        let maxPerCircle = (availableHeight - (Spacing.md * 4)) / 5
        return min(max(maxPerCircle, 60), 120)
    }

    // MARK: - Save logic

    private func saveMeasurement() {
        if let level = selectedLevel {
            onSave(level.rawValue)
            dismiss()
        } else {
            showNoSelectionAlert = true
            alertDismissTask?.cancel()
            alertDismissTask = Task {
                try? await Task.sleep(for: .seconds(3))
                if !Task.isCancelled {
                    showNoSelectionAlert = false
                }
            }
        }
    }

    // MARK: - No selection popup

    private var noSelectionPopup: some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 36))
                .foregroundStyle(ColorPalette.warning)

            Text(lang.s.noSelection)
                .font(Typography.headline)
                .foregroundStyle(.primary)

            Text(lang.s.noSelectionDetail)
                .font(Typography.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.xl)
        .background(
            RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                .fill(.ultraThickMaterial)
                .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 8)
        )
    }
}

#Preview {
    MeasurementView { value in
        print("Selected: \(value)")
    }
    .environment(LanguageService())
}
