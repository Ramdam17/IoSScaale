import SwiftUI

/// PIN entry modes
enum PINEntryMode {
    case create       // Create new PIN (requires confirmation)
    case verify       // Verify existing PIN
}

/// View for entering a 4-digit PIN
struct PINEntryView: View {
    @Environment(PINService.self) private var pinService
    @Environment(LanguageService.self) private var lang
    @Environment(\.dismiss) private var dismiss

    let mode: PINEntryMode
    let onComplete: (Bool) -> Void

    @State private var pin = ""
    @State private var confirmPin = ""
    @State private var isConfirmingPin = false
    @State private var errorMessage: String?
    @State private var attemptsRemaining = 3

    private var currentPin: String {
        isConfirmingPin ? confirmPin : pin
    }

    private var title: String {
        switch mode {
        case .create:
            isConfirmingPin ? lang.s.confirmPINTitle : lang.s.createPINTitle
        case .verify:
            lang.s.enterPINTitle
        }
    }

    private var subtitle: String? {
        if let errorMessage {
            return errorMessage
        }
        switch mode {
        case .create:
            return isConfirmingPin ? lang.s.confirmPINHint : lang.s.choosePINHint
        case .verify:
            return attemptsRemaining < 3 ? lang.s.attemptsRemaining(attemptsRemaining) : nil
        }
    }

    var body: some View {
        ZStack {
            // Background
            ColorPalette.background
                .ignoresSafeArea()

            VStack(spacing: Spacing.xxl) {
                Spacer()

                // Title and subtitle
                VStack(spacing: Spacing.sm) {
                    Text(title)
                        .font(Typography.title)
                        .foregroundStyle(.primary)

                    if let subtitle {
                        Text(subtitle)
                            .font(Typography.subheadline)
                            .foregroundStyle(errorMessage != nil ? ColorPalette.destructive : .secondary)
                            .multilineTextAlignment(.center)
                            .animation(.easeInOut, value: errorMessage)
                    }
                }

                // PIN indicators (4 circles)
                HStack(spacing: Spacing.lg) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(index < currentPin.count ? ColorPalette.accent : Color.clear)
                            .stroke(ColorPalette.accent, lineWidth: 2)
                            .frame(width: 20, height: 20)
                            .scaleEffect(index == currentPin.count - 1 ? 1.2 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: currentPin.count)
                    }
                }
                .padding(.vertical, Spacing.xl)

                Spacer()

                // Numeric keypad
                VStack(spacing: Spacing.md) {
                    ForEach(0..<3) { row in
                        HStack(spacing: Spacing.md) {
                            ForEach(1...3, id: \.self) { col in
                                let number = row * 3 + col
                                NumericButton(number: "\(number)") {
                                    appendDigit("\(number)")
                                }
                            }
                        }
                    }

                    // Bottom row: empty, 0, backspace
                    HStack(spacing: Spacing.md) {
                        Color.clear.frame(width: 80, height: 80)

                        NumericButton(number: "0") {
                            appendDigit("0")
                        }

                        Button {
                            removeLastDigit()
                        } label: {
                            Image(systemName: "delete.left.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                                .frame(width: 80, height: 80)
                                .background(Circle().fill(.ultraThinMaterial))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Spacing.xl)

                Spacer()

                // Cancel button
                Button {
                    onComplete(false)
                    dismiss()
                } label: {
                    Text(lang.s.cancelButton)
                        .font(Typography.headline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, Spacing.md)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, Spacing.xxl)
        }
        .onAppear {
            pin = ""
            confirmPin = ""
            isConfirmingPin = false
            errorMessage = nil
            attemptsRemaining = 3
        }
    }

    // MARK: - PIN Logic

    private func appendDigit(_ digit: String) {
        guard currentPin.count < 4 else { return }

        if isConfirmingPin {
            confirmPin += digit
        } else {
            pin += digit
        }

        errorMessage = nil

        if currentPin.count == 4 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                handlePINComplete()
            }
        }
    }

    private func removeLastDigit() {
        if isConfirmingPin {
            if !confirmPin.isEmpty { confirmPin.removeLast() }
        } else {
            if !pin.isEmpty { pin.removeLast() }
        }
        errorMessage = nil
    }

    private func handlePINComplete() {
        switch mode {
        case .create:
            if isConfirmingPin {
                if pin == confirmPin {
                    pinService.setPIN(pin)
                    onComplete(true)
                    dismiss()
                } else {
                    errorMessage = lang.s.pinMismatch
                    confirmPin = ""
                    pin = ""
                    isConfirmingPin = false
                }
            } else {
                isConfirmingPin = true
            }

        case .verify:
            if pinService.validatePIN(pin) {
                onComplete(true)
                dismiss()
            } else {
                attemptsRemaining -= 1
                if attemptsRemaining > 0 {
                    errorMessage = lang.s.incorrectPIN
                    pin = ""
                } else {
                    errorMessage = lang.s.tooManyAttempts
                    onComplete(false)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Numeric Button

private struct NumericButton: View {
    let number: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(number)
                .font(.system(size: 32, weight: .regular, design: .rounded))
                .foregroundStyle(.primary)
                .frame(width: 80, height: 80)
                .background(Circle().fill(.ultraThinMaterial))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview("Create PIN") {
    PINEntryView(mode: .create) { success in
        print("Create result: \(success)")
    }
    .environment(PINService())
    .environment(LanguageService())
}

#Preview("Verify PIN") {
    PINEntryView(mode: .verify) { success in
        print("Verify result: \(success)")
    }
    .environment(PINService())
    .environment(LanguageService())
}
