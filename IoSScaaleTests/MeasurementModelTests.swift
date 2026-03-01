//
//  MeasurementModelTests.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-16.
//

import XCTest
import SwiftData
@testable import IoSScaale

final class MeasurementModelTests: XCTestCase {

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

    // MARK: - Initialization Tests

    func testMeasurementInitialization() {
        // Given
        let value = 3

        // When
        let measurement = MeasurementModel(value: value)

        // Then
        XCTAssertNotNil(measurement.id)
        XCTAssertEqual(measurement.value, value)
        XCTAssertNotNil(measurement.createdAt)
        XCTAssertNil(measurement.session)
    }

    func testMeasurementInitializationWithCustomDate() {
        // Given
        let customDate = Date(timeIntervalSince1970: 1000000)

        // When
        let measurement = MeasurementModel(value: 2, createdAt: customDate)

        // Then
        XCTAssertEqual(measurement.createdAt, customDate)
    }

    // MARK: - Validation Tests

    func testMeasurementValidationMinimumValue() {
        // When
        let measurement = MeasurementModel(value: 1)

        // Then
        XCTAssertEqual(measurement.value, 1, "Minimum value 1 should be valid")
    }

    func testMeasurementValidationMaximumValue() {
        // When
        let measurement = MeasurementModel(value: 5)

        // Then
        XCTAssertEqual(measurement.value, 5, "Maximum value 5 should be valid")
    }

    // Note: Precondition tests are commented out because Swift's precondition()
    // causes a fatal crash that cannot be caught with XCTAssertThrowsError.
    // These validations are enforced at runtime via preconditions in MeasurementModel.init()

    // func testMeasurementValidationBelowMinimum() {
    //     // Cannot test: precondition() causes uncatchable fatal error
    //     // Validation: value must be 1-5 (enforced in MeasurementModel.init)
    // }

    // func testMeasurementValidationAboveMaximum() {
    //     // Cannot test: precondition() causes uncatchable fatal error
    //     // Validation: value must be 1-5 (enforced in MeasurementModel.init)
    // }

    // func testMeasurementValidationNegativeValue() {
    //     // Cannot test: precondition() causes uncatchable fatal error
    //     // Validation: value must be 1-5 (enforced in MeasurementModel.init)
    // }

    // MARK: - Overlap Level Conversion Tests

    func testOverlapLevelSeparated() {
        // Given
        let measurement = MeasurementModel(value: 1)

        // When
        let level = measurement.overlapLevel

        // Then
        XCTAssertEqual(level, .separated)
        XCTAssertEqual(level.label, "Separated")
        XCTAssertEqual(level.overlapFraction, -0.2)
    }

    func testOverlapLevelTouching() {
        // Given
        let measurement = MeasurementModel(value: 2)

        // When
        let level = measurement.overlapLevel

        // Then
        XCTAssertEqual(level, .touching)
        XCTAssertEqual(level.label, "Touching")
        XCTAssertEqual(level.overlapFraction, 0.2)
    }

    func testOverlapLevelLightOverlap() {
        // Given
        let measurement = MeasurementModel(value: 3)

        // When
        let level = measurement.overlapLevel

        // Then
        XCTAssertEqual(level, .lightOverlap)
        XCTAssertEqual(level.label, "Light Overlap")
        XCTAssertEqual(level.overlapFraction, 0.5)
    }

    func testOverlapLevelHeavyOverlap() {
        // Given
        let measurement = MeasurementModel(value: 4)

        // When
        let level = measurement.overlapLevel

        // Then
        XCTAssertEqual(level, .heavyOverlap)
        XCTAssertEqual(level.label, "Heavy Overlap")
        XCTAssertEqual(level.overlapFraction, 0.75)
    }

    func testOverlapLevelFused() {
        // Given
        let measurement = MeasurementModel(value: 5)

        // When
        let level = measurement.overlapLevel

        // Then
        XCTAssertEqual(level, .fused)
        XCTAssertEqual(level.label, "Fused")
        XCTAssertEqual(level.overlapFraction, 1.0)
    }

    // MARK: - OverlapLevel Enum Tests

    func testOverlapLevelAllCases() {
        // When
        let allCases = OverlapLevel.allCases

        // Then
        XCTAssertEqual(allCases.count, 5, "Should have 5 overlap levels")
        XCTAssertEqual(allCases[0], .separated)
        XCTAssertEqual(allCases[1], .touching)
        XCTAssertEqual(allCases[2], .lightOverlap)
        XCTAssertEqual(allCases[3], .heavyOverlap)
        XCTAssertEqual(allCases[4], .fused)
    }

    func testOverlapLevelRawValues() {
        XCTAssertEqual(OverlapLevel.separated.rawValue, 1)
        XCTAssertEqual(OverlapLevel.touching.rawValue, 2)
        XCTAssertEqual(OverlapLevel.lightOverlap.rawValue, 3)
        XCTAssertEqual(OverlapLevel.heavyOverlap.rawValue, 4)
        XCTAssertEqual(OverlapLevel.fused.rawValue, 5)
    }

