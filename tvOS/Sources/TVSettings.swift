import SwiftUI
import KastideoCore

/// Réglages : sources (ajout, modification, suppression), page de départ, catégories, lecture, TMDB, à propos.
struct TVSettingsView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(TVUI.self) private var ui
    @Environment(MediaInfoStore.self) private var info
    @Environment(TVLanguage.self) private var language
    @AppStorage(IPv4Proxy.defaultsKey) private var forceIPv4 = false
    @AppStorage("start.live") private var startLive = "all"
    @AppStorage("start.movie") private var startMovie = "all"
    @AppStorage("start.series") private var startSeries = "all"
    @AppStorage(PlaybackKeys.buffering) private var buffering = BufferingMode.fast.rawValue
    @AppStorage(PlaybackKeys.resume) private var resume = true
    @AppStorage("decode.always") private var softwareDecoding = false
    @AppStorage("tv.zapMode") private var zapMode = "confirm"
    @AppStorage("adult.show") private var adult = false
    @AppStorage("guide.start") private var guideStart = "now"
    @AppStorage("tv.interface.live") private var styleLive = "classic"
    @AppStorage("tv.interface.movie") private var styleMovie = "classic"
    @AppStorage("tv.interface.series") private var styleSeries = "classic"
    @AppStorage("tv.autoStart") private var autoStart = true
    @AppStorage("tv.startTab") private var startTab = "home"

    var body: some View {
        NavigationStack {
            List {
                AccentSection("Sources") {
                    ForEach(store.sources) { source in
                        NavigationLink {
                            TVSourceDetailView(source: source)
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(source.name)
                                    Text(source.isEnabled ? source.kind.typeLabel : String(localized: "Désactivée"))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                .opacity(source.isEnabled ? 1 : 0.5)
                                Spacer()
                                if store.loading.contains(source.id) { ProgressView() }
                            }
                        }
                        // Activer / désactiver la source d'un clic (elle garde ses réglages).
                        Toggle(isOn: Binding(get: { source.isEnabled }, set: { store.setEnabled(source.id, $0) })) {
                            Text("Activée : \(source.name)").font(.callout)
                        }
                    }
                    NavigationLink("Ajouter depuis un téléphone (QR code)") { TVRemoteSetupView() }
                    NavigationLink("Ajouter une source au clavier…") { TVAddSourceView() }
                    if store.hasSources {
                        Button("Tout actualiser") { store.refreshAll() }
                    }
                }
                // Chaînes du monde (base libre iptv-org) : 10e onglet et tuile d'accueil quand la source est activée.
                TVWorldSettingsSection()
                AccentSection("Langue") {
                    TVChoiceRow(title: String(localized: "Langue de l'application"),
                                options: TVLanguage.options.map { TVOption(value: $0.value, label: $0.label) },
                                selection: Binding(get: { language.choice }, set: { language.select($0) }))
                    Text("Le changement s'applique tout de suite.").font(.callout).foregroundStyle(.secondary)
                }
                AccentSection("Page de départ") {
                    TVChoiceRow(title: String(localized: "Onglet au lancement"), options: [
                        TVOption(value: "home", label: String(localized: "Accueil")),
                        TVOption(value: "live", label: String(localized: "Direct")),
                        TVOption(value: "movies", label: String(localized: "Films")),
                        TVOption(value: "series", label: String(localized: "Séries")),
                        TVOption(value: "guide", label: String(localized: "Guide TV")),
                        TVOption(value: "library", label: String(localized: "Mes vidéos")),
                        TVOption(value: "world", label: String(localized: "Chaînes du monde")),
                    ], selection: $startTab)
                    startPicker(.live, $startLive)
                    startPicker(.movie, $startMovie)
                    startPicker(.series, $startSeries)
                }
                AccentSection("Affichage") {
                    TVChoiceRow(title: MediaKind.live.title, options: TVInterface.available(for: .live).map { TVOption(value: $0.rawValue, label: $0.label) }, selection: $styleLive)
                    TVChoiceRow(title: MediaKind.movie.title, options: TVInterface.available(for: .movie).map { TVOption(value: $0.rawValue, label: $0.label) }, selection: $styleMovie)
                    TVChoiceRow(title: MediaKind.series.title, options: TVInterface.available(for: .series).map { TVOption(value: $0.rawValue, label: $0.label) }, selection: $styleSeries)
                    Toggle("Affichage TV : lancer la dernière chaîne à l'ouverture", isOn: $autoStart)
                }
                AccentSection("Guide TV") {
                    TVChoiceRow(title: String(localized: "À l'ouverture du guide"), options: [
                        TVOption(value: "now", label: String(localized: "Maintenant")),
                        TVOption(value: "last", label: String(localized: "Dernière position"))],
                                selection: Binding(get: { guideStart == "last" ? "last" : "now" }, set: { guideStart = $0 }))
                }
                EPGFallbackSettingsSection()
                AccentSection("Catégories") {
                    NavigationLink("Catégories du direct") { TVCategoriesView(kind: .live) }
                    NavigationLink("Catégories des films") { TVCategoriesView(kind: .movie) }
                    NavigationLink("Catégories des séries") { TVCategoriesView(kind: .series) }
                    AdultToggle(title: "Afficher les chaînes adultes") { ui.perform { store.refreshAdultFilter() } }
                    AdultPinSettings()
                }
                AccentSection("Lecture") {
                    TVChoiceRow(title: String(localized: "Zapping ↑ / ↓"), options: [
                        TVOption(value: "confirm", label: String(localized: "Avec confirmation (liste + clic)")),
                        TVOption(value: "direct", label: String(localized: "Direct (changement immédiat)"))], selection: $zapMode)
                    TVChoiceRow(title: String(localized: "Mémoire tampon"),
                                options: BufferingMode.allCases.map { TVOption(value: $0.rawValue, label: $0.label) }, selection: $buffering)
                    Toggle("Reprendre les films là où je me suis arrêté", isOn: $resume)
                    Toggle("Toujours décoder en logiciel (flux qui se figent)", isOn: $softwareDecoding)
                    Toggle("Forcer IPv4 pour joindre les fournisseurs", isOn: $forceIPv4)
                }
                AccentSection("TMDB") {
                    SecureField("Clé API TMDB (facultatif)", text: Binding(get: { info.tmdbKey }, set: { info.tmdbKey = $0 }))
                    Text("Affiches, résumés, distribution et tendances sur l'Accueil et les fiches.").font(.callout).foregroundStyle(.secondary)
                }
                Section {
                    Text("La synchronisation iCloud n'est pas disponible sur Apple TV : ajoutez votre source depuis un téléphone (QR code) ou au clavier.")
                        .font(.callout).foregroundStyle(.secondary)
                }
                HistoriesSection()
                AccentSection("Diagnostic") {
                    NavigationLink("Journal de lecture") { TVLogView() }
                }
                AccentSection("À propos") {
                    Text("Kastideo \(ReleaseNotes.currentVersion)")
                    Button("Aide") { ui.tab = 8 }
                    Button("Avertissement légal") { ui.showDisclaimer = true }
                    Text("Kastideo est un lecteur : il ne fournit aucun contenu.").font(.callout).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Réglages")
        }
    }

    private func startPicker(_ kind: MediaKind, _ selection: Binding<String>) -> some View {
        let names = store.categoriesByKind[kind] ?? []
        var options = [TVOption(value: "all", label: String(localized: "Première catégorie")),
                       TVOption(value: "favorites", label: String(localized: "Favoris")),
                       TVOption(value: "recents", label: String(localized: "Récents")),
                       TVOption(value: "last", label: String(localized: "Dernière consultée"))]
        options += names.map { TVOption(value: StartPage.categoryValue($0), label: $0) }
        return TVChoiceRow(title: kind.title, options: options, selection: selection)
    }
}

