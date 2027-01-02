import SwiftUI
import KastideoCore

/// Une option d'une liste de choix.
struct TVOption<Value: Hashable>: Identifiable {
    let value: Value
    let label: String
    var id: String { label }
}

/// Liste lisible (une option par ligne, coche sur le choix actuel) : remplace les sélecteurs en boutons minuscules.
struct TVChoiceList<Value: Hashable>: View {
    let title: String
    let options: [TVOption<Value>]
    @Binding var selection: Value
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            ForEach(Array(options.enumerated()), id: \.offset) { _, option in
                Button {
                    selection = option.value
                    dismiss()
                } label: {
                    HStack {
                        TVMarqueeText(option.label)
                        Spacer()
                        if option.value == selection { Image(systemName: "checkmark.circle.fill").foregroundStyle(TVPalette.orange) }
                    }
                }
            }
        }
        .navigationTitle(title)
    }
}

/// Ligne de réglages : titre + valeur actuelle ; ouvre la liste de choix.
struct TVChoiceRow<Value: Hashable>: View {
    let title: String
    let options: [TVOption<Value>]
    @Binding var selection: Value

    var body: some View {
        NavigationLink {
            TVChoiceList(title: title, options: options, selection: $selection)
        } label: {
            HStack {
                Text(title)
                Spacer()
                Text(options.first { $0.value == selection }?.label ?? "").foregroundStyle(.secondary)
            }
        }
    }
}

/// Bouton « Catégorie : … » qui ouvre une fenêtre avec toutes les catégories (Direct, Films, Séries).
struct TVCategoryButton: View {
    let title: String
    let options: [TVOption<TVScope>]
    @Binding var selection: TVScope
    @State private var showing = false

    var body: some View {
        Button { showing = true } label: {
            Label {
                TVMarqueeText(title, font: .callout.weight(.semibold))
            } icon: {
                Image(systemName: "line.3.horizontal.decrease.circle")
            }
        }
        .sheet(isPresented: $showing) {
            NavigationStack {
                TVChoiceList(title: String(localized: "Catégorie"), options: options, selection: $selection)
            }
        }
    }
}

