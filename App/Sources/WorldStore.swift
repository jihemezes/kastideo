import SwiftUI
import KastideoCore

/// Chaînes du monde (base libre iptv-org) : source à activer dans Réglages > Sources ; ajoute la tuile
/// « Chaînes du monde » à l'accueil. Liste préparée chaque nuit par GitHub Actions (flux testés), cache de 24 h,
/// secours direct depuis l'API iptv-org ; test complémentaire des chaînes affichées depuis l'appareil.
/// Commun à macOS, iOS et tvOS (même logique que desktop/lib/core/world_tv.dart).
@MainActor
@Observable
final class WorldStore {
    static let shared = WorldStore()

    enum Live { case online, offline, unknown }

    private enum Keys {
        static let enabled = "world.enabled"
        static let showOffline = "world.showOffline"
        static let checkOnDevice = "world.checkOnDevice"
        static let country = "world.country"
        static let checks = "world.checks.v1"
        static let myCountries = "world.myCountries"
    }

    /// « Mes pays » : pays affichés dans la colonne et dans les listes par catégorie ou par langue. Vide = tous.
    var myCountries: Set<String> = Set(UserDefaults.standard.stringArray(forKey: Keys.myCountries) ?? []) {
        didSet { UserDefaults.standard.set(Array(myCountries).sorted(), forKey: Keys.myCountries) }
    }

    func isMine(_ code: String) -> Bool { myCountries.contains(code) }

    func toggleMine(_ code: String) {
        if myCountries.contains(code) { myCountries.remove(code) } else { myCountries.insert(code) }
        if !myCountries.isEmpty, !myCountries.contains(country), let first = myCountries.sorted().first { country = first }
    }

    private static let maxAge: TimeInterval = 24 * 3600

    var enabled: Bool {
        didSet {
            UserDefaults.standard.set(enabled, forKey: Keys.enabled)
            if enabled, !isLoaded { Task { await refresh() } }
            NotificationCenter.default.post(name: .kastideoWorldChanged, object: nil)
        }
    }
    var showOffline: Bool { didSet { UserDefaults.standard.set(showOffline, forKey: Keys.showOffline) } }
    var checkOnDevice: Bool { didSet { UserDefaults.standard.set(checkOnDevice, forKey: Keys.checkOnDevice) } }
    /// Dernier pays ouvert (France par défaut).
    var country: String { didSet { UserDefaults.standard.set(country, forKey: Keys.country) } }

    private(set) var channels: [WorldChannel] = []
    private(set) var countries: [WorldCountry] = []
    private(set) var categoryNames: [String: String] = [:]
    private(set) var languageNames: [String: String] = [:]
    private(set) var generated: Date?
    private(set) var loading = false
    private(set) var error: String?
    private(set) var checking: Set<String> = []
    private var checks: [String: (ok: Bool, at: Date)] = [:]
    private var countryByCode: [String: WorldCountry] = [:]

    var isLoaded: Bool { !channels.isEmpty }

    private init() {
        let defaults = UserDefaults.standard
        enabled = defaults.bool(forKey: Keys.enabled)
        showOffline = defaults.bool(forKey: Keys.showOffline)
        checkOnDevice = defaults.object(forKey: Keys.checkOnDevice) as? Bool ?? true
        country = defaults.string(forKey: Keys.country) ?? "FR"
        if let saved = defaults.dictionary(forKey: Keys.checks) as? [String: [Double]] {
            let limit = Date().addingTimeInterval(-Self.maxAge)
            for (id, value) in saved where value.count == 2 {
                let at = Date(timeIntervalSince1970: value[1])
                if at > limit { checks[id] = (value[0] == 1, at) }
            }
        }
    }

    /// À appeler au lancement : charge la liste si la source est activée.
    func start() {
        if enabled, !isLoaded { Task { await refresh() } }
    }

    private var cacheURL: URL {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("world.json")
    }

