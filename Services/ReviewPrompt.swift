import Foundation

/// Decides when to ask for an App Store rating: once per app version, only after the person
/// reached the last real card of a report, never on the paywall card or after an error.
struct ReviewPrompt {
    static let key = "goruldu.reviewPromptVersion"

    private let defaults: UserDefaults
    private let version: String

    init(defaults: UserDefaults = .standard, version: String = ReviewPrompt.currentVersion) {
        self.defaults = defaults
        self.version = version
    }

    static var currentVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }

    /// The last card the person can read; the paywall card does not count.
    static func lastContentIndex(in cards: [StoryCard]) -> Int? {
        cards.lastIndex { $0 != .premiumGate }
    }

    func shouldAsk(index: Int, cards: [StoryCard], hadError: Bool) -> Bool {
        guard !hadError, defaults.string(forKey: Self.key) != version else { return false }
        return index == Self.lastContentIndex(in: cards)
    }

    func markAsked() {
        defaults.set(version, forKey: Self.key)
    }
}
