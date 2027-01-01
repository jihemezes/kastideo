import SwiftUI
import KastideoCore

/// Apple TV : Chaînes du monde (base libre iptv-org). Colonne de gauche : modes puis pays (drapeaux), catégories
/// ou langues ; à droite les chaînes. OK : regarder (Haut / Bas zappe dans la liste affichée) ; appui long : favori.
struct TVWorldView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(PlaybackController.self) private var playback
    @Environment(TVUI.self) private var ui
    private let world = WorldStore.shared
    private let model = WorldBrowserModel.shared
    @State private var programme: Programme?

    var body: some View {
        Group {
            if !world.isLoaded {
                VStack(spacing: 20) {
                    if let error = world.error, !world.loading {
                        Text("Liste des chaînes du monde injoignable.").font(.title3)
                        Text(error).font(.caption).foregroundStyle(.secondary)
                        Button("Réessayer") { Task { await world.refresh(force: true) } }
                    } else {
                        ProgressView()
                        Text("Chargement des chaînes du monde…")
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                content
            }
        }
        .task { if !world.isLoaded { await world.refresh() } }
        .sheet(item: $programme) { p in
            TVWorldProgrammeSheet(programme: p, channel: world.channels.first { $0.i.lowercased() == p.channel.lowercased() }?.n ?? "")
        }
    }

    private var content: some View {
        let list = model.channels(favorites: store.isFavorite)
        return HStack(alignment: .top, spacing: 40) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    Text("Chaînes du monde").font(.title2.bold())
                    Text(model.status(list)).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                    ForEach(WorldMode.allCases) { mode in
                        sideButton(selected: model.mode == mode, action: { model.mode = mode; model.query = "" }) {
                            Image(systemName: mode.symbol).frame(width: 40)
                            Text(mode.title)
                        }
                    }
                    sideButton(selected: false, action: { world.showOffline.toggle() }) {
                        Image(systemName: world.showOffline ? "checkmark.square.fill" : "square").frame(width: 40)
                        Text("Hors ligne aussi")
                    }
                    Divider().padding(.vertical, 6)
                    ForEach(model.sideEntries()) { entry in
                        sideButton(selected: model.isSelected(entry.key), action: { model.select(entry.key) }) {
                            switch model.mode {
                            case .countries: WorldFlag(country: world.country(entry.key), height: 28).frame(width: 40)
                            case .categories: Image(systemName: WorldCategories.symbol(entry.key)).frame(width: 40)
                            case .languages, .favorites: Image(systemName: "character.bubble").frame(width: 40)
                            }
                            TVMarqueeText(entry.name, font: .system(size: 26, weight: model.isSelected(entry.key) ? .bold : .regular))
                            Spacer(minLength: 8)
                            Text("\(entry.count)").font(.caption).foregroundStyle(.secondary)
                        }
                        .contextMenu {
                            if model.mode == .countries {
                                Button(world.isMine(entry.key) ? String(localized: "Retirer de mes pays") : String(localized: "Ajouter à mes pays")) {
                                    world.toggleMine(entry.key)
                                }
                            }
                        }
                    }
                    if model.mode == .countries, !world.myCountries.isEmpty {
                        sideButton(selected: false, action: { model.showAllCountries.toggle() }) {
                            Image(systemName: "globe").frame(width: 40)
                            Text(model.showAllCountries ? String(localized: "Mes pays seulement") : String(localized: "Tous les pays"))
                        }
                    }
                }
                .padding(.vertical, 30)
                .padding(.horizontal, 10)
            }
            .frame(width: 480)

            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    if model.mode == .countries { WorldFlag(country: world.country(world.country), height: 40) }
                    Text(model.title).font(.title.bold()).lineLimit(1)
                }
                if list.isEmpty {
                    Text("Aucune chaîne ici.").foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 400), spacing: 30)], spacing: 30) {
                            ForEach(list) { channel in
                                channelButton(channel, list: list)
                            }
                        }
                        .padding(30)
                    }
                }
            }
            .padding(.top, 30)
        }
        .padding(.horizontal, 60)
        .task(id: "\(model.mode)|\(world.country)|\(model.category ?? "")|\(model.language ?? "")|\(list.count)") {
            world.check(Array(list.prefix(120)))
        }
    }

    private func sideButton<Label: View>(selected: Bool, action: @escaping () -> Void, @ViewBuilder label: () -> Label) -> some View {
        Button(action: action) {
            HStack(spacing: 14) { label() }
                .font(.system(size: 26, weight: selected ? .bold : .regular))
                .padding(.horizontal, 18)
                .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
                .background(selected ? Color.white.opacity(0.18) : Color.white.opacity(0.06))
        }
        .buttonStyle(TVTileStyle(radius: 14))
    }

    private func channelButton(_ channel: WorldChannel, list: [WorldChannel]) -> some View {
        let favorite = store.isFavorite(channel.itemID)
        return Button {
            guard let item = world.remember(channel, in: store) else { return }
            world.zapChannels = list
            world.logPlay(item)
            let zap = world.zapItems
            ui.play(item, list: zap, playback: playback)
        } label: {
            HStack(spacing: 18) {
                ArtworkView(url: channel.o.flatMap(URL.init(string:)), name: channel.n)
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 10) {
                        WorldLiveDot(channel: channel, size: 14)
                        TVMarqueeText(channel.n, font: .system(size: 26, weight: .semibold))
                        if favorite { Image(systemName: "star.fill").foregroundStyle(TVBrand.orange) }
                    }
                    if let current = store.epg.current(for: channel.i) {
                        // En ce moment / À suivre (guide xmltvfr.fr ou guide de l'abonnement).
                        HStack(spacing: 8) {
                            Text(current.start.formatted(date: .omitted, time: .shortened)).monospacedDigit().foregroundStyle(.secondary)
                            Text(current.title).lineLimit(1)
                        }
                        .font(.callout)
                        ProgressView(value: current.progress()).tint(TVBrand.orange).frame(maxWidth: 360)
                        if let next = store.epg.upcoming(for: channel.i, after: current.stop, limit: 1).first {
                            Text("\(next.start.formatted(date: .omitted, time: .shortened))  \(next.title)")
                                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    } else {
                        Text(channel.categories.prefix(2).map(world.categoryLabel).joined(separator: " · "))
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .leading)
            .background(Color.white.opacity(0.08))
            .opacity(world.live(channel) == .offline ? 0.5 : 1)
        }
        .buttonStyle(TVTileStyle(radius: 18))
        .contextMenu {
            Button(favorite ? String(localized: "Retirer des favoris") : String(localized: "Ajouter aux favoris du Direct")) {
                world.toggleFavorite(channel, in: store)
            }
            if let current = store.epg.current(for: channel.i) {
                Button("Programme en cours") { programme = current }
            }
        }
    }
}

