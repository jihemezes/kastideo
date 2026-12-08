import XCTest
@testable import KastideoCore

final class ArchiveTests: XCTestCase {
    func testParseArchiveDecodesBase64AndKeepsPast() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let title = Data("Le journal".utf8).base64EncodedString()
        let desc = Data("Infos".utf8).base64EncodedString()
        let json = """
        {"epg_listings":[
          {"title":"\(title)","description":"\(desc)","start_timestamp":"1799990000","stop_timestamp":"1799993600","has_archive":1},
          {"title":"\(title)","start_timestamp":"1800010000","stop_timestamp":"1800013600","has_archive":0}
        ]}
        """
        let list = XtreamAPI.parseArchive(Data(json.utf8), channel: "tf1.fr", now: now)
        XCTAssertEqual(list.count, 1)
        XCTAssertEqual(list.first?.title, "Le journal")
        XCTAssertEqual(list.first?.desc, "Infos")
        XCTAssertEqual(list.first?.channel, "tf1.fr")
    }

    func testStreamIDFromLiveURL() {
        XCTAssertEqual(XtreamAPI.streamID(of: URL(string: "http://h:8080/live/u/p/12345.ts")), "12345")
        XCTAssertNil(XtreamAPI.streamID(of: URL(string: "http://h/playlist/abc.m3u8")))
    }

    func testMergeMissingSkipsKnownProgrammes() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        var index = EPGIndex(programmes: [Programme(channel: "A", start: t, stop: t.addingTimeInterval(3600), title: "Connu")])
        let added = index.mergeMissing([
            Programme(channel: "a", start: t.addingTimeInterval(60), stop: t.addingTimeInterval(3600), title: "Doublon"),
            Programme(channel: "a", start: t.addingTimeInterval(-7200), stop: t.addingTimeInterval(-3600), title: "Archive"),
        ])
        XCTAssertEqual(added, 1)
        XCTAssertEqual(index.programmes(for: "A").map(\.title), ["Archive", "Connu"])
    }
}
