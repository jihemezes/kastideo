import Foundation

// Fil « Pour vous » de YouTube : tout est calculé sur l'appareil, à partir de ce que Kastideo sait déjà (chaînes
// suivies, historique, reprises, rangées thématiques ouvertes). Aucune connexion au compte Google : pas de profil
// publicitaire, pas d'historique envoyé. Les tendances viennent de l'API Data v3 (`videos.list chart=mostPopular`,
// 1 unité de quota par appel), le reste des flux RSS publics (sans quota). Même logique que desktop/lib/core/youtube_feed.dart.

/// Une rangée thématique, adossée à une catégorie YouTube.
public struct YouTubeTheme: Hashable, Identifiable, Sendable {
    /// Identifiant de catégorie YouTube (`videoCategoryId`).
    public var id: String
    /// Libellé français (clé de traduction).
    public var label: String
    /// Symbole SF (Apple) ; la version Flutter a sa propre icône.
    public var symbol: String

    public init(id: String, label: String, symbol: String) {
        self.id = id
        self.label = label
        self.symbol = symbol
    }

    /// Catégories proposées, dans l'ordre par défaut (avant que les habitudes ne le modifient).
    public static let all: [YouTubeTheme] = [
        YouTubeTheme(id: "10", label: "Musique", symbol: "music.note"),
        YouTubeTheme(id: "20", label: "Jeux vidéo", symbol: "gamecontroller"),
        YouTubeTheme(id: "25", label: "Actualité", symbol: "newspaper"),
        YouTubeTheme(id: "17", label: "Sport", symbol: "sportscourt"),
        YouTubeTheme(id: "24", label: "Divertissement", symbol: "sparkles"),
        YouTubeTheme(id: "23", label: "Humour", symbol: "face.smiling"),
        YouTubeTheme(id: "28", label: "Sciences et techno", symbol: "atom"),
        YouTubeTheme(id: "1", label: "Films et animation", symbol: "film")
    ]
}

public enum YouTubeForYou {
    /// Durée de validité du cache des tendances et des rangées thématiques.
    public static let cacheLifetime: TimeInterval = 3 * 3600

    /// Région des tendances : celle de l'appareil si elle a deux lettres, la France sinon.
    public static func region(from code: String?) -> String {
        guard let code, code.count == 2, code.allSatisfy({ $0.isLetter && $0.isASCII }) else { return "FR" }
        return code.uppercased()
    }

    public static func trendingURL(apiKey: String, region: String, category: String? = nil, maxResults: Int = 24) -> URL {
        var c = URLComponents(string: "https://www.googleapis.com/youtube/v3/videos")!
        var items = [
            URLQueryItem(name: "part", value: "snippet"),
            URLQueryItem(name: "chart", value: "mostPopular"),
            URLQueryItem(name: "regionCode", value: region),
            URLQueryItem(name: "maxResults", value: String(maxResults)),
            URLQueryItem(name: "key", value: apiKey)
        ]
        if let category { items.append(URLQueryItem(name: "videoCategoryId", value: category)) }
        c.queryItems = items
        return c.url!
    }