/// Afficher ou masquer les catégories d'un type de contenu.
struct TVCategoriesView: View {
    let kind: MediaKind
    @Environment(LibraryStore.self) private var store
    @Environment(TVUI.self) private var ui
    /// Brouillon : les choix s'affichent aussitôt, le recalcul du catalogue (long) se fait une seule fois en quittant l'écran.
    @State private var draft: Set<String> = []
    @State private var keywordsCleared = false
    @State private var loaded = false
    @State private var dirty = false

    var body: some View {
        let names = store.allCategoriesByKind[kind] ?? []
        let prefs = store.prefs(for: kind)
        let keywordHidden = Set(names.filter { prefs.isHiddenByKeyword($0) })
        func isHidden(_ name: String) -> Bool { draft.contains(name) || (!keywordsCleared && keywordHidden.contains(name)) }
        return List {
            Text("Les changements s'appliquent en quittant cet écran.").font(.callout).foregroundStyle(.secondary)
            Button("Tout afficher") { draft = []; keywordsCleared = true; dirty = true }
            Button("Tout masquer") { draft = Set(names); dirty = true }
            ForEach(names, id: \.self) { name in
                let hidden = isHidden(name)
                Button {
                    if hidden {
                        if keywordHidden.contains(name) && !keywordsCleared {
                            // Masquée par mot-clé : on garde les autres masquées, celle-ci redevient visible.
                            draft.formUnion(keywordHidden.subtracting([name]))
                            keywordsCleared = true
                        }
                        draft.remove(name)
                    } else {
                        draft.insert(name)
                    }
                    dirty = true
                } label: {
                    HStack {
                        Text(prefs.renames[name] ?? name).foregroundStyle(hidden ? .secondary : .primary)
                        Spacer()
                        Image(systemName: hidden ? "eye.slash" : "checkmark.circle.fill")
                    }
                }
            }
        }
        .navigationTitle(kind.title)
        .onAppear {
            guard !loaded else { return }
            loaded = true
            draft = prefs.hidden
        }
        .onDisappear { commit() }
    }

