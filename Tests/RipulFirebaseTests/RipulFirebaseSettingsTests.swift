import XCTest
@testable import RipulFirebaseCore
@testable import RipulFirebase

final class RipulFirebaseSettingsTests: XCTestCase {
    private let right = ["bundle": "com.example.library", "appId": "1:123456789012:ios:0a1b2c3d4e5f", "senderId": "123456789012",
                         "projectId": "library-1", "webKey": "A" + String(repeating: "x", count: 38)]

    func testTakesWhatFirebaseGives() {
        XCTAssertEqual(RipulFirebaseSettings(right)?.projectId, "library-1")
        XCTAssertEqual(RipulFirebaseSettings.wrong(right), [])
    }

    /// Firebase would end the app over the first two.
    func testNamesWhatCantBeRight() {
        func wrong(_ name: String, _ value: String?) -> [String] { var s = right; s[name] = value; return RipulFirebaseSettings.wrong(s) }
        XCTAssertEqual(wrong("appId", "1:123456789012:android:0a1b2c"), ["appId"])
        XCTAssertEqual(wrong("webKey", "made-up"), ["webKey"])
        XCTAssertEqual(wrong("senderId", nil), ["senderId"])
        XCTAssertEqual(wrong("projectId", "Library 1"), ["projectId"])
        XCTAssertNil(RipulFirebaseSettings([:]))
    }
}