    /// Réponse de `videos.list` (l'identifiant est une chaîne, contrairement à `search.list`).
    public static func parseVideoList(_ data: Data) throws -> [YouTubeVideo] {
        guard let root = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw YouTubeError.notFound }
        if let error = root["error"] as? [String: Any] {
            throw YouTubeError.api(error["code"] as? Int ?? 0, error["message"] as? String ?? "")
        }
        var out: [YouTubeVideo] = []
        for item in root["items"] as? [[String: Any]] ?? [] {
            guard let id = item["id"] as? String, YouTube.isVideoID(id), let snippet = item["snippet"] as? [String: Any] else { continue }
            out.append(YouTubeVideo(id: id,
                                    title: YouTube.decodeXML(snippet["title"] as? String ?? ""),
                                    channel: YouTube.decodeXML(snippet["channelTitle"] as? String ?? ""),
                                    published: snippet["publishedAt"] as? String))
        }
        return out
    }

    static func date(_ iso: String?) -> Date? {
        guard let iso else { return nil }
        let f = ISO8601DateFormatter()
        if let d = f.date(from: iso) { return d }
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f.date(from: iso)
    }

    /// « Nouveautés de mes chaînes » : vidéos récentes des chaînes suivies, pas encore regardées. Les chaînes que l'on
    /// regarde souvent remontent (6 h d'avance par lecture, au plus 10), et 3 vidéos au plus par chaîne pour garder de
    /// la variété.
    public static func newVideos(channels: [YouTubeChannel], feeds: [String: [YouTubeVideo]], history: [YouTubeVideo],
                                 now: Date = Date(), maxAgeDays: Double = 21, perChannel: Int = 3, limit: Int = 30) -> [YouTubeVideo] {
        var plays: [String: Int] = [:]
        for video in history { plays[video.channel.lowercased(), default: 0] += 1 }
        let seen = Set(history.map(\.id))
        let oldest = now.addingTimeInterval(-maxAgeDays * 86400)
        var scored: [(video: YouTubeVideo, score: Double)] = []
        var ids = Set<String>()
        for channel in channels {
            var taken = 0
            let videos = (feeds[channel.id] ?? []).sorted { (date($0.published) ?? .distantPast) > (date($1.published) ?? .distantPast) }
            for video in videos where taken < perChannel {
                guard !seen.contains(video.id), !ids.contains(video.id), let d = date(video.published), d >= oldest else { continue }
                let name = (video.channel.isEmpty ? channel.title : video.channel).lowercased()
                let boost = Double(min(plays[name] ?? plays[channel.title.lowercased()] ?? 0, 10)) * 6 * 3600
                scored.append((video, d.timeIntervalSince1970 + boost))
                ids.insert(video.id)
                taken += 1
            }
        }
        return scored.sorted { $0.score > $1.score }.prefix(limit).map(\.video)
    }

    /// Une position de reprise (secondes vues, durée, date) telle que les deux versions la conservent.
    public struct Point: Sendable {
        public var t: Double
        public var d: Double
        public var at: Date
        public init(t: Double, d: Double, at: Date) {
            self.t = t
            self.d = d
            self.at = at
        }
    }

    /// « Reprendre » : vidéos commencées (au moins 10 s) et pas terminées, la plus récente d'abord.
    public static func resume(known: [YouTubeVideo], progress: [String: Point], limit: Int = 20) -> [YouTubeVideo] {
        var byID: [String: YouTubeVideo] = [:]
        for video in known where byID[video.id] == nil { byID[video.id] = video }
        return progress
            .filter { $0.value.t >= 10 && $0.value.d > 0 && $0.value.t / $0.value.d < 0.95 && byID[$0.key] != nil }
            .sorted { $0.value.at > $1.value.at }
            .prefix(limit)
            .compactMap { byID[$0.key] }
    }

    /// Rangées thématiques triées selon les lectures faites depuis chacune (ordre par défaut à égalité).
    public static func orderedThemes(scores: [String: Int], hidden: Set<String> = []) -> [YouTubeTheme] {
        let base = YouTubeTheme.all.enumerated().filter { !hidden.contains($0.element.id) }
        return base.sorted { a, b in
            let sa = scores[a.element.id] ?? 0, sb = scores[b.element.id] ?? 0
            return sa != sb ? sa > sb : a.offset < b.offset
        }.map(\.element)
    }
}

extension YouTubeClient {
    /// Vidéos populaires du moment (une catégorie, ou toutes).
    public func trending(region: String, category: String? = nil) async throws -> [YouTubeVideo] {
        guard !apiKey.isEmpty else { throw YouTubeError.noKey }
        return try YouTubeForYou.parseVideoList(try await fetch(YouTubeForYou.trendingURL(apiKey: apiKey, region: region, category: category)))
    }
}
