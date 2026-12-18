import XCTest
@testable import Goruldu

final class StoryTests: XCTestCase {
    func testFullReportShowsEveryCard() throws {
        let report = try Fixture.report("lise-tayfa")
        XCTAssertEqual(
            StoryCard.cards(for: report),
            [.cover, .talker, .slowReplier, .nightOwl, .words, .ceremony, .roast, .premiumGate]
        )
        XCTAssertTrue(StoryCard.cards(for: report, premium: true).contains(.role))
        XCTAssertEqual(StoryCard.cards(for: report, premium: true).last, .cliques)
    }

    func testCardsWithoutDataAreLeftOut() throws {
        var report = try Fixture.report("lise-tayfa")
        report.slowReplier = nil
        report.nightOwl = nil
        report.topWords = []
        report.awards = []
        XCTAssertEqual(StoryCard.cards(for: report), [.cover, .talker, .roast, .premiumGate])
    }

    func testAwardNumbersFollowShownCards() {
        let all = StoryCard.allCases
        XCTAssertEqual(StoryCard.awardNumber(of: .talker, in: all), "01")
        XCTAssertEqual(StoryCard.awardNumber(of: .nightOwl, in: all), "03")
        XCTAssertEqual(StoryCard.awardNumber(of: .nightOwl, in: [.cover, .talker, .nightOwl, .roast]), "02")
    }

    func testShareCardHidesNames() throws {
        let report = try Fixture.report("lise-tayfa")
        let open = ShareContent.make(card: .talker, report: report, roasts: [], hideNames: false)
        let hidden = ShareContent.make(card: .talker, report: report, roasts: [], hideNames: true)
        XCTAssertEqual(open.name, "Burak")
        XCTAssertEqual(hidden.name, "B.")
        XCTAssertEqual(open.rows.first?.name, "Burak")
        XCTAssertEqual(hidden.rows.first?.name, "B.")

        let roasts = [Roast(name: "Burak", line: "Burak yazar, Deniz okumaz.")]
        let roast = ShareContent.make(card: .roast, report: report, roasts: roasts, hideNames: true)
        XCTAssertEqual(roast.name, "B.")
        XCTAssertEqual(roast.note, "B. yazar, D. okumaz.")
    }

    func testShareOpensOnTheCardItCameFrom() throws {
        let report = try Fixture.report("lise-tayfa")
        let cards = StoryCard.cards(for: report)
        let roasts = [Roast(name: "Burak", line: "Bir satır.")]
        let deck = ShareContent.deck(report: report, roasts: roasts, hideNames: false)
        XCTAssertEqual(deck.map(\.card), cards.filter { $0 != .premiumGate && $0 != .fastest })
        XCTAssertEqual(ShareContent.startIndex(of: .slowReplier, in: deck), deck.firstIndex { $0.card == .slowReplier })
        XCTAssertEqual(ShareContent.startIndex(of: .premiumGate, in: deck), 0)
        let withoutRoast = ShareContent.deck(report: report, roasts: [], hideNames: false)
        XCTAssertFalse(withoutRoast.contains { $0.card == .roast })
        XCTAssertEqual(ShareContent.startIndex(of: .roast, in: withoutRoast), 0)
    }

