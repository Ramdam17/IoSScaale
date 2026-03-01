import SwiftUI

/// Navigation state for the app
enum AppScreen: Hashable {
    case participantEntry
    case menu
    case view
    case test
    case record
    case settings
    case sessionDetail(sessionId: UUID)
}

/// Manages navigation state across the app
@Observable
final class AppRouter {
    var currentScreen: AppScreen = .participantEntry
    var navigationPath: [AppScreen] = []

    func navigate(to screen: AppScreen) {
        currentScreen = screen
    }

    func goBack() {
        currentScreen = .menu
    }

    func goToMenu() {
        currentScreen = .menu
    }
}