    /// Charge la liste (cache de 24 h, sinon téléchargement). `force` : ignore le cache.
    func refresh(force: Bool = false) async {
        guard !loading else { return }
        loading = true
        error = nil
        defer { loading = false }
        let file = cacheURL
        do {
            var data: Data?
            if !force, let attributes = try? FileManager.default.attributesOfItem(atPath: file.path),
               let date = attributes[.modificationDate] as? Date, Date().timeIntervalSince(date) < Self.maxAge {
                data = try? Data(contentsOf: file)
            }
            if data == nil {
                do {
                    let fresh = try await HTTP.get(WorldCatalog.dataURL, timeout: 60)
                    _ = try WorldCatalog.decode(fresh)
                    data = fresh
                } catch {
                    PlaybackLog.shared.note("Chaînes du monde : liste préparée injoignable (\(error.localizedDescription)), construction depuis iptv-org", topic: .sources)
                    data = try await Self.buildFromAPI()
                }
                try? data?.write(to: file, options: .atomic)
            }
            guard let data else { return }
            apply(try await Task.detached { try WorldCatalog.decode(data) }.value)
        } catch {
            if !isLoaded, let old = try? Data(contentsOf: file), let catalog = try? WorldCatalog.decode(old) {
                apply(catalog)
            } else if !isLoaded {
                self.error = error.localizedDescription
            }
            PlaybackLog.shared.note("Chaînes du monde : \(error.localizedDescription)", topic: .sources)
        }
    }

    private static func buildFromAPI() async throws -> Data {
        @Sendable func get(_ name: String) async throws -> Data {
            try await HTTP.get(WorldCatalog.apiBase.appendingPathComponent("\(name).json"), timeout: 120)
        }
        async let channels = get("channels")
        async let streams = get("streams")
        async let countries = get("countries")
        async let categories = get("categories")
        async let blocklist = get("blocklist")
        async let logos = get("logos")
        let parts = try await (channels, streams, countries, categories, blocklist, logos)
        return try await Task.detached {
            let catalog = try WorldAssembler.assemble(channels: parts.0, streams: parts.1, countries: parts.2,
                                                      categories: parts.3, blocklist: parts.4, logos: parts.5)
            return try JSONEncoder().encode(catalog)
        }.value
    }

    private func apply(_ catalog: WorldCatalog) {
        channels = catalog.channels
        countries = catalog.countryList
        countryByCode = Dictionary(countries.map { ($0.code, $0) }, uniquingKeysWith: { a, _ in a })
        categoryNames = catalog.categoryNames
        languageNames = catalog.languages ?? [:]
        generated = catalog.generatedDate
        NotificationCenter.default.post(name: .kastideoWorldChanged, object: nil)
    }

    /// Pays couverts par les guides xmltvfr.fr : leurs chaînes du monde reçoivent un programme TV.
    static let guideCountries: Set<String> = ["FR", "BE", "CH", "LU", "MC"]

    /// Chaînes du monde à rapprocher du guide TV (pays francophones couverts par xmltvfr.fr).
    var guideItems: [MediaItem] {
        guard enabled else { return [] }
        return channels.filter { Self.guideCountries.contains($0.c) && !$0.isAdult }.compactMap(mediaItem)
    }

    /// Catégorie spéciale de la grille du Guide TV qui affiche les chaînes du monde (Mac, iPhone/iPad, Apple TV).
    static var guideCategory: String { "🌍 " + String(localized: "Chaînes du monde") }

    /// Rubrique à proposer dans le guide : chaînes du monde activées et au moins une avec programme.
    func showsGuideCategory(epg: EPGIndex) -> Bool { enabled && guideItems.contains { epg.hasProgrammes(for: $0.epgID) } }

    /// Chaînes du monde ayant un programme, pour la grille du guide (pays courant d'abord).
    func guideChannels(epg: EPGIndex) -> [MediaItem] {
        let current = country
        return guideItems
            .filter { epg.hasProgrammes(for: $0.epgID) }
            .sorted { a, b in
                if (a.country == current) != (b.country == current) { return a.country == current }
                return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
            }
    }

    // MARK: Affichage

    func country(_ code: String) -> WorldCountry? { countryByCode[code] }

    func categoryLabel(_ id: String) -> String {
        if let french = WorldCategories.french[id] { return String(localized: String.LocalizationValue(french)) }
        return categoryNames[id] ?? id
    }

    func languageName(_ code: String) -> String { languageNames[code] ?? code }

    func live(_ channel: WorldChannel) -> Live {
        if let checked = checks[channel.i] { return checked.ok ? .online : .offline }
        if let listed = channel.listedLive { return listed ? .online : .offline }
        return .unknown
    }

    func isChecking(_ channel: WorldChannel) -> Bool { checking.contains(channel.i) }

    /// Hors ligne masquées sauf réglage contraire ; contenus adultes selon le réglage « adult.show ».
    func isVisible(_ channel: WorldChannel) -> Bool {
        if channel.isAdult, !UserDefaults.standard.bool(forKey: "adult.show") { return false }
        return showOffline || live(channel) != .offline
    }

