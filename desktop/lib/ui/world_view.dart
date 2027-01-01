import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../core/device.dart';
import '../core/world_tv.dart';
import '../l10n.dart';
import '../theme.dart';
import 'help_dialog.dart';
import 'multiview_view.dart';
import 'player_pane.dart';
import 'themes_view.dart';
import 'tv_marquee.dart';
import 'tv_shell.dart';
import 'widgets.dart';

/// Façon de parcourir les chaînes du monde.
enum WorldMode { countries, categories, languages, favorites }

/// État de navigation conservé quand on revient de la lecture.
class _WorldState {
  static WorldMode mode = WorldMode.countries;
  static String? category; // catégorie (mode Catégories) ou filtre de catégorie (mode Pays)
  static String? language;
  static String query = '';
  static String sideFilter = '';

  /// Prévient la liste des chaînes d'un changement fait dans la colonne.
  static final changed = ValueNotifier<int>(0);
}

/// Drapeau d'un pays (image flagcdn, emoji en secours).
class WorldFlag extends StatelessWidget {
  const WorldFlag({super.key, required this.country, this.height = 18});
  final WorldCountry? country;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = country;
    if (c == null) return Icon(Icons.public_rounded, size: height, color: KPalette.ink54);
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: Image.network(
        c.flagUrl,
        height: height,
        width: height * 4 / 3,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => SizedBox(
          width: height * 4 / 3,
          child: Center(child: Text(c.flag, style: TextStyle(fontSize: height * 0.8))),
        ),
      ),
    );
  }
}

/// Liste filtrée selon le mode et la sélection (partagée par l'écran classique et l'écran TV).
List<WorldChannel> worldSelection(BuildContext context) {
  final world = WorldTv.shared;
  final adult = context.library.showAdult;
  final library = context.library;
  final query = _WorldState.query.trim().toLowerCase();
  Iterable<WorldChannel> list = world.channels.where((c) => world.visible(c, adult: adult));
  if (query.isNotEmpty) {
    list = list.where((c) => c.searchKey.contains(query));
  } else {
    switch (_WorldState.mode) {
      case WorldMode.countries:
        list = list.where((c) => c.country == world.country);
        if (_WorldState.category != null) list = list.where((c) => c.categories.contains(_WorldState.category));
      case WorldMode.categories:
        final cat = _WorldState.category;
        list = cat == null ? const [] : list.where((c) => c.categories.contains(cat) && world.countryAllowed(c));
      case WorldMode.languages:
        final lang = _WorldState.language;
        list = lang == null ? const [] : list.where((c) => c.languages.contains(lang) && world.countryAllowed(c));
      case WorldMode.favorites:
        list = list.where((c) => library.isFavorite(c.itemId));
    }
  }
  final result = list.toList();
  int rank(WorldChannel c) => switch (world.liveOf(c)) { WorldLive.online => 0, WorldLive.unknown => 1, WorldLive.offline => 2 };
  result.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : a.searchKey.compareTo(b.searchKey);
  });
  return result;
}

/// Lance une chaîne du monde dans le lecteur de l'écran Monde (jamais via le Direct d'un abonnement).
/// [list] : liste affichée, utilisée pour le zapping.
Future<void> playWorldChannel(BuildContext context, WorldChannel c, List<WorldChannel> list) async {
  final world = WorldTv.shared;
  final item = world.itemFor(c);
  context.library.rememberExtra(item);
  world.zapList = list;
  world.logPlay(item);
  context.playback.play(item);
  context.library.noteRecent(item);
}

/// Vrai si le lecteur joue une chaîne du monde.
bool worldPlaying(BuildContext context) => context.playback.current?.sourceId == WorldTv.sourceId;

void toggleWorldFavorite(BuildContext context, WorldChannel c) {
  final library = context.library;
  library.rememberExtra(WorldTv.shared.itemFor(c));
  library.toggleFavorite(c.itemId);
}

// MARK: Écran classique (ordinateur, téléphone, tablette)

class WorldScreen extends StatelessWidget {
  const WorldScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListenableBuilder(
          listenable: Listenable.merge([WorldTv.shared, context.navigation, context.playback]),
          builder: (context, _) => worldPlaying(context) && context.navigation.theater
              ? const PlayerPane()
              : SidebarShell(
            title: tr('Chaînes du monde'),
            sidebar: const _WorldSidebar(),
            child: const _WorldBrowser(),
          ),
        ),
      );
}

