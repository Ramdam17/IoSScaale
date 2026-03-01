import Foundation

/// Holds the current session's participant identity.
/// In-memory only — reset on every app launch.
@Observable
final class SessionContext {
    private(set) var participantCode: String = ""
    private(set) var isGuest: Bool = true

    /// Human-readable identifier for display
    var displayCode: String {
        isGuest ? "Guest" : participantCode
    }

    func setParticipant(code: String) {
        participantCode = code
        isGuest = false
    }

    func setGuest() {
        participantCode = ""
        isGuest = true
    }
}
