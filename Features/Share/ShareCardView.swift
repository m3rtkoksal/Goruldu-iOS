import CoreImage.CIFilterBuiltins
import SwiftUI

/// A share image in the same story colors as the screen, with the medal podium on ranking pages.
struct ShareCardView: View {
    static let width: CGFloat = 360
    static let size = CGSize(width: 360, height: 640)

    let content: ShareContent

    private var theme: StoryTheme { StoryTheme.theme(for: content.card) }

    static func canvasSize(for content: ShareContent) -> CGSize {
        size
    }

    /// Every image is a 9:16 story, so long lists are cut to what fits instead of stretching the
    /// card. The viewer's own row is kept, as on the story page.
    static func visibleRows(_ content: ShareContent) -> [ShareContent.Row] {
        let hasStrip = content.card == .slowReplier && !content.name.isEmpty
        let limit = hasStrip ? 4 : 5
        guard content.rows.count > limit else { return content.rows }
        var rows = Array(content.rows.prefix(limit))
        if let you = content.rows.dropFirst(limit).first(where: \.you) {
            rows[limit - 1] = you
        }
        return rows
    }

    static let lineLimit = 4

    static func visibleLines(_ content: ShareContent) -> [ShareContent.Line] {
        Array(content.lines.prefix(lineLimit))
    }