class _WorldSidebar extends StatefulWidget {
  const _WorldSidebar();

  @override
  State<_WorldSidebar> createState() => _WorldSidebarState();
}

class _WorldSidebarState extends State<_WorldSidebar> {
  final _filter = TextEditingController(text: _WorldState.sideFilter);

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  void _select(VoidCallback change) {
    setState(change);
    _WorldState.query = '';
    _WorldState.changed.value++;
    Scaffold.maybeOf(context)?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    final adult = context.library.showAdult;
    final visible = [for (final c in world.channels) if (world.visible(c, adult: adult) && (_WorldState.mode == WorldMode.countries || world.countryAllowed(c))) c];
    final filter = _WorldState.sideFilter.toLowerCase();
    final entries = <(String, String, Widget, int, bool, VoidCallback)>[];
    switch (_WorldState.mode) {
      case WorldMode.countries:
        final counts = <String, int>{};
        for (final c in visible) {
          counts[c.country] = (counts[c.country] ?? 0) + 1;
        }
        final list = world.orderedCountries(counts);
        for (final c in list) {
          if (filter.isNotEmpty && !c.name.toLowerCase().contains(filter)) continue;
          entries.add((c.code, c.name, WorldFlag(country: c), counts[c.code]!, c.code == world.country, () => _select(() {
                world.setCountry(c.code);
                _WorldState.category = null;
              })));
        }
        if (world.myCountries.isNotEmpty) {
          entries.add(('all:countries', world.showAllCountries ? tr('Mes pays seulement') : tr('Tous les pays'),
              Icon(Icons.public_rounded, size: 18, color: KPalette.ink70), 0, false, () => world.setShowAllCountries(!world.showAllCountries)));
        }
      case WorldMode.categories:
        final counts = <String, int>{};
        for (final c in visible) {
          for (final g in c.categories) {
            counts[g] = (counts[g] ?? 0) + 1;
          }
        }
        final keys = counts.keys.toList()..sort((a, b) => world.categoryName(a).compareTo(world.categoryName(b)));
        for (final k in keys) {
          final name = worldCategoryLabel(k);
          if (filter.isNotEmpty && !name.toLowerCase().contains(filter)) continue;
          entries.add((k, name, Icon(_categoryIcon(k), size: 18, color: KPalette.ink70), counts[k]!, _WorldState.category == k, () => _select(() => _WorldState.category = k)));
        }
      case WorldMode.languages:
        final counts = <String, int>{};
        for (final c in visible) {
          for (final l in c.languages) {
            counts[l] = (counts[l] ?? 0) + 1;
          }
        }
        final keys = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
        for (final k in keys) {
          final name = world.languageName(k);
          if (filter.isNotEmpty && !name.toLowerCase().contains(filter)) continue;
          entries.add((k, name, Icon(Icons.translate_rounded, size: 18, color: KPalette.ink70), counts[k]!, _WorldState.language == k, () => _select(() => _WorldState.language = k)));
        }
      case WorldMode.favorites:
        break;
    }
    return Container(
      color: KPalette.sidebar,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
          child: Row(children: [
            IconButton(
              tooltip: tr('Accueil'),
              icon: Icon(Icons.home_rounded, color: KPalette.ink70),
              onPressed: () => context.navigation.go(Screen.home),
            ),
            Expanded(child: Text(tr('Chaînes du monde'), style: kRounded(17, FontWeight.w800), overflow: TextOverflow.ellipsis)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            for (final m in WorldMode.values)
              ChoiceChip(
                label: Text(_modeLabel(m), style: kText(12)),
                selected: _WorldState.mode == m,
                onSelected: (_) => _select(() {
                  _WorldState.mode = m;
                  _WorldState.sideFilter = '';
                  _filter.clear();
                }),
              ),
          ]),
        ),
        if (_WorldState.mode != WorldMode.favorites)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            child: TextField(
              controller: _filter,
              style: kText(13),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                hintText: _WorldState.mode == WorldMode.countries ? tr('Rechercher un pays') : tr('Filtrer'),
              ),
              onChanged: (v) => setState(() => _WorldState.sideFilter = v),
            ),
          ),
        Expanded(
          child: _WorldState.mode == WorldMode.favorites
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(tr('Les chaînes mises en favori apparaissent aussi dans les favoris du Direct.'), style: kText(12, color: KPalette.ink60)),
                )
              : ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    final country = _WorldState.mode == WorldMode.countries && !e.$1.startsWith('all:');
                    return GestureDetector(
                      onSecondaryTap: country ? () => _countryMenu(context, e.$1) : null,
                      child: ListTile(
                      dense: true,
                      selected: e.$5,
                      selectedTileColor: KPalette.accent.withValues(alpha: 0.18),
                      leading: SizedBox(width: 26, child: Center(child: e.$3)),
                      title: Text(e.$2, style: kText(13, weight: e.$5 ? FontWeight.w700 : FontWeight.w400), maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: e.$1.startsWith('all:') ? null : Text('${e.$4}', style: kText(11, color: KPalette.ink54)),
                      onTap: e.$6,
                      // Appui long (téléphone) ou clic droit : ajouter ou retirer ce pays de « Mes pays ».
                      onLongPress: country ? () => _countryMenu(context, e.$1) : null,
                    ));
                  },
                ),
        ),
      ]),
    );
  }
}

