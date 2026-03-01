import SwiftUI
import SwiftData

/// Settings view: language, theme, device identity, security, data
struct SettingsView: View {
    @Environment(AppRouter.self) private var router
    @Environment(LanguageService.self) private var lang
    @Environment(ThemeManager.self) private var themeManager
    @Environment(PINService.self) private var pinService
    @Environment(\.modelContext) private var modelContext

    @State private var deviceCustomId: String = StorageService.deviceCustomId
    @State private var showDeleteConfirmation = false
    @State private var showPINEntry = false
    @State private var pinEntryMode: PINEntryMode = .create

    var body: some View {
        GeometryReader { _ in
            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        router.goToMenu()
                    } label: {
                        HStack(spacing: Spacing.xs) {
                            Image(systemName: "chevron.left")
                            Text("Menu")
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text(lang.s.settingsTitle)
                        .font(Typography.title2)
                        .foregroundStyle(.primary)

                    Spacer()

                    Color.clear.frame(width: 80, height: 1)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.md)

                // Settings content
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        settingsContent
                    }
                    .frame(maxWidth: 600)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.bottom, Spacing.xl)
                }
            }
        }
        .gradientBackground()
        .alert(lang.s.deleteDataConfirmTitle, isPresented: $showDeleteConfirmation) {
            Button(lang.s.deleteButton, role: .destructive) {
                deleteAllData()
            }
            Button(lang.s.cancelButton, role: .cancel) {}
        } message: {
            Text(lang.s.deleteDataConfirmMessage)
        }
        .sheet(isPresented: $showPINEntry) {
            PINEntryView(mode: pinEntryMode) { _ in }
        }
    }

    // MARK: - Settings Sections

    @ViewBuilder
    private var settingsContent: some View {
        // Language
        settingsSection(title: lang.s.languageSection, icon: "globe") {
            Picker("", selection: Binding(get: { lang.current }, set: { lang.set($0) })) {
                Text("Français").tag(AppLanguage.french)
                Text("English").tag(AppLanguage.english)
            }
            .pickerStyle(.segmented)
        }

        // Appearance
        settingsSection(title: lang.s.themeSection, icon: "paintbrush") {
            @Bindable var tm = themeManager
            VStack(spacing: Spacing.sm) {
                Picker("Theme", selection: $tm.themeMode) {
                    ForEach(ThemeMode.allCases) { mode in
                        Label(mode.label, systemImage: mode.icon)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }
        }

        // Device Identity
        settingsSection(title: lang.s.deviceSection, icon: "ipad") {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    Text("iPad Name")
                        .font(Typography.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(UIDevice.current.name)
                        .font(Typography.subheadline)
                        .foregroundStyle(.primary)
                }

                Divider()

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    HStack {
                        Text(lang.s.deviceCustomIdLabel)
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(deviceCustomId.count)/50")
                            .font(Typography.caption)
                            .foregroundStyle(deviceCustomId.count > 50 ? ColorPalette.destructive : .secondary)
                    }
                    TextField("Optional custom name", text: $deviceCustomId)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: deviceCustomId) {
                            let trimmed = deviceCustomId.trimmingCharacters(in: .whitespacesAndNewlines)
                            if trimmed.count > 50 {
                                deviceCustomId = String(trimmed.prefix(50))
                            } else {
                                deviceCustomId = trimmed
                            }
                            StorageService.deviceCustomId = deviceCustomId
                        }
                }
            }
        }

        // Security (PIN)
        settingsSection(title: lang.s.pinSection, icon: "lock") {
            VStack(spacing: Spacing.sm) {
                if pinService.hasPIN {
                    HStack {
                        Text(lang.s.currentPINLabel)
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(pinService.currentPIN)
                            .font(.system(.title3, design: .monospaced))
                            .foregroundStyle(.primary)
                            .padding(.horizontal, Spacing.xs)
                            .padding(.vertical, Spacing.xxs)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(.ultraThinMaterial)
                            )
                    }

                    Divider()

                    Button {
                        pinEntryMode = .create
                        showPINEntry = true
                    } label: {
                        HStack {
                            Image(systemName: "pencil")
                            Text(lang.s.changePINButton)
                            Spacer()
                        }
                        .foregroundStyle(.primary)
                        .font(Typography.subheadline)
                    }
                    .buttonStyle(.plain)

                    Divider()

                    Button {
                        pinService.clearPIN()
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text(lang.s.removePINButton)
                            Spacer()
                        }
                        .foregroundStyle(ColorPalette.destructive)
                        .font(Typography.subheadline)
                    }
                    .buttonStyle(.plain)
                } else {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(lang.s.noPINSet)
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)

                        Button {
                            pinEntryMode = .create
                            showPINEntry = true
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text(lang.s.setPINButton)
                                Spacer()
                            }
                            .foregroundStyle(ColorPalette.accent)
                            .font(Typography.subheadline)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, Spacing.xxs)
                    }
                }
            }
        }

        // Data
        settingsSection(title: lang.s.dataSection, icon: "externaldrive") {
            VStack(spacing: Spacing.sm) {
                HStack {
                    Text("iCloud Sync")
                        .font(Typography.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Image(systemName: "checkmark.icloud")
                        .foregroundStyle(ColorPalette.success)
                    Text("Enabled")
                        .font(Typography.caption)
                        .foregroundStyle(ColorPalette.success)
                }

                Divider()

                Button {
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text(lang.s.deleteDataButton)
                        Spacer()
                    }
                    .foregroundStyle(ColorPalette.destructive)
                    .font(Typography.subheadline)
                }
                .buttonStyle(.plain)
            }
        }

        // App info
        settingsSection(title: "About", icon: "info.circle") {
            VStack(spacing: Spacing.xs) {
                HStack {
                    Text("Version")
                        .font(Typography.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("1.0")
                        .font(Typography.subheadline)
                        .foregroundStyle(.primary)
                }
                HStack {
                    Text("IoS Scale")
                        .font(Typography.caption)
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Text("Inclusion of Other in the Self")
                        .font(Typography.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    // MARK: - Section builder

    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label(title, systemImage: icon)
                .font(Typography.headline)
                .foregroundStyle(.primary)

            content()
                .padding(Spacing.md)
                .background(
                    RoundedRectangle(cornerRadius: LayoutConstants.cardCornerRadius)
                        .fill(.ultraThinMaterial)
                        .stroke(ColorPalette.border, lineWidth: 0.5)
                )
        }
    }

    // MARK: - Delete all data

    private func deleteAllData() {
        do {
            try modelContext.delete(model: MeasurementModel.self)
            try modelContext.delete(model: SessionModel.self)
            try modelContext.save()
        } catch {
            // Handle silently
        }
    }
}

#Preview {
    SettingsView()
        .environment(AppRouter())
        .environment(LanguageService())
        .environment(ThemeManager())
        .environment(PINService())
        .modelContainer(for: [SessionModel.self, MeasurementModel.self], inMemory: true)
}
