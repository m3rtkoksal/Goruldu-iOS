import Foundation
import Observation

/// Whether the person allowed the summary to be sent to the AI provider.
/// Nothing is sent to the API until this is granted.
@Observable
final class AIConsentStore {
    static let shared = AIConsentStore()

    enum Choice: String, Sendable {
        case undecided
        case granted
        case declined
    }

    static let key = "goruldu.aiConsent"

    private let defaults: UserDefaults

    var choice: Choice {
        didSet { defaults.set(choice.rawValue, forKey: Self.key) }
    }

    var isGranted: Bool { choice == .granted }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        choice = Choice(rawValue: defaults.string(forKey: Self.key) ?? "") ?? .undecided
    }
}
