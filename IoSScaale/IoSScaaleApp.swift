//
//  IoSScaaleApp.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-07.
//

import SwiftUI
import SwiftData
import CloudKit
import CoreData

/// Observable object that monitors CloudKit account + sync status for debug display
@Observable
class CloudKitStatusMonitor {
    static var cloudKitEnabled: Bool = false
    static var initError: String? = nil
    
    var statusText: String = "Checking iCloud…"
    var syncDetail: String = ""
    var isAvailable: Bool = false
    
    private let containerID = "iCloud.IoSScaaleApp"
    
    init() {
        listenForCoreDataCloudKitEvents()
    }
    
    func checkStatus() {
        #if DEBUG
        // Debug diagnostics logging (only in Debug builds)
        let bundleID = Bundle.main.bundleIdentifier ?? "unknown"
        let defaultContainer = CKContainer.default()
        print("📋 Bundle ID: \(bundleID)")
        print("📋 Container target: \(containerID)")
        print("📋 Default CKContainer ID: \(defaultContainer.containerIdentifier ?? "nil")")
        print("📋 CloudKit enabled: \(Self.cloudKitEnabled)")
        print("📋 Init error: \(Self.initError ?? "none")")

        // Check embedded provisioning profile for iCloud entitlements
        if let profileURL = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
           let data = try? Data(contentsOf: profileURL),
           let profileString = String(data: data, encoding: .ascii) {
            if profileString.contains("com.apple.developer.icloud-container-identifiers") {
                print("📋 Provisioning profile HAS iCloud container entitlement")
            } else {
                print("📋 ⚠️ Provisioning profile MISSING iCloud container entitlement!")
            }
            if profileString.contains(containerID) {
                print("📋 Provisioning profile contains \(containerID)")
            } else {
                print("📋 ⚠️ Provisioning profile does NOT contain \(containerID)!")
            }
        } else {
            print("📋 No embedded.mobileprovision found (simulator or dev-signed)")
        }
        #endif
        
        // If CloudKit init failed and we fell back to local
        guard Self.cloudKitEnabled else {
            statusText = "⚠️ iCloud: Disabled (local mode)"
            syncDetail = Self.initError ?? "ModelContainer fell back to .none"
            isAvailable = false
            return
        }
        
        statusText = "Checking iCloud…"
        syncDetail = "Bundle: \(bundleID)"
        let container = CKContainer(identifier: containerID)
        container.accountStatus { [weak self] status, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.statusText = "iCloud error: \(error.localizedDescription)"
                    self?.isAvailable = false
                    return
                }
                switch status {
                case .available:
                    self?.statusText = "✅ iCloud: Active"
                    self?.isAvailable = true
                    // Also verify we can actually reach the private database
                    self?.testCloudKitAccess(container: container)
                case .noAccount:
                    self?.statusText = "⚠️ iCloud: No account"
                    self?.isAvailable = false
                case .restricted:
                    self?.statusText = "⚠️ iCloud: Restricted"
                    self?.isAvailable = false
                case .couldNotDetermine:
                    self?.statusText = "⚠️ iCloud: Could not determine"
                    self?.isAvailable = false
                case .temporarilyUnavailable:
                    self?.statusText = "⚠️ iCloud: Temporarily unavailable"
                    self?.isAvailable = false
                @unknown default:
                    self?.statusText = "⚠️ iCloud: Unknown status"
                    self?.isAvailable = false
                }
            }
        }
    }
    
    /// Test actual CloudKit access by fetching the private database zones
    private func testCloudKitAccess(container: CKContainer) {
        let privateDB = container.privateCloudDatabase
        privateDB.fetchAllRecordZones { [weak self] zones, error in
            DispatchQueue.main.async {
                if let error = error as? CKError {
                    self?.syncDetail = "CK error \(error.errorCode): \(error.localizedDescription)"
                    if error.code == .permissionFailure {
                        self?.statusText = "❌ iCloud: Permission denied (bundle ID mismatch?)"
                        self?.isAvailable = false
                    }
                } else if let error = error {
                    self?.syncDetail = "DB error: \(error.localizedDescription)"
                } else {
                    let zoneNames = zones?.map(\.zoneID.zoneName).joined(separator: ", ") ?? "none"
                    self?.syncDetail = "Zones: \(zoneNames)"
                    self?.statusText = "✅ iCloud: Syncing (\(zones?.count ?? 0) zones)"
                }
            }
        }
    }
    
    /// Listen for CoreData+CloudKit mirroring notifications
    private func listenForCoreDataCloudKitEvents() {
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("NSCloudKitMirroringDelegate.setupDidComplete"),
            object: nil, queue: .main
        ) { [weak self] _ in
            self?.syncDetail = "CloudKit setup complete"
            self?.statusText = "✅ iCloud: Sync ready"
            self?.isAvailable = true
        }
        
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("NSCloudKitMirroringDelegate.setupDidFail"),
            object: nil, queue: .main
        ) { [weak self] notification in
            if let error = notification.userInfo?["NSUnderlyingErrorKey"] as? Error {
                self?.syncDetail = "Setup failed: \(error.localizedDescription)"
            } else {
                self?.syncDetail = "Setup failed (no details)"
            }
            self?.statusText = "❌ iCloud: Setup failed"
            self?.isAvailable = false
        }
        
        // NSPersistentCloudKitContainer events
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name.NSPersistentStoreRemoteChange,
            object: nil, queue: .main
        ) { [weak self] _ in
            self?.syncDetail = "Remote change received"
        }
    }
}