/// Menu d'un pays : ajouter à « Mes pays » ou l'en retirer.
Future<void> _countryMenu(BuildContext context, String code) async {
  final world = WorldTv.shared;
  final mine = world.isMine(code);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    builder: (c) => SafeArea(
      child: ListTile(
        leading: Icon(mine ? Icons.remove_circle_outline_rounded : Icons.add_circle_outline_rounded),
        title: Text(mine ? tr('Retirer de mes pays') : tr('Ajouter à mes pays')),
        subtitle: Text(world.countryOf(code)?.name ?? code),
        onTap: () => Navigator.pop(c, true),
      ),
    ),
  );
  if (ok == true) world.toggleMine(code);
}

/// Nom traduit d'une catégorie iptv-org (identifiant anglais).
String worldCategoryLabel(String id) => tr(const {
      'auto': 'Auto', 'animation': 'Animation', 'business': 'Économie', 'classic': 'Classiques', 'comedy': 'Humour',
      'cooking': 'Cuisine', 'culture': 'Culture', 'documentary': 'Documentaires', 'education': 'Éducation',
      'entertainment': 'Divertissement', 'family': 'Famille', 'general': 'Généraliste', 'interactive': 'Interactif',
      'kids': 'Jeunesse', 'legislative': 'Parlement', 'lifestyle': 'Art de vivre', 'movies': 'Films', 'music': 'Musique',
      'news': 'Info', 'outdoor': 'Plein air', 'public': 'Service public', 'relax': 'Détente', 'religious': 'Religion',
      'science': 'Sciences', 'series': 'Séries', 'shop': 'Téléachat', 'sports': 'Sport', 'travel': 'Voyage',
      'weather': 'Météo', 'xxx': 'Adulte', 'undefined': 'Non classée',
    }[id] ?? WorldTv.shared.categoryName(id));

String _modeLabel(WorldMode m) => switch (m) {
      WorldMode.countries => tr('Pays'),
      WorldMode.categories => tr('Catégories'),
      WorldMode.languages => tr('Langues'),
      WorldMode.favorites => tr('Favoris'),
    };

IconData _categoryIcon(String id) => switch (id) {
      'news' => Icons.newspaper_rounded,
      'sports' => Icons.sports_soccer_rounded,
      'movies' => Icons.movie_rounded,
      'series' => Icons.tv_rounded,
      'music' => Icons.music_note_rounded,
      'kids' || 'animation' => Icons.child_care_rounded,
      'documentary' || 'science' => Icons.science_rounded,
      'religious' => Icons.church_rounded,
      'cooking' => Icons.restaurant_rounded,
      'travel' || 'outdoor' => Icons.flight_rounded,
      'business' => Icons.business_center_rounded,
      'weather' => Icons.cloud_rounded,
      'shop' => Icons.shopping_bag_rounded,
      'auto' => Icons.directions_car_rounded,
      'comedy' || 'entertainment' => Icons.theater_comedy_rounded,
      'education' => Icons.school_rounded,
      'legislative' => Icons.account_balance_rounded,
      'culture' || 'classic' => Icons.palette_rounded,
      _ => Icons.live_tv_rounded,
    };

