import SwiftUI
import KastideoCore

/// Mac : Chaînes du monde dans la fenêtre principale (barre latérale de l'application + navigateur).
/// Une chaîne choisie s'ouvre dans le lecteur du Direct ; elle rejoint les récents et, avec l'étoile, les favoris.
struct WorldRootView: View {
    @Environment(LibraryStore.self) private var store
    @Environment(NavigationModel.self) private var navigation
    @State private var columns = NavigationSplitViewVisibility.all

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 200, ideal: 240, max: 320)
        } detail: {
            WorldBrowserView(play: { channel, _ in
                guard let item = WorldStore.shared.remember(channel, in: store) else { return }
                navigation.watchLive(item)
            })
            .navigationTitle("Chaînes du monde")
        }
        .toolbar {
            MainToolbar(store: store, scope: nil, style: .classic)
        }
    }
}
