import SwiftUI

/// Export sheet: allows choosing format (CSV, TSV, JSON) and sharing
struct ExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let sessions: [SessionModel]
    
    @State private var selectedFormat: ExportService.ExportFormat = .csv
    @State private var exportURL: URL?
    @State private var showShareSheet = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.lg) {
                // Format picker
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    Text("Export Format")
                        .font(Typography.headline)
                        .foregroundStyle(.primary)
                    
                    Picker("Format", selection: $selectedFormat) {
                        ForEach(ExportService.ExportFormat.allCases) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Info
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Label(
                        "\(sessions.count) session(s)",
                        systemImage: "doc.text"
                    )
                    .font(Typography.subheadline)
                    .foregroundStyle(.secondary)
                    
                    let totalMeasurements = sessions.reduce(0) { $0 + $1.measurementCount }
                    Label(
                        "\(totalMeasurements) measurement(s)",
                        systemImage: "ruler"
                    )
                    .font(Typography.subheadline)
                    .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // Export button
                if let url = exportURL {
                    ShareLink(
                        item: url,
                        subject: Text("IoS Scale Export"),
                        message: Text("IoS Scale session data export")
                    ) {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share")
                                .font(Typography.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: LayoutConstants.buttonHeight)
                        .background(
                            RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                                .fill(ColorPalette.accent)
                        )
                        .foregroundStyle(.white)
                    }
                } else {
                    Button {
                        generateExport()
                    } label: {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "doc.badge.arrow.up")
                            Text("Generate Export")
                                .font(Typography.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: LayoutConstants.buttonHeight)
                        .background(
                            RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                                .fill(ColorPalette.accent)
                        )
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
                
                // Error message with retry button
                if let error = errorMessage {
                    VStack(spacing: Spacing.xs) {
                        HStack(spacing: Spacing.xxs) {
                            Image(systemName: "exclamationmark.circle")
                                .font(.caption)
                            Text(error)
                                .font(Typography.caption)
                        }
                        .foregroundStyle(ColorPalette.destructive)

                        Button {
                            errorMessage = nil
                            generateExport()
                        } label: {
                            HStack(spacing: Spacing.xxs) {
                                Image(systemName: "arrow.clockwise")
                                    .font(.caption)
                                Text("Retry")
                                    .font(Typography.caption.bold())
                            }
                            .foregroundStyle(ColorPalette.accent)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xxs)
                            .background(
                                Capsule()
                                    .stroke(ColorPalette.accent, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(Spacing.xl)
            .navigationTitle("Export")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onChange(of: selectedFormat) {
                exportURL = nil
                errorMessage = nil
            }
        }
    }
    
    private func generateExport() {
        guard let data = ExportService.exportAll(sessions: sessions, format: selectedFormat) else {
            errorMessage = "Unable to export sessions. Please check your data and try again."
            return
        }

        let fileName = "ios_scale_export_\(participantIdentifier())_\(formattedDate())"
        if let url = ExportService.writeToTempFile(data: data, fileName: fileName, format: selectedFormat) {
            exportURL = url
            errorMessage = nil
        } else {
            errorMessage = "Unable to save export file. Please check storage permissions."
        }
    }

    /// Returns a filename-safe participant identifier.
    /// Uses the shared code if all sessions have the same one, otherwise "all".
    private func participantIdentifier() -> String {
        let codes = Set(sessions.map { $0.participantCode.isEmpty ? "Guest" : $0.participantCode })
        let raw = codes.count == 1 ? codes.first! : "all"
        return raw
            .replacingOccurrences(of: " ", with: "_")
            .filter { $0.isLetter || $0.isNumber || $0 == "_" || $0 == "-" }
    }

    private func formattedDate() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd_HHmmss"
        return f.string(from: Date())
    }
}
