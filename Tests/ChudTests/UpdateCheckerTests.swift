import XCTest
@testable import Chud

final class UpdateCheckerTests: XCTestCase {
    func testOnlyNewerVersionsAreOffered() {
        XCTAssertEqual(UpdateChecker.newerVersion(tag: "v0.3.0", than: "0.2.0"), "0.3.0")
        XCTAssertEqual(UpdateChecker.newerVersion(tag: "v0.10.0", than: "0.9.0"), "0.10.0")
        XCTAssertNil(UpdateChecker.newerVersion(tag: "v0.2.0", than: "0.2.0"))
        XCTAssertNil(UpdateChecker.newerVersion(tag: "v0.2.0", than: "0.3.0"))
    }
}
