//
//  SessionModelTests.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-16.
//

import XCTest
import SwiftData
@testable import IoSScaale

final class SessionModelTests: XCTestCase {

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

    func testSessionInitialization() {
        // Given
        let deviceName = "Test Device"
        let customId = "Custom123"

        // When
        let session = SessionModel(deviceName: deviceName, deviceCustomId: customId)

        // Then
        XCTAssertNotNil(session.id)
        XCTAssertEqual(session.deviceName, deviceName)
        XCTAssertEqual(session.deviceCustomId, customId)
        XCTAssertNotNil(session.createdAt)
        XCTAssertEqual(session.measurements?.count, 0)
    }

    func testSessionInitializationWithDefaults() {
        // When
        let session = SessionModel(deviceName: "Device")

        // Then
        XCTAssertEqual(session.deviceCustomId, "")
        XCTAssertNotNil(session.id)
        XCTAssertNotNil(session.createdAt)
    }

    // MARK: - Validation Tests

    // Note: Precondition tests are commented out because Swift's precondition()
    // causes a fatal crash that cannot be caught with XCTAssertThrowsError.
    // These validations are enforced at runtime via preconditions in SessionModel.init()

    // func testSessionValidationEmptyDeviceName() {
    //     // Cannot test: precondition() causes uncatchable fatal error
    //     // Validation: deviceName cannot be empty (enforced in SessionModel.init)
    // }

    // func testSessionValidationCustomIdTooLong() {
    //     // Cannot test: precondition() causes uncatchable fatal error
    //     // Validation: customId max 50 chars (enforced in SessionModel.init)
    // }

    func testSessionValidationCustomIdExactly50Chars() {
        // Given
        let customId = String(repeating: "a", count: 50)

        // When
        let session = SessionModel(deviceName: "Device", deviceCustomId: customId)

        // Then
        XCTAssertEqual(session.deviceCustomId, customId, "Custom ID of exactly 50 chars should be valid")
    }

    // MARK: - Display Device Name Tests

    func testDisplayDeviceNameWithCustomId() {
        // Given
        let session = SessionModel(deviceName: "iPhone 15 Pro", deviceCustomId: "MyPhone")

        // When
        let displayName = session.displayDeviceName

        // Then
        XCTAssertEqual(displayName, "MyPhone", "Should return custom ID when set")
    }

    func testDisplayDeviceNameWithoutCustomId() {
        // Given
        let session = SessionModel(deviceName: "iPhone 15 Pro", deviceCustomId: "")

        // When
        let displayName = session.displayDeviceName

        // Then
        XCTAssertEqual(displayName, "iPhone 15 Pro", "Should return device name when custom ID is empty")
    }

    func testDisplayDeviceNameWithWhitespaceCustomId() {
        // Given
        let session = SessionModel(deviceName: "iPhone 15 Pro", deviceCustomId: "   ")

        // When
        let displayName = session.displayDeviceName

        // Then
        // Note: Current implementation treats whitespace as non-empty
        XCTAssertEqual(displayName, "   ", "Whitespace custom ID is considered non-empty")
    }

    // MARK: - Measurement Count Tests

    func testMeasurementCountEmpty() {
        // Given
        let session = SessionModel(deviceName: "Device")
        modelContext.insert(session)

        // When
        let count = session.measurementCount

        // Then
        XCTAssertEqual(count, 0, "New session should have 0 measurements")
    }

    func testMeasurementCountWithMeasurements() {
        // Given
        let session = SessionModel(deviceName: "Device")
        modelContext.insert(session)

        let m1 = MeasurementModel(value: 1)
        let m2 = MeasurementModel(value: 2)
        let m3 = MeasurementModel(value: 3)

        m1.session = session
        m2.session = session
        m3.session = session

        modelContext.insert(m1)
        modelContext.insert(m2)
        modelContext.insert(m3)

        // When
        let count = session.measurementCount

        // Then
        XCTAssertEqual(count, 3, "Session should have 3 measurements")
    }

    // MARK: - Sorted Measurements Tests

    func testSortedMeasurementsOrdering() {
        // Given
        let session = SessionModel(deviceName: "Device")
        modelContext.insert(session)

        let now = Date()
        let m1 = MeasurementModel(value: 1, createdAt: now.addingTimeInterval(10))
        let m2 = MeasurementModel(value: 2, createdAt: now.addingTimeInterval(5))
        let m3 = MeasurementModel(value: 3, createdAt: now.addingTimeInterval(15))

        m1.session = session
        m2.session = session
        m3.session = session

        modelContext.insert(m1)
        modelContext.insert(m2)
        modelContext.insert(m3)

        // When
        let sorted = session.sortedMeasurements

        // Then
        XCTAssertEqual(sorted.count, 3)
        XCTAssertEqual(sorted[0].value, 2, "First should be m2 (earliest)")
        XCTAssertEqual(sorted[1].value, 1, "Second should be m1")
        XCTAssertEqual(sorted[2].value, 3, "Third should be m3 (latest)")
    }

    func testSortedMeasurementsEmpty() {
        // Given
        let session = SessionModel(deviceName: "Device")

        // When
        let sorted = session.sortedMeasurements

        // Then
        XCTAssertEqual(sorted.count, 0, "Empty session should have empty sorted array")
    }

    func testSortedMeasurementsSingleItem() {
        // Given
        let session = SessionModel(deviceName: "Device")
        modelContext.insert(session)

        let m1 = MeasurementModel(value: 5)
        m1.session = session
        modelContext.insert(m1)

        // When
        let sorted = session.sortedMeasurements

        // Then
        XCTAssertEqual(sorted.count, 1)
        XCTAssertEqual(sorted[0].value, 5)
    }

    // MARK: - Cascade Delete Tests

    func testCascadeDeleteMeasurements() {
        // Given
        let session = SessionModel(deviceName: "Device")
        modelContext.insert(session)

        let m1 = MeasurementModel(value: 1)
        let m2 = MeasurementModel(value: 2)
        m1.session = session
        m2.session = session
        modelContext.insert(m1)
        modelContext.insert(m2)

        try? modelContext.save()

        // When
        modelContext.delete(session)
        try? modelContext.save()

        // Then
        let descriptor = FetchDescriptor<MeasurementModel>()
        let remainingMeasurements = try? modelContext.fetch(descriptor)
        XCTAssertEqual(remainingMeasurements?.count, 0, "Measurements should be cascade deleted with session")
    }

    // MARK: - Persistence Tests

    func testSessionPersistence() {
        // Given
        let session = SessionModel(deviceName: "Test Device", deviceCustomId: "Custom")
        modelContext.insert(session)
        let sessionId = session.id

        // When
        try? modelContext.save()

        // Fetch from context
        let descriptor = FetchDescriptor<SessionModel>(
            predicate: #Predicate { $0.id == sessionId }
        )
        let fetched = try? modelContext.fetch(descriptor)

        // Then
        XCTAssertEqual(fetched?.count, 1)
        XCTAssertEqual(fetched?.first?.deviceName, "Test Device")
        XCTAssertEqual(fetched?.first?.deviceCustomId, "Custom")
    }

    // MARK: - Participant Code Tests

    func testParticipantCodeDefaultsToEmpty() {
        let session = SessionModel(deviceName: "iPad", participantCode: "")
        XCTAssertEqual(session.participantCode, "")
    }

    func testParticipantCodeStored() {
        let session = SessionModel(deviceName: "iPad", participantCode: "P042")
        XCTAssertEqual(session.participantCode, "P042")
    }
}
