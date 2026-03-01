import XCTest
import SwiftUI
@testable import IoSScaale

/// Generates the 3 AppIcon variants (light / dark / tinted) at 1024×1024.
///
/// Run testExportIcons() once. It tries 3 output strategies:
///   1. Write directly into AppIcon.appiconset/ (ideal — commit the PNGs after)
///   2. Write to ~/Desktop/IoSScaale-AppIcons/ (drag them into Xcode's asset editor)
///   3. Attach to test result (right-click attachment → "Export Attachment…")
///
/// Check the console output to see which strategy succeeded.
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

        // Strategy 1: write to AppIcon.appiconset via #file path
        let appiconset = URL(fileURLWithPath: #file)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("IoSScaale/Assets.xcassets/AppIcon.appiconset")

        try? FileManager.default.createDirectory(at: appiconset, withIntermediateDirectories: true)
        if (try? data.write(to: appiconset.appendingPathComponent("\(name).png"))) != nil {
            print("✅ \(name).png → AppIcon.appiconset/ (commit the file)")
            return
        }

        // Strategy 2: write to Desktop
        let desktop = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop/IoSScaale-AppIcons")
        try? FileManager.default.createDirectory(at: desktop, withIntermediateDirectories: true)
        if (try? data.write(to: desktop.appendingPathComponent("\(name).png"))) != nil {
            print("⚠️ \(name).png → ~/Desktop/IoSScaale-AppIcons/ (drag into Xcode)")
            return
        }

        // Strategy 3: attach to test result
        let attachment = XCTAttachment(image: image)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        print("⚠️ \(name).png attached to test result (right-click → Export Attachment…)")
    }
}
