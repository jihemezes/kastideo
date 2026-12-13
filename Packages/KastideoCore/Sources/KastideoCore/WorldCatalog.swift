import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// « Chaînes du monde » : liste de chaînes gratuites tirée de la base libre iptv-org.
///
/// Format compact produit chaque nuit par `scripts/world_build.py` (branche world-data du dépôt) et lu aussi par
/// la version Flutter : une entrée par chaîne avec son meilleur flux et, si les flux ont été testés, son état.
public struct WorldCatalog: Codable, Sendable {
    public var v: Int
    public var generated: String?
    public var checked: Bool?
    /// [code, nom, drapeau emoji]
    public var countries: [[String]]
    /// [identifiant, nom anglais]
    public var categories: [[String]]?
    public var languages: [String: String]?
    public var channels: [WorldChannel]

    /// Fichier préparé chaque nuit par GitHub Actions (flux testés).
    public static let dataURL = URL(string: "https://raw.githubusercontent.com/jihemezes/kastideo/world-data/world.json")!
    /// API iptv-org, utilisée en secours si le fichier préparé est injoignable.
    public static let apiBase = URL(string: "https://iptv-org.github.io/api/")!
    /// Source fictive des chaînes du monde (favoris, récents).
    public static let sourceID = UUID(uuidString: "00000000-0000-4000-8000-776F726C6421")!
    public static let itemPrefix = "world:"
    /// Source fictive des chaînes du monde : flux publics, indépendants des abonnements (4 écrans en MultiVue).
    public static var pseudoSource: Source {
        #if canImport(Darwin)
        let name = String(localized: "Chaînes du monde")
        #else
        let name = "Chaînes du monde"
        #endif
        return Source(id: sourceID, name: name, kind: .m3uURL(URL(string: "https://iptv-org.github.io/")!))
    }
    /// Réglage « Chaînes du monde » activé (lu sans passer par l'interface).
    public static var isEnabled: Bool { UserDefaults.standard.bool(forKey: "world.enabled") }

    public init(v: Int = 1, generated: String? = nil, checked: Bool? = nil, countries: [[String]], categories: [[String]]? = nil,
                languages: [String: String]? = nil, channels: [WorldChannel]) {
        self.v = v
        self.generated = generated
        self.checked = checked
        self.countries = countries
        self.categories = categories
        self.languages = languages
        self.channels = channels
    }

    public static func decode(_ data: Data) throws -> WorldCatalog {
        try JSONDecoder().decode(WorldCatalog.self, from: data)
    }

    public var generatedDate: Date? {
        generated.flatMap { ISO8601DateFormatter().date(from: $0) }
    }

    public var countryList: [WorldCountry] {
        countries.compactMap { $0.count >= 2 ? WorldCountry(code: $0[0], name: $0[1], flag: $0.count > 2 ? $0[2] : "") : nil }
    }

    public var categoryNames: [String: String] {
        Dictionary((categories ?? []).compactMap { $0.count >= 2 ? ($0[0], $0[1]) : nil }, uniquingKeysWith: { a, _ in a })
    }
}

public struct WorldChannel: Codable, Sendable, Hashable, Identifiable {
    /// Identifiant iptv-org (ex. TF1.fr).
    public var i: String
    public var n: String
    public var c: String
    public var g: [String]?
    public var l: [String]?
    public var o: String?
    public var u: String
    public var r: String?
    public var a: String?
    public var q: String?
    /// 1 = contenu adulte.
    public var x: Int?
    /// Test nocturne : 1 en ligne, 0 hors ligne, absent = non testé.
    public var k: Int?

    public init(i: String, n: String, c: String, g: [String]? = nil, l: [String]? = nil, o: String? = nil, u: String,
                q: String? = nil, x: Int? = nil, k: Int? = nil) {
        self.i = i
        self.n = n
        self.c = c
        self.g = g
        self.l = l
        self.o = o
        self.u = u
        self.q = q
        self.x = x
        self.k = k
    }

    public var id: String { i }
    public var name: String { n }
    public var country: String { c }
    public var categories: [String] { g ?? [] }
    public var languages: [String] { l ?? [] }
    public var quality: String? { q }
    public var isAdult: Bool { x == 1 }
    public var listedLive: Bool? { k.map { $0 == 1 } }
    public var itemID: String { WorldCatalog.itemPrefix + i }

    /// Élément lisible par le lecteur ; sa catégorie est le nom du pays.
    public func mediaItem(countryName: String?) -> MediaItem? {
        guard let url = URL(string: u) else { return nil }
        var item = MediaItem(id: itemID, sourceID: WorldCatalog.sourceID, kind: .live, name: n,
                             group: countryName ?? c, logoURL: o.flatMap(URL.init(string:)), streamURL: url)
        item.country = c
        // Les identifiants iptv-org (TF1.fr, France2.fr…) sont aussi ceux de xmltvfr.fr : le guide se rapproche directement.
        item.epgID = i
        return item
    }
}

public struct WorldCountry: Sendable, Hashable, Identifiable {
    public var code: String
    public var name: String
    public var flag: String
    public var id: String { code }
    /// Drapeau en image (flagcdn).
    public var flagURL: URL? { URL(string: "https://flagcdn.com/w80/\(code.lowercased()).png") }

    public init(code: String, name: String, flag: String) {
        self.code = code
        self.name = name
        self.flag = flag
    }
}

