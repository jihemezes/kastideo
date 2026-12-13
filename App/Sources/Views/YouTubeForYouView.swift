import SwiftUI
import KastideoCore

/// Page d'ouverture de la section YouTube sur Mac : « Pour vous » (Reprendre, Nouveautés de mes chaînes, Tendances,
/// rangées thématiques). Même contenu que sur iPhone, en grilles adaptées à la largeur de la fenêtre.
struct MacYouTubeForYou: View {
    var onAddChannel: () -> Void
    var onImport: () -> Void

    private let feed = YouTubeFeedStore.shared
    private let youtube = YouTubeStore.shared
    @State private var expanded: Set<String> = []
    @State private var confirmClear = false
    private static let collapsed = 8

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            HStack {
                if let error = feed.error {
                    Label(error, systemImage: "exclamationmark.triangle").font(.callout).foregroundStyle(.orange)
                }
                Spacer()
                if feed.loading { ProgressView().controlSize(.small) }
                Button { Task { await feed.refresh(force: true) } } label: { Label("Actualiser", systemImage: "arrow.clockwise") }
                    .disabled(feed.loading)
            }

            let resume = feed.resume
            if !resume.isEmpty {
                HStack {
                    header("Reprendre", symbol: "play.circle")
                    Button("Tout retirer") { confirmClear = true }.buttonStyle(.link)
                }
                row(resume, theme: nil)
                Text("Clic droit sur une vignette pour la retirer.").font(.caption).foregroundStyle(.secondary)
            }

            header("Nouveautés de mes chaînes", symbol: "person.2.wave.2", id: "new", count: feed.newVideos.count)
            if youtube.channels.isEmpty {
                HStack(spacing: 14) {
                    Text("Suivez des chaînes pour voir ici leurs dernières vidéos, classées selon ce que vous regardez le plus.")
                        .foregroundStyle(.secondary)
                    Button("Ajouter une chaîne…", action: onAddChannel).buttonStyle(.borderedProminent)
                    Button("Importer mes abonnements…", action: onImport)
                }
            } else if feed.newVideos.isEmpty {
                Text(youtube.loadingFeeds ? LocalizedStringKey("Chargement…") : LocalizedStringKey("Rien de nouveau ces trois dernières semaines."))
                    .foregroundStyle(.secondary)
            } else {
                grid(feed.newVideos, id: "new")
            }

            if feed.canSuggest {
                ForEach(feed.suggestions) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .firstTextBaseline) {
                            Label("Parce que vous avez regardé", systemImage: "sparkles").font(.title2.weight(.bold))
                            Text(item.seed.title).foregroundStyle(.secondary).lineLimit(1)
                        }
                        row(item.videos, theme: nil, suggestion: true)
                    }
                }
            } else if youtube.history.count >= 3 || !youtube.favorites.isEmpty {
                HStack(spacing: 14) {
                    Text("« Parce que vous avez regardé… » lance des recherches d'après vos favoris et les vidéos vues jusqu'au bout. Elles coûtent du quota : ces rangées n'apparaissent qu'avec votre propre clé d'API.")
                        .foregroundStyle(.secondary)
                    SettingsLink { Text("Ajouter ma clé d'API YouTube") }
                }
            }

            header("Tendances", symbol: "flame", id: "trend", count: feed.trending.count, suffix: feed.region)
            if !feed.hasAnyKey {
                HStack(spacing: 14) {
                    Text("Les tendances et les rangées par thème demandent une clé API Google gratuite (à saisir une fois dans les réglages YouTube).")
                        .foregroundStyle(.secondary)
                    SettingsLink { Text("Ajouter ma clé d'API YouTube") }
                }
            } else if !feed.trending.isEmpty {
                grid(feed.trending, id: "trend")
            }

            let discover = feed.discover
            if !discover.isEmpty {
                header("Chaînes à découvrir", symbol: "person.crop.circle.badge.plus")
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(discover) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                YouTubeCard(video: item.sample, width: 210) { youtube.play([item.sample]) }
                                HStack {
                                    Text(item.channel.title).font(.callout.weight(.semibold)).lineLimit(1)
                                    Spacer()
                                    Button("Suivre") { Task { await feed.follow(item) } }
                                    Menu { Button("Ne plus proposer cette chaîne") { feed.block(channel: item.channel.title) } } label: { Image(systemName: "ellipsis") }
                                        .menuStyle(.borderlessButton).fixedSize()
                                }
                            }
                            .frame(width: 210)
                        }
                    }
                }
            }

            ForEach(feed.themes) { theme in
                let videos = feed.videos(of: theme)
                if !videos.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Label(LocalizedStringKey(theme.label), systemImage: theme.symbol).font(.title2.weight(.bold))
                            Spacer()
                            Button("Masquer cette rangée") { feed.hide(theme) }.buttonStyle(.link).font(.caption)
                        }
                        row(videos, theme: theme)
                    }
                }
            }
            if !feed.hidden.isEmpty {
                Button("Réafficher les rangées masquées") { feed.showAllThemes() }
            }
            Text("Le fil est calculé sur votre appareil à partir de vos chaînes et de votre historique Kastideo : aucun compte Google, aucun suivi. Lecteur officiel en mode confidentialité avancée : moins de publicités, sans garantie.")
                .font(.caption).foregroundStyle(.secondary)
        }
        .task { await feed.refresh() }
        .confirmationDialog("Vider « Reprendre » ?", isPresented: $confirmClear) {
            Button("Tout retirer", role: .destructive) { youtube.forgetAllProgress() }
        } message: {
            Text("Les positions de lecture sont oubliées ; les vidéos restent dans l'historique.")
        }
    }

    private func header(_ title: LocalizedStringKey, symbol: String, id: String? = nil, count: Int = 0, suffix: String? = nil) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Label(title, systemImage: symbol).font(.title2.weight(.bold))
            if let suffix { Text(suffix).font(.caption.weight(.semibold)).foregroundStyle(.secondary) }
            Spacer()
            if let id, count > Self.collapsed {
                Button(expanded.contains(id) ? LocalizedStringKey("Moins") : LocalizedStringKey("Tout afficher")) {
                    if expanded.contains(id) { expanded.remove(id) } else { expanded.insert(id) }
                }
                .buttonStyle(.link)
            }
        }
    }

    private func grid(_ videos: [YouTubeVideo], id: String) -> some View {
        let shown = expanded.contains(id) ? videos : Array(videos.prefix(Self.collapsed))
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 240), spacing: 16, alignment: .top)], alignment: .leading, spacing: 18) {
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, video in
                YouTubeCard(video: video, width: nil, feedback: true) { youtube.play(videos, at: index) }
            }
        }
    }

    private func row(_ videos: [YouTubeVideo], theme: YouTubeTheme?, suggestion: Bool = false) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(Array(videos.enumerated()), id: \.element.id) { index, video in
                    YouTubeCard(video: video, width: 230, feedback: theme != nil || suggestion) {
                        if let theme { feed.played(from: theme) }
                        youtube.play(videos, at: index)
                    }
                }
            }
        }
    }
}