class _WorldBrowser extends StatefulWidget {
  const _WorldBrowser();

  @override
  State<_WorldBrowser> createState() => _WorldBrowserState();
}

class _WorldBrowserState extends State<_WorldBrowser> {
  final _query = TextEditingController(text: _WorldState.query);
  String _checkedKey = '';

  @override
  void initState() {
    super.initState();
    final world = WorldTv.shared;
    if (!world.isLoaded && !world.loading) world.refresh();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// Teste les chaînes affichées (une fois par sélection).
  void _checkSoon(List<WorldChannel> list) {
    final key = '${_WorldState.mode}|${WorldTv.shared.country}|${_WorldState.category}|${_WorldState.language}|${_WorldState.query}|${list.length}';
    if (key == _checkedKey) return;
    _checkedKey = key;
    WidgetsBinding.instance.addPostFrameCallback((_) => WorldTv.shared.check(list.take(200)));
  }

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    return ListenableBuilder(
      listenable: Listenable.merge([context.library, _WorldState.changed, context.playback, context.navigation]),
      builder: (context, _) {
        if (!world.isLoaded) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (world.loading) ...[const CircularProgressIndicator(), const SizedBox(height: 14), Text(tr('Chargement des chaînes du monde…'), style: kText(13))],
              if (!world.loading && world.error != null) ...[
                Text(tr('Liste des chaînes du monde injoignable.'), style: kText(14, weight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(world.error!, style: kText(11, color: KPalette.ink54), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: () => world.refresh(force: true), child: Text(tr('Réessayer'))),
              ],
            ]),
          );
        }
        final list = worldSelection(context);
        _checkSoon(list);
        final narrow = MediaQuery.sizeOf(context).width < 600;
        final playing = worldPlaying(context);
        final landscapePhone = Device.isPhone && MediaQuery.orientationOf(context) == Orientation.landscape;
        // Mode cinéma / plein écran (bouton du lecteur, double-clic, F11) : le lecteur occupe tout l'écran Monde.
        if (playing && (landscapePhone || context.navigation.theater)) return const PlayerPane();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Lecteur propre au Monde : la chaîne se lit ici, le Direct de l'abonnement reste libre (MultiVue possible).
          if (playing)
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * (narrow ? 0.34 : 0.46)),
                child: const AspectRatio(aspectRatio: 16 / 9, child: PlayerPane()),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(narrow ? 12 : 22, 14, narrow ? 12 : 22, 6),
            child: Wrap(spacing: 12, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              _title(context),
              SizedBox(
                width: narrow ? double.infinity : 280,
                child: TextField(
                  controller: _query,
                  style: kText(13),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    hintText: tr('Rechercher une chaîne (tous pays)'),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () => setState(() {
                              _query.clear();
                              _WorldState.query = '';
                            }),
                          ),
                  ),
                  onChanged: (v) => setState(() => _WorldState.query = v),
                ),
              ),
              FilterChip(
                label: Text(tr('Hors ligne aussi'), style: kText(12)),
                selected: world.showOffline,
                onSelected: world.setShowOffline,
              ),
              IconButton(
                tooltip: tr('Retester ces chaînes'),
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () {
                  world.clearChecks(list);
                  _checkedKey = '';
                  setState(() {});
                },
              ),
              HelpLink(label: tr('Aide'), page: 'chaines-du-monde'),
            ]),
          ),
          if (_WorldState.mode == WorldMode.countries && _WorldState.query.isEmpty) _categoryChips(context),
          Padding(
            padding: EdgeInsets.fromLTRB(narrow ? 12 : 22, 4, 22, 8),
            child: Text(_status(list), style: kText(11, color: KPalette.ink54)),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(child: Text(tr('Aucune chaîne ici.'), style: kText(13, color: KPalette.ink60)))
                : GridView.builder(
                    padding: EdgeInsets.fromLTRB(narrow ? 12 : 22, 0, narrow ? 12 : 22, 120),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: narrow ? 600 : 340,
                      mainAxisExtent: 76,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) => _ChannelCard(channel: list[i], list: list),
                  ),
          ),
        ]);
      },
    );
  }

  Widget _title(BuildContext context) {
    final world = WorldTv.shared;
    if (_WorldState.query.isNotEmpty) return Text(tr('Recherche'), style: kRounded(22, FontWeight.w800));
    return switch (_WorldState.mode) {
      WorldMode.countries => Row(mainAxisSize: MainAxisSize.min, children: [
          WorldFlag(country: world.countryOf(world.country), height: 22),
          const SizedBox(width: 10),
          Text(world.countryOf(world.country)?.name ?? world.country, style: kRounded(22, FontWeight.w800)),
        ]),
      WorldMode.categories => Text(_WorldState.category == null ? tr('Choisissez une catégorie') : worldCategoryLabel(_WorldState.category!), style: kRounded(22, FontWeight.w800)),
      WorldMode.languages => Text(_WorldState.language == null ? tr('Choisissez une langue') : world.languageName(_WorldState.language!), style: kRounded(22, FontWeight.w800)),
      WorldMode.favorites => Text(tr('Favoris'), style: kRounded(22, FontWeight.w800)),
    };
  }

  Widget _categoryChips(BuildContext context) {
    final world = WorldTv.shared;
    final adult = context.library.showAdult;
    final counts = <String, int>{};
    for (final c in world.channels) {
      if (c.country != world.country || !world.visible(c, adult: adult)) continue;
      for (final g in c.categories) {
        counts[g] = (counts[g] ?? 0) + 1;
      }
    }
    final keys = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(label: Text(tr('Toutes'), style: kText(12)), selected: _WorldState.category == null, onSelected: (_) => setState(() => _WorldState.category = null)),
          ),
          for (final k in keys)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                avatar: Icon(_categoryIcon(k), size: 15),
                label: Text('${worldCategoryLabel(k)} ${counts[k]}', style: kText(12)),
                selected: _WorldState.category == k,
                onSelected: (_) => setState(() => _WorldState.category = _WorldState.category == k ? null : k),
              ),
            ),
        ],
      ),
    );
  }

  String _status(List<WorldChannel> list) {
    final world = WorldTv.shared;
    final online = list.where((c) => world.liveOf(c) == WorldLive.online).length;
    final checking = list.where(world.isChecking).length;
    final date = world.generated;
    final parts = [
      '${list.length} ${tr(list.length == 1 ? 'chaîne' : 'chaînes')}',
      '$online ${tr('en ligne')}',
      if (checking > 0) '${tr('test en cours')} ($checking)',
      if (date != null) '${tr('liste du')} ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}',
      'iptv-org',
    ];
    return parts.join(' · ');
  }
}

