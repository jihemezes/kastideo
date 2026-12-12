import SwiftUI
import KastideoCore

/// Fil « Pour vous » de YouTube (Mac et iPhone/iPad) : Reprendre, Nouveautés de mes chaînes, Tendances, rangées
/// thématiques. Tout est calculé sur l'appareil (voir KastideoCore/YouTubeForYou.swift) ; seules les tendances et les
/// rangées thématiques passent par l'API (1 unité de quota par rangée, mises en cache 3 h).
@MainActor
@Observable
final class YouTubeFeedStore {
    static let shared = YouTubeFeedStore()

    private static let cacheKey = "youtube.forYou.cache.v1"
    private static let scoresKey = "youtube.themeScores"
    private static let hiddenKey = "youtube.hiddenThemes"

    struct Cached: Codable {
        var at: Date
        var videos: [YouTubeVideo]
    }

    private var cache: [String: Cached] = [:]
    private(set) var loading = false
    private(set) var error: String?
    /// Lectures lancées depuis chaque rangée thématique : les plus regardées remontent.
    private(set) var scores: [String: Int] = [:]
    private(set) var hidden: Set<String> = []

    private var youtube: YouTubeStore { YouTubeStore.shared }

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Self.cacheKey), let saved = try? JSONDecoder().decode([String: Cached].self, from: data) { cache = saved }
        scores = defaults.dictionary(forKey: Self.scoresKey) as? [String: Int] ?? [:]
        hidden = Set(defaults.stringArray(forKey: Self.hiddenKey) ?? [])
    }

    // MARK: Clé

    /// Clé partagée de Kastideo, injectée à la compilation par la CI (secret YOUTUBE_API_KEY) ; vide si absente.
    static let sharedKey: String = {
        let raw = (Bundle.main.object(forInfoDictionaryKey: "KastideoYouTubeKey") as? String ?? "").trimmingCharacters(in: .whitespaces)
        return raw.hasPrefix("$(") ? "" : raw
    }()

    /// La clé personnelle si elle existe, sinon celle de Kastideo.
    var effectiveKey: String { youtube.hasKey ? youtube.apiKey : Self.sharedKey }
    var hasAnyKey: Bool { !effectiveKey.trimmingCharacters(in: .whitespaces).isEmpty }
    var region: String { YouTubeForYou.region(from: Locale.current.region?.identifier) }

    // MARK: Rangées

    var resume: [YouTubeVideo] {
        let points = youtube.progress.mapValues { YouTubeForYou.Point(t: $0.t, d: $0.d, at: $0.at) }
        return YouTubeForYou.resume(known: youtube.history + youtube.watchLater + youtube.favorites, progress: points)
    }

    var newVideos: [YouTubeVideo] {
        YouTubeForYou.newVideos(channels: youtube.channels, feeds: youtube.feeds, history: youtube.history)
    }

    var trending: [YouTubeVideo] { cache[key(nil)]?.videos ?? [] }
    var themes: [YouTubeTheme] { YouTubeForYou.orderedThemes(scores: scores, hidden: hidden) }
    func videos(of theme: YouTubeTheme) -> [YouTubeVideo] { cache[key(theme.id)]?.videos ?? [] }

    private func key(_ category: String?) -> String { "\(region):\(category ?? "all")" }

    // MARK: Chargement

    /// Recharge les flux des chaînes puis les tendances et les thèmes dont le cache a expiré (tout avec `force`).
    func refresh(force: Bool = false) async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        await youtube.refreshFeeds(force: force)
        guard hasAnyKey else { return }
        let client = YouTubeClient(apiKey: effectiveKey)
        let region = self.region
        let wanted: [String?] = [nil] + themes.map(\.id)
        let stale = wanted.filter { category in
            force || cache[key(category)].map { Date().timeIntervalSince($0.at) > YouTubeForYou.cacheLifetime } ?? true
        }
        guard !stale.isEmpty else { return }
        error = nil
        await withTaskGroup(of: (String?, Result<[YouTubeVideo], Error>).self) { group in
            for category in stale {
                group.addTask {
                    do { return (category, .success(try await client.trending(region: region, category: category))) }
                    catch { return (category, .failure(error)) }
                }
            }
            for await (category, result) in group {
                switch result {
                case .success(let videos):
                    // Une catégorie absente dans ce pays renvoie une liste vide : la rangée disparaît simplement.
                    cache[key(category)] = Cached(at: Date(), videos: videos)
                case .failure(let failure):
                    if let apiError = failure as? YouTubeError, case .api(let code, let text) = apiError {
                        error = code == 403
                            ? String(localized: "Quota du jour atteint ou clé refusée par Google. Ajoutez votre propre clé dans les réglages YouTube.")
                            : String(localized: "Erreur de l'API YouTube : ") + text
                    } else if category == nil {
                        error = String(localized: "Tendances indisponibles : ") + failure.localizedDescription
                    }
                }
            }
        }
        UserDefaults.standard.set(try? JSONEncoder().encode(cache), forKey: Self.cacheKey)
    }

    // MARK: Habitudes

    func played(from theme: YouTubeTheme) {
        scores[theme.id, default: 0] += 1
        UserDefaults.standard.set(scores, forKey: Self.scoresKey)
    }

    func hide(_ theme: YouTubeTheme) {
        hidden.insert(theme.id)
        UserDefaults.standard.set(Array(hidden), forKey: Self.hiddenKey)
    }

    func showAllThemes() {
        hidden = []
        UserDefaults.standard.set([String](), forKey: Self.hiddenKey)
    }

    /// Oublie les habitudes (ordre des thèmes) et vide le cache.
    func reset() {
        scores = [:]
        cache = [:]
        UserDefaults.standard.removeObject(forKey: Self.scoresKey)
        UserDefaults.standard.removeObject(forKey: Self.cacheKey)
    }
}
