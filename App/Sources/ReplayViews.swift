import SwiftUI
import KastideoCore

/// Page « Replay » (Mac, iPhone / iPad, Apple TV) : les chaînes qui ont un replay, puis les jours (jusqu'à 14),
/// puis les programmes revisionnables. Le guide XMLTV est complété par l'archive du fournisseur (Xtream).
struct ReplayBrowserView: View {
    /// Lance un programme passé (chaîne, programme).
    let play: (MediaItem, Programme) -> Void

    @Environment(LibraryStore.self) private var store
    @State private var search = ""

    private var channels: [MediaItem] {
        let all = store.replayChannels
        let q = search.trimmingCharacters(in: .whitespaces)
        return q.isEmpty ? all : all.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if store.replayChannels.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock.arrow.circlepath").font(.system(size: 40)).foregroundStyle(.secondary)
                        Text("Aucune chaîne avec replay").font(.headline)
                        Text("Le replay dépend de votre fournisseur (chaînes marquées « archive » dans un abonnement Xtream Codes) et du réglage Replay.")
                            .font(.callout).foregroundStyle(.secondary).multilineTextAlignment(.center)
                    }
                    .padding(30)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(channels) { channel in
                        NavigationLink(value: channel.id) {
                            HStack(spacing: 12) {
                                ReplayLogo(url: channel.logoURL, name: channel.name)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(channel.name).lineLimit(1)
                                    Text(String(localized: "Replay \(store.replayDays(of: channel)) jours"))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .searchable(text: $search, prompt: Text("Rechercher une chaîne"))
                }
            }
            .navigationTitle("Replay")
            .navigationDestination(for: String.self) { id in
                if let channel = store.item(id: id) {
                    ReplayChannelView(channel: channel, play: play)
                }
            }
        }
    }
}

/// Jours puis programmes revisionnables d'une chaîne.
struct ReplayChannelView: View {
    let channel: MediaItem
    let play: (MediaItem, Programme) -> Void

    @Environment(LibraryStore.self) private var store
    @State private var dayOffset = 0
    @State private var loading = true

    private var days: Int { min(max(store.replayDays(of: channel), 1), 14) }

    var body: some View {
        let day = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
        let programmes = store.replayProgrammes(of: channel, day: day).reversed()
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<days, id: \.self) { offset in
                        Button {
                            dayOffset = offset
                        } label: {
                            Text(Self.dayLabel(offset))
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(dayOffset == offset ? Color.accentColor.opacity(0.85) : Color.secondary.opacity(0.15), in: Capsule())
                                .foregroundStyle(dayOffset == offset ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
            if programmes.isEmpty {
                VStack(spacing: 8) {
                    if loading { ProgressView() }
                    Text(loading ? String(localized: "Chargement de l'archive du fournisseur…") : String(localized: "Aucun programme revisionnable ce jour-là."))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(Array(programmes)) { programme in
                    Button {
                        play(channel, programme)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "clock.arrow.circlepath").foregroundStyle(.orange)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(programme.title).font(.body.weight(.semibold)).lineLimit(2)
                                Text("\(programme.start.formatted(date: .omitted, time: .shortened)) – \(programme.stop.formatted(date: .omitted, time: .shortened))")
                                    .font(.caption).foregroundStyle(.secondary)
                                if let desc = programme.desc, !desc.isEmpty {
                                    Text(desc).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(channel.name)
        .task {
            loading = true
            await store.loadArchive(for: channel)
            loading = false
        }
    }

    static func dayLabel(_ offset: Int) -> String {
        switch offset {
        case 0: return String(localized: "Aujourd'hui")
        case 1: return String(localized: "Hier")
        default:
            let date = Calendar.current.date(byAdding: .day, value: -offset, to: Date()) ?? Date()
            return date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        }
    }
}

struct ReplayLogo: View {
    let url: URL?
    let name: String

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().aspectRatio(contentMode: .fit)
            } else {
                Text(String(name.prefix(2)).uppercased()).font(.caption.bold()).foregroundStyle(.secondary)
            }
        }
        .frame(width: 40, height: 40)
        .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

/// Petite pastille « replay » à côté du nom d'une chaîne qui a une archive.
struct ReplayBadge: View {
    var body: some View {
        Image(systemName: "clock.arrow.circlepath")
            .font(.caption2.weight(.bold))
            .foregroundStyle(.orange)
            .accessibilityLabel(Text("Replay"))
    }
}

extension View {
    /// Jours passés du guide : complète le guide avec l'archive du fournisseur pour les chaînes affichées.
    func replayArchive(_ store: LibraryStore, channels: [MediaItem], active: Bool) -> some View {
        task(id: active ? channels.count : -1) {
            guard active else { return }
            for channel in channels.prefix(60) where store.replayDays(of: channel) > 0 {
                if Task.isCancelled { return }
                await store.loadArchive(for: channel)
            }
        }
    }
}
