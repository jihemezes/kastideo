import XCTest
@testable import KastideoCore

final class HLSPlaylistTests: XCTestCase {
    let base = URL(string: "https://cdn.example.com/live/tf1/index.m3u8")!

    func testMasterPicksBestVariant() {
        let text = """
        #EXTM3U
        #EXT-X-STREAM-INF:AVERAGE-BANDWIDTH=9000000,BANDWIDTH=800000,RESOLUTION=640x360
        low.m3u8
        #EXT-X-STREAM-INF:BANDWIDTH=4000000,RESOLUTION=1280x720
        https://other.example.com/hd.m3u8
        """
        let p = HLSPlaylist.parse(text, base: base)
        XCTAssertTrue(p.isMaster)
        XCTAssertEqual(p.variants.first?.bandwidth, 800000)
        XCTAssertEqual(p.bestVariant?.url.absoluteString, "https://other.example.com/hd.m3u8")
    }

    func testMediaPlaylistSegments() {
        let text = """
        #EXTM3U
        #EXT-X-TARGETDURATION:6
        #EXT-X-MEDIA-SEQUENCE:120
        #EXTINF:6.0,
        seg120.ts
        #EXTINF:5.5,
        seg121.ts?token=a
        """
        let p = HLSPlaylist.parse(text, base: base)
        XCTAssertFalse(p.isMaster)
        XCTAssertEqual(p.segments.map(\.sequence), [120, 121])
        XCTAssertEqual(p.segments[1].url.absoluteString, "https://cdn.example.com/live/tf1/seg121.ts?token=a")
        XCTAssertEqual(p.segments[1].duration, 5.5)
        XCTAssertTrue(p.isRelayable)
    }

    func testFragmentedAndEncryptedAreNotRelayable() {
        XCTAssertFalse(HLSPlaylist.parse("#EXTM3U\n#EXT-X-MAP:URI=\"init.mp4\"\n#EXTINF:4,\na.m4s", base: base).isRelayable)
        XCTAssertFalse(HLSPlaylist.parse("#EXTM3U\n#EXT-X-KEY:METHOD=AES-128,URI=\"k\"\n#EXTINF:4,\na.ts", base: base).isRelayable)
        XCTAssertTrue(HLSPlaylist.parse("#EXTM3U\n#EXT-X-KEY:METHOD=NONE\n#EXTINF:4,\na.ts", base: base).isRelayable)
    }
}
