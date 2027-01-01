import SwiftUI
import KastideoCore

/// Écran « Chaînes du monde » commun au Mac et à l'iPhone / iPad (l'Apple TV a le sien : TVWorld.swift).
/// Large : colonne pays / catégories / langues à gauche, chaînes à droite. Étroit (iPhone) : liste puis chaînes.
struct WorldBrowserView: View {
    /// Lance une chaîne ; la liste affichée sert au zapping.
    let play: (WorldChannel, [WorldChannel]) -> Void
    var compact = false

    @State private var path: [String] = []
    private let world = WorldStore.shared
    private let model = WorldBrowserModel.shared

    var body: some View {
        Group {
            if !world.isLoaded {
                WorldLoadingView()
            } else if compact {
                NavigationStack(path: $path) {
                    WorldSideList(compact: true) { path = ["channels"] }
                        .navigationTitle("Chaînes du monde")
                        .navigationDestination(for: String.self) { _ in
                            WorldChannelsPane(play: play, compact: true)
                                .navigationTitle(model.title)
                        }
                }
            } else {
                HStack(spacing: 0) {
                    WorldSideList(compact: false) {}
                        .frame(width: 260)
                    Divider()
                    WorldChannelsPane(play: play, compact: false)
                }
            }
        }
        .task {
            if !world.isLoaded { await world.refresh() }
        }
    }
}

struct WorldLoadingView: View {
    private let world = WorldStore.shared