    /// Enregistre les choix et recalcule le catalogue (une seule fois).
    private func commit() {
        guard dirty else { return }
        dirty = false
        let hidden = draft, clear = keywordsCleared
        ui.perform {
            store.updateCategories(kind) { p in
                p.hidden = hidden
                if clear { p.keywords = [] }
            }
        }
    }
}

/// Une source : modifier, actualiser, supprimer.
struct TVSourceDetailView: View {
    let source: Source
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(TVUI.self) private var ui
    @State private var name: String
    @State private var server: String
    @State private var username: String
    @State private var password = ""
    @State private var token = ""
    @State private var epg: String
    @State private var confirmDelete = false
    @State private var saved = false
    @State private var errorText: String?

    init(source: Source) {
        self.source = source
        _name = State(initialValue: source.name)
        var server = "", user = ""
        switch source.kind {
        case .xtream(let url, let u): server = url.absoluteString; user = u
        case .m3uURL(let url): server = url.absoluteString
        case .mediaServer(_, let url, let u): server = url.absoluteString; user = u
        default: break
        }
        _server = State(initialValue: server)
        _username = State(initialValue: user)
        _epg = State(initialValue: source.epgURL?.absoluteString ?? "")
    }

    private var isXtream: Bool { if case .xtream = source.kind { return true } else { return false } }
    private var serverType: MediaServerType? { source.kind.serverType }
    private var isURL: Bool { if case .m3uURL = source.kind { return true } else { return isXtream || serverType != nil } }

    var body: some View {
        Form {
            AccentSection("Source") {
                TextField("Nom", text: $name)
                if isURL {
                    TextField(isXtream ? "Serveur (http://…)" : "Adresse de la liste (http://…)", text: $server)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                if isXtream || (serverType != nil && serverType != .plex) {
                    TextField("Identifiant", text: $username).textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("Nouveau mot de passe (vide = inchangé)", text: $password)
                }
                if serverType == .plex {
                    TextField("Nouveau jeton Plex (vide = inchangé)", text: $token).textInputAutocapitalization(.never).autocorrectionDisabled()
                }
                if isURL && serverType == nil {
                    TextField("Guide TV XMLTV (facultatif)", text: $epg).textInputAutocapitalization(.never).autocorrectionDisabled()
                    GuidePresetMenu(title: epg.isEmpty ? String(localized: "Guide du fournisseur (automatique)") : epg) { epg = $0 }
                }
            }
            AccentSection("Ordre d'affichage") {
                let position = store.sources.firstIndex(where: { $0.id == source.id })
                let total = store.sources.count
                Text(String(localized: "Position \((position ?? 0) + 1) sur \(total)"))
                if let position, position > 0 {
                    Button("Monter dans la liste") {
                        ui.perform { store.moveSources(from: IndexSet(integer: position), to: position - 1) }
                    }
                }
                if let position, position < total - 1 {
                    Button("Descendre dans la liste") {
                        ui.perform { store.moveSources(from: IndexSet(integer: position), to: position + 2) }
                    }
                }
                Text("Les sources en haut de la liste s'affichent en premier dans Direct, Films et Séries.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            Section {
                Button("Enregistrer et actualiser") { Task { await save() } }
                Button("Actualiser") { store.refresh(source) }
                Button("Supprimer cette source", role: .destructive) { confirmDelete = true }
                if saved { Label("Enregistré", systemImage: "checkmark.circle.fill").foregroundStyle(.green) }
                if let errorText { Text(errorText).foregroundStyle(.red) }
            }
        }
        .navigationTitle(source.name)
        .confirmationDialog("Supprimer « \(source.name) » ?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) {
                store.removeSource(source.id)
                dismiss()
            }
            Button("Annuler", role: .cancel) {}
        }
    }

    private func save() async {
        errorText = nil
        var updated = source
        let title = name.trimmingCharacters(in: .whitespaces)
        if !title.isEmpty { updated.name = title }
        if isURL {
            var text = server.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.contains("://") { text = "http://" + text }
            if let url = URL(string: text), url.host != nil {
                if isXtream {
                    updated.kind = .xtream(server: url, username: username.trimmingCharacters(in: .whitespaces))
                } else if let type = serverType {
                    let normalized = (try? MediaServerHTTP.normalize(server, type: type)) ?? url
                    updated.kind = .mediaServer(type: type, server: normalized, username: username.trimmingCharacters(in: .whitespaces))
                } else {
                    updated.kind = .m3uURL(url)
                }
            }
            if serverType == nil {
                let guide = epg.trimmingCharacters(in: .whitespaces)
                EPGKeys.remember(guide)
                updated.epgURL = guide.isEmpty ? nil : URL(string: guide)
            }
        }
        if serverType != nil {
            do {
                try await store.updateMediaServer(updated, password: password, token: token.isEmpty ? nil : token, accessChanged: updated.kind != source.kind)
            } catch {
                var message = LibraryStore.describe(error)
                if let detail = (error as? MediaServerError)?.detail { message += "\n" + detail }
                errorText = message
                return
            }
        } else {
            store.updateSource(updated, password: password)
        }
        saved = true
    }
}

/// Ajout d'une source : abonnement IPTV (Xtream, M3U) ou « Mes vidéos » (Jellyfin, Emby, Plex).
struct TVAddSourceView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var type = "xtream"
    @State private var name = ""
    @State private var server = ""
    @State private var username = ""
    @State private var password = ""
    @State private var token = ""
    @State private var error: String?
    @State private var busy = false

