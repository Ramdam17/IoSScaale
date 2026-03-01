import XCTest
@testable import IoSScaale

final class LanguageServiceTests: XCTestCase {

    override func setUp() {
        super.setUp()
        UserDefaults.standard.removeObject(forKey: "app_language")
    }

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: "app_language")
        super.tearDown()
    }

    func testDefaultLanguageIsFrench() {
        let service = LanguageService()
        XCTAssertEqual(service.current, .french)
    }

    func testSetLanguagePersists() {
        let service = LanguageService()
        service.set(.english)
        let service2 = LanguageService()
        XCTAssertEqual(service2.current, .english)
    }

    func testSetLanguageToFrench() {
        let service = LanguageService()
        service.set(.english)
        service.set(.french)
        XCTAssertEqual(service.current, .french)
    }

    func testAllLanguageCases() {
        XCTAssertEqual(AppLanguage.allCases.count, 2)
        XCTAssertTrue(AppLanguage.allCases.contains(.french))
        XCTAssertTrue(AppLanguage.allCases.contains(.english))
    }
}
