import SwiftUI

/// One line of a ranking under the medal podium.
struct RankEntry: Equatable {
    var place: Int
    var name: String
    var value: String
    var isYou = false
}

/// The ranking under the podium. With `limit`, only that many rows are shown so the page fits
/// the screen; if the viewer falls below the cut, their row replaces the last one.
struct RankBoard: View {
    let entries: [RankEntry]
    var limit: Int?
    let theme: StoryTheme
    let compact: Bool

    static func visible(_ entries: [RankEntry], limit: Int?) -> [RankEntry] {
        guard let limit, limit > 0, entries.count > limit else { return entries }
        var rows = Array(entries.prefix(limit))
        if let you = entries.dropFirst(limit).first(where: \.isYou) {
            rows[limit - 1] = you
        }
        return rows
    }

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Self.visible(entries, limit: limit), id: \.place) { entry in
                row(entry)
            }
        }
    }

    private func row(_ entry: RankEntry) -> some View {
        HStack(spacing: 8) {
            // The place must never truncate to "…" at large text sizes, so it takes the width it needs.
            Text(verbatim: "#\(entry.place)")
                .font(.ui(14, .bold))
                .monospacedDigit()
                .fixedSize()
                .frame(minWidth: 28, alignment: .leading)
            Text(verbatim: entry.name)
                .font(.ui(15, .bold))
                .lineLimit(1)
            if entry.isYou {
                Text(verbatim: L10n.tr("cast.you"))
                    .font(.ui(11, .bold))
                    .foregroundStyle(theme.foreground)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(theme.background, in: Capsule())
                    .fixedSize()
            }
            Spacer(minLength: 8)
            Text(verbatim: entry.value)
                .font(.ui(15, .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: compact ? 32 : 36)
        // The viewer's own row is inverted so it reads first in a long list.
        .foregroundStyle(entry.isYou ? theme.background : theme.foreground)
        .background(
            entry.isYou ? theme.foreground : theme.foreground.opacity(0.1),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }
}

/// The left-on-read award as a ranking: slowest first, so the podium crowns the award winner.
enum ReplyRace {
    /// Empty when fewer than two people reply often enough to compare.
    static func slowestFirst(_ report: ChatReport) -> [ChatReport.Participant] {
        let fastest = PremiumFacts.fastest(report)
        guard fastest.count >= 2 else { return [] }
        var ranked = Array(fastest.reversed())
        // The award and the podium must name the same person even if their pools differ.
        if let winner = report.slowReplier?.name,
           let index = ranked.firstIndex(where: { $0.name == winner }), index > 0 {
            ranked.insert(ranked.remove(at: index), at: 0)
        }
        return Array(ranked.prefix(ReportBoard.listLimit))
    }

    /// The quickest replier, shown as the counterpoint under the ranking.
    static func quickest(_ report: ChatReport) -> ChatReport.Participant? {
        let fastest = PremiumFacts.fastest(report)
        guard fastest.count >= 2 else { return nil }
        return fastest.first
    }
}