/// Recherche dans les chaînes, films, séries et Mes vidéos : une rangée par type (Films, Séries, Direct, Mes vidéos),
/// avec sous chaque vignette le titre complet (défile quand elle est choisie), le type, l'année, la qualité, la langue
/// et la catégorie du fournisseur. `kinds` / `libraryOnly` : recherche limitée à l'écran d'où elle est ouverte.
struct TVSearchView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(PlaybackController.self) private var playback
    @Environment(TVUI.self) private var ui
    var kinds: Set<MediaKind>? = nil
    var libraryOnly = false
    var scope: String? = nil
    @State private var query = ""
    @State private var sections: [SearchSection] = []
    @State private var expanded: String?
    @State private var searching = false
    /// Dernières recherches (12 au plus), proposées sous la ligne de saisie. La dictée passe par le micro de la
    /// télécommande Siri, directement dans le clavier de tvOS.
    @AppStorage("search.history") private var historyRaw = ""

    private var history: [String] { historyRaw.split(separator: "\n").map(String.init).filter { !$0.isEmpty } }

    private func remember(_ text: String) {
        let t = text.trimmingCharacters(in: .whitespaces)
        guard t.count >= 2 else { return }
        let list = [t] + history.filter { $0.lowercased() != t.lowercased() }
        historyRaw = list.prefix(12).joined(separator: "\n")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let scope { Text(String(localized: "Rechercher") + " · " + scope).font(.title3.bold()).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 60) }
                if sections.isEmpty {
                    Text(query.count < 2 ? String(localized: "Saisissez au moins 2 lettres.") : (searching ? String(localized: "Recherche…") : String(localized: "Aucun résultat.")))
                        .foregroundStyle(.secondary).padding(.top, 60)
                } else if let id = expanded, let section = sections.first(where: { $0.id == id }) {
                    VStack(alignment: .leading, spacing: 20) {
                        Button { expanded = nil } label: { Label(section.title + " · " + String(localized: "Retour aux rangées"), systemImage: "chevron.left") }
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220, maximum: 260), spacing: 36, alignment: .top)], spacing: 40) {
                            ForEach(store.searchAll(query, section: section.id)) { item in card(item) }
                        }
                    }
                    .padding(.horizontal, 60)
                } else {
                    LazyVStack(alignment: .leading, spacing: 40) {
                        ForEach(sections) { section in
                            VStack(alignment: .leading, spacing: 16) {
                                Text("\(section.title)  \(section.total)").font(.title3.bold()).padding(.horizontal, 60)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(alignment: .top, spacing: 36) {
                                        ForEach(section.items) { item in card(item) }
                                        if section.total > section.items.count {
                                            Button { expanded = section.id } label: {
                                                VStack(spacing: 8) {
                                                    Image(systemName: "square.grid.2x2").font(.largeTitle)
                                                    Text("Voir tout (\(section.total))").font(.headline)
                                                }
                                                .frame(width: 220, height: 300)
                                            }
                                            .buttonStyle(.card)
                                        }
                                    }
                                    .padding(.horizontal, 60)
                                    .padding(.vertical, 20)
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: Text(libraryOnly ? "Mes vidéos" : "Chaînes, films, séries"))
            .searchSuggestions {
                if query.isEmpty {
                    ForEach(history, id: \.self) { text in
                        Label(text, systemImage: "clock.arrow.circlepath").searchCompletion(text)
                    }
                    if !history.isEmpty {
                        Button(role: .destructive) { historyRaw = "" } label: { Label("Effacer l'historique", systemImage: "trash") }
                    }
                }
            }
            .onSubmit(of: .search) { remember(query) }
            .task(id: query) { await search() }
        }
    }

    private func card(_ item: MediaItem) -> some View {
        Button { open(item) } label: {
            VStack(alignment: .leading, spacing: 6) {
                ArtworkView(url: item.logoURL, name: item.name, contentMode: item.kind == .live ? .fit : .fill)
                    .frame(width: 220, height: item.kind == .live ? 124 : 330)
                    .clipped()
                    .overlay(alignment: .topTrailing) { if item.kind != .live { TVWatchedMark(id: item.id) } }
                VStack(alignment: .leading, spacing: 4) {
                    TVMarqueeText(TMDB.cleanTitle(item.name).title, font: .system(size: 22, weight: .semibold))
                    ItemTagsView(item: item, compact: true)
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 10)
            }
            .frame(width: 220)
        }
        .buttonStyle(.card)
    }

    private func search() async {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard text.count >= 2 else { sections = []; return }
        searching = true
        try? await Task.sleep(for: .milliseconds(450))
        if Task.isCancelled { return }
        let found = store.searchSections(text, kinds: kinds, libraryOnly: libraryOnly)
        if !Task.isCancelled { sections = found; expanded = nil; searching = false }
    }

    private func open(_ item: MediaItem) {
        remember(query)
        if item.kind == .live {
            ui.play(item, list: sections.first { $0.id == "live" }?.items ?? [item], playback: playback)
        } else {
            ui.detail = item
        }
    }
}

/// Bouton « Rechercher » des écrans Direct, Films, Séries et Mes vidéos : recherche dans tout l'écran
/// (toutes ses catégories), résultats rangés par type.
struct TVSearchButton: View {
    var kind: MediaKind? = nil
    var libraryOnly = false
    @State private var showing = false

    var body: some View {
        Button { showing = true } label: { Label("Rechercher", systemImage: "magnifyingglass") }
            .fullScreenCover(isPresented: $showing) {
                TVSearchView(kinds: kind.map { [$0] }, libraryOnly: libraryOnly, scope: title)
            }
    }

    private var title: String {
        if libraryOnly { return String(localized: "Mes vidéos") }
        switch kind {
        case .live: return String(localized: "Direct")
        case .movie: return String(localized: "Films")
        case .series: return String(localized: "Séries")
        default: return ""
        }
    }
}