/// Fiche d'un programme d'une chaîne du monde (appui long > Programme en cours).
struct TVWorldProgrammeSheet: View {
    let programme: Programme
    let channel: String

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(channel).font(.headline).foregroundStyle(.secondary)
            Text(programme.title).font(.title2.weight(.bold))
            Text("\(programme.start.formatted(date: .abbreviated, time: .shortened)) – \(programme.stop.formatted(date: .omitted, time: .shortened))")
                .foregroundStyle(.secondary)
            if let category = programme.category { Text(category).font(.callout) }
            if let desc = programme.desc, !desc.isEmpty {
                ScrollView { Text(desc).font(.body) }
            }
        }
        .padding(60)
        .frame(maxWidth: 1200, alignment: .leading)
    }
}

/// Réglages > Sources : Chaînes du monde.
struct TVWorldSettingsSection: View {
    @Bindable private var world = WorldStore.shared

    var body: some View {
        Section {
            Toggle("Chaînes du monde (iptv-org)", isOn: $world.enabled)
            if world.enabled {
                Toggle("Afficher aussi les chaînes hors ligne", isOn: $world.showOffline)
                Toggle("Tester les chaînes affichées depuis cet appareil", isOn: $world.checkOnDevice)
                Button("Actualiser la liste") { Task { await world.refresh(force: true) } }
                    .disabled(world.loading)
                NavigationLink(world.myCountries.isEmpty ? String(localized: "Mes pays : tous")
                                                         : String(localized: "Mes pays : \(world.myCountries.count)")) {
                    WorldMyCountriesList()
                }
            }
        } header: {
            Text("Chaînes du monde").settingsHeader()
        } footer: {
            Text("Chaînes gratuites du monde entier, classées par pays, catégorie et langue, tirées de la base libre iptv-org. Ajoute la tuile « Chaînes du monde » à l'accueil.")
        }
    }
}
