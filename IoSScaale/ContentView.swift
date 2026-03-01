//
//  ContentView.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-07.
//

import SwiftUI
import SwiftData

/// Root view: switches between screens based on AppRouter state
struct ContentView: View {
    @Environment(AppRouter.self) private var router
    @Environment(ThemeManager.self) private var themeManager
    @Environment(CloudKitStatusMonitor.self) private var cloudKitStatus

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch router.currentScreen {
                case .participantEntry:
                    ParticipantCodeView()

                case .menu:
                    MainMenuView()

                case .view:
                    HistoryView()

                case .test:
                    SessionView(isTestMode: true)

                case .record:
                    SessionView(isTestMode: false)

                case .settings:
                    SettingsView()

                case .sessionDetail:
                    HistoryView()
                }
            }
        }
        .preferredColorScheme(themeManager.colorScheme)
        .animation(.easeInOut(duration: 0.25), value: router.currentScreen)
        .animation(.spring(duration: 0.3), value: cloudKitStatus.isAvailable)
        .onAppear {
            cloudKitStatus.checkStatus()
        }
    }
}

#Preview {
    ContentView()
        .environment(AppRouter())
        .environment(ThemeManager())
        .environment(CloudKitStatusMonitor())
        .environment(LanguageService())
        .environment(SessionContext())
        .environment(PINService())
        .modelContainer(for: [SessionModel.self, MeasurementModel.self], inMemory: true)
}
