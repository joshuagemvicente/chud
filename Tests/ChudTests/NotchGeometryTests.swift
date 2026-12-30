import XCTest
@testable import Chud

final class NotchGeometryTests: XCTestCase {
    func testWindowStaysOnWholePointsAndCentredOnTheNotch() {
        // MacBook Air M2: a 179-point notch centred at x = 735.
        let notch = NotchGeometry(cutout: NSSize(width: 179, height: 32), topCenter: NSPoint(x: 735, y: 956))
        let frame = notch.windowFrame(fitting: notch.cutout)
        XCTAssertEqual(frame, NSRect(x: 645, y: 924, width: 180, height: 32))
        XCTAssertEqual(frame.midX, 735)
    }
}
