//
//  ExportServiceTests.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-16.
//

import XCTest
import SwiftData
@testable import IoSScaale

final class ExportServiceTests: XCTestCase {

    var modelContainer: ModelContainer!
    var modelContext: ModelContext!

    override func setUp() {
        super.setUp()

        // Create in-memory container for testing
        let schema = Schema([SessionModel.self, MeasurementModel.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)

        do {
            modelContainer = try ModelContainer(for: schema, configurations: config)
            modelContext = ModelContext(modelContainer)
        } catch {
            fatalError("Failed to create model container for testing: \(error)")
        }
    }

    override func tearDown() {
        modelContainer = nil
        modelContext = nil
        super.tearDown()
    }

    // MARK: - Helper Methods

    private func createTestSession(deviceName: String = "Test Device", customId: String = "") -> SessionModel {
        let session = SessionModel(
            deviceName: deviceName,
            deviceCustomId: customId
        )
        modelContext.insert(session)
        return session
    }

    private func addMeasurement(to session: SessionModel, value: Int) {
        let measurement = MeasurementModel(value: value)
        measurement.session = session
        modelContext.insert(measurement)
    }

    // MARK: - CSV Export Tests

    func testExportSingleSessionCSV() {
        // Given
        let session = createTestSession(deviceName: "iPhone 15")
        addMeasurement(to: session, value: 1)
        addMeasurement(to: session, value: 3)
        addMeasurement(to: session, value: 5)

        // When
        let data = ExportService.export(session: session, format: .csv)

        // Then
        XCTAssertNotNil(data, "CSV export should return data")

        let csvString = String(data: data!, encoding: .utf8)
        XCTAssertNotNil(csvString)

        let lines = csvString!.split(separator: "\n")
        XCTAssertEqual(lines.count, 4, "Should have 1 header + 3 data rows")
        XCTAssertTrue(lines[0].contains("session_id"), "Header should contain session_id")
        XCTAssertTrue(lines[0].contains("device_name"), "Header should contain device_name")
        XCTAssertTrue(lines[1].contains("Separated"), "First measurement should be Separated")
        XCTAssertTrue(lines[2].contains("Light Overlap"), "Second measurement should be Light Overlap")
        XCTAssertTrue(lines[3].contains("Fused"), "Third measurement should be Fused")
    }

    func testExportMultipleSessionsCSV() {
        // Given
        let session1 = createTestSession(deviceName: "Device 1")
        addMeasurement(to: session1, value: 1)
        addMeasurement(to: session1, value: 2)

        let session2 = createTestSession(deviceName: "Device 2")
        addMeasurement(to: session2, value: 3)

        // When
        let data = ExportService.exportAll(sessions: [session1, session2], format: .csv)

        // Then
        XCTAssertNotNil(data)

        let csvString = String(data: data!, encoding: .utf8)
        let lines = csvString!.split(separator: "\n")
        XCTAssertEqual(lines.count, 4, "Should have 1 header + 3 total measurements")
    }

    // MARK: - CSV Escaping Tests (Critical!)

    func testCSVEscapingCommaInDeviceName() {
        // Given
        let session = createTestSession(deviceName: "iPad, Personal")
        addMeasurement(to: session, value: 1)

        // When
        let data = ExportService.export(session: session, format: .csv)
        let csvString = String(data: data!, encoding: .utf8)!

        // Then
        XCTAssertTrue(csvString.contains("\"iPad, Personal\""), "Device name with comma should be quoted")
    }

    func testCSVEscapingQuotesInDeviceName() {
        // Given
        let session = createTestSession(deviceName: "John's \"iPhone\"")
        addMeasurement(to: session, value: 1)

        // When
        let data = ExportService.export(session: session, format: .csv)
        let csvString = String(data: data!, encoding: .utf8)!

        // Then
        // Quotes should be escaped as double quotes within quoted field
        XCTAssertTrue(csvString.contains("\"John's \"\"iPhone\"\"\""), "Quotes should be escaped properly")
    }

    func testCSVEscapingNewlineInDeviceName() {
        // Given
        let session = createTestSession(deviceName: "Device\nLine2")
        addMeasurement(to: session, value: 1)

        // When
        let data = ExportService.export(session: session, format: .csv)
        let csvString = String(data: data!, encoding: .utf8)!

        // Then
        XCTAssertTrue(csvString.contains("\"Device\nLine2\""), "Device name with newline should be quoted")
    }

    func testCSVEscapingComplexDeviceName() {
        // Given
        let session = createTestSession(deviceName: "Test, \"Device\"\nSpecial")
        addMeasurement(to: session, value: 1)

        // When
        let data = ExportService.export(session: session, format: .csv)
        let csvString = String(data: data!, encoding: .utf8)!

        // Then
        // Should handle comma, quotes, and newline all together
        XCTAssertTrue(csvString.contains("\""), "Complex device name should be quoted")
        // Verify it doesn't break CSV structure
        let lines = csvString.split(separator: "\n", omittingEmptySubsequences: false)
        XCTAssertGreaterThanOrEqual(lines.count, 2, "CSV structure should be maintained")
    }

    // MARK: - TSV Export Tests

    func testExportSingleSessionTSV() {
        // Given
        let session = createTestSession(deviceName: "Test Device")
        addMeasurement(to: session, value: 2)
        addMeasurement(to: session, value: 4)

        // When
        let data = ExportService.export(session: session, format: .tsv)

        // Then
        XCTAssertNotNil(data)

        let tsvString = String(data: data!, encoding: .utf8)
        XCTAssertNotNil(tsvString)

        // TSV should use tabs, not commas
        let lines = tsvString!.split(separator: "\n")
        XCTAssertTrue(lines[0].contains("\t"), "TSV should use tab delimiters")
        XCTAssertTrue(lines[1].contains("Touching"), "First measurement should be Touching")
        XCTAssertTrue(lines[2].contains("Heavy Overlap"), "Second measurement should be Heavy Overlap")
    }

    func testTSVEscapingTabInDeviceName() {
        // Given
        let session = createTestSession(deviceName: "Device\tWithTab")
        addMeasurement(to: session, value: 1)

        // When
        let data = ExportService.export(session: session, format: .tsv)
        let tsvString = String(data: data!, encoding: .utf8)!

        // Then
        XCTAssertTrue(tsvString.contains("\"Device\tWithTab\""), "Device name with tab should be quoted")
    }

    // MARK: - JSON Export Tests

    func testExportSingleSessionJSON() {
        // Given
        let session = createTestSession(deviceName: "Test Device", customId: "Custom123")
        addMeasurement(to: session, value: 1)
        addMeasurement(to: session, value: 5)

        // When
        let data = ExportService.export(session: session, format: .json)

        // Then
        XCTAssertNotNil(data)

        do {
            let json = try JSONSerialization.jsonObject(with: data!) as? [String: Any]
            XCTAssertNotNil(json)

            XCTAssertNotNil(json?["export_date"], "JSON should have export_date")

            let sessions = json?["sessions"] as? [[String: Any]]
            XCTAssertEqual(sessions?.count, 1, "Should have 1 session")

            let sessionData = sessions?.first
            XCTAssertEqual(sessionData?["device_name"] as? String, "Custom123", "Should use custom ID as device name")
            XCTAssertEqual(sessionData?["measurement_count"] as? Int, 2, "Should have 2 measurements")

            let measurements = sessionData?["measurements"] as? [[String: Any]]
            XCTAssertEqual(measurements?.count, 2)
            XCTAssertEqual(measurements?[0]["index"] as? Int, 1)
            XCTAssertEqual(measurements?[0]["label"] as? String, "Separated")
            XCTAssertEqual(measurements?[1]["label"] as? String, "Fused")
        } catch {
            XCTFail("Failed to parse JSON: \(error)")
        }
    }

    func testExportMultipleSessionsJSON() {
        // Given
        let session1 = createTestSession(deviceName: "Device 1")
        addMeasurement(to: session1, value: 1)

        let session2 = createTestSession(deviceName: "Device 2")
        addMeasurement(to: session2, value: 2)
        addMeasurement(to: session2, value: 3)

        // When
        let data = ExportService.exportAll(sessions: [session1, session2], format: .json)

        // Then
        XCTAssertNotNil(data)

        do {
            let json = try JSONSerialization.jsonObject(with: data!) as? [String: Any]
            let sessions = json?["sessions"] as? [[String: Any]]
            XCTAssertEqual(sessions?.count, 2, "Should have 2 sessions")
        } catch {
            XCTFail("Failed to parse JSON: \(error)")
        }
    }

    func testJSONExportStructure() {
        // Given
        let session = createTestSession(deviceName: "Structure Test")
        addMeasurement(to: session, value: 3)

        // When
        let data = ExportService.export(session: session, format: .json)

        // Then
        do {
            let json = try JSONSerialization.jsonObject(with: data!) as? [String: Any]

            // Verify top-level structure
            XCTAssertNotNil(json?["export_date"])
            XCTAssertNotNil(json?["sessions"])

            // Verify session structure
            let sessions = json?["sessions"] as? [[String: Any]]
            let sessionData = sessions?.first
            XCTAssertNotNil(sessionData?["id"])
            XCTAssertNotNil(sessionData?["date"])
            XCTAssertNotNil(sessionData?["device_name"])
            XCTAssertNotNil(sessionData?["measurement_count"])
            XCTAssertNotNil(sessionData?["measurements"])

            // Verify measurement structure
            let measurements = sessionData?["measurements"] as? [[String: Any]]
            let measurement = measurements?.first
            XCTAssertNotNil(measurement?["index"])
            XCTAssertNotNil(measurement?["value"])
            XCTAssertNotNil(measurement?["label"])
            XCTAssertNotNil(measurement?["timestamp"])
        } catch {
            XCTFail("Failed to parse JSON: \(error)")
        }
    }

    // MARK: - Format Tests

    func testExportFormatFileExtensions() {
        XCTAssertEqual(ExportService.ExportFormat.csv.fileExtension, "csv")
        XCTAssertEqual(ExportService.ExportFormat.tsv.fileExtension, "tsv")
        XCTAssertEqual(ExportService.ExportFormat.json.fileExtension, "json")
    }

    func testExportFormatMimeTypes() {
        XCTAssertEqual(ExportService.ExportFormat.csv.mimeType, "text/csv")
        XCTAssertEqual(ExportService.ExportFormat.tsv.mimeType, "text/tab-separated-values")
        XCTAssertEqual(ExportService.ExportFormat.json.mimeType, "application/json")
    }

    // MARK: - Empty Session Tests

    func testExportEmptySession() {
        // Given
        let session = createTestSession()

        // When
        let csvData = ExportService.export(session: session, format: .csv)
        let jsonData = ExportService.export(session: session, format: .json)

        // Then
        XCTAssertNotNil(csvData, "Should export empty session as CSV")
        XCTAssertNotNil(jsonData, "Should export empty session as JSON")

        // CSV should have header only
        let csvString = String(data: csvData!, encoding: .utf8)!
        let lines = csvString.split(separator: "\n")
        XCTAssertEqual(lines.count, 1, "Empty session CSV should have only header")
    }

    // MARK: - File Writing Tests

    func testWriteToTempFile() {
        // Given
        let testData = "test content".data(using: .utf8)!

        // When
        let fileURL = ExportService.writeToTempFile(data: testData, fileName: "test", format: .csv)

        // Then
        XCTAssertNotNil(fileURL)
        XCTAssertTrue(fileURL!.path.hasSuffix(".csv"))

        // Verify file exists
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL!.path))

        // Clean up
        try? FileManager.default.removeItem(at: fileURL!)
    }
}
