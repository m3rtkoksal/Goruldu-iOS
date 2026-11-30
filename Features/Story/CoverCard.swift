import SwiftUI

struct CoverCard: View {
    let report: ChatReport
    let theme: StoryTheme
    let compact: Bool
    /// The page's room, as the story passes it to ranking cards: fewer award chips when tight.
    var rowLimit: Int?

    private struct Teaser: Identifiable {
        var title: String
        var name: String
        var background: Color
        var id: String { title }
    }

    /// The winners of the first three awards: a trailer for the pages that follow.
    private var teasers: [Teaser] {
        var all = [Teaser(title: L10n.tr("award.talker"), name: report.talker.name, background: Palette.lime)]
        if let slow = report.slowReplier {
            all.append(Teaser(title: L10n.tr("award.slowReplier"), name: slow.name, background: Palette.pink))
        }
        if let owl = report.nightOwl {
            all.append(Teaser(title: L10n.tr("award.nightOwl"), name: owl.name, background: Palette.paper))
        }
        let room = rowLimit.map { max(0, $0 - 3) } ?? all.count
        return Array(all.prefix(room))
    }

    var body: some View {
        let shown = teasers
        VStack(alignment: .leading, spacing: 0) {
            Sticker(text: L10n.tr("story.yearReport", report.year), background: theme.accent, foreground: theme.onAccent)
                .padding(.top, 6)
            CoverTitle(text: report.title, compact: compact)
                .padding(.top, 22)
            Rectangle().fill(theme.foreground).frame(height: 2)
                .padding(.top, 20)
            HStack(alignment: .top, spacing: 12) {
                stat(Format.number(report.totalMessages), L10n.tr("cover.stat.messages"))
                stat(Format.number(report.participantCount), L10n.tr("cover.stat.people"))
                stat(Format.number(report.activeDays), L10n.tr("cover.stat.days"))
            }
            .padding(.top, 12)
            if shown.isEmpty {
                Text(verbatim: L10n.tr("cover.lead"))
                    .font(.ui(17))
                    .lineSpacing(4)
                    .opacity(0.88)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 22)
                Spacer(minLength: 16)
            } else {
                Spacer(minLength: 16)
                Text(verbatim: L10n.tr("cover.teaser"))
                    .labelStyle(12, tracking: 0.07)
                    .opacity(0.84)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 10) {
                    ForEach(Array(shown.enumerated()), id: \.element.id) { position, teaser in
                        chip(teaser)
                            .rotationEffect(.degrees([-3, 3, -2][position % 3]))
                            .frame(maxWidth: .infinity, alignment: position == 1 ? .trailing : .leading)
                            .padding(.leading, position == 2 ? 24 : 0)
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 6)
            }
        }
        .foregroundStyle(theme.foreground)
    }

    private func chip(_ teaser: Teaser) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(verbatim: teaser.title)
                .labelStyle(12, tracking: 0.06)
                .lineLimit(1)
                .fixedSize()
            Text(verbatim: teaser.name)
                .displayStyle(24)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(teaser.background, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func stat(_ value: String, _ caption: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: value)
                .displayStyle(34)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(verbatim: caption)
                .labelStyle(12, tracking: 0.06)
                .opacity(0.78)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Long WhatsApp titles stay in the text face. The poster face is only for a short name.
struct CoverTitle: View {
    let text: String
    let compact: Bool

    private var isLong: Bool { text.count > 18 }

    var body: some View {
        Text(verbatim: text)
            .font(isLong ? .ui(compact ? 30 : 34, .bold) : .display(compact ? 84 : 100))
            .tracking(isLong ? -0.4 : (compact ? -3.4 : -4))
            .lineSpacing(isLong ? 3 : 0)
            .lineLimit(isLong ? 3 : 2)
            .minimumScaleFactor(isLong ? 0.8 : 0.5)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}