    private var typeOptions: [TVOption<String>] {
        [TVOption(value: "xtream", label: "IPTV · Xtream Codes"), TVOption(value: "m3u", label: String(localized: "IPTV · Liste M3U (adresse)")),
         TVOption(value: "jellyfin", label: "Mes vidéos · Jellyfin"), TVOption(value: "emby", label: "Mes vidéos · Emby"), TVOption(value: "plex", label: "Mes vidéos · Plex")]
    }

    var body: some View {
        Form {
            TVChoiceRow(title: String(localized: "Type"), options: typeOptions, selection: $type)
            TextField("Nom (facultatif)", text: $name)
            TextField(type == "m3u" ? "Adresse de la liste (http://…)" : "Serveur (http://…)", text: $server)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if type != "m3u" && type != "plex" {
                TextField("Identifiant", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Mot de passe", text: $password)
            }
            if type == "plex" {
                TextField("Jeton Plex (facultatif)", text: $token).textInputAutocapitalization(.never).autocorrectionDisabled()
            }
            if let error { Text(error).foregroundStyle(.red) }
            Button(busy ? "Connexion…" : "Ajouter") { Task { await add() } }.disabled(busy)
        }
        .navigationTitle("Ajouter une source")
    }

    private func add() async {
        error = nil
        var text = server.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.contains("://") { text = "http://" + text }
        guard let url = URL(string: text), url.host != nil else {
            error = String(localized: "Adresse invalide.")
            return
        }
        let title = name.trimmingCharacters(in: .whitespaces)
        let user = username.trimmingCharacters(in: .whitespaces)
        switch type {
        case "m3u":
            store.addSource(Source(name: title.isEmpty ? (url.host ?? "M3U") : title, kind: .m3uURL(url)), password: nil)
        case "xtream":
            guard !user.isEmpty, !password.isEmpty else {
                error = String(localized: "Identifiant et mot de passe requis.")
                return
            }
            store.addSource(Source(name: title.isEmpty ? (url.host ?? "Xtream") : title, kind: .xtream(server: url, username: user)), password: password)
        default:
            guard let serverType = MediaServerType(rawValue: type), let normalized = try? MediaServerHTTP.normalize(server, type: serverType) else {
                error = String(localized: "Adresse invalide.")
                return
            }
            if serverType != .plex, user.isEmpty {
                error = String(localized: "Identifiant et mot de passe requis.")
                return
            }
            busy = true
            defer { busy = false }
            let source = Source(name: title.isEmpty ? (normalized.host ?? serverType.label) : title, kind: .mediaServer(type: serverType, server: normalized, username: user))
            do {
                try await store.addMediaServer(source, password: password, token: token.isEmpty ? nil : token)
                if store.catalogOrigin == .iptv { store.catalogOrigin = .all }
            } catch {
                var message = LibraryStore.describe(error)
                if let detail = (error as? MediaServerError)?.detail { message += "\n" + detail }
                self.error = message
                return
            }
        }
        dismiss()
    }
}
