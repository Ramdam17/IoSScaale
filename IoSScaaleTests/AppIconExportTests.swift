import XCTest
import SwiftUI
@testable import IoSScaale

/// Generates the 3 AppIcon variants (light / dark / tinted) at 1024×1024.
///
/// Run testExportIcons() once. It tries 3 output strategies in order:
///   1. Write directly into AppIcon.appiconset/ → commit the 3 PNGs when done.
///   2. Write to ~/Desktop/IoSScaale-AppIcons/ → drag them into Xcode's asset editor.
///   3. Attach to the test result → right-click attachment → "Export Attachment…"
///
/// Check the Xcode console output to see which strategy was used.
@MainActor
final class AppIconExportTests: XCTestCase {

    func testExportIcons() {
        render(.light,  name: "AppIcon-Light")
        render(.dark,   name: "AppIcon-Dark")
        render(.tinted, name: "AppIcon-Tinted")
    }

    // MARK: - Private

    private func render(_ variant: AppIconView.Variant, name: String) {
        let view = AppIconView(variant: variant).frame(width: 1024, height: 1024)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0

        guard let image = renderer.uiImage, let data = image.pngData() else {
            XCTFail("ImageRenderer returned nil for \(name)")
            return
        }

        // Strategy 1: write to AppIcon.appiconset via compile-time #file path
        let iconDir = URL(fileURLWithPath: #file)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("IoSScaale/Assets.xcassets/AppIcon.appiconset")

        try? FileManager.default.createDirectory(at: iconDir, withIntermediateDirectories: true)
        if write(data, to: iconDir.appendingPathComponent("\(name).png")) {
            print("✅ \(name).png → AppIcon.appiconset/ (commit the file)")
            return
        }

        // Strategy 2: write to Mac Desktop.
        // SIMULATOR_HOST_HOME is injected by the iOS Simulator and points to the Mac's home.
        if let macHome = ProcessInfo.processInfo.environment["SIMULATOR_HOST_HOME"] {
            let desktopDir = URL(fileURLWithPath: macHome)
                .appendingPathComponent("Desktop/IoSScaale-AppIcons")
            try? FileManager.default.createDirectory(at: desktopDir, withIntermediateDirectories: true)
            if write(data, to: desktopDir.appendingPathComponent("\(name).png")) {
                print("⚠️ \(name).png → ~/Desktop/IoSScaale-AppIcons/ (drag into Xcode)")
                return
            }
        }

        // Strategy 3: attach to test result for manual export.
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        print("⚠️ \(name).png attached to test result (right-click → Export Attachment…)")
    }

    /// Returns true if write succeeded.
    @discardableResult
    private func write(_ data: Data, to url: URL) -> Bool {
        (try? data.write(to: url)) != nil
    }
}