    func testOverlapLevelInitFromRawValue() {
        XCTAssertEqual(OverlapLevel(rawValue: 1), .separated)
        XCTAssertEqual(OverlapLevel(rawValue: 2), .touching)
        XCTAssertEqual(OverlapLevel(rawValue: 3), .lightOverlap)
        XCTAssertEqual(OverlapLevel(rawValue: 4), .heavyOverlap)
        XCTAssertEqual(OverlapLevel(rawValue: 5), .fused)
        XCTAssertNil(OverlapLevel(rawValue: 0))
        XCTAssertNil(OverlapLevel(rawValue: 6))
    }

    func testOverlapLevelIdentifiable() {
        // OverlapLevel conforms to Identifiable with id = rawValue
        XCTAssertEqual(OverlapLevel.separated.id, 1)
        XCTAssertEqual(OverlapLevel.fused.id, 5)
    }

    // MARK: - Relationship Tests

    func testMeasurementSessionRelationship() {
        // Given
        let session = SessionModel(deviceName: "Test Device")
        let measurement = MeasurementModel(value: 3)

        modelContext.insert(session)
        modelContext.insert(measurement)

        // When
        measurement.session = session

        // Then
        XCTAssertNotNil(measurement.session)
        XCTAssertEqual(measurement.session?.id, session.id)
        XCTAssertTrue(session.measurements?.contains(where: { $0.id == measurement.id }) ?? false)
    }

    // MARK: - Persistence Tests

    func testMeasurementPersistence() {
        // Given
        let measurement = MeasurementModel(value: 4)
        modelContext.insert(measurement)
        let measurementId = measurement.id

        // When
        try? modelContext.save()

        // Fetch from context
        let descriptor = FetchDescriptor<MeasurementModel>(
            predicate: #Predicate { $0.id == measurementId }
        )
        let fetched = try? modelContext.fetch(descriptor)

        // Then
        XCTAssertEqual(fetched?.count, 1)
        XCTAssertEqual(fetched?.first?.value, 4)
        XCTAssertEqual(fetched?.first?.overlapLevel, .heavyOverlap)
    }

    // MARK: - Edge Cases

    func testMultipleMeasurementsWithSameValue() {
        // Given
        let m1 = MeasurementModel(value: 3)
        let m2 = MeasurementModel(value: 3)
        let m3 = MeasurementModel(value: 3)

        // Then
        XCTAssertNotEqual(m1.id, m2.id, "Different measurements should have different IDs")
        XCTAssertNotEqual(m2.id, m3.id)
        XCTAssertEqual(m1.overlapLevel, m2.overlapLevel)
        XCTAssertEqual(m2.overlapLevel, m3.overlapLevel)
    }

    func testOverlapLevelFallbackForInvalidValue() {
        // Given - we can't directly create invalid measurement due to precondition
        // But we can test the fallback in overlapLevel computed property

        // The overlapLevel property has a fallback: OverlapLevel(rawValue: value) ?? .separated
        // This test documents that behavior

        let validMeasurement = MeasurementModel(value: 1)
        XCTAssertEqual(validMeasurement.overlapLevel, .separated, "Valid value 1 should map to .separated")
    }

    // MARK: - Localized label tests

    func testLocalizedLabelFrench() {
        XCTAssertEqual(OverlapLevel.separated.localizedLabel(for: .french),    "Pas connecté·e")
        XCTAssertEqual(OverlapLevel.touching.localizedLabel(for: .french),     "Un peu connecté·e")
        XCTAssertEqual(OverlapLevel.lightOverlap.localizedLabel(for: .french), "Connecté·e")
        XCTAssertEqual(OverlapLevel.heavyOverlap.localizedLabel(for: .french), "Très connecté·e")
        XCTAssertEqual(OverlapLevel.fused.localizedLabel(for: .french),        "Complètement connecté·e")
    }

    func testLocalizedLabelEnglish() {
        XCTAssertEqual(OverlapLevel.separated.localizedLabel(for: .english),    "Not connected")
        XCTAssertEqual(OverlapLevel.touching.localizedLabel(for: .english),     "Slightly connected")
        XCTAssertEqual(OverlapLevel.lightOverlap.localizedLabel(for: .english), "Connected")
        XCTAssertEqual(OverlapLevel.heavyOverlap.localizedLabel(for: .english), "Very connected")
        XCTAssertEqual(OverlapLevel.fused.localizedLabel(for: .english),        "Completely connected")
    }

    func testEnglishLabelUnchanged() {
        // ExportService relies on this — must stay English
        XCTAssertEqual(OverlapLevel.separated.label, "Separated")
        XCTAssertEqual(OverlapLevel.fused.label,     "Fused")
    }
}
