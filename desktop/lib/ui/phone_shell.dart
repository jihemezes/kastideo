import 'package:flutter/material.dart';

import '../app_state.dart';
import '../core/device.dart';
import '../core/models.dart';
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
    if (!Device.isPhone) return child;
    final navigation = context.navigation;
    final playback = context.playback;
    return Column(children: [
      Expanded(child: child),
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
              item(Icons.grid_view_rounded, tr('MultiVue'), () => openMultiView(context)),
              item(Icons.smart_display_rounded, 'YouTube', () => navigation.go(Screen.youtube)),
              item(Icons.radio_button_checked_rounded, tr('Enregistrements'), () => navigation.go(Screen.recordings)),
              if (library.hasLibrary) item(Icons.video_library_rounded, tr('Mes vidéos'), () => navigation.go(Screen.library)),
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
