import SwiftUI
import KastideoCore

/// Page d'ouverture de l'onglet YouTube : « Pour vous ». Sur iPhone, présentation de l'appli YouTube : grandes
/// vignettes pleine largeur l'une sous l'autre ; rangées horizontales seulement pour « Reprendre » et les thèmes.
/// Toutes les zones tactiles font au moins 44 points.
struct IOSYouTubeForYou: View {
    var onAddChannel: () -> Void
    var onImport: () -> Void
    var onSettings: () -> Void

    private let feed = YouTubeFeedStore.shared
    private let youtube = YouTubeStore.shared
    @State private var expanded: Set<String> = []
    @State private var confirmClear = false

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            if let error = feed.error {
                Label(error, systemImage: "exclamationmark.triangle").font(.callout).foregroundStyle(.orange)
            }

            let resume = feed.resume
            if !resume.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label("Reprendre", systemImage: "play.circle").font(.title3.weight(.bold))
                        Spacer()
                        Button("Tout retirer") { confirmClear = true }
                            .font(.subheadline.weight(.semibold))
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    row(resume, width: 230, theme: nil)
                    Text("Appui long sur une vignette pour la retirer.").font(.caption).foregroundStyle(.secondary)
                }
                .confirmationDialog("Vider « Reprendre » ?", isPresented: $confirmClear, titleVisibility: .visible) {
                    Button("Tout retirer", role: .destructive) { withAnimation { youtube.forgetAllProgress() } }
                } message: {
                    Text("Les positions de lecture sont oubliées ; les vidéos restent dans l'historique.")
                }
            }

            section("Nouveautés de mes chaînes", symbol: "person.2.wave.2", id: "new", count: feed.newVideos.count) {
                if youtube.channels.isEmpty {
                    card {
                        Text("Suivez des chaînes pour voir ici leurs dernières vidéos, classées selon ce que vous regardez le plus.")
                            .font(.callout).foregroundStyle(.secondary)
                        Button(action: onAddChannel) { Label("Ajouter une chaîne (@nom ou lien)…", systemImage: "plus").frame(maxWidth: .infinity, minHeight: 44) }
                            .buttonStyle(.borderedProminent)
                        Button(action: onImport) { Label("Récupérer mes abonnements YouTube…", systemImage: "square.and.arrow.down").frame(maxWidth: .infinity, minHeight: 44) }
                            .buttonStyle(.bordered)
                    }
                } else if feed.newVideos.isEmpty {
                    Text(youtube.loadingFeeds ? LocalizedStringKey("Chargement…") : LocalizedStringKey("Rien de nouveau ces trois dernières semaines."))
                        .font(.callout).foregroundStyle(.secondary)
                } else {
                    list(feed.newVideos, id: "new")
                }
            }

            if feed.canSuggest {
                ForEach(feed.suggestions) { row in
                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Parce que vous avez regardé", systemImage: "sparkles").font(.title3.weight(.bold))
                            Text(row.seed.title).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                        }
                        self.row(row.videos, width: 250, theme: nil, suggestion: true)
                    }
                }
            } else if youtube.history.count >= 3 || !youtube.favorites.isEmpty {
                card {
                    Label("Suggestions personnalisées", systemImage: "sparkles").font(.headline)
                    Text("« Parce que vous avez regardé… » lance des recherches d'après vos favoris et les vidéos vues jusqu'au bout. Elles coûtent du quota : ces rangées n'apparaissent qu'avec votre propre clé d'API.")
                        .font(.callout).foregroundStyle(.secondary)
                    Button(action: onSettings) { Label("Ajouter ma clé d'API YouTube", systemImage: "key").frame(maxWidth: .infinity, minHeight: 44) }
                        .buttonStyle(.bordered)
                }
            }

            section(LocalizedStringKey("Tendances"), symbol: "flame", id: "trend", count: feed.trending.count, suffix: feed.region) {
                if !feed.hasAnyKey {
                    card {
                        Text("Les tendances et les rangées par thème demandent une clé API Google gratuite (à saisir une fois dans les réglages YouTube).")
                            .font(.callout).foregroundStyle(.secondary)
                        Button(action: onSettings) { Label("Ajouter ma clé d'API YouTube", systemImage: "key").frame(maxWidth: .infinity, minHeight: 44) }
                            .buttonStyle(.bordered)
                    }
                } else if feed.trending.isEmpty {
                    if feed.loading { ProgressView().frame(maxWidth: .infinity, minHeight: 80) }
                } else {
                    list(feed.trending, id: "trend")
                }
            }

            let discover = feed.discover
            if !discover.isEmpty {
                section("Chaînes à découvrir", symbol: "person.crop.circle.badge.plus") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(alignment: .top, spacing: 12) {
                            ForEach(discover) { item in discoverCard(item) }
                        }
                    }
                }
            }

            ForEach(feed.themes) { theme in
                let videos = feed.videos(of: theme)
                if !videos.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label(LocalizedStringKey(theme.label), systemImage: theme.symbol).font(.title3.weight(.bold))
                            Spacer()
                            Menu {
                                Button("Masquer cette rangée", systemImage: "eye.slash") { feed.hide(theme) }
                            } label: {
                                Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(Rectangle())
                            }
                            .accessibilityLabel(Text("Options de la rangée"))
                        }
                        row(videos, width: 250, theme: theme)
                    }
                }
            }

            if !feed.hidden.isEmpty {
                Button { feed.showAllThemes() } label: {
                    Label("Réafficher les rangées masquées", systemImage: "eye").frame(minHeight: 44)
                }
            }
            Text("Le fil est calculé sur votre appareil à partir de vos chaînes et de votre historique Kastideo : aucun compte Google, aucun suivi. Lecteur officiel en mode confidentialité avancée : moins de publicités, sans garantie.")
                .font(.caption2).foregroundStyle(.secondary)
        }
        .task { await feed.refresh() }
    }

    // MARK: Briques

    private func section<Content: View>(_ title: LocalizedStringKey, symbol: String, id: String? = nil, count: Int = 0,
                                         suffix: String? = nil, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Label(title, systemImage: symbol).font(.title3.weight(.bold))
                if let suffix { Text(suffix).font(.caption.weight(.semibold)).foregroundStyle(.secondary) }
                Spacer()
                if let id, count > Self.collapsed {
                    Button(expanded.contains(id) ? LocalizedStringKey("Moins") : LocalizedStringKey("Tout afficher")) {
                        withAnimation { if expanded.contains(id) { expanded.remove(id) } else { expanded.insert(id) } }
                    }
                    .font(.subheadline.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            content()
        }
    }

    private static let collapsed = 6

    /// Liste verticale (une colonne sur iPhone, plusieurs sur iPad).
    private func list(_ videos: [YouTubeVideo], id: String) -> some View {
        let shown = expanded.contains(id) ? videos : Array(videos.prefix(Self.collapsed))
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 14, alignment: .top)], alignment: .leading, spacing: 20) {
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, video in
                IOSYouTubeCard(video: video, width: nil, large: true, feedback: true) { youtube.play(videos, at: index) }
            }
        }
    }

    private func row(_ videos: [YouTubeVideo], width: CGFloat, theme: YouTubeTheme?, suggestion: Bool = false) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 12) {
                ForEach(Array(videos.enumerated()), id: \.element.id) { index, video in
                    IOSYouTubeCard(video: video, width: width, feedback: theme != nil || suggestion) {
                        if let theme { feed.played(from: theme) }
                        youtube.play(videos, at: index)
                    }
                }
            }
        }
    }

    private func discoverCard(_ item: YouTubeDiscovery) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { youtube.play([item.sample]) } label: {
                AsyncImage(url: item.sample.thumbnailURL) { image in image.resizable().scaledToFill() } placeholder: { Color.gray.opacity(0.2) }
                    .frame(width: 200, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            Text(item.channel.title).font(.subheadline.weight(.semibold)).lineLimit(1)
            Text(item.sample.title).font(.caption).foregroundStyle(.secondary).lineLimit(2, reservesSpace: true)
            HStack(spacing: 8) {
                Button { Task { await feed.follow(item) } } label: {
                    Label("Suivre", systemImage: "plus").frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                Menu {
                    Button("Ne plus proposer cette chaîne", systemImage: "nosign", role: .destructive) {
                        withAnimation { feed.block(channel: item.channel.title) }
                    }
                } label: {
                    Image(systemName: "ellipsis").frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Options de la chaîne"))
            }
        }
        .frame(width: 200)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10, content: content)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(IOSPalette.card, in: RoundedRectangle(cornerRadius: 12))
    }
}