/// Pastille d'état : vert en ligne, gris hors ligne, orange en cours de test, contour si inconnu.
class WorldLiveDot extends StatelessWidget {
  const WorldLiveDot({super.key, required this.channel, this.size = 9});
  final WorldChannel channel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    final checking = world.isChecking(channel);
    final live = world.liveOf(channel);
    final color = checking
        ? KPalette.orange
        : switch (live) {
            WorldLive.online => const Color(0xFF34C759),
            WorldLive.offline => Colors.grey,
            WorldLive.unknown => Colors.transparent,
          };
    return Tooltip(
      message: checking ? tr('Test en cours') : switch (live) { WorldLive.online => tr('En ligne'), WorldLive.offline => tr('Hors ligne'), WorldLive.unknown => tr('Non testée') },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: live == WorldLive.unknown && !checking ? KPalette.ink38 : color, width: 1.4)),
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({required this.channel, required this.list});
  final WorldChannel channel;
  final List<WorldChannel> list;

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    final c = channel;
    final favorite = context.library.isFavorite(c.itemId);
    final offline = world.liveOf(c) == WorldLive.offline;
    final subtitle = [
      if (_WorldState.mode != WorldMode.countries || _WorldState.query.isNotEmpty) world.countryOf(c.country)?.name ?? c.country,
      ...c.categories.take(2).map((g) => worldCategoryLabel(g)),
      if (c.quality != null) c.quality!,
    ].join(' · ');
    return Opacity(
      opacity: offline ? 0.5 : 1,
      child: Material(
        color: context.playback.current?.id == c.itemId ? KPalette.accent.withValues(alpha: 0.22) : KPalette.ink.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => playWorldChannel(context, c, list),
          onLongPress: () => toggleWorldFavorite(context, c),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(children: [
              LogoView(url: c.logo, name: c.name, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Row(children: [
                    WorldLiveDot(channel: c),
                    const SizedBox(width: 6),
                    Expanded(child: Text(c.name, style: kText(14, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 3),
                  Row(children: [
                    if (_WorldState.mode != WorldMode.countries || _WorldState.query.isNotEmpty) ...[
                      WorldFlag(country: world.countryOf(c.country), height: 11),
                      const SizedBox(width: 5),
                    ],
                    Expanded(child: Text(subtitle, style: kText(11, color: KPalette.ink54), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                  ?_nowNext(context, c),
                ]),
              ),
              if (context.settings.multiviewAvailableFor(context.library.multiviewSources))
                IconButton(
                  tooltip: tr('Ajouter à la MultiVue'),
                  icon: Icon(Icons.grid_view_rounded, color: KPalette.ink38, size: 20),
                  onPressed: () {
                    final item = world.itemFor(c);
                    context.library.rememberExtra(item);
                    openMultiView(context, add: item);
                  },
                ),
              IconButton(
                tooltip: favorite ? tr('Retirer des favoris') : tr('Ajouter aux favoris du Direct'),
                icon: Icon(favorite ? Icons.star_rounded : Icons.star_outline_rounded, color: favorite ? KPalette.orange : KPalette.ink38),
                onPressed: () => toggleWorldFavorite(context, c),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// En ce moment / À suivre d'une chaîne du monde (guide xmltvfr.fr ou guide de l'abonnement) ; touché : fiche du programme.
Widget? _nowNext(BuildContext context, WorldChannel c, {bool tv = false}) {
  final epg = context.guide.epg;
  final now = epg.current(c.id);
  if (now == null) return null;
  final next = epg.upcoming(c.id, afterS: now.stopS - 1, limit: 1).firstOrNull;
  String hm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  final line = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
    const SizedBox(height: 4),
    Text('${hm(now.start)}  ${now.title}',
        style: tv ? kTextD(14) : kText(12, weight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
    const SizedBox(height: 3),
    ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(value: now.progress(), minHeight: 3, color: KPalette.orange, backgroundColor: KPalette.ink.withValues(alpha: 0.1)),
    ),
    if (next != null)
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text('${hm(next.start)}  ${next.title}',
            style: tv ? kTextD(12, color: Colors.white54) : kText(11, color: KPalette.ink54), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
  ]);
  if (tv) return line;
  return GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => showProgrammeInfo(context, WorldTv.shared.itemFor(c), now),
    child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 36), child: line),
  );
}

// MARK: Écran TV (télécommande)

/// Chaînes du monde sur Android TV : colonne des pays (ou catégories, langues) à gauche, chaînes à droite.
/// Haut / Bas pour se déplacer, Droite pour passer aux chaînes, OK pour regarder, appui long sur OK : favori.
class TvWorldScreen extends StatefulWidget {
  const TvWorldScreen({super.key});

  /// Touche Retour : referme d'abord le lecteur du Monde.
  static bool Function()? onBack;

  @override
  State<TvWorldScreen> createState() => _TvWorldScreenState();
}

class _TvWorldScreenState extends State<TvWorldScreen> {
  String _checkedKey = '';

  /// Lecteur plein écran du Monde (Haut / Bas : zapping dans la liste, Retour : revient à la liste).
  bool _player = false;

  @override
  void initState() {
    super.initState();
    final world = WorldTv.shared;
    if (!world.isLoaded && !world.loading) world.refresh();
    TvWorldScreen.onBack = _back;
  }

  @override
  void dispose() {
    if (TvWorldScreen.onBack == _back) TvWorldScreen.onBack = null;
    super.dispose();
  }

  bool _back() {
    if (!_player) return false;
    context.playback.stop();
    setState(() => _player = false);
    return true;
  }

  KeyEventResult _playerKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowUp || event.logicalKey == LogicalKeyboardKey.channelUp) {
      zapChannel(context, -1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown || event.logicalKey == LogicalKeyboardKey.channelDown) {
      zapChannel(context, 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  List<(String, String, WorldCountry?, IconData?, bool, VoidCallback)> _sideEntries(BuildContext context) {
    final world = WorldTv.shared;
    final adult = context.library.showAdult;
    final out = <(String, String, WorldCountry?, IconData?, bool, VoidCallback)>[];
    for (final m in WorldMode.values) {
      out.add(('mode:${m.name}', _modeLabel(m), null, switch (m) {
        WorldMode.countries => Icons.flag_rounded,
        WorldMode.categories => Icons.category_rounded,
        WorldMode.languages => Icons.translate_rounded,
        WorldMode.favorites => Icons.star_rounded,
      }, _WorldState.mode == m, () => setState(() => _WorldState.mode = m)));
    }
    out.add(('mode:offline', tr('Hors ligne aussi'), null, world.showOffline ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, false, () => world.setShowOffline(!world.showOffline)));
    final visible = [for (final c in world.channels) if (world.visible(c, adult: adult) && (_WorldState.mode == WorldMode.countries || world.countryAllowed(c))) c];
    switch (_WorldState.mode) {
      case WorldMode.countries:
        final counts = <String, int>{};
        for (final c in visible) {
          counts[c.country] = (counts[c.country] ?? 0) + 1;
        }
        final list = world.orderedCountries(counts);
        for (final c in list) {
          out.add((c.code, '${c.name}  ${counts[c.code]}', c, null, c.code == world.country, () => setState(() {
                world.setCountry(c.code);
                _WorldState.category = null;
              })));
        }
        if (world.myCountries.isNotEmpty) {
          out.add(('all:countries', world.showAllCountries ? tr('Mes pays seulement') : tr('Tous les pays'), null, Icons.public_rounded, false,
              () => setState(() => world.setShowAllCountries(!world.showAllCountries))));
        }
      case WorldMode.categories:
        final counts = <String, int>{};
        for (final c in visible) {
          for (final g in c.categories) {
            counts[g] = (counts[g] ?? 0) + 1;
          }
        }
        final keys = counts.keys.toList()..sort((a, b) => worldCategoryLabel(a).compareTo(worldCategoryLabel(b)));
        for (final k in keys) {
          out.add((k, '${worldCategoryLabel(k)}  ${counts[k]}', null, _categoryIcon(k), _WorldState.category == k, () => setState(() => _WorldState.category = k)));
        }
      case WorldMode.languages:
        final counts = <String, int>{};
        for (final c in visible) {
          for (final l in c.languages) {
            counts[l] = (counts[l] ?? 0) + 1;
          }
        }
        final keys = counts.keys.toList()..sort((a, b) => counts[b]!.compareTo(counts[a]!));
        for (final k in keys.take(80)) {
          out.add((k, '${world.languageName(k)}  ${counts[k]}', null, Icons.translate_rounded, _WorldState.language == k, () => setState(() => _WorldState.language = k)));
        }
      case WorldMode.favorites:
        break;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    return Scaffold(
      backgroundColor: KPalette.night,
      body: ListenableBuilder(
        listenable: Listenable.merge([world, context.library, context.playback]),
        builder: (context, _) {
          if (_player && worldPlaying(context)) {
            return Focus(autofocus: true, onKeyEvent: _playerKey, child: const PlayerPane(tvMode: true));
          }
          if (!world.isLoaded) {
            return Center(
              child: world.loading
                  ? Text(tr('Chargement des chaînes du monde…'), style: kTextD(22))
                  : Text('${tr('Liste des chaînes du monde injoignable.')}\n${world.error ?? ''}', style: kTextD(20), textAlign: TextAlign.center),
            );
          }
          _WorldState.query = '';
          final side = _sideEntries(context);
          final list = worldSelection(context);
          final key = '${_WorldState.mode}|${world.country}|${_WorldState.category}|${_WorldState.language}|${list.length}';
          if (key != _checkedKey) {
            _checkedKey = key;
            WidgetsBinding.instance.addPostFrameCallback((_) => world.check(list.take(120)));
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(48, 32, 48, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 340,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(tr('Chaînes du monde'), style: kRounded(30, FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text('iptv-org · ${list.length} ${tr('chaînes')}', style: kTextD(14, color: Colors.white54)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemExtent: 58,
                      padding: EdgeInsets.only(bottom: MediaQuery.sizeOf(context).height / 2),
                      itemCount: side.length,
                      itemBuilder: (context, i) {
                        final e = side[i];
                        final country = _WorldState.mode == WorldMode.countries && e.$3 != null;
                        return _TvItem(
                          autofocus: e.$5 && !e.$1.startsWith('mode:'),
                          selected: e.$5,
                          onSelect: e.$6,
                          // Appui long sur OK : ajouter ou retirer ce pays de « Mes pays » (★ = dans mes pays).
                          onLongSelect: country ? () => setState(() => world.toggleMine(e.$1)) : null,
                          builder: (focused) => Row(children: [
                            const SizedBox(width: 14),
                            if (e.$3 != null) WorldFlag(country: e.$3, height: 22) else Icon(e.$4, color: Colors.white70, size: 24),
                            const SizedBox(width: 14),
                            Expanded(child: TvMarquee(e.$2, style: kTextD(18, weight: e.$5 ? FontWeight.w800 : FontWeight.w500), active: focused)),
                            if (country && world.isMine(e.$1)) const Padding(padding: EdgeInsets.only(right: 10), child: Icon(Icons.star_rounded, color: KPalette.orange, size: 20)),
                          ]),
                        );
                      },
                    ),
                  ),
                ]),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: list.isEmpty
                    ? Center(child: Text(tr('Aucune chaîne ici.'), style: kTextD(20, color: Colors.white54)))
                    : GridView.builder(
                        padding: EdgeInsets.only(top: 8, bottom: MediaQuery.sizeOf(context).height / 2),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 380, mainAxisExtent: 96, crossAxisSpacing: 16, mainAxisSpacing: 16),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final c = list[i];
                          final favorite = context.library.isFavorite(c.itemId);
                          return _TvItem(
                            onSelect: () {
                              playWorldChannel(context, c, list);
                              setState(() => _player = true);
                            },
                            onLongSelect: () => toggleWorldFavorite(context, c),
                            builder: (focused) => Opacity(
                              opacity: world.liveOf(c) == WorldLive.offline ? 0.5 : 1,
                              child: Row(children: [
                                const SizedBox(width: 12),
                                LogoView(url: c.logo, name: c.name, size: 64),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Row(children: [
                                      WorldLiveDot(channel: c, size: 12),
                                      const SizedBox(width: 8),
                                      Expanded(child: TvMarquee(c.name, style: kTextD(18, weight: FontWeight.w700), active: focused)),
                                      if (favorite) const Icon(Icons.star_rounded, color: KPalette.orange, size: 22),
                                    ]),
                                    const SizedBox(height: 4),
                                    _nowNext(context, c, tv: true) ??
                                        Text(c.categories.take(2).map((g) => worldCategoryLabel(g)).join(' · '), style: kTextD(13, color: Colors.white54), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ]),
                                ),
                              ]),
                            ),
                          );
                        },
                      ),
              ),
            ]),
          );
        },
      ),
    );
  }
}

/// Élément sélectionnable à la télécommande (OK, appui long sur OK).
class _TvItem extends StatefulWidget {
  const _TvItem({required this.builder, required this.onSelect, this.onLongSelect, this.selected = false, this.autofocus = false});
  final Widget Function(bool focused) builder;
  final VoidCallback onSelect;
  final VoidCallback? onLongSelect;
  final bool selected;
  final bool autofocus;

  @override
  State<_TvItem> createState() => _TvItemState();
}

class _TvItemState extends State<_TvItem> {
  bool _focused = false;
  DateTime? _down;

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final k = event.logicalKey;
    if (k != LogicalKeyboardKey.select && k != LogicalKeyboardKey.enter && k != LogicalKeyboardKey.gameButtonA) return KeyEventResult.ignored;
    if (event is KeyDownEvent) {
      _down = DateTime.now();
      return KeyEventResult.handled;
    }
    if (event is KeyRepeatEvent) return KeyEventResult.handled;
    if (event is KeyUpEvent) {
      final long = _down != null && DateTime.now().difference(_down!) > const Duration(milliseconds: 600);
      _down = null;
      if (long && widget.onLongSelect != null) {
        widget.onLongSelect!();
      } else {
        widget.onSelect();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
        autofocus: widget.autofocus,
        onFocusChange: (f) {
          setState(() => _focused = f);
          if (f) Scrollable.ensureVisible(context, alignment: 0.5, duration: const Duration(milliseconds: 160));
        },
        onKeyEvent: _key,
        child: GestureDetector(
          onTap: widget.onSelect,
          onLongPress: widget.onLongSelect,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
            child: TvFocusBox(
              selected: _focused,
              scale: 1.03,
              radius: 14,
              child: Container(
                color: widget.selected ? Colors.white.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.06),
                child: widget.builder(_focused),
              ),
            ),
          ),
        ),
      );
}
