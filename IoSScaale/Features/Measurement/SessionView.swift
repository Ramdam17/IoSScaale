import SwiftUI
import SwiftData

/// Session view showing measurement count + New Measurement / Save Session buttons
/// Used for both Test and Record modes
struct SessionView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext
    @Environment(PINService.self) private var pinService
    @Environment(LanguageService.self) private var lang
    @Environment(SessionContext.self) private var sessionContext

    let isTestMode: Bool

    @State private var measurementCount: Int = 0
    @State private var measurements: [Int] = [] // stored values (1-5)
    @State private var showMeasurementView = false
    @State private var showSaveConfirmation = false
    @State private var showDiscardConfirmation = false
    @State private var showPINEntry = false
    @State private var pinEntryMode: PINEntryMode = .verify

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        if measurementCount > 0 {
                            showDiscardConfirmation = true
                        } else {
                            router.goToMenu()
                        }
                    } label: {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "chevron.left")
                            Text(lang.s.backButton)
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    // Mode indicator
                    if isTestMode {
                        Label(lang.s.testModeLabel, systemImage: "testtube.2")
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xxs)
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            )
                    } else {
                        Label(lang.s.recordingLabel, systemImage: "record.circle")
                            .font(Typography.subheadline)
                            .foregroundStyle(ColorPalette.accent)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, Spacing.xxs)
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            )
                    }

                    Spacer()

                    // Invisible spacer for balance
                    Color.clear.frame(width: 80, height: 1)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)

                Spacer()

                // Center content
                VStack(spacing: Spacing.xxl) {
                    // Measurement counter
                    VStack(spacing: Spacing.sm) {
                        Text("\(measurementCount)")
                            .font(.system(size: 72, weight: .thin, design: .rounded))
                            .foregroundStyle(.primary)
                            .contentTransition(.numericText())

                        Text(lang.s.measurementCount)
                            .font(Typography.title3)
                            .foregroundStyle(.secondary)
                    }

                    // New Measurement button (centered)
                    Button {
                        showMeasurementView = true
                    } label: {
                        HStack(spacing: Spacing.sm) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text(lang.s.newMeasurement)
                                .font(Typography.headline)
                        }
                        .frame(maxWidth: 300)
                        .frame(height: LayoutConstants.buttonHeight)
                        .background(
                            RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                                .fill(ColorPalette.accent)
                        )
                        .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }

                Spacer()
            }

            // Undo button - floating bottom-left
            Button {
                undoLastMeasurement()
            } label: {
                VStack(spacing: Spacing.xxs) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.title2)
                    Text(lang.s.undoButton)
                        .font(Typography.caption)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                        .fill(measurementCount > 0 ? Color.orange.opacity(0.9) : Color.orange.opacity(0.3))
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                )
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(measurementCount == 0)
            .padding([.bottom, .leading], Spacing.xl)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

            // Save/End button - floating bottom-right
            Button {
                if isTestMode {
                    router.goToMenu()
                } else {
                    triggerPINFlow()
                }
            } label: {
                HStack(spacing: Spacing.sm) {
                    Image(systemName: isTestMode ? "xmark.circle" : "checkmark.circle.fill")
                        .font(.title2)
                    Text(isTestMode ? lang.s.endTest : lang.s.saveSession)
                        .font(Typography.headline)
                }
                .padding(.horizontal, Spacing.lg)
                .padding(.vertical, Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                        .fill(measurementCount > 0 ? ColorPalette.accent : ColorPalette.accent.opacity(0.4))
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                )
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(measurementCount == 0)
            .padding([.bottom, .trailing], Spacing.xl)
            }
        }
        .gradientBackground()
        .fullScreenCover(isPresented: $showMeasurementView) {
            MeasurementView { selectedValue in
                measurements.append(selectedValue)
                measurementCount = measurements.count
            }
        }
        .alert(lang.s.discardSessionTitle, isPresented: $showDiscardConfirmation) {
            Button(lang.s.discardButton, role: .destructive) {
                router.goToMenu()
            }
            Button(lang.s.cancelButton, role: .cancel) {}
        } message: {
            Text(lang.s.discardSessionMessage)
        }
        .alert(lang.s.sessionSavedTitle, isPresented: $showSaveConfirmation) {
            Button("OK") {
                router.goToMenu()
            }
        } message: {
            Text(lang.s.sessionSavedMessage)
        }
        .sheet(isPresented: $showPINEntry) {
            PINEntryView(mode: pinEntryMode) { success in
                if success {
                    saveSession()
                }
            }
        }
    }

    // MARK: - PIN Flow

    private func triggerPINFlow() {
        guard measurementCount > 0 else { return }

        if pinService.hasPIN {
            pinEntryMode = .verify
            showPINEntry = true
        } else {
            pinEntryMode = .create
            showPINEntry = true
        }
    }

    // MARK: - Undo

    private func undoLastMeasurement() {
        guard !measurements.isEmpty else { return }
        measurements.removeLast()
        measurementCount = measurements.count
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    // MARK: - Save

    private func saveSession() {
        guard !measurements.isEmpty else { return }

        let session = SessionModel(
            deviceName: UIDevice.current.name,
            deviceCustomId: StorageService.deviceCustomId,
            participantCode: sessionContext.participantCode
        )

        modelContext.insert(session)

        for value in measurements {
            let measurement = MeasurementModel(value: value)
            measurement.session = session
            modelContext.insert(measurement)
        }

        try? modelContext.save()
        showSaveConfirmation = true
    }
}

#Preview {
    SessionView(isTestMode: false)
        .environment(AppRouter())
        .environment(LanguageService())
        .environment(SessionContext())
        .environment(PINService())
        .modelContainer(for: [SessionModel.self, MeasurementModel.self], inMemory: true)
}