@main
struct IoSScaaleApp: App {
    @State private var languageService = LanguageService()
    @State private var sessionContext = SessionContext()
    @State private var router = AppRouter()
    @State private var themeManager = ThemeManager()
    @State private var cloudKitStatus = CloudKitStatusMonitor()
    @State private var pinService = PINService()
    
    let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([SessionModel.self, MeasurementModel.self])
        
        do {
            let cloudConfig = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .private("iCloud.IoSScaaleApp")
            )
            modelContainer = try ModelContainer(for: schema, configurations: [cloudConfig])
            CloudKitStatusMonitor.cloudKitEnabled = true
            CloudKitStatusMonitor.initError = nil
        } catch {
            // Enhanced CloudKit error logging for diagnosis
            let errorMsg = "\(error)"
            print("⚠️ CloudKit ModelContainer init failed: \(errorMsg)")

            // If it's a CloudKit-specific error, log detailed info
            if let ckError = error as? CKError {
                print("   ├─ CKError code: \(ckError.errorCode)")
                print("   ├─ Description: \(ckError.localizedDescription)")
                if let underlyingError = ckError.errorUserInfo[NSUnderlyingErrorKey] as? Error {
                    print("   └─ Underlying error: \(underlyingError.localizedDescription)")
                }

                // Specific diagnostic messages for common issues
                switch ckError.code {
                case .networkUnavailable, .networkFailure:
                    print("   💡 Diagnostic: Check internet connection")
                case .notAuthenticated:
                    print("   💡 Diagnostic: No iCloud account signed in")
                case .permissionFailure:
                    print("   💡 Diagnostic: Permission denied. Verify:")
                    print("      - Bundle ID matches container ID")
                    print("      - iCloud capability enabled in Xcode")
                    print("      - Correct provisioning profile")
                case .badContainer:
                    print("   💡 Diagnostic: Invalid container ID or not configured in Apple Developer")
                default:
                    print("   💡 Diagnostic: Uncommon CKError - check Apple Developer console")
                }
            } else if let nsError = error as NSError? {
                print("   ├─ Domain: \(nsError.domain)")
                print("   ├─ Code: \(nsError.code)")
                print("   └─ UserInfo: \(nsError.userInfo)")
            }

            print("   ➡️ Falling back to local-only mode (data saved on device only)")
            CloudKitStatusMonitor.initError = errorMsg
            do {
                let localConfig = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
                modelContainer = try ModelContainer(for: schema, configurations: [localConfig])
                CloudKitStatusMonitor.cloudKitEnabled = false
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(languageService)
                .environment(sessionContext)
                .environment(router)
                .environment(themeManager)
                .environment(cloudKitStatus)
                .environment(pinService)
        }
        .modelContainer(modelContainer)
    }
}