    /// En ligne d'abord, puis non testées, puis hors ligne ; ordre alphabétique ensuite.
    func sorted(_ list: [WorldChannel]) -> [WorldChannel] {
        func rank(_ c: WorldChannel) -> Int {
            switch live(c) { case .online: 0; case .unknown: 1; case .offline: 2 }
        }
        return list.sorted { rank($0) != rank($1) ? rank($0) < rank($1) : $0.n.localizedCaseInsensitiveCompare($1.n) == .orderedAscending }
    }

    func mediaItem(_ channel: WorldChannel) -> MediaItem? {
        channel.mediaItem(countryName: country(channel.c)?.name)
    }

    /// Catégories pour la MultiVue : favoris, pays courant, puis les autres pays (chaînes visibles).
    func liveCategories(isFavorite: (String) -> Bool) -> [LiveCategory] {
        let visible = channels.filter(isVisible)
        var result: [LiveCategory] = []
        let favorites = visible.filter { isFavorite($0.itemID) }.compactMap(mediaItem)
        if !favorites.isEmpty { result.append(LiveCategory(name: String(localized: "Favoris"), items: favorites)) }
        var byCountry: [String: [MediaItem]] = [:]
        for c in visible { if let item = mediaItem(c) { byCountry[c.c, default: []].append(item) } }
        let current: String = country
        let codes = byCountry.keys.sorted { a, b in
            if a == current { return true }
            if b == current { return false }
            return (self.country(a)?.name ?? a).localizedCompare(self.country(b)?.name ?? b) == .orderedAscending
        }
        for code in codes { result.append(LiveCategory(name: self.country(code)?.name ?? code, items: byCountry[code] ?? [])) }
        return result
    }

    /// Liste affichée au moment de la lecture : sert au zapping (jamais les chaînes d'un abonnement).
    var zapChannels: [WorldChannel] = []
    var zapItems: [MediaItem] { zapChannels.compactMap(mediaItem) }

    /// Journal : adresse réellement lue (jamais un abonnement).
    func logPlay(_ item: MediaItem) {
        PlaybackLog.shared.note("Chaînes du monde : « \(item.name) » lue depuis \(item.streamURL?.host ?? "?") (flux public iptv-org, aucun abonnement utilisé)", topic: .playback)
    }

    // MARK: Test depuis l'appareil

    /// Teste les chaînes données (6 à la fois), sauf celles testées depuis moins de 24 h.
    func check(_ list: [WorldChannel]) {
        guard checkOnDevice else { return }
        let todo = list.filter { checks[$0.i] == nil && !checking.contains($0.i) }
        guard !todo.isEmpty else { return }
        checking.formUnion(todo.map(\.i))
        // 6 tests à la fois : chaque file traite une chaîne sur six.
        for lane in 0..<6 {
            let slice = stride(from: lane, to: todo.count, by: 6).map { todo[$0] }
            guard !slice.isEmpty else { continue }
            Task {
                for channel in slice {
                    var ok = false
                    if let url = URL(string: channel.u) { ok = await WorldProbe.check(url) }
                    checking.remove(channel.i)
                    checks[channel.i] = (ok, Date())
                }
                saveChecks()
            }
        }
    }

    /// Oublie les tests faits sur l'appareil (bouton « Retester »).
    func forgetChecks(_ list: [WorldChannel]) {
        for c in list { checks[c.i] = nil }
        saveChecks()
    }

    private func saveChecks() {
        let value = checks.mapValues { [$0.ok ? 1.0 : 0.0, $0.at.timeIntervalSince1970] }
        UserDefaults.standard.set(value, forKey: Keys.checks)
    }

    // MARK: Lecture et favoris

    /// Garde l'élément pour les favoris et les récents du Direct, puis le renvoie.
    @discardableResult
    func remember(_ channel: WorldChannel, in store: LibraryStore) -> MediaItem? {
        guard let item = mediaItem(channel) else { return nil }
        store.rememberExtra(item)
        return item
    }

    func toggleFavorite(_ channel: WorldChannel, in store: LibraryStore) {
        guard remember(channel, in: store) != nil else { return }
        store.toggleFavorite(channel.itemID)
    }
}

/// Façon de parcourir les chaînes du monde (commun aux trois plateformes).
enum WorldMode: String, CaseIterable, Identifiable {
    case countries, categories, languages, favorites
    var id: String { rawValue }
    var title: String {
        switch self {
        case .countries: String(localized: "Pays")
        case .categories: String(localized: "Catégories")
        case .languages: String(localized: "Langues")
        case .favorites: String(localized: "Favoris")
        }
    }
    var symbol: String {
        switch self {
        case .countries: "flag.fill"
        case .categories: "square.grid.2x2.fill"
        case .languages: "character.bubble.fill"
        case .favorites: "star.fill"
        }
    }
}

