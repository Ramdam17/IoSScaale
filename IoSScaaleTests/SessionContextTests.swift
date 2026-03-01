import XCTest
@testable import IoSScaale

final class SessionContextTests: XCTestCase {

    func testDefaultIsGuest() {
        let ctx = SessionContext()
        XCTAssertTrue(ctx.isGuest)
        XCTAssertEqual(ctx.participantCode, "")
    }

    func testSetParticipantCode() {
        let ctx = SessionContext()
        ctx.setParticipant(code: "P001")
        XCTAssertFalse(ctx.isGuest)
        XCTAssertEqual(ctx.participantCode, "P001")
    }

    func testSetGuest() {
        let ctx = SessionContext()
        ctx.setParticipant(code: "P001")
        ctx.setGuest()
        XCTAssertTrue(ctx.isGuest)
        XCTAssertEqual(ctx.participantCode, "")
    }

    func testDisplayCode() {
        let ctx = SessionContext()
        XCTAssertEqual(ctx.displayCode, "Guest")
        ctx.setParticipant(code: "ABC")
        XCTAssertEqual(ctx.displayCode, "ABC")
    }
}
