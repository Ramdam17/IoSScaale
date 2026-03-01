import Foundation

/// Centralized service for managing UserDefaults storage
/// Provides type-safe access to all user preferences and settings
enum StorageService {
    // MARK: - Keys

    private enum Keys {
        static let themeMode = "theme_mode"
        static let deviceCustomId = "device_custom_id"
        static let sessionPIN = "sessionPIN"
        static let appleUserName = "apple_user_name"
    }

    // MARK: - Theme

    static var themeMode: String {
        get {
            UserDefaults.standard.string(forKey: Keys.themeMode) ?? ThemeMode.auto.rawValue
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.themeMode)
        }
    }

    // MARK: - Device

    static var deviceCustomId: String {
        get {
            UserDefaults.standard.string(forKey: Keys.deviceCustomId) ?? ""
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.deviceCustomId)
        }
    }

    // MARK: - Security (PIN)

    static var sessionPIN: String? {
        get {
            UserDefaults.standard.string(forKey: Keys.sessionPIN)
        }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue, forKey: Keys.sessionPIN)
            } else {
                UserDefaults.standard.removeObject(forKey: Keys.sessionPIN)
            }
        }
    }

    // MARK: - Authentication

    static var appleUserName: String {
        get {
            UserDefaults.standard.string(forKey: Keys.appleUserName) ?? ""
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Keys.appleUserName)
        }
    }

    // MARK: - Clear Data

    /// Clear all non-essential storage (useful for sign-out or reset)
    static func clear() {
        sessionPIN = nil
        // Note: Theme and device ID are preserved across sign-outs
    }
}
