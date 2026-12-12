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
    private static let watchedKey = "youtube.watched"
    private static let notInterestedKey = "youtube.notInterested"
    private static let blockedKey = "youtube.blockedChannels"
    private static let suggestKey = "youtube.forYou.suggest.v1"

    /// Une rangée « Parce que vous avez regardé… » : la vidéo de départ et les résultats de la recherche tirée de son titre.
    struct Suggestion: Codable, Identifiable {
        var at: Date
        var seed: YouTubeVideo
        var videos: [YouTubeVideo]
        var id: String { seed.id }
    }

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
    /// Vidéos vues à 70 % au moins (point de départ des suggestions), la plus récente en dernier.
    private(set) var watched: [String] = []
    private(set) var notInterested: [String] = []
    /// Chaînes à ne plus proposer (noms affichés ; la comparaison ignore la casse).
    private(set) var blockedChannels: [String] = []
    private var suggestionCache: [String: Suggestion] = [:]

    private var youtube: YouTubeStore { YouTubeStore.shared }

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Self.cacheKey), let saved = try? JSONDecoder().decode([String: Cached].self, from: data) { cache = saved }
        scores = defaults.dictionary(forKey: Self.scoresKey) as? [String: Int] ?? [:]
        hidden = Set(defaults.stringArray(forKey: Self.hiddenKey) ?? [])
        watched = defaults.stringArray(forKey: Self.watchedKey) ?? []
        notInterested = defaults.stringArray(forKey: Self.notInterestedKey) ?? []
        blockedChannels = defaults.stringArray(forKey: Self.blockedKey) ?? []
        if let data = defaults.data(forKey: Self.suggestKey), let saved = try? JSONDecoder().decode([String: Suggestion].self, from: data) {
            suggestionCache = saved
        }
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

    private var blockedSet: Set<String> { Set(blockedChannels.map { $0.lowercased() }) }

    private func clean(_ videos: [YouTubeVideo], excluding: Set<String> = []) -> [YouTubeVideo] {
        YouTubeForYou.filter(videos, notInterested: Set(notInterested), blockedChannels: blockedSet, excluding: excluding)
    }

    var newVideos: [YouTubeVideo] {
        clean(YouTubeForYou.newVideos(channels: youtube.channels, feeds: youtube.feeds, history: youtube.history))
    }

    var trending: [YouTubeVideo] { clean(cache[key(nil)]?.videos ?? []) }
    var themes: [YouTubeTheme] { YouTubeForYou.orderedThemes(scores: scores, hidden: hidden) }
    func videos(of theme: YouTubeTheme) -> [YouTubeVideo] { clean(cache[key(theme.id)]?.videos ?? []) }

    /// Suggestions affichables : uniquement avec une clé personnelle (une recherche coûte 100 unités de quota).
    var canSuggest: Bool { youtube.hasKey }

    private var seeds: [YouTubeVideo] {
        YouTubeForYou.seeds(favorites: youtube.favorites, history: youtube.history, watched: Set(watched))
    }

    /// Rangées « Parce que vous avez regardé… », sans la vidéo de départ ni les vidéos déjà vues.
    var suggestions: [Suggestion] {
        guard canSuggest else { return [] }
        let seen = Set(youtube.history.map(\.id))
        return seeds.compactMap { seed in
            guard var row = suggestionCache[seed.id] else { return nil }
            row.videos = clean(row.videos, excluding: seen.union([seed.id]))
            return row.videos.isEmpty ? nil : row
        }
    }

    /// Chaînes qui reviennent dans les tendances, les thèmes et les suggestions sans être suivies.
    var discover: [YouTubeDiscovery] {
        let pool = (cache[key(nil)]?.videos ?? []) + themes.flatMap { cache[key($0.id)]?.videos ?? [] } + suggestions.flatMap(\.videos)
        return YouTubeForYou.discover(pool: pool, followed: youtube.channels, blockedChannels: blockedSet)
    }

    private func key(_ category: String?) -> String { "\(region):\(category ?? "all")" }

    // MARK: Chargement

    /// Recharge les flux des chaînes puis les tendances et les thèmes dont le cache a expiré (tout avec `force`).
    func refresh(force: Bool = false) async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        await youtube.refreshFeeds(force: force)
        await refreshSuggestions(force: force)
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

    /// Une recherche par vidéo de départ et par jour au plus, et seulement avec la clé personnelle.
    private func refreshSuggestions(force: Bool) async {
        guard canSuggest else { return }
        let client = YouTubeClient(apiKey: youtube.apiKey)
        let current = seeds
        for seed in current {
            if !force, let row = suggestionCache[seed.id], Date().timeIntervalSince(row.at) < YouTubeForYou.suggestionLifetime { continue }
            guard let query = YouTubeForYou.searchQuery(from: seed.title) else { continue }
            do {
                let page = try await client.search(query)
                suggestionCache[seed.id] = Suggestion(at: Date(), seed: seed, videos: page.videos)
            } catch {
                if let apiError = error as? YouTubeError, case .api(let code, _) = apiError, code == 403 {
                    self.error = String(localized: "Quota du jour atteint ou clé refusée par Google. Ajoutez votre propre clé dans les réglages YouTube.")
                    break
                }
            }
        }
        // On ne garde que les rangées des vidéos de départ actuelles.
        let keep = Set(current.map(\.id))
        suggestionCache = suggestionCache.filter { keep.contains($0.key) }
        UserDefaults.standard.set(try? JSONEncoder().encode(suggestionCache), forKey: Self.suggestKey)
    }

    // MARK: Retours

    /// Appelé par la lecture : une vidéo vue à 70 % au moins peut servir de point de départ aux suggestions.
    func markWatched(_ id: String) {
        guard watched.last != id else { return }
        watched.removeAll { $0 == id }
        watched.append(id)
        if watched.count > 300 { watched.removeFirst(watched.count - 300) }
        UserDefaults.standard.set(watched, forKey: Self.watchedKey)
    }

    /// « Pas intéressé » : la vidéo quitte le fil et ne sert plus de point de départ.
    func markNotInterested(_ video: YouTubeVideo) {
        guard !notInterested.contains(video.id) else { return }
        notInterested.append(video.id)
        if notInterested.count > 500 { notInterested.removeFirst(notInterested.count - 500) }
        watched.removeAll { $0 == video.id }
        suggestionCache[video.id] = nil
        UserDefaults.standard.set(notInterested, forKey: Self.notInterestedKey)
        UserDefaults.standard.set(watched, forKey: Self.watchedKey)
    }

    /// « Ne plus proposer cette chaîne » (réversible dans les réglages YouTube).
    func block(channel name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !blockedSet.contains(trimmed.lowercased()) else { return }
        blockedChannels.append(trimmed)
        UserDefaults.standard.set(blockedChannels, forKey: Self.blockedKey)
    }

    func unblock(channel name: String) {
        blockedChannels.removeAll { $0.lowercased() == name.lowercased() }
        UserDefaults.standard.set(blockedChannels, forKey: Self.blockedKey)
    }

    /// Suit une chaîne proposée dans « Chaînes à découvrir ».
    func follow(_ discovery: YouTubeDiscovery) async {
        _ = try? await youtube.follow(source: .channel(discovery.channel.id))
        await youtube.refreshFeeds(force: false)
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

    /// Oublie les habitudes (ordre des thèmes, vidéos vues, « Pas intéressé ») et vide les caches. Les chaînes à ne
    /// plus proposer restent : elles se gèrent une par une dans les réglages.
    func reset() {
        scores = [:]
        cache = [:]
        watched = []
        notInterested = []
        suggestionCache = [:]
        for key in [Self.scoresKey, Self.cacheKey, Self.watchedKey, Self.notInterestedKey, Self.suggestKey] {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}

/// Liste des chaînes à ne plus proposer, chacune réautorisable (réglages YouTube, Mac et iPhone/iPad).
struct BlockedYouTubeChannelsView: View {
    private let feed = YouTubeFeedStore.shared

    var body: some View {
        let list = List {
            ForEach(feed.blockedChannels, id: \.self) { name in
                HStack {
                    Text(name)
                    Spacer()
                    Button("Réautoriser") { withAnimation { feed.unblock(channel: name) } }
                        .frame(minHeight: 44)
                }
            }
        }
        #if os(iOS)
        list.navigationTitle("Chaînes à ne plus proposer")
        #else
        list.frame(minHeight: 120, maxHeight: 220)
        #endif
    }
}
