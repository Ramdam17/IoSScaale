import SwiftUI

struct ParticipantCodeView: View {
    @Environment(AppRouter.self) private var router
    @Environment(SessionContext.self) private var sessionContext
    @Environment(LanguageService.self) private var lang

    @State private var code: String = ""
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        GeometryReader { _ in
            HStack {
                Spacer()
                VStack(spacing: Spacing.xl) {
                    Spacer()

                    // App icon + title
                    VStack(spacing: Spacing.md) {
                        Image(systemName: "circle.lefthalf.filled.righthalf.striped.horizontal")
                            .font(.system(size: 60))
                            .foregroundStyle(ColorPalette.accent)

                        Text("IoS Scale")
                            .font(Typography.largeTitle)
                            .foregroundStyle(.primary)

                        Text("Inclusion of Other in the Self")
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    // Code entry
                    VStack(spacing: Spacing.md) {
                        Text(lang.s.participantCodeTitle)
                            .font(Typography.headline)
                            .foregroundStyle(.primary)

                        Text(lang.s.participantCodeSubtitle)
                            .font(Typography.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        TextField(lang.s.participantCodePlaceholder, text: $code)
                            .textFieldStyle(.plain)
                            .font(Typography.title3)
                            .multilineTextAlignment(.center)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.characters)
                            .focused($isTextFieldFocused)
                            .frame(maxWidth: 280)
                            .padding(Spacing.md)
                            .background(
                                RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                                    .fill(.ultraThinMaterial)
                                    .stroke(ColorPalette.border, lineWidth: 1)
                            )

                        // Continue button
                        Button {
                            let trimmed = code.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty {
                                sessionContext.setParticipant(code: trimmed)
                                router.navigate(to: .menu)
                            }
                        } label: {
                            Text(lang.s.continueButton)
                                .font(Typography.headline)
                                .frame(maxWidth: 280)
                                .frame(height: LayoutConstants.buttonHeight)
                                .background(
                                    RoundedRectangle(cornerRadius: LayoutConstants.buttonCornerRadius)
                                        .fill(code.trimmingCharacters(in: .whitespaces).isEmpty
                                              ? ColorPalette.accent.opacity(0.4)
                                              : ColorPalette.accent)
                                )
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                        .disabled(code.trimmingCharacters(in: .whitespaces).isEmpty)

                        // Guest button
                        Button {
                            sessionContext.setGuest()
                            router.navigate(to: .menu)
                        } label: {
                            Text(lang.s.guestButton)
                                .font(Typography.subheadline)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, Spacing.sm)
                        }
                        .buttonStyle(.plain)
                    }

                    Spacer()
                }
                .frame(maxWidth: 500)
                Spacer()
            }
        }
        .gradientBackground()
        .onAppear { isTextFieldFocused = true }
    }
}

#Preview {
    ParticipantCodeView()
        .environment(AppRouter())
        .environment(SessionContext())
        .environment(LanguageService())
}
