import XCTest
import SwiftUI
@testable import IoSScaale

/// Generates the 3 AppIcon variants and writes them directly into AppIcon.appiconset.
///
/// How to use:
///   1. Run this test once (Product → Test, or click the diamond next to testExportIcons)
///   2. The 3 PNG files appear in IoSScaale/Assets.xcassets/AppIcon.appiconset/
///   3. Commit the generated files — you're done.
///
/// Re-run any time you change AppIconView.
@MainActor
final class AppIconExportTests: XCTestCase {

    func testExportIcons() throws {
        let iconDir = try iconDirectory()
        try renderAndSave(variant: .light,  name: "AppIcon-Light",  to: iconDir)
        try renderAndSave(variant: .dark,   name: "AppIcon-Dark",   to: iconDir)
        try renderAndSave(variant: .tinted, name: "AppIcon-Tinted", to: iconDir)
        print("✅ Icons written to: \(iconDir.path)")
    }

    // MARK: - Private

    private func renderAndSave(variant: AppIconView.Variant, name: String, to dir: URL) throws {
        let view = AppIconView(variant: variant)
            .frame(width: 1024, height: 1024)

        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0

        guard let image = renderer.uiImage, let data = image.pngData() else {
            XCTFail("Could not render \(name)")
            return
        }

        let url = dir.appendingPathComponent("\(name).png")
        try data.write(to: url)
    }

    /// Resolves AppIcon.appiconset using the compile-time path of this source file.
    /// Works because iOS simulator tests share the Mac's filesystem.
    private func iconDirectory() throws -> URL {
        URL(fileURLWithPath: #file)
            .deletingLastPathComponent()          // IoSScaaleTests/
            .deletingLastPathComponent()          // project root
            .appendingPathComponent("IoSScaale/Assets.xcassets/AppIcon.appiconset")
    }
}
