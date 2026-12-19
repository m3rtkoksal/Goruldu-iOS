import Foundation

/// The synthetic chat bundled with the app. English users get the same chat translated, with the
/// same senders, timestamps and message shapes, so every number on the cards stays the same.
enum SampleChat {
    struct Cast {
        let talker: String
        let slowReplier: String
        let nightOwl: String
    }

    static func resource(for language: String) -> String {
        language == "tr" ? "lise-tayfa" : "sample-en"
    }

    static func title(for language: String) -> String {
        language == "tr" ? "Lise Tayfa" : "High School Crew"
    }

    /// Names shown on the welcome screen's fan cards, next to the sample's own numbers
    /// (1,329 messages, 11h 20m average reply, 02:00 peak).
    static func cast(for language: String) -> Cast {
        language == "tr"
            ? Cast(talker: "Burak", slowReplier: "Deniz", nightOwl: "Can")
            : Cast(talker: "Jake", slowReplier: "Sam", nightOwl: "Leo")
    }
}
