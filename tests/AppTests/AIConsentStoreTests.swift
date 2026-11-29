import XCTest
@testable import Goruldu

final class AIConsentStoreTests: XCTestCase {
    private var suite = ""
    private var defaults = UserDefaults.standard

    override func setUpWithError() throws {
        suite = "consent-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    func testStartsUndecidedAndSendsNothing() {
        let store = AIConsentStore(defaults: defaults)
        XCTAssertEqual(store.choice, .undecided)
        XCTAssertFalse(store.isGranted)
    }

    func testChoiceSurvivesRelaunch() {
        AIConsentStore(defaults: defaults).choice = .granted
        XCTAssertTrue(AIConsentStore(defaults: defaults).isGranted)
        AIConsentStore(defaults: defaults).choice = .declined
        XCTAssertEqual(AIConsentStore(defaults: defaults).choice, .declined)
    }

    func testUnknownStoredValueCountsAsUndecided() {
        defaults.set("maybe", forKey: AIConsentStore.key)
        XCTAssertEqual(AIConsentStore(defaults: defaults).choice, .undecided)
    }
}
