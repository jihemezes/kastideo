import Foundation

/// Liste HLS (.m3u8) : liste principale (variantes de qualité) ou liste de segments.
/// Sert au relais HLS de Kastideo, qui transforme un direct HLS en flux continu (.ts) que le moteur VLC peut mettre
/// en pause et lire en différé.
public struct HLSPlaylist: Sendable, Equatable {
    public struct Variant: Sendable, Equatable {
        public var bandwidth: Int
        public var url: URL
    }

    public struct Segment: Sendable, Equatable {
        public var sequence: Int
        public var url: URL
        public var duration: Double
    }

    public var variants: [Variant] = []
    public var segments: [Segment] = []
    public var targetDuration: Double = 6
    public var endList = false
    /// Segments en fragments MP4 (EXT-X-MAP) : non concaténables en flux .ts.
    public var isFragmentedMP4 = false
    /// Segments chiffrés (EXT-X-KEY autre que NONE).
    public var isEncrypted = false

    public var isMaster: Bool { !variants.isEmpty }

    /// Variante de meilleure qualité (débit le plus élevé).
    public var bestVariant: Variant? { variants.max { $0.bandwidth < $1.bandwidth } }

    /// Le relais sait-il servir ces segments comme un flux .ts continu ?
    public var isRelayable: Bool { !isFragmentedMP4 && !isEncrypted }

    public init() {}

    public static func parse(_ text: String, base: URL) -> HLSPlaylist {
        var playlist = HLSPlaylist()
        var sequence = 0
        var pendingDuration: Double?
        var pendingBandwidth: Int?
        for raw in text.components(separatedBy: .newlines) {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            if line.hasPrefix("#") {
                if line.hasPrefix("#EXT-X-STREAM-INF:") {
                    pendingBandwidth = attribute("BANDWIDTH", in: line).flatMap { Int($0) } ?? 0
                } else if line.hasPrefix("#EXTINF:") {
                    let value = line.dropFirst("#EXTINF:".count).split(separator: ",").first.map(String.init) ?? ""
                    pendingDuration = Double(value.trimmingCharacters(in: .whitespaces)) ?? playlist.targetDuration
                } else if line.hasPrefix("#EXT-X-MEDIA-SEQUENCE:") {
                    sequence = Int(line.dropFirst("#EXT-X-MEDIA-SEQUENCE:".count)) ?? 0
                } else if line.hasPrefix("#EXT-X-TARGETDURATION:") {
                    playlist.targetDuration = Double(line.dropFirst("#EXT-X-TARGETDURATION:".count)) ?? 6
                } else if line.hasPrefix("#EXT-X-ENDLIST") {
                    playlist.endList = true
                } else if line.hasPrefix("#EXT-X-MAP") {
                    playlist.isFragmentedMP4 = true
                } else if line.hasPrefix("#EXT-X-KEY:") {
                    if (attribute("METHOD", in: line) ?? "NONE").uppercased() != "NONE" { playlist.isEncrypted = true }
                }
                continue
            }
            guard let url = URL(string: line, relativeTo: base)?.absoluteURL else { continue }
            if let bandwidth = pendingBandwidth {
                playlist.variants.append(Variant(bandwidth: bandwidth, url: url))
                pendingBandwidth = nil
            } else {
                playlist.segments.append(Segment(sequence: sequence, url: url, duration: pendingDuration ?? playlist.targetDuration))
                sequence += 1
                pendingDuration = nil
                let ext = url.pathExtension.lowercased()
                if ext == "m4s" || ext == "mp4" { playlist.isFragmentedMP4 = true }
            }
        }
        return playlist
    }

    /// Valeur d'un attribut (NOM=valeur ou NOM="valeur") d'une ligne de balise.
    static func attribute(_ name: String, in line: String) -> String? {
        var searchStart = line.startIndex
        var found: Range<String.Index>?
        while let range = line.range(of: name + "=", range: searchStart..<line.endIndex) {
            let before = range.lowerBound == line.startIndex ? nil : line[line.index(before: range.lowerBound)]
            if before == nil || before == ":" || before == "," { found = range; break }
            searchStart = range.upperBound
        }
        guard let range = found else { return nil }
        var rest = line[range.upperBound...]
        if rest.first == "\"" {
            rest = rest.dropFirst()
            return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
        }
        return String(rest.prefix { $0 != "," })
    }
}
