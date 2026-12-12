import Foundation
import XCTest
@testable import KastideoCore

final class YouTubeForYouTests: XCTestCase {
    let now = ISO8601DateFormatter().date(from: "2026-12-10T12:00:00Z")!

    func v(_ n: Int, _ channel: String, _ day: Int) -> YouTubeVideo {
        YouTubeVideo(id: String(format: "vid%08d", n), title: "T\(n)", channel: channel, published: String(format: "2026-12-%02dT10:00:00+00:00", day))
    }

    func testNewVideosRanksAndFilters() {
        let a = YouTubeChannel(id: "A", title: "Alpha"), b = YouTubeChannel(id: "B", title: "Beta")
        let feeds = ["A": [v(1, "Alpha", 9), v(2, "Alpha", 8), v(3, "Alpha", 7), v(4, "Alpha", 6), v(9, "Alpha", 1)],
                     "B": [v(5, "Beta", 10), v(6, "Beta", 9)]]
        // Alpha regardée 5 fois : +30 h, elle passe devant Beta du même jour.
        let history = [v(2, "Alpha", 8), v(20, "Alpha", 1), v(21, "Alpha", 1), v(22, "Alpha", 1), v(23, "Alpha", 1)]
        let out = YouTubeForYou.newVideos(channels: [a, b], feeds: feeds, history: history, now: now, maxAgeDays: 5)
        XCTAssertTrue(!out.contains { $0.id == "vid00000002" })   // déjà vue
        XCTAssertTrue(!out.contains { $0.id == "vid00000009" })   // trop ancienne
        XCTAssertTrue(out.first?.id == "vid00000001")
        XCTAssertTrue(out.filter { $0.channel == "Alpha" }.count == 3)
    }

    func testResumeKeepsUnfinished() {
        let known = [v(1, "A", 1), v(2, "A", 1), v(3, "A", 1)]
        let p: [String: YouTubeForYou.Point] = [
            "vid00000001": .init(t: 100, d: 1000, at: now),
            "vid00000002": .init(t: 990, d: 1000, at: now),
            "vid00000003": .init(t: 50, d: 1000, at: now.addingTimeInterval(60)),
            "vid00000099": .init(t: 50, d: 1000, at: now)
        ]
        XCTAssertTrue(YouTubeForYou.resume(known: known, progress: p).map(\.id) == ["vid00000003", "vid00000001"])
    }

    func testThemesFollowHabits() {
        let ordered = YouTubeForYou.orderedThemes(scores: ["17": 3, "28": 1], hidden: ["1"])
        XCTAssertTrue(ordered.first?.id == "17")
        XCTAssertTrue(ordered[1].id == "28")
        XCTAssertTrue(ordered[2].id == "10")
        XCTAssertTrue(!ordered.contains { $0.id == "1" })
    }

    func testTrendingParsing() throws {
        let url = YouTubeForYou.trendingURL(apiKey: "K", region: "FR", category: "10")
        XCTAssertTrue(url.absoluteString.contains("chart=mostPopular"))
        XCTAssertTrue(url.absoluteString.contains("videoCategoryId=10"))
        let json = #"{"items":[{"id":"abcdefghijk","snippet":{"title":"Rock &amp; roll","channelTitle":"C","publishedAt":"2026-12-01T00:00:00Z"}},{"id":"bad"}]}"#
        let list = try YouTubeForYou.parseVideoList(Data(json.utf8))
        XCTAssertTrue(list.count == 1 && list[0].title == "Rock & roll")
        XCTAssertThrowsError(try YouTubeForYou.parseVideoList(Data(#"{"error":{"code":403,"message":"quota"}}"#.utf8)))
        XCTAssertTrue(YouTubeForYou.region(from: "be") == "BE")
        XCTAssertTrue(YouTubeForYou.region(from: nil) == "FR")
    }

    func testSearchQuery() {
        XCTAssertEqual(YouTubeForYou.searchQuery(from: "Daft Punk - Get Lucky (Official Video) [4K] #music"), "Daft Punk Get Lucky")
        XCTAssertNil(YouTubeForYou.searchQuery(from: "Clip officiel"))
        XCTAssertEqual(YouTubeForYou.searchQuery(from: "Les châteaux de la Loire en drone, épisode 3"), "châteaux de la Loire en drone")
    }

    func testSeedsAndFilters() {
        func t(_ n: Int, _ ch: String) -> YouTubeVideo { var x = v(n, ch, 1); x.title = "Recette du pain maison \(n)"; return x }
        let fav = [t(1, "A"), t(2, "B")]
        let hist = [t(3, "C"), t(4, "C"), t(5, "D")]
        let seeds = YouTubeForYou.seeds(favorites: fav, history: hist, watched: ["vid00000003", "vid00000004"], limit: 4)
        XCTAssertEqual(seeds.map(\.id), ["vid00000003", "vid00000002", "vid00000001"])
        let f = YouTubeForYou.filter([v(1, "A", 1), v(2, "Spam", 1), v(3, "C", 1)], notInterested: ["vid00000001"], blockedChannels: ["spam"])
        XCTAssertEqual(f.map(\.id), ["vid00000003"])
    }

    func testDiscover() {
        func c(_ n: Int, _ ch: String, _ id: String) -> YouTubeVideo { var x = v(n, ch, 1); x.channelID = id; return x }
        let pool = [c(1, "X", "UCx"), c(2, "Y", "UCy"), c(3, "Y", "UCy"), c(4, "Followed", "UCf"), c(5, "Bad", "UCb"), v(6, "NoID", 1)]
        let d = YouTubeForYou.discover(pool: pool, followed: [YouTubeChannel(id: "UCf", title: "Followed")], blockedChannels: ["bad"])
        XCTAssertEqual(d.map(\.id), ["UCy", "UCx"])
        XCTAssertEqual(d.first?.count, 2)
    }
}