/// Entrée de la colonne de gauche (pays, catégorie ou langue) ou d'une pastille de catégorie.
struct WorldSideEntry: Identifiable, Hashable {
    let key: String
    let name: String
    let count: Int
    var id: String { key }
}

/// Sélection courante (mode, pays, catégorie, langue, recherche) et calcul des listes, partagée par les vues.
@MainActor
@Observable
final class WorldBrowserModel {
    static let shared = WorldBrowserModel()

    var mode: WorldMode = .countries
    /// « Tous les pays » : revoir temporairement la liste complète malgré « Mes pays » (non mémorisé).
    var showAllCountries = false
    var category: String?
    var language: String?
    var query = ""

    private var world: WorldStore { .shared }

    /// Entrées de la colonne de gauche : (clé, nom, nombre).
    /// Filtre « Mes pays » (sauf pendant « Tous les pays ») : vide = tous les pays.
    private var countryFilter: Set<String>? { world.myCountries.isEmpty || showAllCountries ? nil : world.myCountries }

    func sideEntries() -> [WorldSideEntry] {
        var visible = world.channels.filter(world.isVisible)
        if mode != .countries, let mine = countryFilter { visible = visible.filter { mine.contains($0.c) } }
        switch mode {
        case .countries:
            var counts: [String: Int] = [:]
            for c in visible { counts[c.c, default: 0] += 1 }
            let mine = world.myCountries
            return world.countries.filter { counts[$0.code, default: 0] > 0 && (countryFilter?.contains($0.code) ?? true) }
                .sorted { a, b in
                    // Mes pays en tête (les plus fournis d'abord), puis les autres par ordre alphabétique (France d'abord).
                    let ma = mine.contains(a.code), mb = mine.contains(b.code)
                    if ma != mb { return ma }
                    if ma { return counts[a.code, default: 0] > counts[b.code, default: 0] }
                    if mine.isEmpty, a.code == "FR" || b.code == "FR" { return a.code == "FR" }
                    return a.name.localizedCompare(b.name) == .orderedAscending
                }
                .map { WorldSideEntry(key: $0.code, name: $0.name, count: counts[$0.code] ?? 0) }
        case .categories:
            var counts: [String: Int] = [:]
            for c in visible { for g in c.categories { counts[g, default: 0] += 1 } }
            return counts.keys.map { WorldSideEntry(key: $0, name: world.categoryLabel($0), count: counts[$0] ?? 0) }
                .sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .languages:
            var counts: [String: Int] = [:]
            for c in visible { for l in c.languages { counts[l, default: 0] += 1 } }
            return counts.keys.map { WorldSideEntry(key: $0, name: world.languageName($0), count: counts[$0] ?? 0) }.sorted { $0.count > $1.count }
        case .favorites:
            return []
        }
    }

    func isSelected(_ key: String) -> Bool {
        switch mode {
        case .countries: world.country == key
        case .categories: category == key
        case .languages: language == key
        case .favorites: false
        }
    }

    func select(_ key: String) {
        query = ""
        switch mode {
        case .countries:
            world.country = key
            category = nil
        case .categories: category = key
        case .languages: language = key
        case .favorites: break
        }
    }

    /// Catégories présentes dans le pays courant (pastilles), les plus fournies d'abord.
    func countryCategories() -> [WorldSideEntry] {
        var counts: [String: Int] = [:]
        for c in world.channels where c.c == world.country && world.isVisible(c) {
            for g in c.categories { counts[g, default: 0] += 1 }
        }
        return counts.map { WorldSideEntry(key: $0.key, name: world.categoryLabel($0.key), count: $0.value) }.sorted { $0.count > $1.count }
    }

    func channels(favorites: (String) -> Bool) -> [WorldChannel] {
        var visible = world.channels.filter(world.isVisible)
        if mode == .categories || mode == .languages, let mine = countryFilter { visible = visible.filter { mine.contains($0.c) } }
        let q = query.trimmingCharacters(in: .whitespaces)
        let list: [WorldChannel]
        if !q.isEmpty {
            list = visible.filter { $0.n.localizedCaseInsensitiveContains(q) }
        } else {
            switch mode {
            case .countries:
                list = visible.filter { $0.c == world.country && (category == nil || $0.categories.contains(category!)) }
            case .categories:
                list = category.map { cat in visible.filter { $0.categories.contains(cat) } } ?? []
            case .languages:
                list = language.map { lang in visible.filter { $0.languages.contains(lang) } } ?? []
            case .favorites:
                list = visible.filter { favorites($0.itemID) }
            }
        }
        return world.sorted(list)
    }

