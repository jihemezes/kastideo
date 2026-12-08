import SwiftUI
import KastideoCore

/// iPhone / iPad : page Replay (chaînes avec archive, jours, programmes).
struct IOSReplayScreen: View {
    @Environment(LibraryStore.self) private var store
    @Environment(PlaybackController.self) private var playback
    @Environment(IOSUI.self) private var ui

    var body: some View {
        ReplayBrowserView { channel, programme in
            ui.playReplay(channel: channel, programme: programme, store: store, playback: playback)
        }
    }
}