/// Noms français des catégories iptv-org (traduits ensuite par les fichiers de langue).
public enum WorldCategories {
    public static let french: [String: String] = [
        "auto": "Auto", "animation": "Animation", "business": "Économie", "classic": "Classiques", "comedy": "Humour",
        "cooking": "Cuisine", "culture": "Culture", "documentary": "Documentaires", "education": "Éducation",
        "entertainment": "Divertissement", "family": "Famille", "general": "Généraliste", "interactive": "Interactif",
        "kids": "Jeunesse", "legislative": "Parlement", "lifestyle": "Art de vivre", "movies": "Films", "music": "Musique",
        "news": "Info", "outdoor": "Plein air", "public": "Service public", "relax": "Détente", "religious": "Religion",
        "science": "Sciences", "series": "Séries", "shop": "Téléachat", "sports": "Sport", "travel": "Voyage",
        "weather": "Météo", "xxx": "Adulte", "undefined": "Non classée",
    ]

    /// Symbole SF Symbols d'une catégorie.
    public static func symbol(_ id: String) -> String {
        switch id {
        case "news": return "newspaper.fill"
        case "sports": return "sportscourt.fill"
        case "movies": return "film.fill"
        case "series": return "tv.fill"
        case "music": return "music.note"
        case "kids", "animation": return "figure.and.child.holdinghands"
        case "documentary", "science": return "atom"
        case "religious": return "building.columns.fill"
        case "cooking": return "fork.knife"
        case "travel", "outdoor": return "airplane"
        case "business": return "briefcase.fill"
        case "weather": return "cloud.sun.fill"
        case "shop": return "bag.fill"
        case "auto": return "car.fill"
        case "comedy", "entertainment": return "theatermasks.fill"
        case "education": return "graduationcap.fill"
        case "legislative": return "building.columns"
        case "culture", "classic": return "paintpalette.fill"
        default: return "play.tv.fill"
        }
    }
}

/// Test d'un flux : réponse HTTP correcte et début de playlist ou de vidéo.
public enum WorldProbe {
    public static func looksLikeStream(status: Int?, contentType: String?, head: Data) -> Bool {
        if let status, status >= 400 { return false }
        let type = (contentType ?? "").lowercased()
        let text = String(decoding: head.prefix(64), as: UTF8.self)
        return text.contains("#EXTM3U") || type.contains("mpegurl") || type.contains("video") || type.contains("mp2t")
            || type.contains("octet-stream") || head.first == 0x47
    }

    /// Lit le début du flux (au plus quelques kilo-octets) et dit s'il répond.
    public static func check(_ url: URL, timeout: TimeInterval = 8) async -> Bool {
        #if canImport(FoundationNetworking)
        return false // tests Linux : pas de lecture progressive
        #else
        var request = URLRequest(url: url, timeoutInterval: timeout)
        request.setValue(HTTP.userAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("bytes=0-2047", forHTTPHeaderField: "Range")
        do {
            let (bytes, response) = try await URLSession.shared.bytes(for: request)
            let http = response as? HTTPURLResponse
            var head = Data()
            for try await byte in bytes {
                head.append(byte)
                if head.count >= 512 { break }
            }
            return looksLikeStream(status: http?.statusCode, contentType: http?.value(forHTTPHeaderField: "Content-Type"), head: head)
        } catch {
            return false
        }
        #endif
    }
}

/// Construction de secours depuis l'API iptv-org (même résultat que scripts/world_build.py, sans test des flux).
public enum WorldAssembler {
    struct Channel: Decodable { var id: String; var name: String; var country: String?; var categories: [String]?; var is_nsfw: Bool?; var closed: String? }
    struct Stream: Decodable { var channel: String?; var url: String; var quality: String?; var labels: [String]? }
    struct Country: Decodable { var code: String; var name: String; var flag: String? }
    struct Category: Decodable { var id: String; var name: String }
    struct Blocked: Decodable { var channel: String }
    struct Logo: Decodable { var channel: String; var feed: String?; var url: String }

    static func score(_ s: Stream) -> Int {
        var v = s.url.hasPrefix("https://") ? 100 : 0
        if (s.labels ?? []).contains("Not 24/7") { v -= 30 }
        let q = ["2160p": 6, "1440p": 5, "1080p": 4, "1080i": 4, "720p": 3, "576p": 2, "576i": 2, "480p": 1, "360p": 0]
        return v + (q[s.quality ?? ""] ?? 1) * 5
    }

    public static func assemble(channels: Data, streams: Data, countries: Data, categories: Data, blocklist: Data, logos: Data) throws -> WorldCatalog {
        let decoder = JSONDecoder()
        let byID = Dictionary(try decoder.decode([Channel].self, from: channels).map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let blocked = Set(try decoder.decode([Blocked].self, from: blocklist).map(\.channel))
        var logoOf: [String: String] = [:]
        for l in try decoder.decode([Logo].self, from: logos) where l.feed == nil && logoOf[l.channel] == nil { logoOf[l.channel] = l.url }
        var best: [String: Stream] = [:]
        for s in try decoder.decode([Stream].self, from: streams) {
            guard let id = s.channel, let c = byID[id], c.closed == nil, !blocked.contains(id) else { continue }
            if let old = best[id], score(old) >= score(s) { continue }
            best[id] = s
        }
        var out: [WorldChannel] = best.compactMap { id, s in
            guard let c = byID[id] else { return nil }
            return WorldChannel(i: id, n: c.name, c: c.country ?? "", g: c.categories, o: logoOf[id], u: s.url, q: s.quality,
                                x: c.is_nsfw == true ? 1 : nil)
        }
        out.sort { ($0.c, $0.n.lowercased()) < ($1.c, $1.n.lowercased()) }
        let present = Set(out.map(\.c))
        return WorldCatalog(generated: ISO8601DateFormatter().string(from: Date()), checked: false,
                            countries: try decoder.decode([Country].self, from: countries).filter { present.contains($0.code) }.map { [$0.code, $0.name, $0.flag ?? ""] },
                            categories: try decoder.decode([Category].self, from: categories).map { [$0.id, $0.name] },
                            languages: [:], channels: out)
    }
}