    var body: some View {
        VStack(spacing: 12) {
            if let error = world.error, !world.loading {
                Text("Liste des chaînes du monde injoignable.").font(.headline)
                Text(error).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button("Réessayer") { Task { await world.refresh(force: true) } }
            } else {
                ProgressView()
                Text("Chargement des chaînes du monde…").foregroundStyle(.secondary)
            }
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Colonne de gauche : choix du mode et liste des pays (drapeaux), catégories ou langues.
struct WorldSideList: View {
    let compact: Bool
    let opened: () -> Void

    @State private var filter = ""
    private let world = WorldStore.shared
    @Bindable private var model = WorldBrowserModel.shared

    var body: some View {
        VStack(spacing: 8) {
            Picker("Parcourir", selection: $model.mode) {
                ForEach(WorldMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, 10)
            .padding(.top, 10)
            .onChange(of: model.mode) { _, mode in
                filter = ""
                if mode == .favorites, compact { opened() }
            }
            if model.mode != .favorites {
                TextField(model.mode == .countries ? String(localized: "Rechercher un pays") : String(localized: "Filtrer"), text: $filter)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 10)
            }
            List {
                if model.mode == .favorites {
                    Button {
                        opened()
                    } label: {
                        Label("Mes chaînes du monde favorites", systemImage: "star.fill")
                    }
                    Text("Les chaînes mises en favori apparaissent aussi dans les favoris du Direct.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                ForEach(entries) { entry in
                    Button {
                        model.select(entry.key)
                        opened()
                    } label: {
                        HStack(spacing: 10) {
                            icon(entry.key)
                            Text(entry.name)
                                .fontWeight(model.isSelected(entry.key) && !compact ? .bold : .regular)
                                .lineLimit(1)
                            Spacer()
                            Text("\(entry.count)").font(.caption).foregroundStyle(.secondary)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(model.isSelected(entry.key) && !compact ? Color.accentColor.opacity(0.18) : nil)
                    .contextMenu {
                        if model.mode == .countries {
                            Button(world.isMine(entry.key) ? String(localized: "Retirer de mes pays") : String(localized: "Ajouter à mes pays"),
                                   systemImage: world.isMine(entry.key) ? "minus.circle" : "plus.circle") {
                                world.toggleMine(entry.key)
                            }
                        }
                    }
                }
                if model.mode == .countries, !world.myCountries.isEmpty {
                    Button {
                        model.showAllCountries.toggle()
                    } label: {
                        Label(model.showAllCountries ? String(localized: "Mes pays seulement") : String(localized: "Tous les pays"),
                              systemImage: model.showAllCountries ? "line.3.horizontal.decrease.circle" : "globe")
                            .frame(minHeight: 44)
                    }
                }
            }
            .listStyle(.plain)
        }
    }

    private var entries: [WorldSideEntry] {
        let all = model.sideEntries()
        let f = filter.trimmingCharacters(in: .whitespaces)
        return f.isEmpty ? all : all.filter { $0.name.localizedCaseInsensitiveContains(f) }
    }

    @ViewBuilder
    private func icon(_ key: String) -> some View {
        switch model.mode {
        case .countries: WorldFlag(country: world.country(key))
        case .categories: Image(systemName: WorldCategories.symbol(key)).frame(width: 22)
        case .languages, .favorites: Image(systemName: "character.bubble").frame(width: 22)
        }
    }
}

/// Partie droite : titre, recherche dans tous les pays, filtres, état, grille des chaînes.
struct WorldChannelsPane: View {
    let play: (WorldChannel, [WorldChannel]) -> Void
    let compact: Bool

    @Environment(LibraryStore.self) private var store
    @Bindable private var model = WorldBrowserModel.shared
    @Bindable private var world = WorldStore.shared

    var body: some View {
        let list = model.channels(favorites: store.isFavorite)
        VStack(alignment: .leading, spacing: 8) {
            header
            if model.mode == .countries, model.query.trimmingCharacters(in: .whitespaces).isEmpty { chips }
            Text(model.status(list))
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 18)
            if list.isEmpty {
                Text("Aucune chaîne ici.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: compact ? 280 : 300), spacing: 10)], spacing: 10) {
                        ForEach(list) { channel in
                            WorldChannelCard(channel: channel, showCountry: model.mode != .countries || !model.query.isEmpty) {
                                play(channel, list)
                            }
                        }
                    }
                    .padding(.horizontal, compact ? 12 : 18)
                    .padding(.bottom, 40)
                }
            }
        }
        .task(id: "\(model.mode)|\(world.country)|\(model.category ?? "")|\(model.language ?? "")|\(model.query)|\(list.count)") {
            world.check(Array(list.prefix(200)))
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            if model.mode == .countries, model.query.isEmpty, !compact {
                WorldFlag(country: world.country(world.country), height: 22)
            }
            if !compact {
                Text(model.title).font(.title2.bold()).lineLimit(1)
            }
            TextField("Rechercher une chaîne (tous pays)", text: $model.query)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: compact ? .infinity : 280)
            Toggle("Hors ligne aussi", isOn: $world.showOffline)
                #if os(macOS)
                .toggleStyle(.checkbox)
                #endif
                .fixedSize()
            Button {
                let list = model.channels(favorites: store.isFavorite)
                world.forgetChecks(list)
                world.check(Array(list.prefix(200)))
            } label: {
                Image(systemName: "arrow.clockwise")
            }
            .help("Retester ces chaînes")
            if !compact { Spacer() }
        }
        .padding(.horizontal, compact ? 12 : 18)
        .padding(.top, 12)
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                chip(String(localized: "Toutes"), symbol: nil, selected: model.category == nil) { model.category = nil }
                ForEach(model.countryCategories()) { entry in
                    chip("\(entry.name) \(entry.count)", symbol: WorldCategories.symbol(entry.key),
                         selected: model.category == entry.key) {
                        model.category = model.category == entry.key ? nil : entry.key
                    }
                }
            }
            .padding(.horizontal, compact ? 12 : 18)
        }
    }

    private func chip(_ title: String, symbol: String?, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let symbol { Image(systemName: symbol).font(.caption) }
                Text(title).font(.callout)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(selected ? Color.accentColor.opacity(0.85) : Color.secondary.opacity(0.15), in: Capsule())
            .foregroundStyle(selected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
    }
}

/// Logo d'une chaîne du monde (initiales en secours).
struct WorldLogo: View {
    let channel: WorldChannel
    var size: CGFloat = 46

    var body: some View {
        AsyncImage(url: channel.o.flatMap(URL.init(string:))) { phase in
            if let image = phase.image {
                image.resizable().aspectRatio(contentMode: .fit)
            } else {
                Text(String(channel.n.prefix(2)).uppercased())
                    .font(.system(size: size * 0.32, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(4)
        .frame(width: size, height: size)
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct WorldChannelCard: View {
    let channel: WorldChannel
    let showCountry: Bool
    let action: () -> Void

    @Environment(LibraryStore.self) private var store
    #if os(iOS)
    @Environment(IOSUI.self) private var ui
    #endif
    @State private var popover: Programme?
    private let world = WorldStore.shared

    var body: some View {
        let favorite = store.isFavorite(channel.itemID)
        let current = store.epg.current(for: channel.i)
        let next = store.epg.upcoming(for: channel.i, after: current?.stop ?? Date(), limit: 1).first
        VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 12) {
            Button(action: action) {
                HStack(spacing: 12) {
                    WorldLogo(channel: channel)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            WorldLiveDot(channel: channel)
                            Text(channel.n).font(.body.weight(.semibold)).lineLimit(1)
                        }
                        HStack(spacing: 5) {
                            if showCountry { WorldFlag(country: world.country(channel.c), height: 11) }
                            Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button {
                world.toggleFavorite(channel, in: store)
            } label: {
                Image(systemName: favorite ? "star.fill" : "star")
                    .foregroundStyle(favorite ? Color.orange : Color.secondary)
            }
            .buttonStyle(.plain)
            .help(favorite ? String(localized: "Retirer des favoris") : String(localized: "Ajouter aux favoris du Direct"))
        }
            if let current {
                // En ce moment / À suivre (guide xmltvfr.fr ou guide de l'abonnement) ; touché : fiche du programme.
                Button { open(current) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(current.start.formatted(date: .omitted, time: .shortened)).monospacedDigit().foregroundStyle(.secondary)
                            Text(current.title).fontWeight(.medium).lineLimit(1)
                        }
                        ProgressView(value: current.progress()).tint(.orange)
                        if let next {
                            HStack(spacing: 6) {
                                Text(next.start.formatted(date: .omitted, time: .shortened)).monospacedDigit()
                                Text(next.title).lineLimit(1)
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                    .font(.caption)
                    .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                #if os(macOS)
                .popover(item: $popover) { programme in
                    if let item = world.mediaItem(channel) {
                        GuideProgrammePopover(item: item, programme: programme) { popover = nil }
                    }
                }
                #endif
            }
        }
        .padding(10)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .opacity(world.live(channel) == .offline ? 0.5 : 1)
        .contextMenu {
            Button(favorite ? String(localized: "Retirer des favoris") : String(localized: "Ajouter aux favoris du Direct")) {
                world.toggleFavorite(channel, in: store)
            }
        }
    }

    private func open(_ programme: Programme) {
        #if os(iOS)
        if let item = world.mediaItem(channel) { ui.programme = ProgrammeRef(channel: item, programme: programme) }
        #else
        popover = programme
        #endif
    }

    private var subtitle: String {
        var parts: [String] = []
        if showCountry { parts.append(world.country(channel.c)?.name ?? channel.c) }
        parts += channel.categories.prefix(2).map(world.categoryLabel)
        if let q = channel.quality { parts.append(q) }
        return parts.joined(separator: " · ")
    }
}

/// Réglage commun (Mac, iPhone / iPad) : activation et options de la source.
struct WorldSourceSettings: View {
    @Bindable private var world = WorldStore.shared

    var body: some View {
        Toggle(isOn: $world.enabled) {
            VStack(alignment: .leading, spacing: 2) {
                Label("Chaînes du monde (iptv-org)", systemImage: "globe")
                Text("Chaînes gratuites du monde entier, classées par pays, catégorie et langue, tirées de la base libre iptv-org. Ajoute la tuile « Chaînes du monde » à l'accueil.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        if world.enabled {
            Toggle("Afficher aussi les chaînes hors ligne", isOn: $world.showOffline)
            Toggle(isOn: $world.checkOnDevice) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Tester les chaînes affichées depuis cet appareil")
                    Text("En plus du test fait chaque nuit : certaines chaînes ne sont visibles que depuis leur pays.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Button("Actualiser la liste") { Task { await world.refresh(force: true) } }
                    .disabled(world.loading)
                Text(summary).font(.caption).foregroundStyle(.secondary)
            }
            #if os(macOS)
            DisclosureGroup(myCountriesTitle) { WorldMyCountriesList().frame(height: 260) }
            #else
            NavigationLink(myCountriesTitle) { WorldMyCountriesList().navigationTitle("Mes pays") }
            #endif
        }
    }

    private var myCountriesTitle: String {
        world.myCountries.isEmpty ? String(localized: "Mes pays : tous")
                                  : String(localized: "Mes pays : \(world.myCountries.count)")
    }

    private var summary: String {
        if world.loading { return String(localized: "Chargement…") }
        guard world.isLoaded else { return world.error ?? "" }
        var text = "\(world.channels.count.formatted()) " + String(localized: "chaînes") + " · \(world.countries.count) " + String(localized: "pays")
        if let date = world.generated { text += " · " + String(localized: "liste du") + " " + date.formatted(.dateTime.day().month(.twoDigits)) }
        return text
    }
}