    func testShareImagesUseTheSameListsAsTheScreen() throws {
        let report = try Fixture.report("lise-tayfa")
        let roasts = [
            Roast(name: "Burak", line: "Bir satır."),
            Roast(name: "Deniz", line: "İkinci satır."),
        ]
        let deck = ShareContent.deck(report: report, roasts: roasts, hideNames: false, viewerName: "Zeynep")
        let cover = try XCTUnwrap(deck.first { $0.card == .cover })
        XCTAssertEqual(cover.stats.map(\.value), [
            Format.number(report.totalMessages),
            Format.number(report.participantCount),
            Format.number(report.activeDays),
        ])
        XCTAssertTrue(cover.rows.isEmpty)
        let talkers = try XCTUnwrap(deck.first { $0.card == .talker })
        XCTAssertEqual(talkers.rows.map(\.name), ReportBoard.talkers(report).map(\.name))
        XCTAssertEqual(talkers.rows.map(\.value), ReportBoard.talkers(report).map { Format.percent($0.sharePercent) })
        XCTAssertEqual(talkers.rows.count, 8)
        XCTAssertTrue(talkers.rows.contains { $0.name == "Zeynep" && $0.you })

        let speed = try XCTUnwrap(deck.first { $0.card == .slowReplier })
        let slowest = ReplyRace.slowestFirst(report)
        XCTAssertEqual(speed.label, L10n.tr("award.slowReplier"))
        XCTAssertEqual(speed.rows.map(\.name), slowest.map(\.name))
        XCTAssertEqual(speed.rows.map(\.value), slowest.map { Format.duration(minutes: $0.avgReplyMinutes ?? 0) })
        XCTAssertEqual(speed.rows.first?.name, report.slowReplier?.name)
        XCTAssertEqual(speed.name, ReplyRace.quickest(report)?.name)

        let night = try XCTUnwrap(deck.first { $0.card == .nightOwl })
        XCTAssertEqual(night.rows.map(\.name), ReportBoard.night(report).map(\.name))
        XCTAssertEqual(night.rows.map(\.value), ReportBoard.night(report).map { Format.percent($0.nightPercent) })

        let words = try XCTUnwrap(deck.first { $0.card == .words })
        XCTAssertEqual(words.name, report.topWords[0].word)
        XCTAssertEqual(words.stat, Format.number(report.topWords[0].count))
        XCTAssertEqual(words.rows.map(\.name), report.topWords.prefix(8).map(\.word))
        XCTAssertEqual(words.rows.map(\.value), report.topWords.prefix(8).map { Format.number($0.count) })

        let awards = try XCTUnwrap(deck.first { $0.card == .ceremony })
        XCTAssertEqual(awards.lines.count, ReportBoard.awards(report, premium: false).count)
        XCTAssertEqual(deck.first { $0.card == .roast }?.lines.count, 1)

        let paid = ShareContent.deck(report: report, roasts: roasts, hideNames: false, premium: true, viewerName: "Burak")
        XCTAssertEqual(paid.first { $0.card == .ceremony }?.lines.count, report.awards.count)
        XCTAssertEqual(paid.first { $0.card == .roast }?.lines.count, 2)
        XCTAssertEqual(paid.first { $0.card == .cast }?.lines.map(\.title), report.participants.map(\.name))
        XCTAssertEqual(StoreLink.url.absoluteString, "https://apps.apple.com/app/id6839817495")
        XCTAssertTrue(cover.spoken.contains(StoreLink.url.absoluteString))
    }

    func testShareCoverNamesTheFirstAwardWinners() throws {
        let report = try Fixture.report("lise-tayfa")
        let open = ShareContent.make(card: .cover, report: report, roasts: [], hideNames: false)
        XCTAssertEqual(open.lines.first?.title, L10n.tr("award.talker"))
        XCTAssertEqual(open.lines.first?.text, report.talker.name)
        XCTAssertEqual(open.lines.count, 1 + (report.slowReplier == nil ? 0 : 1) + (report.nightOwl == nil ? 0 : 1))
        let hidden = ShareContent.make(card: .cover, report: report, roasts: [], hideNames: true)
        XCTAssertEqual(hidden.lines.first?.text, Format.masked(report.talker.name))
    }