    var title: String {
        if !query.trimmingCharacters(in: .whitespaces).isEmpty { return String(localized: "Recherche") }
        switch mode {
        case .countries: return world.country(world.country)?.name ?? world.country
        case .categories: return category.map(world.categoryLabel) ?? String(localized: "Choisissez une catégorie")
        case .languages: return language.map(world.languageName) ?? String(localized: "Choisissez une langue")
        case .favorites: return String(localized: "Favoris")
        }
    }

    /// « 205 chaînes · 161 en ligne · liste du 08/12 · iptv-org »
    func status(_ list: [WorldChannel]) -> String {
        let online = list.filter { world.live($0) == .online }.count
        let testing = list.filter(world.isChecking).count
        var parts = ["\(list.count) " + String(localized: list.count == 1 ? "chaîne" : "chaînes"),
                     "\(online) " + String(localized: "en ligne")]
        if testing > 0 { parts.append(String(localized: "test en cours") + " (\(testing))") }
        if let date = world.generated { parts.append(String(localized: "liste du") + " " + date.formatted(.dateTime.day().month(.twoDigits))) }
        parts.append("iptv-org")
        return parts.joined(separator: " · ")
    }
}

/// Drapeau d'un pays (image flagcdn, emoji en secours).
struct WorldFlag: View {
    let country: WorldCountry?
    var height: CGFloat = 16

    var body: some View {
        if let country {
            AsyncImage(url: country.flagURL) { phase in
                if let image = phase.image {
                    image.resizable().aspectRatio(contentMode: .fill)
                } else {
                    Text(country.flag).font(.system(size: height * 0.8))
                }
            }
            .frame(width: height * 4 / 3, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 3))
        } else {
            Image(systemName: "globe").frame(width: height * 4 / 3, height: height)
        }
    }
}

/// Pastille d'état : vert en ligne, gris hors ligne, orange en cours de test, contour si non testée.
struct WorldLiveDot: View {
    let channel: WorldChannel
    var size: CGFloat = 8

    var body: some View {
        let world = WorldStore.shared
        let state = world.live(channel)
        let testing = world.isChecking(channel)
        let color: Color = testing ? .orange : state == .online ? .green : state == .offline ? .gray : .clear
        Circle()
            .fill(color)
            .overlay(Circle().stroke(state == .unknown && !testing ? Color.secondary : color, lineWidth: 1.2))
            .frame(width: size, height: size)
            #if !os(tvOS)
            .help(testing ? String(localized: "Test en cours")
                  : state == .online ? String(localized: "En ligne")
                  : state == .offline ? String(localized: "Hors ligne") : String(localized: "Non testée"))
            #endif
    }
}

extension Notification.Name {
    /// Chaînes du monde activées, désactivées ou rechargées (le guide TV doit les rapprocher à nouveau).
    static let kastideoWorldChanged = Notification.Name("kastideo.world.changed")
}

/// « Mes pays » : pays à afficher dans les Chaînes du monde (cochés) ; aucun coché = tous les pays.
/// Mac, iPhone / iPad et Apple TV.
struct WorldMyCountriesList: View {
    @Bindable private var world = WorldStore.shared
    @State private var filter = ""

    var body: some View {
        let mine = world.myCountries
        let list = world.countries
            .filter { filter.isEmpty || $0.name.localizedCaseInsensitiveContains(filter) }
            .sorted { a, b in mine.contains(a.code) != mine.contains(b.code) ? mine.contains(a.code) : a.name.localizedCompare(b.name) == .orderedAscending }
        List {
            Section {
                Text("Cochez les pays qui vous intéressent : les autres disparaissent de la colonne des pays et des listes par catégorie ou par langue. Aucun pays coché : tous sont affichés.")
                    .font(.caption).foregroundStyle(.secondary)
                if !mine.isEmpty {
                    Button("Tout décocher (afficher tous les pays)") { world.myCountries = [] }
                }
            }
            ForEach(list, id: \.code) { country in
                Button {
                    world.toggleMine(country.code)
                } label: {
                    HStack(spacing: 12) {
                        WorldFlag(country: country)
                        Text(country.name)
                        Spacer()
                        if mine.contains(country.code) { Image(systemName: "checkmark").foregroundStyle(Color.accentColor) }
                    }
                    .frame(minHeight: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        #if !os(tvOS)
        .searchable(text: $filter, prompt: Text("Rechercher un pays"))
        #endif
    }
}
