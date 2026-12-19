import XCTest
@testable import Goruldu

final class ChatImporterTests: XCTestCase {
    func testUnzipsDeflatedExportAndTakesTitleFromArchiveName() throws {
        let result = try ChatImporter.unzip(Fixture.data("export-deflated", "zip"), archiveName: "WhatsApp Chat - Aile.zip")
        XCTAssertEqual(result.data, try Fixture.data("ios-tr", "txt"))
        XCTAssertEqual(result.title, "Aile")
    }

    func testStoredExportTakesTitleFromEntryName() throws {
        let result = try ChatImporter.unzip(Fixture.data("export-stored", "zip"), archiveName: "export.zip")
        XCTAssertEqual(result.title, "Aile")
    }

    func testFileImportMatchesFixtureReport() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let file = folder.appendingPathComponent("WhatsApp Chat - ios-tr.zip")
        try Fixture.data("export-deflated", "zip").write(to: file)

        let report = try ChatImporter.loadSync(.file(file), fallbackTitle: "Sohbet")
        XCTAssertEqual(report, try Fixture.expectedReport("ios-tr"))
    }

    func testSampleChatIsBundledAndMatchesFixture() throws {
        var expected = try Fixture.expectedReport("lise-tayfa")
        expected.title = SampleChat.title(for: "tr")
        XCTAssertEqual(try ChatImporter.loadSync(.sample, fallbackTitle: "Sohbet", language: "tr"), expected)
    }

    /// The English sample is the Turkish one translated: same people (renamed), same numbers, so the
    /// English App Store screenshots and the welcome fan say the same things as the Turkish ones.
    func testEnglishSampleMirrorsTurkishSample() throws {
        let names = [
            "Burak": "Jake", "Zeynep": "Emma", "Can": "Leo", "Selin": "Chloe",
            "Emre": "Ryan", "Mert": "Max", "Elif": "Mia", "Deniz": "Sam",
        ]
        func renamed(_ name: String) -> String { names[name] ?? name }

        let turkish = try ChatImporter.loadSync(.sample, fallbackTitle: "Sohbet", language: "tr")
        let english = try ChatImporter.loadSync(.sample, fallbackTitle: "Chat", language: "en")

        var expected = turkish
        expected.title = SampleChat.title(for: "en")
        expected.turkish = false
        expected.participants = turkish.participants.map { person in
            var person = person
            person.name = renamed(person.name)
            return person
        }
        expected.talker.name = renamed(turkish.talker.name)
        expected.slowReplier?.name = renamed(turkish.slowReplier?.name ?? "")
        expected.slowReplier?.fastestName = turkish.slowReplier?.fastestName.map(renamed)
        expected.nightOwl?.name = renamed(turkish.nightOwl?.name ?? "")
        expected.awards = turkish.awards.map { award in
            var award = award
            award.name = renamed(award.name)
            return award
        }
        expected.topWords = english.topWords

        XCTAssertEqual(english, expected)
        XCTAssertEqual(english.topWords.first?.word, "lol")
        XCTAssertEqual(english.topWords.first?.count, turkish.topWords.first?.count)

        let cast = SampleChat.cast(for: "en")
        XCTAssertEqual(english.talker.name, cast.talker)
        XCTAssertEqual(english.slowReplier?.name, cast.slowReplier)
        XCTAssertEqual(english.nightOwl?.name, cast.nightOwl)
    }

    func testFailuresAreMapped() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let notAChat = folder.appendingPathComponent("not-a-chat.txt")
        try Fixture.data("not-a-chat", "txt").write(to: notAChat)
        XCTAssertThrowsError(try ChatImporter.loadSync(.file(notAChat), fallbackTitle: "Sohbet")) { error in
            XCTAssertEqual(error as? ImportFailure, .unrecognized)
        }

        let tooShort = folder.appendingPathComponent("too-short.txt")
        try Fixture.data("too-short", "txt").write(to: tooShort)
        XCTAssertThrowsError(try ChatImporter.loadSync(.file(tooShort), fallbackTitle: "Sohbet")) { error in
            XCTAssertEqual(error as? ImportFailure, .tooShort)
        }

        let missing = folder.appendingPathComponent("yok.txt")
        XCTAssertThrowsError(try ChatImporter.loadSync(.file(missing), fallbackTitle: "Sohbet")) { error in
            XCTAssertEqual(error as? ImportFailure, .unreadable)
        }

        let brokenZip = folder.appendingPathComponent("bozuk.zip")
        try Data("zip değil".utf8).write(to: brokenZip)
        XCTAssertThrowsError(try ChatImporter.loadSync(.file(brokenZip), fallbackTitle: "Sohbet")) { error in
            XCTAssertEqual(error as? ImportFailure, .unreadable)
        }
    }
}