    func testShareImagesStayStorySized() throws {
        let report = try Fixture.report("lise-tayfa")
        let deck = ShareContent.deck(report: report, roasts: [], hideNames: false, premium: true, viewerName: "Zeynep")
        for item in deck {
            XCTAssertEqual(ShareCardView.canvasSize(for: item), ShareCardView.size)
        }
        let talkers = try XCTUnwrap(deck.first { $0.card == .talker })
        let rows = ShareCardView.visibleRows(talkers)
        XCTAssertLessThanOrEqual(rows.count, 5)
        XCTAssertTrue(rows.contains { $0.name == "Zeynep" && $0.you })
        let speed = try XCTUnwrap(deck.first { $0.card == .slowReplier })
        XCTAssertLessThanOrEqual(ShareCardView.visibleRows(speed).count, 4)
        let cast = try XCTUnwrap(deck.first { $0.card == .cast })
        XCTAssertEqual(ShareCardView.visibleLines(cast).count, min(cast.lines.count, ShareCardView.lineLimit))
        XCTAssertEqual(ShareCardView.hiddenLineCount(cast), max(0, cast.lines.count - ShareCardView.lineLimit))
    }

    func testShareMessageNamesTheWinnerAndLinksTheStore() throws {
        let report = try Fixture.report("lise-tayfa")
        let open = ShareContent.make(card: .talker, report: report, roasts: [], hideNames: false)
        XCTAssertEqual(open.headline, "\(L10n.tr("award.talker")): Burak")
        XCTAssertTrue(open.invite.contains(open.headline))
        XCTAssertTrue(open.invite.hasSuffix(StoreLink.url.absoluteString))

        let hidden = ShareContent.make(card: .talker, report: report, roasts: [], hideNames: true)
        XCTAssertFalse(hidden.invite.contains("Burak"))

        // The slow card's `name` is the quickest replier; the message names the slowest.
        let slow = ShareContent.make(card: .slowReplier, report: report, roasts: [], hideNames: false)
        XCTAssertEqual(slow.headline, "\(L10n.tr("award.slowReplier")): \(ReplyRace.slowestFirst(report)[0].name)")

        let cover = ShareContent.make(card: .cover, report: report, roasts: [], hideNames: false)
        XCTAssertEqual(cover.headline, "")
        XCTAssertTrue(cover.invite.hasSuffix(StoreLink.url.absoluteString))
        XCTAssertNotNil(ShareCardView.storeCode)
    }

    func testShareFallsBackToTalkerWhenRoastIsMissing() throws {
        let report = try Fixture.report("lise-tayfa")
        let content = ShareContent.make(card: .roast, report: report, roasts: [], hideNames: false)
        XCTAssertEqual(content.card, .talker)
        XCTAssertEqual(content.name, report.talker.name)
    }

    func testShortRankingKeepsTheViewer() {
        let entries = (1...8).map { RankEntry(place: $0, name: "P\($0)", value: "", isYou: $0 == 7) }
        XCTAssertEqual(RankBoard.visible(entries, limit: nil).count, 8)
        XCTAssertEqual(RankBoard.visible(entries, limit: 8).count, 8)
        XCTAssertEqual(RankBoard.visible(entries, limit: 4).map(\.place), [1, 2, 3, 7])
        let viewerOnTop = (1...8).map { RankEntry(place: $0, name: "P\($0)", value: "", isYou: $0 == 2) }
        XCTAssertEqual(RankBoard.visible(viewerOnTop, limit: 4).map(\.place), [1, 2, 3, 4])
    }

    func testLeftOnReadBoardCrownsTheAwardWinner() throws {
        let report = try Fixture.report("lise-tayfa")
        let ranked = ReplyRace.slowestFirst(report)
        XCTAssertGreaterThanOrEqual(ranked.count, 2)
        XCTAssertEqual(ranked.first?.name, report.slowReplier?.name)
        XCTAssertNotEqual(ranked.first?.name, ReplyRace.quickest(report)?.name)
        // Every numbered page shows its number, so the numbers run 01, 02, 03 without a gap.
        let cards = StoryCard.cards(for: report)
        XCTAssertEqual(
            [StoryCard.talker, .slowReplier, .nightOwl].map { StoryCard.awardNumber(of: $0, in: cards) },
            ["01", "02", "03"]
        )
    }
}
