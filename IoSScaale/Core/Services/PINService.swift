import SwiftUI

/// Service for managing 4-digit PIN protection for session saves
/// PIN is stored in plain text (user-facing security, not cryptographic)
@Observable
final class PINService {
    /// Check if a PIN has been set
    var hasPIN: Bool {
        StorageService.sessionPIN != nil
    }

    /// Get the current PIN (returns empty string if no PIN set)
    /// Note: PIN is stored in plain text for user convenience
    var currentPIN: String {
        StorageService.sessionPIN ?? ""
    }

    /// Set a new PIN
    /// - Parameter pin: 4-digit PIN string
    func setPIN(_ pin: String) {
        guard pin.count == 4, pin.allSatisfy({ $0.isNumber }) else {
            print("⚠️ Invalid PIN: must be 4 digits")
            return
        }
        StorageService.sessionPIN = pin
    }

    /// Validate if the provided PIN matches the stored PIN
    /// - Parameter input: PIN string to validate
    /// - Returns: true if PIN matches, false otherwise
    func validatePIN(_ input: String) -> Bool {
        return input == currentPIN
    }

    /// Clear the stored PIN
    func clearPIN() {
        StorageService.sessionPIN = nil
    }
}
