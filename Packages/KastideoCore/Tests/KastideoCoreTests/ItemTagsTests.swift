import XCTest
@testable import KastideoCore

final class ItemTagsTests: XCTestCase {
    func item(_ name: String, _ group: String, _ kind: MediaKind = .movie) -> MediaItem {
        MediaItem(id: name, sourceID: UUID(), kind: kind, name: name, group: group, streamURL: URL(string: "http://x/1.mp4")!)
    }

    func testQualityLanguageYear() {
        let t = ItemTags.make(item("The Mandalorian and Grogu (2026) 4K HDR MULTI", "FR | Films 4K"))
        XCTAssertEqual(t.kind, "Film")
        XCTAssertEqual(t.year, 2026)
        XCTAssertEqual(t.quality, ["4K", "HDR"])
        XCTAssertEqual(t.language, ["MULTI"])
        XCTAssertEqual(t.line(kindLabel: "Film"), "Film · 2026 · 4K · HDR · MULTI")
    }

    func testPrefixLanguageAndSeries() {
        let t = ItemTags.make(item("Star Wars: The Mandalorian", "|EN| Séries", .series))
        XCTAssertEqual(t.kind, "Série")
        XCTAssertEqual(t.language, ["EN"])
        XCTAssertTrue(t.quality.isEmpty)
        XCTAssertEqual(ItemTags.make(item("Film VOSTFR 1080p", "Nouveautés")).quality, ["FHD"])
        XCTAssertEqual(ItemTags.make(item("Film VOSTFR 1080p", "Nouveautés")).language, ["VOSTFR"])
    }
}
