import 'replay_view.dart';
import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../app_state.dart';
import '../core/world_tv.dart';
import '../core/device.dart';
import '../core/models.dart';
import '../core/settings.dart';
import '../l10n.dart';
import '../theme.dart';
import 'help_dialog.dart';
import 'multiview_view.dart';
import 'settings_dialog.dart';

/// Smartphone Android : barre d'onglets en bas (Accueil, Direct, Films, Séries, Plus), comme sur iPhone.
/// Sur tablette, ordinateur et téléviseur, ne change rien.
class PhoneScaffold extends StatelessWidget {
  const PhoneScaffold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Device.detectPhone(MediaQuery.sizeOf(context).shortestSide);
    if (Device.isTouch) {
      // Image dans l'image : seule la vidéo est affichée dans la petite fenêtre.
      return ValueListenableBuilder<bool>(
        valueListenable: Device.inPip,
        builder: (context, inPip, _) => inPip
            ? ColoredBox(color: Colors.black, child: Video(controller: context.playback.video, controls: NoVideoControls))
            : _content(context),
      );
    }
    return child;
  }

  Widget _content(BuildContext context) {
    if (!Device.isPhone) return child;
    final navigation = context.navigation;
    final playback = context.playback;
    return Column(children: [
      Expanded(child: child),
      const _MiniPlayer(),
      ListenableBuilder(
        listenable: Listenable.merge([navigation, playback, context.settings]),
        builder: (context, _) {
          final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
          final screen = navigation.screen;
          final livePlaying = playback.current?.kind == MediaKind.live;
          // Sans barre : plein écran du lecteur (paysage, mode cinéma, film ou épisode en lecture) et MultiVue.
          final hidden = navigation.theater ||
              screen == Screen.multiview ||
              (landscape && (livePlaying || navigation.showPlayer)) ||
              (navigation.showPlayer && screen != Screen.live);
          if (hidden) return const SizedBox.shrink();
          return const _PhoneTabBar();
        },
      ),
    ]);
  }
}

class _PhoneTabBar extends StatelessWidget {
  const _PhoneTabBar();

  static const _tabs = [Screen.home, Screen.live, Screen.movies, Screen.series];

  @override
  Widget build(BuildContext context) {
    final navigation = context.navigation;
    final index = _tabs.indexOf(navigation.screen);
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        height: 60,
        backgroundColor: KPalette.panel,
        indicatorColor: KPalette.accent.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) => kText(11, weight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500)),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? KPalette.accent : KPalette.ink54)),
      ),
      child: NavigationBar(
        selectedIndex: index < 0 ? 4 : index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) {
          if (i == 4) {
            _openMore(context);
            return;
          }
          navigation.go(_tabs[i]);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: tr('Accueil')),
          NavigationDestination(icon: const Icon(Icons.sensors_rounded), label: tr('Direct')),
          NavigationDestination(icon: const Icon(Icons.movie_outlined), selectedIcon: const Icon(Icons.movie_rounded), label: tr('Films')),
          NavigationDestination(icon: const Icon(Icons.video_library_outlined), selectedIcon: const Icon(Icons.video_library_rounded), label: tr('Séries')),
          NavigationDestination(icon: const Icon(Icons.more_horiz_rounded), label: tr('Plus')),
        ],
      ),
    );
  }

  void _openMore(BuildContext context) {
    final navigation = context.navigation;
    final library = context.library;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: KPalette.panel,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) {
        Widget item(IconData icon, String title, VoidCallback onTap, {int badge = 0}) => ListTile(
              leading: Icon(icon, color: KPalette.accent),
              title: Text(title, style: kText(15)),
              trailing: badge > 0 ? Text('$badge', style: kText(13, color: KPalette.ink54)) : null,
              onTap: () {
                Navigator.pop(sheet);
                onTap();
              },
            );
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              item(Icons.star_rounded, tr('Favoris'), () => navigation.show(MediaKind.live, const FavoriteItems()), badge: library.favoriteIds.length),
              item(Icons.history_rounded, tr('Récents'), () => navigation.show(MediaKind.live, const RecentItems()), badge: library.recentIds.length),
              item(Icons.calendar_month_rounded, tr('Guide TV'), () => navigation.go(Screen.guide)),
              if (hasReplayChannels(context)) item(Icons.replay_rounded, tr('Replay'), () => openReplay(context)),
              item(Icons.grid_view_rounded, tr('MultiVue'), () => openMultiView(context)),
              item(Icons.smart_display_rounded, 'YouTube', () => navigation.go(Screen.youtube)),
              item(Icons.radio_button_checked_rounded, tr('Enregistrements'), () => navigation.go(Screen.recordings)),
              if (library.hasLibrary) item(Icons.video_library_rounded, tr('Mes vidéos'), () => navigation.go(Screen.library)),
              if (WorldTv.shared.enabled) item(Icons.public_rounded, tr('Chaînes du monde'), () => navigation.go(Screen.world)),
              const Divider(height: 1),
              item(Icons.settings_rounded, tr('Réglages'), () => showSettingsDialog(context)),
              item(Icons.help_outline_rounded, tr('Aide'), () => showHelpDialog(context, page: helpPageFor(navigation.screen))),
            ]),
          ),
        );
      },
    );
  }
}

/// Mini-lecteur : une chaîne ou un film joue alors que son lecteur n'est pas à l'écran (autre onglet, autre page).
/// Un appui rouvre le lecteur ; les boutons mettent en pause ou arrêtent.
class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    final navigation = context.navigation;
    final playback = context.playback;
    return ListenableBuilder(
      listenable: Listenable.merge([navigation, playback, context.settings]),
      builder: (context, _) {
        final item = playback.current;
        if (item == null) return const SizedBox.shrink();
        final landscape = MediaQuery.orientationOf(context) == Orientation.landscape;
        final live = item.kind == MediaKind.live;
        final classicLive = live && navigation.screen == Screen.live && context.settings.interfaceFor(MediaKind.live) != InterfaceStyle.cinema;
        final worldHere = item.sourceId == WorldTv.sourceId && navigation.screen == Screen.world;
        final visible = worldHere || navigation.showPlayer || classicLive || navigation.theater || landscape || navigation.screen == Screen.multiview;
        if (visible) return const SizedBox.shrink();
        return Material(
          color: KPalette.panel,
          child: InkWell(
            onTap: () {
              // Chaîne du monde : on revient à l'écran Monde (son lecteur), pas au Direct de l'abonnement.
              if (item.sourceId == WorldTv.sourceId) {
                navigation.go(Screen.world);
                return;
              }
              navigation.go(screenFor(item.kind));
              if (!live) navigation.select(item.kind, item);
              navigation.openPlayer();
            },
            child: Container(
              height: 56,
              padding: const EdgeInsets.only(left: 16, right: 4),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: KPalette.separator))),
              child: Row(children: [
                Icon(live ? Icons.sensors_rounded : Icons.movie_rounded, color: KPalette.accent, size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text(item.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: kText(14, weight: FontWeight.w600))),
                IconButton(
                  tooltip: playback.isPlaying ? tr('Pause') : tr('Lecture'),
                  onPressed: playback.togglePause,
                  icon: Icon(playback.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                ),
                IconButton(tooltip: tr('Arrêter'), onPressed: playback.stopByUser, icon: const Icon(Icons.close_rounded)),
              ]),
            ),
          ),
        );
      },
    );
  }
}
