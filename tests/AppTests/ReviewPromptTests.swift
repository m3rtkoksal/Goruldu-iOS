import XCTest
@testable import Goruldu

final class ReviewPromptTests: XCTestCase {
    private var suite = ""
    private var defaults = UserDefaults.standard

    override func setUpWithError() throws {
        suite = "review-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
    }

    private let freeCards: [StoryCard] = [.cover, .talker, .roast, .premiumGate]
    private let paidCards: [StoryCard] = [.cover, .talker, .roast, .role, .cliques]

    func testAsksOnLastContentCardNotOnPaywall() {
        let prompt = ReviewPrompt(defaults: defaults, version: "1.0.1")
        XCTAssertTrue(prompt.shouldAsk(index: 2, cards: freeCards, hadError: false))
        XCTAssertFalse(prompt.shouldAsk(index: 3, cards: freeCards, hadError: false))
        XCTAssertFalse(prompt.shouldAsk(index: 1, cards: freeCards, hadError: false))
        XCTAssertTrue(prompt.shouldAsk(index: 4, cards: paidCards, hadError: false))
    }

    func testNeverAfterAnError() {
        let prompt = ReviewPrompt(defaults: defaults, version: "1.0.1")
        XCTAssertFalse(prompt.shouldAsk(index: 2, cards: freeCards, hadError: true))
    }

    func testOncePerVersion() {
        ReviewPrompt(defaults: defaults, version: "1.0.1").markAsked()
        XCTAssertFalse(ReviewPrompt(defaults: defaults, version: "1.0.1").shouldAsk(index: 2, cards: freeCards, hadError: false))
        XCTAssertTrue(ReviewPrompt(defaults: defaults, version: "1.0.2").shouldAsk(index: 2, cards: freeCards, hadError: false))
    }
}
