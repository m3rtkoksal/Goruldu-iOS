import SwiftUI

struct TalkerCard: View {
    let report: ChatReport
    let number: String
    let theme: StoryTheme
    let compact: Bool
    var viewer: String = ""
    var rowLimit: Int?

    var body: some View {
        let rows = ReportBoard.talkers(report)
        VStack(alignment: .leading, spacing: 0) {
            StoryHeadline(text: L10n.tr("story.award", number, L10n.tr("award.talker")), compact: compact)
            MedalPodium(
                slots: rows.prefix(3).enumerated().map { index, person in
                    MedalPodium.Slot(place: index + 1, name: person.name, value: Format.percent(person.sharePercent))
                },
                compact: compact
            )
            .padding(.top, 12)
            RankBoard(
                entries: rows.enumerated().map { position, person in
                    RankEntry(
                        place: position + 1,
                        name: person.name,
                        value: Format.percent(person.sharePercent),
                        isYou: person.name == viewer
                    )
                },
                limit: rowLimit,
                theme: theme,
                compact: compact
            )
            .padding(.top, 14)
            Spacer(minLength: 8)
        }
        .foregroundStyle(theme.foreground)
    }
}
