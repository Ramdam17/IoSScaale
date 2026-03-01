//
//  PINServiceTests.swift
//  IoSScaale
//
//  Created by Remy Ramadour on 2026-02-16.
//

import XCTest
@testable import IoSScaale

final class PINServiceTests: XCTestCase {

    var pinService: PINService!
    var testDefaults: UserDefaults!

    override func setUp() {
        super.setUp()

        // Use a separate UserDefaults suite for testing
        testDefaults = UserDefaults(suiteName: "test.iosscaale.pinsuite")!
        testDefaults.removePersistentDomain(forName: "test.iosscaale.pinsuite")

        // Override StorageService defaults for testing
        UserDefaults.standard.set(nil, forKey: "sessionPIN")

        pinService = PINService()
    }

    override func tearDown() {
        // Clean up
        UserDefaults.standard.set(nil, forKey: "sessionPIN")
        testDefaults.removePersistentDomain(forName: "test.iosscaale.pinsuite")
        pinService = nil
        testDefaults = nil

        super.tearDown()
    }

    // MARK: - PIN Creation Tests

    func testSetValidPIN() {
        // Given
        let validPIN = "1234"

        // When
        pinService.setPIN(validPIN)

        // Then
        XCTAssertTrue(pinService.hasPIN, "PIN should be set")
        XCTAssertEqual(pinService.currentPIN, validPIN, "Stored PIN should match input")
    }

    func testSetInvalidPINTooShort() {
        // Given
        let shortPIN = "123"

        // When
        pinService.setPIN(shortPIN)

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN should not be set with invalid length")
    }

    func testSetInvalidPINTooLong() {
        // Given
        let longPIN = "12345"

        // When
        pinService.setPIN(longPIN)

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN should not be set with invalid length")
    }

    func testSetInvalidPINWithLetters() {
        // Given
        let alphaNumericPIN = "12AB"

        // When
        pinService.setPIN(alphaNumericPIN)

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN should not be set with non-numeric characters")
    }

    func testSetInvalidPINWithSpecialCharacters() {
        // Given
        let specialCharPIN = "12#$"

        // When
        pinService.setPIN(specialCharPIN)

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN should not be set with special characters")
    }

    func testSetPINWithAllZeros() {
        // Given
        let zerosPIN = "0000"

        // When
        pinService.setPIN(zerosPIN)

        // Then
        XCTAssertTrue(pinService.hasPIN, "PIN with all zeros should be valid")
        XCTAssertEqual(pinService.currentPIN, zerosPIN)
    }

    func testSetPINWithRepeatingDigits() {
        // Given
        let repeatingPIN = "9999"

        // When
        pinService.setPIN(repeatingPIN)

        // Then
        XCTAssertTrue(pinService.hasPIN, "PIN with repeating digits should be valid")
        XCTAssertEqual(pinService.currentPIN, repeatingPIN)
    }

    // MARK: - PIN Validation Tests

    func testValidatePINCorrect() {
        // Given
        pinService.setPIN("5678")

        // When
        let isValid = pinService.validatePIN("5678")

        // Then
        XCTAssertTrue(isValid, "Correct PIN should validate successfully")
    }

    func testValidatePINIncorrect() {
        // Given
        pinService.setPIN("5678")

        // When
        let isValid = pinService.validatePIN("1234")

        // Then
        XCTAssertFalse(isValid, "Incorrect PIN should fail validation")
    }

    func testValidatePINEmpty() {
        // Given
        pinService.setPIN("5678")

        // When
        let isValid = pinService.validatePIN("")

        // Then
        XCTAssertFalse(isValid, "Empty PIN should fail validation")
    }

    func testValidatePINWhenNoPINSet() {
        // Given - no PIN set

        // When
        let isValid = pinService.validatePIN("1234")

        // Then
        XCTAssertFalse(isValid, "Validation should fail when no PIN is set")
    }

    // MARK: - PIN State Tests

    func testHasPINWhenNoPINSet() {
        // Given - fresh service

        // Then
        XCTAssertFalse(pinService.hasPIN, "hasPIN should be false when no PIN is set")
    }

    func testHasPINAfterSettingPIN() {
        // Given
        pinService.setPIN("4321")

        // Then
        XCTAssertTrue(pinService.hasPIN, "hasPIN should be true after setting PIN")
    }

    func testCurrentPINWhenNoPINSet() {
        // Given - no PIN set

        // Then
        XCTAssertEqual(pinService.currentPIN, "", "currentPIN should return empty string when no PIN is set")
    }

    func testCurrentPINAfterSettingPIN() {
        // Given
        let testPIN = "7890"
        pinService.setPIN(testPIN)

        // Then
        XCTAssertEqual(pinService.currentPIN, testPIN, "currentPIN should return the set PIN")
    }

    // MARK: - PIN Clearing Tests

    func testClearPIN() {
        // Given
        pinService.setPIN("1111")
        XCTAssertTrue(pinService.hasPIN, "PIN should be set initially")

        // When
        pinService.clearPIN()

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN should be cleared")
        XCTAssertEqual(pinService.currentPIN, "", "currentPIN should be empty after clearing")
    }

    func testClearPINWhenNoPINSet() {
        // Given - no PIN set

        // When
        pinService.clearPIN()

        // Then
        XCTAssertFalse(pinService.hasPIN, "hasPIN should remain false")
    }

    // MARK: - PIN Update Tests

    func testUpdateExistingPIN() {
        // Given
        pinService.setPIN("1234")
        XCTAssertEqual(pinService.currentPIN, "1234")

        // When
        pinService.setPIN("5678")

        // Then
        XCTAssertEqual(pinService.currentPIN, "5678", "PIN should be updated to new value")
        XCTAssertTrue(pinService.validatePIN("5678"), "New PIN should validate")
        XCTAssertFalse(pinService.validatePIN("1234"), "Old PIN should no longer validate")
    }

    // MARK: - Edge Cases

    func testConsecutiveDigits() {
        // Given
        let consecutivePIN = "1234"

        // When
        pinService.setPIN(consecutivePIN)

        // Then
        XCTAssertTrue(pinService.hasPIN, "Consecutive digits should be valid")
        XCTAssertEqual(pinService.currentPIN, consecutivePIN)
    }

    func testWhitespaceInPIN() {
        // Given
        let whitespacePin = "12 4"

        // When
        pinService.setPIN(whitespacePin)

        // Then
        XCTAssertFalse(pinService.hasPIN, "PIN with whitespace should be invalid")
    }
}