    /// How many lines did not fit, said under the list so the image does not look complete.
    static func hiddenLineCount(_ content: ShareContent) -> Int {
        max(0, content.lines.count - lineLimit)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: content.group)
                .font(.ui(14, .bold))
                .lineLimit(2)
                .minimumScaleFactor(0.75)
            board
            Spacer(minLength: 8)
            footer
        }
        .padding(20)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .clipped()
        .background(theme.background)
        .foregroundStyle(theme.foreground)
        .dynamicTypeSize(.large)
    }

    @ViewBuilder private var board: some View {
        switch content.card {
        case .cover:
            cover
        case .talker, .slowReplier, .nightOwl, .words:
            if let title = heading {
                Text(verbatim: title)
                    .displayStyle(34, tracking: -0.045)
                    .textCase(.uppercase)
                    .lineLimit(3)
                    .minimumScaleFactor(0.6)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if content.rows.count >= 2 {
                podium
            }
            if !content.rows.isEmpty {
                rankList(Self.visibleRows(content))
            }
            if content.card == .slowReplier, !content.name.isEmpty {
                lastPlace
            }
        case .ceremony, .roast, .cast, .moments, .archetypes, .cliques:
            if let title = heading {
                Text(verbatim: title).font(.ui(18, .bold))
            }
            if content.lines.isEmpty {
                statement
            } else {
                lineList
            }
        default:
            statement
        }
    }

    private var heading: String? {
        switch content.card {
        case .talker: return L10n.tr("award.talker")
        case .slowReplier: return L10n.tr("award.slowReplier")
        case .nightOwl: return L10n.tr("award.nightOwl")
        case .words: return L10n.tr("words.eyebrow")
        case .ceremony, .roast, .cast, .moments, .archetypes, .cliques, .role, .vibe:
            return content.label.isEmpty ? nil : content.label
        default:
            return nil
        }
    }

    /// The cover as the story shows it: the group, three numbers and the first award winners.
    private var cover: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(verbatim: content.name)
                .font(.display(content.name.count > 18 ? 34 : 56))
                .lineLimit(3)
                .minimumScaleFactor(0.6)
            Rectangle().fill(theme.foreground).frame(height: 2)
            HStack(alignment: .top, spacing: 10) {
                ForEach(Array(content.stats.enumerated()), id: \.offset) { _, stat in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: stat.value)
                            .displayStyle(28, tracking: -0.04)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        Text(verbatim: stat.caption)
                            .labelStyle(11, tracking: 0.06)
                            .opacity(0.78)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if !content.lines.isEmpty {
                Text(verbatim: L10n.tr("cover.teaser"))
                    .labelStyle(12, tracking: 0.07)
                    .opacity(0.84)
                    .padding(.top, 6)
                VStack(spacing: 8) {
                    ForEach(Self.visibleLines(content)) { teaser in
                        coverChip(teaser)
                            .rotationEffect(.degrees([-3, 3, -2][teaser.id % 3]))
                            .frame(maxWidth: .infinity, alignment: teaser.id == 1 ? .trailing : .leading)
                            .padding(.leading, teaser.id == 2 ? 20 : 0)
                    }
                }
            }
        }
        .padding(.top, 8)
    }

    private func coverChip(_ teaser: ShareContent.Line) -> some View {
        let backgrounds = [Palette.lime, Palette.pink, Palette.paper]
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: teaser.title)
                .labelStyle(11, tracking: 0.06)
                .lineLimit(1)
                .fixedSize()
            Text(verbatim: teaser.text)
                .displayStyle(22)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(backgrounds[teaser.id % backgrounds.count], in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var podiumSlots: [MedalPodium.Slot] {
        content.rows.prefix(3).map { row in
            MedalPodium.Slot(place: row.place, name: row.name, value: row.value)
        }
    }

    @ViewBuilder private var podium: some View {
        if podiumSlots.count >= 2 {
            MedalPodium(slots: podiumSlots, compact: true, crowned: content.card == .slowReplier)
        }
    }

    private func rankList(_ rows: [ShareContent.Row]) -> some View {
        VStack(spacing: 6) {
            ForEach(rows) { row in
                HStack(spacing: 8) {
                    Text(verbatim: "#\(row.place)")
                        .font(.ui(13, .bold))
                        .frame(width: 26, alignment: .leading)
                    Text(verbatim: row.name)
                        .font(.ui(14, .bold))
                        .lineLimit(1)
                    if row.you {
                        Text(verbatim: L10n.tr("cast.you"))
                            .font(.ui(11, .bold))
                            .foregroundStyle(theme.onAccent)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(theme.accent, in: Capsule())
                    }
                    Spacer(minLength: 6)
                    Text(verbatim: row.value)
                        .font(.ui(14, .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .padding(.horizontal, 10)
                .frame(height: 32)
                .background(theme.foreground.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private var lastPlace: some View {
        HStack(spacing: 8) {
            Text(verbatim: content.note)
                .font(.ui(13, .bold))
            Spacer(minLength: 6)
            Text(verbatim: content.name)
                .font(.ui(14, .bold))
                .lineLimit(1)
            Text(verbatim: content.stat)
                .font(.ui(14, .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(theme.onAccent)
        .padding(.horizontal, 12)
        .frame(height: 40)
        .background(theme.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var lineList: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Self.visibleLines(content)) { line in
                VStack(alignment: .leading, spacing: 3) {
                    if !line.title.isEmpty {
                        Text(verbatim: line.title)
                            .font(.ui(14, .bold))
                            .lineLimit(1)
                    }
                    if !line.text.isEmpty {
                        Text(verbatim: line.text)
                            .font(.ui(15, .bold))
                            .lineLimit(3)
                    }
                    if !line.note.isEmpty {
                        Text(verbatim: line.note)
                            .font(.ui(13))
                            .opacity(0.8)
                            .lineLimit(2)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.foreground.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            if Self.hiddenLineCount(content) > 0 {
                Text(verbatim: L10n.tr("share.more", Format.number(Self.hiddenLineCount(content))))
                    .font(.ui(13, .bold))
                    .opacity(0.8)
            }
        }
    }

    private var statement: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !content.label.isEmpty, heading == nil {
                Text(verbatim: content.label).font(.ui(13, .bold))
            }
            if !content.name.isEmpty {
                Text(verbatim: content.name)
                    .displayStyle(content.name.count > 22 ? 32 : 44, tracking: -0.04)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !content.stat.isEmpty {
                Text(verbatim: content.stat)
                    .displayStyle(28, tracking: -0.03)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
            if !content.note.isEmpty {
                Text(verbatim: content.note)
                    .font(.ui(16, .medium))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Asks whoever sees the card to try their own group, with a code the phone camera opens.
    private var footer: some View {
        HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: L10n.tr("share.cta.title"))
                    .font(.ui(18, .bold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                Text(verbatim: L10n.tr("share.cta.hint"))
                    .font(.ui(12.5, .bold))
                    .opacity(0.8)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                HStack(spacing: 6) {
                    TicksIcon(size: 16)
                    Text(verbatim: L10n.tr("share.mark"))
                        .font(.ui(12, .bold))
                        .lineLimit(1)
                }
                .padding(.top, 4)
            }
            Spacer(minLength: 0)
            // Without a code the text above still says where to find the app.
            if let code = Self.storeCode {
                Image(decorative: code, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 64, height: 64)
                    .padding(5)
                    .background(.white, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    static let storeCode: CGImage? = {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(StoreLink.url.absoluteString.utf8)
        filter.correctionLevel = "M"
        guard let image = filter.outputImage else { return nil }
        return CIContext().createCGImage(image, from: image.extent)
    }()
}
