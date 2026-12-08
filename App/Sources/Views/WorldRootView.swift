import SwiftUI
import KastideoCore

/// Mac : Chaînes du monde dans la fenêtre principale (barre latérale de l'application + navigateur).
/// La chaîne se lit dans le lecteur propre au Monde, en haut de l'écran : le Direct de l'abonnement n'est jamais
/// utilisé (MultiVue possible à côté). ⌘↑ / ⌘↓ zappent dans la liste du Monde affichée.
struct WorldRootView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(NavigationModel.self) private var navigation
    @Environment(PlaybackController.self) private var playback
    @State private var columns = NavigationSplitViewVisibility.all

    private var playingWorld: Bool { playback.current?.sourceID == WorldCatalog.sourceID }

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 240, max: 320)
        } detail: {
            VStack(spacing: 0) {
                if playingWorld {
                    VideoSurface()
                        .frame(maxWidth: .infinity)
                        .frame(height: navigation.isTheater ? nil : 380)
                        .frame(maxHeight: navigation.isTheater ? .infinity : nil)
                    Divider()
                }
                if !navigation.isTheater {
                    WorldBrowserView(play: { channel, list in play(channel, list: list) })
                }
            }
            .navigationTitle("Chaînes du monde")
        }
        .toolbar {
            MainToolbar(store: store, scope: nil, style: .classic)
        }
        // Zapping (menu Élément précédent / suivant) : rejoue la chaîne du monde choisie.
        .onChange(of: navigation.selectedItemID) { _, id in
            guard let id, id.hasPrefix(WorldCatalog.itemPrefix), playback.current?.id != id,
                  let channel = WorldStore.shared.channels.first(where: { $0.itemID == id }) else { return }
            start(channel)
        }
    }

    private func play(_ channel: WorldChannel, list: [WorldChannel]) {
        navigation.visibleIDs = list.map(\.itemID)
        navigation.selectedItemID = channel.itemID
        start(channel)
    }

    private func start(_ channel: WorldChannel) {
        guard let item = WorldStore.shared.remember(channel, in: store) else { return }
        WorldStore.shared.logPlay(item)
        playback.play(item)
        store.recordPlay(item)
    }
}
