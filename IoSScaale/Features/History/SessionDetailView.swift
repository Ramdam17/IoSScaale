import SwiftUI
import SwiftData

/// Detail view for a single session: shows all measurements + export
struct SessionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LanguageService.self) private var lang

    let session: SessionModel

    @State private var showExportSheet = false

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .medium
        return f
    }

    private var timeFormatter: DateFormatter {
        let f = DateFormatter()
        f.timeStyle = .medium
        return f
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    // Session info header
                    VStack(spacing: Spacing.sm) {
                        HStack(spacing: Spacing.md) {
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                Text(lang.s.sessionLabel)
                                    .font(Typography.title3)
                                    .foregroundStyle(.primary)
                                Text(dateFormatter.string(from: session.createdAt))
                                    .font(Typography.subheadline)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                                Text("\(session.measurementCount)")
                                    .font(Typography.title)
                                    .foregroundStyle(ColorPalette.accent)
                                Text(lang.s.measurementCount)
                                    .font(Typography.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if !session.displayDeviceName.isEmpty {
                            HStack {
                                Label(session.displayDeviceName, systemImage: "ipad")
                                    .font(Typography.caption)
                                    .foregroundStyle(.tertiary)
                                Spacer()
                            }
                        }
                    }
                    .padding(Spacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                            .fill(.ultraThinMaterial)
                            .stroke(ColorPalette.border, lineWidth: 0.5)
                    )

                    // Measurements list
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text(lang.s.measurementsSection)
                            .font(Typography.headline)
                            .foregroundStyle(.primary)

                        ForEach(Array(session.sortedMeasurements.enumerated()), id: \.element.id) { index, measurement in
                            MeasurementRowView(
                                index: index + 1,
                                measurement: measurement,
                                timeFormatter: timeFormatter,
                                lang: lang
                            )
                        }
                    }
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.vertical, Spacing.lg)
            }
            .gradientBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(lang.s.closeButton) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showExportSheet = true
                    } label: {
                        Label(lang.s.exportButton, systemImage: "square.and.arrow.up")
                    }
                }
            }
            .sheet(isPresented: $showExportSheet) {
                ExportSheet(sessions: [session])
            }
        }
    }
}

// MARK: - Measurement Row

private struct MeasurementRowView: View {
    let index: Int
    let measurement: MeasurementModel
    let timeFormatter: DateFormatter
    let lang: LanguageService

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Index
            Text("#\(index)")
                .font(Typography.monoCaption)
                .foregroundStyle(.tertiary)
                .frame(width: 32, alignment: .leading)

            // Overlap visualization (mini)
            StaticCirclePairView(
                overlapLevel: measurement.overlapLevel,
                isSelected: false,
                diameter: 28,
                language: lang.current
            )
            .scaleEffect(0.8)

            // Label + value
            VStack(alignment: .leading, spacing: 2) {
                Text(measurement.overlapLevel.localizedLabel(for: lang.current))
                    .font(Typography.callout)
                    .foregroundStyle(.primary)
                Text("\(lang.s.valueLabel): \(measurement.value)")
                    .font(Typography.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Time
            Text(timeFormatter.string(from: measurement.createdAt))
                .font(Typography.monoCaption)
                .foregroundStyle(.tertiary)
        }
        .padding(Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.ultraThinMaterial)
                .stroke(ColorPalette.border, lineWidth: 0.5)
        )
    }
}
