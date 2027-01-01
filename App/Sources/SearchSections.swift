import SwiftUI
import KastideoCore

/// Recherche globale rangée par type (Films, Séries, Direct, Mes vidéos) : Mac, iPhone / iPad et Apple TV.
/// Même classement que desktop/lib/core/search_sections.dart.
struct SearchSection: Identifiable {
    /// movie, series, live ou library.
    let id: String
    let title: String
    let items: [MediaItem]
    let total: Int
}

extension LibraryStore {
    /// `kinds` restreint la recherche (écran Films, Séries…) ; `libraryOnly` : seulement Mes vidéos.
    func searchSections(_ text: String, limit: Int = 30, kinds: Set<MediaKind>? = nil, libraryOnly: Bool = false) -> [SearchSection] {
        let key = text.kastideoSearchKey
        guard !key.isEmpty else { return [] }
        var out: [SearchSection] = []
        func add(_ id: String, _ title: String, _ source: [MediaItem]) {
            var found: [MediaItem] = []
            var total = 0
            for item in source where item.searchKey.contains(key) {
                total += 1
                if found.count < limit { found.append(item) }
            }
            if total > 0 { out.append(SearchSection(id: id, title: title, items: found, total: total)) }
        }
        if !libraryOnly {
            for (id, kind, title) in [("movie", MediaKind.movie, String(localized: "Films")),
                                      ("series", MediaKind.series, String(localized: "Séries")),
                                      ("live", MediaKind.live, String(localized: "Direct"))]
            where kinds == nil || kinds!.contains(kind) {
                add(id, title, items(for: .all(kind)).filter { !isLibraryItem($0) })
            }
        }
        if libraryOnly || kinds == nil { add("library", String(localized: "Mes vidéos"), libraryItems()) }
        return out
    }

    /// Tous les résultats d'une rangée (« Voir tout »).
    func searchAll(_ text: String, section: String) -> [MediaItem] {
        let key = text.kastideoSearchKey
        let source: [MediaItem]
        switch section {
        case "movie": source = items(for: .all(.movie)).filter { !isLibraryItem($0) }
        case "series": source = items(for: .all(.series)).filter { !isLibraryItem($0) }
        case "live": source = items(for: .all(.live))
        default: source = libraryItems()
        }
        return source.filter { $0.searchKey.contains(key) }
    }
}

/// Ligne d'infos sous un titre : « Film · 2026 · 4K · VOSTFR » puis la catégorie du fournisseur.
struct ItemTagsView: View {
    let item: MediaItem
    var compact = false

    var body: some View {
        let tags = ItemTags.make(item)
        VStack(alignment: .leading, spacing: 1) {
            Text(tags.line(kindLabel: String(localized: String.LocalizationValue(tags.kind))))
                .font(compact ? .caption2.weight(.semibold) : .caption.weight(.semibold))
                .foregroundStyle(.orange)
                .lineLimit(1)
            if !tags.category.isEmpty {
                Text(tags.category)
                    .font(compact ? .caption2 : .caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
