import XCTest
@testable import KastideoCore

final class WorldCatalogTests: XCTestCase {
    func testDecodeCompactFormat() throws {
        let json = """
        {"v":1,"generated":"2026-12-08T03:20:00Z","checked":true,
         "countries":[["FR","France","🇫🇷"]],"categories":[["news","News"]],"languages":{"fra":"French"},
         "channels":[{"i":"TF1.fr","n":"TF1","c":"FR","g":["general"],"l":["fra"],"u":"https://example.com/tf1.m3u8","q":"1080p","k":1},
                     {"i":"X.us","n":"X","c":"US","u":"http://a/b","x":1}]}
        """
        let catalog = try WorldCatalog.decode(Data(json.utf8))
        XCTAssertEqual(catalog.channels.count, 2)
        XCTAssertEqual(catalog.countryList.first?.name, "France")
        XCTAssertNotNil(catalog.generatedDate)
        let tf1 = catalog.channels[0]
        XCTAssertEqual(tf1.listedLive, true)
        XCTAssertEqual(tf1.itemID, "world:TF1.fr")
        let item = try XCTUnwrap(tf1.mediaItem(countryName: "France"))
        XCTAssertEqual(item.kind, .live)
        XCTAssertEqual(item.group, "France")
        XCTAssertEqual(item.sourceID, WorldCatalog.sourceID)
        XCTAssertTrue(catalog.channels[1].isAdult)
        XCTAssertNil(catalog.channels[1].listedLive)
    }

    func testProbeHeuristics() {
        XCTAssertTrue(WorldProbe.looksLikeStream(status: 200, contentType: "application/vnd.apple.mpegurl", head: Data()))
        XCTAssertTrue(WorldProbe.looksLikeStream(status: 200, contentType: "text/plain", head: Data("#EXTM3U\n".utf8)))
        XCTAssertTrue(WorldProbe.looksLikeStream(status: 206, contentType: nil, head: Data([0x47, 0x40])))
        XCTAssertFalse(WorldProbe.looksLikeStream(status: 404, contentType: "video/mp2t", head: Data()))
        XCTAssertFalse(WorldProbe.looksLikeStream(status: 200, contentType: "text/html", head: Data("<html>".utf8)))
    }

    func testAssembleFromAPI() throws {
        let channels = #"[{"id":"A.fr","name":"A","country":"FR","categories":["news"],"is_nsfw":false,"closed":null},{"id":"B.fr","name":"B","country":"FR","categories":[],"is_nsfw":false,"closed":"2020-01-01"}]"#
        let streams = #"[{"channel":"A.fr","url":"http://a/1.m3u8","quality":"720p","labels":[]},{"channel":"A.fr","url":"https://a/2.m3u8","quality":"480p","labels":[]},{"channel":"B.fr","url":"https://b/1.m3u8"},{"channel":null,"url":"https://c"}]"#
        let countries = #"[{"code":"FR","name":"France","flag":"🇫🇷"},{"code":"US","name":"United States","flag":"🇺🇸"}]"#
        let categories = #"[{"id":"news","name":"News"}]"#
        let catalog = try WorldAssembler.assemble(channels: Data(channels.utf8), streams: Data(streams.utf8), countries: Data(countries.utf8),
                                                  categories: Data(categories.utf8), blocklist: Data("[]".utf8), logos: Data("[]".utf8))
        XCTAssertEqual(catalog.channels.map(\.i), ["A.fr"])
        XCTAssertEqual(catalog.channels.first?.u, "https://a/2.m3u8")
        XCTAssertEqual(catalog.countryList.map(\.code), ["FR"])
    }
}
