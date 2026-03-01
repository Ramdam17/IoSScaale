import SwiftUI
import SwiftData

/// History view: list of past sessions with export capability
struct HistoryView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(PINService.self) private var pinService
    @Environment(LanguageService.self) private var lang

    @Query(sort: \SessionModel.createdAt, order: .reverse)
    private var sessions: [SessionModel]

    @State private var selectedSession: SessionModel?
    @State private var showExportSheet = false
    @State private var showExportAllSheet = false
    @State private var sessionToDelete: SessionModel?
    @State private var showPINEntry = false
    @State private var pinEntryMode: PINEntryMode = .verify

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        router.goToMenu()
                    } label: {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "chevron.left")
                            Text(lang.s.backButton)
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(lang.s.sessionsTitle)
                        .font(Typography.title2)
                        .foregroundStyle(.primary)

                    Spacer()

                    if !sessions.isEmpty {
                        Button {
                            showExportAllSheet = true
                        } label: {
                            HStack(spacing: Spacing.xs) {
                                Image(systemName: "square.and.arrow.up")
                                Text(lang.s.exportAll)
                            }
                            .font(Typography.subheadline)
                            .foregroundStyle(ColorPalette.accent)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Color.clear.frame(width: 100, height: 1)
                    }
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.md)

                // Content
                if sessions.isEmpty {
                    Spacer()
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "tray")
                            .font(.system(size: 48))
                            .foregroundStyle(.tertiary)
                        Text(lang.s.noSessionsYet)
                            .font(Typography.title3)
                            .foregroundStyle(.secondary)
                        Text(lang.s.noSessionsDetail)
                            .font(Typography.subheadline)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: Spacing.sm) {
                            ForEach(sessions) { session in
                                SessionRowView(session: session, lang: lang) {
                                    selectedSession = session
                                } onDelete: {
                                    sessionToDelete = session
                                    pinEntryMode = pinService.hasPIN ? .verify : .create
                                    showPINEntry = true
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.xl)
                        .padding(.bottom, Spacing.lg)
                    }
                }
            }
        }
        .gradientBackground()
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session)
        }
        .sheet(isPresented: $showExportAllSheet) {
            ExportSheet(sessions: sessions)
        }
        .fullScreenCover(isPresented: $showPINEntry) {
            PINEntryView(mode: pinEntryMode) { success in
                if success, let session = sessionToDelete {
                    deleteSession(session)
                }
                sessionToDelete = nil
            }
        }
    }

    // MARK: - Deletion

    private func deleteSession(_ session: SessionModel) {
        withAnimation {
            modelContext.delete(session)
            try? modelContext.save()
        }
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: SessionModel
    let lang: LanguageService
    let onTap: () -> Void
    let onDelete: () -> Void

    private var dateFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }

    var body: some View {
        HStack(spacing: Spacing.sm) {
            // Session info (tappable)
            Button(action: onTap) {
                HStack(spacing: Spacing.md) {
                    // Date icon
                    VStack {
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundStyle(ColorPalette.accent)
                    }
                    .frame(width: 44)

                    // Info
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(dateFormatter.string(from: session.createdAt))
                            .font(Typography.headline)
                            .foregroundStyle(.primary)

                        HStack(spacing: Spacing.sm) {
                            Label("\(session.measurementCount) \(lang.s.measurementCount)", systemImage: "ruler")
                                .font(Typography.caption)
                                .foregroundStyle(.secondary)

                            if !session.displayDeviceName.isEmpty {
                                Label(session.displayDeviceName, systemImage: "ipad")
                                    .font(Typography.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(Typography.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)

            // Delete button
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .font(Typography.callout)
                    .foregroundStyle(ColorPalette.destructive.opacity(0.7))
                    .padding(Spacing.sm)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .padding(.trailing, Spacing.xs)
        .background(
            RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                .fill(.ultraThinMaterial)
                .stroke(ColorPalette.border, lineWidth: 0.5)
        )
    }
}

#Preview {
    HistoryView()
        .environment(AppRouter())
        .environment(LanguageService())
        .environment(PINService())
        .modelContainer(for: [SessionModel.self, MeasurementModel.self], inMemory: true)
}
