import SwiftUI
import KastideoCore

/// iPhone / iPad : Chaînes du monde. iPhone : liste des pays (ou catégories, langues) puis chaînes ;
/// iPad : deux colonnes. Une chaîne se lance dans le lecteur plein écran ; elle rejoint les récents du Direct.
struct IOSWorldScreen: View {
    @Environment(LibraryStore.self) private var store
    @Environment(PlaybackController.self) private var playback
    @Environment(IOSUI.self) private var ui
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        WorldBrowserView(play: { channel, list in
            guard let item = WorldStore.shared.remember(channel, in: store) else { return }
            WorldStore.shared.zapChannels = list
            WorldStore.shared.logPlay(item)
            ui.play(item, store: store, playback: playback)
        }, compact: sizeClass == .compact)
        .background(IOSBrand.night.ignoresSafeArea())
    }
}
