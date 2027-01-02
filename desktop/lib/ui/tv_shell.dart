import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';
import 'tv_marquee.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';

import '../app_state.dart';
import '../core/device.dart';
import '../core/details.dart' show SeriesSeason;
import '../core/downloads.dart' show DownloadStatus;
import '../core/log.dart';
import '../core/models.dart';
import '../core/tv_setup.dart';
import '../l10n.dart';
import 'tv_home.dart' show tvOpenItem;
import 'tv_keyboard.dart';
import '../main.dart' show mediaSync;
import '../theme.dart';
import '../core/settings.dart' show InterfaceStyle;
import 'player_pane.dart';
import 'tv_cinema.dart';
import 'tv_search.dart';
import 'tv_view.dart';
import 'widgets.dart';

// Interface Android TV : écrans pensés pour la télécommande (flèches, OK, Retour).
// Les touches sont lues avant le système de focus de Flutter (comme l'interface TV du direct) : la sélection est
// gérée ici, par indices, et toujours dessinée avec un contour orange et un léger agrandissement, comme sur Apple TV.

/// Touches de la télécommande.
enum TvKey { up, down, left, right, ok, menu }

TvKey? tvKeyOf(KeyEvent event) {
  final k = event.logicalKey;
  if (k == LogicalKeyboardKey.arrowUp) return TvKey.up;
  if (k == LogicalKeyboardKey.arrowDown) return TvKey.down;
  if (k == LogicalKeyboardKey.arrowLeft) return TvKey.left;
  if (k == LogicalKeyboardKey.arrowRight) return TvKey.right;
  if (k == LogicalKeyboardKey.select || k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.gameButtonA) {
    return TvKey.ok;
  }
  if (k == LogicalKeyboardKey.contextMenu || k == LogicalKeyboardKey.info || k == LogicalKeyboardKey.colorF0Red) return TvKey.menu;
  return null;
}

/// Reçoit les touches de la télécommande tant que l'écran est au premier plan.
mixin TvKeys<T extends StatefulWidget> on State<T> {
  /// Renvoie vrai si la touche est traitée.
  bool onTvKey(TvKey key);

  void startTvKeys() => HardwareKeyboard.instance.addHandler(_tvHandler);
  void stopTvKeys() => HardwareKeyboard.instance.removeHandler(_tvHandler);

  /// Vrai quand l'élément sélectionné a un appui long sur OK : OK agit alors au relâchement, l'appui long
  /// (plus de 0,55 s) appelle [onTvLongOk].
  bool get tvWantsLongOk => false;
  void onTvLongOk() {}
  DateTime? _okDown;
  bool _longFired = false;

  bool _tvHandler(KeyEvent event) {
    if (!mounted) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (_okDown != null && tvKeyOf(event) == TvKey.ok) {
      const threshold = Duration(milliseconds: 550);
      final held = DateTime.now().difference(_okDown!);
      if (event is KeyRepeatEvent) {
        if (!_longFired && held > threshold) {
          _longFired = true;
          onTvLongOk();
        }
        return true;
      }
      if (event is KeyUpEvent) {
        final fired = _longFired;
        _okDown = null;
        if (!fired) held > threshold ? onTvLongOk() : onTvKey(TvKey.ok);
        return true;
      }
    }
    if (event is KeyUpEvent) return false;
    final key = tvKeyOf(event);
    if (key == TvKey.ok && event is KeyDownEvent && tvWantsLongOk) {
      _okDown = DateTime.now();
      _longFired = false;
      return true;
    }
    if (key == null) return false;
    // OK et Menu ne se répètent pas (appui long).
    if (event is KeyRepeatEvent && (key == TvKey.ok || key == TvKey.menu)) return true;
    return onTvKey(key);
  }
}

/// Fond sombre des écrans TV.
class TvBackground extends StatelessWidget {
  const TvBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DarkZone(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF0B0B10), Color(0xFF241236), Color(0xFF3B1233)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      );
}

/// Élément sélectionné : contour orange épais et agrandissement (sans halo).
class TvFocusBox extends StatelessWidget {
  const TvFocusBox({super.key, required this.selected, required this.child, this.radius = 18, this.scale = 1.07});
  final bool selected;
  /// Agrandissement quand l'élément est sélectionné (réduit pour les éléments très larges).
  final double scale;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => AnimatedScale(
        scale: selected ? scale : 1.0,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: selected ? KPalette.orange : Colors.transparent, width: 5),
          ),
          child: ClipRRect(borderRadius: BorderRadius.circular(radius - 4), child: child),
        ),
      );
}

/// Logo de l'application en grand, en transparence derrière l'accueil et les écrans Cinéma.
class TvWatermark extends StatelessWidget {
  const TvWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final side = math.min(math.max(box.maxHeight * 0.95, 400.0), 900.0);
      return Stack(children: [
        Positioned(
          left: box.maxWidth - side * 0.28 - side / 2,
          top: box.maxHeight * 0.52 - side / 2,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: -8 * math.pi / 180,
              child: Opacity(opacity: 0.22, child: Image.asset('assets/images/icon_rounded.png', width: side, height: side, filterQuality: FilterQuality.medium)),
            ),
          ),
        ),
      ]);
    });
  }
}

/// Rappel des touches, en bas de l'écran.
class TvHints extends StatelessWidget {
  const TvHints({super.key, this.items});
  final List<(String, String)>? items;

  @override
  Widget build(BuildContext context) {
    final list = items ?? [('OK', tr('Choisir')), ('◀ ▲ ▼ ▶', tr('Se déplacer')), (tr('Retour'), tr('Revenir')), ('Menu', tr('Journal'))];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final h in list) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
            child: Text(h.$1, style: kTextD(15, weight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Text(tr(h.$2), style: kTextD(15, color: Colors.white70)),
          const SizedBox(width: 28),
        ],
      ],
    );
  }
}

// MARK: Films et séries

enum _Mode { grid, all, detail, episodes, player }

/// Films ou séries : catégories en haut, affiches en dessous, fiche, épisodes puis lecteur plein cadre.
class TvCatalog extends StatefulWidget {
  const TvCatalog({super.key, required this.kind, this.library = false});
  final MediaKind kind;

  /// « Mes vidéos » : vidéothèque (dossiers, serveurs, galerie) au lieu du catalogue IPTV.
  final bool library;

  /// Élément à ouvrir directement sur sa fiche (depuis l'accueil, la recherche, les favoris…).
  static MediaItem? pendingOpen;

  /// Touche Retour : revient d'un cran (lecteur, épisodes, fiche). Vrai si quelque chose a été refermé.
  static bool Function()? onBack;

  @override
  State<TvCatalog> createState() => _TvCatalogState();
}

class _TvCatalogState extends State<TvCatalog> with TvKeys<TvCatalog> {
  int _chip = 0;
  /// Bouton « Rechercher » en haut de l'écran (▲ depuis les catégories ou la première rangée).
  bool _inSearch = false;
  int _cell = 0;
  bool _inChips = false;
  _Mode _mode = _Mode.grid;
  MediaItem? _item;
  int _button = 0; // fiche : Lecture, Épisodes, Favori
  int _season = 0;
  int _episode = 0; // -1 : en-tête (saison, OK = télécharger la saison)
  bool _epIcon = false; // le focus est sur l'icône de téléchargement de l'épisode
  final _epScroll = ScrollController();
  int _columns = 6;
  double _rowHeight = 300;
  final _scroll = ScrollController();
  final _chipScroll = ScrollController();
  final _rails = GlobalKey<TvRailsState>();

  // « Voir tout » du mode Cinéma : une rangée en grille complète, avec choix du tri.
  String _allTitle = '';
  List<MediaItem> _allItems = const [];
  List<MediaItem> _allSorted = const [];
  int _allCell = 0;
  int _allSort = 0;
  bool _allInHeader = false;
  bool _fromAll = false; // la fiche ou le lecteur a été ouvert depuis « Voir tout » : Retour y revient
  final _allScroll = ScrollController();

  bool get _useRails => !widget.library && context.settings.interfaceFor(widget.kind) == InterfaceStyle.cinema;
  bool get _live => widget.kind == MediaKind.live && !widget.library;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    TvCatalog.onBack = _back;
    if (!widget.library) _chip = _startChip();
    if (widget.kind == MediaKind.live && !widget.library && context.playback.current?.kind == MediaKind.live) {
      _mode = _Mode.player; // une chaîne est déjà lancée (depuis l'accueil, le guide…)
    }
    final pending = TvCatalog.pendingOpen;
    if (pending != null) {
      TvCatalog.pendingOpen = null;
      _item = pending;
      _mode = _Mode.detail;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? context.info.load(pending) : null);
    }
  }

  @override
  void dispose() {
    stopTvKeys();
    if (TvCatalog.onBack == _back) TvCatalog.onBack = null;
    _scroll.dispose();
    _allScroll.dispose();
    _chipScroll.dispose();
    super.dispose();
  }

  /// Puce de départ d'après Réglages > Page de départ (Toutes, Favoris, Récents, Dernière consultée ou une catégorie).
  int _startChip() {
    final settings = context.settings;
    final kind = widget.kind;
    var mode = settings.startPage(kind);
    if (mode == 'last') mode = settings.startLast(kind);
    switch (mode) {
      case 'favorites':
        return 1;
      case 'recents':
        return 2;
    }
    if (mode.startsWith('cat:')) {
      final i = context.library.categories(kind).indexOf(mode.substring(4));
      if (i >= 0) return 3 + i;
    }
    return 0;
  }

  /// Mémorise la page consultée (option « Dernière consultée »).
  void _rememberChip() {
    if (widget.library) return;
    final value = switch (_chip) {
      0 => 'all',
      1 => 'favorites',
      2 => 'recents',
      _ => 'cat:${context.library.categories(widget.kind)[(_chip - 3).clamp(0, context.library.categories(widget.kind).length - 1)]}',
    };
    context.settings.rememberStart(widget.kind, value);
  }

  bool _back() {
    switch (_mode) {
      case _Mode.player:
        if (_live && (TVView.onBack?.call() ?? false)) return true;
        final playback = context.playback;
        if (playback.current != null) playback.stop();
        setState(() => _mode = _live ? (_fromAll ? _Mode.all : _Mode.grid) : (_item?.kind == MediaKind.series ? _Mode.episodes : _Mode.detail));
        return true;
      case _Mode.episodes:
        setState(() => _mode = _Mode.detail);
        return true;
      case _Mode.detail:
        setState(() => _mode = _fromAll ? _Mode.all : _Mode.grid);
        return true;
      case _Mode.all:
        setState(() {
          _mode = _Mode.grid;
          _fromAll = false;
        });
        return true;
      case _Mode.grid:
        return false;
    }
  }

  List<String> get _chipNames {
    final library = context.library;
    if (widget.library) return [tr('Tout'), tr('Favoris'), tr('Récents')];
    return [tr('Tout'), tr('Favoris'), tr('Récents'), ...library.categories(widget.kind)];
  }

  List<MediaItem> get _items {
    final library = context.library;
    final kind = widget.kind;
    if (widget.library) {
      final all = library.libraryItems();
      return switch (_chip) {
        0 => all,
        1 => [for (final i in all) if (library.isFavorite(i.id)) i],
        _ => [for (final i in library.recents) if (library.isLibraryItem(i)) i],
      };
    }
    return switch (_chip) {
      0 => library.items(kind),
      1 => library.favoritesOf(kind),
      2 => library.recentsOf(kind),
      _ => library.itemsInCategory(kind, library.categories(kind)[_chip - 3]),
    };
  }

  @override
  bool get tvWantsLongOk => _mode == _Mode.grid && !_inSearch && _useRails && (_rails.currentState?.onResume ?? false);

  @override
  void onTvLongOk() => _rails.currentState?.resumeMenu();

  @override
  bool onTvKey(TvKey key) {
    if (_mode == _Mode.player) return false; // le lecteur gère lui-même les touches
    setState(() {
      switch (_mode) {
        case _Mode.grid:
          if (_inSearch) {
            if (key == TvKey.ok) _openSearch();
            if (key == TvKey.down) _inSearch = false;
            return;
          }
          if (_useRails) {
            _rails.currentState?.handle(key);
          } else {
            _gridKey(key);
          }
        case _Mode.all:
          _allKey(key);
        case _Mode.detail:
          _detailKey(key);
        case _Mode.episodes:
          _episodesKey(key);
        case _Mode.player:
          break;
      }
    });
    if (key == TvKey.menu) openTvLog(context);
    return true;
  }

  void _gridKey(TvKey key) {
    final items = _items;
    if (_inChips) {
      final count = _chipNames.length;
      switch (key) {
        case TvKey.left:
          _chip = (_chip - 1 + count) % count;
          _cell = 0;
        case TvKey.right:
          _chip = (_chip + 1) % count;
          _cell = 0;
        case TvKey.down:
          if (items.isNotEmpty) _inChips = false;
        case TvKey.up:
          _inSearch = true;
        case TvKey.ok:
        case TvKey.menu:
          break;
      }
      _scroll.hasClients ? _scroll.jumpTo(0) : null;
      _ensureChipVisible();
      if (key == TvKey.left || key == TvKey.right) _rememberChip();
      return;
    }
    switch (key) {
      case TvKey.left:
        if (_cell % _columns > 0) _cell--;
      case TvKey.right:
        if (_cell % _columns < _columns - 1 && _cell + 1 < items.length) _cell++;
      case TvKey.down:
        if (_cell + _columns < items.length) _cell += _columns;
      case TvKey.up:
        if (_cell - _columns >= 0) {
          _cell -= _columns;
        } else {
          _inChips = true;
        }
      case TvKey.ok:
        if (items.isNotEmpty) _openItem(items[_cell.clamp(0, items.length - 1)]);
      case TvKey.menu:
        break;
    }
    _ensureCellVisible();
  }

  // MARK: « Voir tout » (mode Cinéma)

  static const _sortLabels = ['Ordre du fournisseur', 'Trier de A à Z', 'Ajout récent', 'Année'];

  void _openAll(String title, List<MediaItem> items) {
    setState(() {
      _mode = _Mode.all;
      _allTitle = title;
      _allItems = items;
      _allSort = 0;
      _allCell = 0;
      _allInHeader = false;
      _fromAll = false;
      _applyAllSort();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_allScroll.hasClients) _allScroll.jumpTo(0);
    });
  }

  void _applyAllSort() {
    final list = List<MediaItem>.of(_allItems);
    switch (_allSort) {
      case 1:
        list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
      case 2:
        list.sort((a, b) => (b.added ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(a.added ?? DateTime.fromMillisecondsSinceEpoch(0)));
      case 3:
        list.sort((a, b) => (b.year ?? 0).compareTo(a.year ?? 0));
    }
    _allSorted = list;
  }

  /// Dernière rangée du Cinéma : choisir une catégorie parmi toutes, puis la voir en grille.
  void _pickCategory() {
    final library = context.library;
    final kind = widget.kind;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TvMenuPage(
        title: tr('Toutes les catégories'),
        entries: (_) => [
          for (final name in library.categories(kind))
            TvEntry(library.categoryName(kind, name), (c) {
              Navigator.of(c).pop();
              if (mounted) _openAll(library.categoryName(kind, name), library.itemsInCategory(kind, name));
            }, detail: '${library.itemsInCategory(kind, name).length}'),
        ],
      ),
    ));
  }

  void _allKey(TvKey key) {
    final items = _allSorted;
    if (_allInHeader) {
      switch (key) {
        case TvKey.left:
          _allSort = (_allSort + _sortLabels.length - 1) % _sortLabels.length;
          _allCell = 0;
          _applyAllSort();
        case TvKey.right:
          _allSort = (_allSort + 1) % _sortLabels.length;
          _allCell = 0;
          _applyAllSort();
        case TvKey.down:
          if (items.isNotEmpty) _allInHeader = false;
        case TvKey.up:
        case TvKey.ok:
        case TvKey.menu:
          break;
      }
      if (_allScroll.hasClients) _allScroll.jumpTo(0);
      return;
    }
    switch (key) {
      case TvKey.left:
        if (_allCell % _columns > 0) _allCell--;
      case TvKey.right:
        if (_allCell % _columns < _columns - 1 && _allCell + 1 < items.length) _allCell++;
      case TvKey.down:
        if (_allCell + _columns < items.length) _allCell += _columns;
      case TvKey.up:
        if (_allCell - _columns >= 0) {
          _allCell -= _columns;
        } else {
          _allInHeader = true;
        }
      case TvKey.ok:
        if (items.isNotEmpty) {
          _fromAll = true;
          _openItem(items[_allCell.clamp(0, items.length - 1)]);
        }
      case TvKey.menu:
        break;
    }
    if (_allScroll.hasClients) {
      final row = _allCell ~/ _columns;
      final view = _allScroll.position.viewportDimension;
      final target = (row * _rowHeight - (view - _rowHeight) / 2).clamp(0.0, _allScroll.position.maxScrollExtent);
      if (target != _allScroll.offset) _allScroll.animateTo(target, duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
    }
  }

  /// Ouvre un élément : une chaîne est lancée aussitôt ; un film ou une série ouvre sa fiche.
  void _openItem(MediaItem item) {
    if (item.kind == MediaKind.live) {
      _play(item);
      return;
    }
    setState(() {
      _item = item;
      _mode = _Mode.detail;
      _button = 0;
      _season = 0;
      _episode = 0;
    });
    context.info.load(item);
  }

  void _ensureCellVisible() {
    if (!_scroll.hasClients) return;
    final row = _cell ~/ _columns;
    final view = _scroll.position.viewportDimension;
    final target = (row * _rowHeight - (view - _rowHeight) / 2).clamp(0.0, _scroll.position.maxScrollExtent);
    if (target != _scroll.offset) _scroll.animateTo(target, duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
  }

  void _ensureChipVisible() {
    if (!_chipScroll.hasClients) return;
    final target = (_chip * 170.0 - 300).clamp(0.0, _chipScroll.position.maxScrollExtent);
    _chipScroll.animateTo(target, duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
  }

  // Fiche : Lecture / Épisodes / Favori.
  List<String> get _buttons {
    final item = _item!;
    final library = context.library;
    return [
      if (item.kind != MediaKind.series) tr('Lecture') else tr('Épisodes'),
      library.isFavorite(item.id) ? tr('Retirer des favoris') : tr('Ajouter aux favoris'),
      if (item.kind == MediaKind.series || widget.kind != MediaKind.live) context.watch.isWatched(item.id) ? tr('Marquer comme non vu') : tr('Marquer comme vu'),
      tr('Retour'),
    ];
  }

  void _detailKey(TvKey key) {
    final count = _buttons.length;
    switch (key) {
      case TvKey.left:
        _button = (_button - 1 + count) % count;
      case TvKey.right:
        _button = (_button + 1) % count;
      case TvKey.ok:
        final item = _item!;
        if (_button == 0) {
          if (item.kind == MediaKind.series) {
            context.info.load(item); // retente si la série était restée sans épisodes
            _mode = _Mode.episodes;
            _season = 0;
            _episode = 0;
          } else {
            _play(item);
          }
        } else if (_button == 1) {
          context.library.toggleFavorite(item.id);
        } else if (_button == 2 && _buttons.length > 3) {
          _markWatched(item);
        } else {
          _mode = _Mode.grid;
        }
      case TvKey.up:
      case TvKey.down:
      case TvKey.menu:
        break;
    }
  }

  void _episodesKey(TvKey key) {
    final seasons = context.info.seasons(_item!.id) ?? const [];
    if (seasons.isEmpty) {
      if (key == TvKey.ok && !context.info.isLoading(_item!.id)) context.info.load(_item!, force: true);
      return;
    }
    _season = _season.clamp(0, seasons.length - 1);
    final episodes = seasons[_season].episodes;
    _episode = _episode.clamp(-1, episodes.isEmpty ? -1 : episodes.length - 1);
    switch (key) {
      case TvKey.left:
        if (_episode == -1) {
          if (_season > 0) _season--;
        } else if (_epIcon) {
          _epIcon = false;
        }
      case TvKey.right:
        if (_episode == -1) {
          if (_season < seasons.length - 1) _season++;
        } else if (episodes.isNotEmpty) {
          _epIcon = true;
        }
      case TvKey.up:
        _epIcon = false;
        if (_episode > -1) _episode--;
      case TvKey.down:
        _epIcon = false;
        if (_episode < episodes.length - 1) _episode++;
      case TvKey.ok:
        if (_episode == -1) {
          _downloadEpisodes(episodes, seasons[_season].number);
        } else if (episodes.isNotEmpty) {
          final e = episodes[_episode];
          if (_epIcon) {
            _downloadEpisodes([e], seasons[_season].number);
          } else {
            _play(e);
          }
        }
      case TvKey.menu:
        if (episodes.isNotEmpty) _episodeMenu(seasons, _season, episodes[_episode.clamp(0, episodes.length - 1)]);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _followEpisode());
  }

  void _followEpisode() {
    if (!_epScroll.hasClients) return;
    const row = 76.0;
    final view = _epScroll.position.viewportDimension;
    final target = _episode < 0 ? 0.0 : (8 + _episode * row - (view - row) / 2).clamp(0.0, _epScroll.position.maxScrollExtent);
    _epScroll.animateTo(target, duration: const Duration(milliseconds: 110), curve: Curves.easeOut);
  }

  /// Ajoute des épisodes à la file de téléchargement (dossier Séries du dossier Kastideo).
  void _downloadEpisodes(List<MediaItem> list, int season) {
    final downloads = context.downloads;
    var added = 0;
    for (final e in list) {
      if ((e.stream ?? '').startsWith('http') && !downloads.contains(e.id)) {
        downloads.enqueue(e, season: season);
        added++;
      }
    }
    final text = added == 0 ? tr('Déjà dans les téléchargements (Enregistrements).') : (added == 1 ? tr('Téléchargement ajouté : suivez-le dans Enregistrements.') : '$added ${tr('téléchargements ajoutés : suivez-les dans Enregistrements.')}');
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text, style: kTextD(20)), duration: const Duration(seconds: 3)));
  }

  /// Vu / non vu d'un film ou, pour une série, de tous ses épisodes.
  Future<void> _markWatched(MediaItem item) async {
    if (item.kind == MediaKind.series) {
      final seasons = context.info.seasons(item.id) ?? const [];
      final all = [for (final s in seasons) ...s.episodes];
      final watched = all.isNotEmpty && all.every((e) => context.watch.isWatched(e.id));
      for (final e in all) {
        await mediaSync.setPlayed(e, !watched);
      }
    } else {
      await mediaSync.setPlayed(item, !context.watch.isWatched(item.id));
    }
  }

  /// Menu d'un épisode (touche Menu) : vu / non vu pour l'épisode, la saison ou toute la série.
  void _episodeMenu(List<SeriesSeason> seasons, int season, MediaItem episode) {
    final watch = context.watch;
    final seasonNumber = seasons[season].number;
    Future<void> mark(Iterable<MediaItem> list, bool watched) async {
      for (final e in list) {
        await mediaSync.setPlayed(e, watched);
      }
    }
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => TvMenuPage(
        title: episode.displayName,
        entries: (_) => [
          TvEntry(watch.isWatched(episode.id) ? tr('Marquer comme non vu') : tr('Marquer comme vu'), (c) async {
            await mark([episode], !watch.isWatched(episode.id));
            if (c.mounted) Navigator.of(c).pop();
          }, icon: Icons.check_circle_outline_rounded),
          TvEntry(tr('Marquer la saison %s comme vue').replaceAll('%s', '$seasonNumber'), (c) async {
            await mark(seasons[season].episodes, true);
            if (c.mounted) Navigator.of(c).pop();
          }),
          TvEntry(tr('Marquer la saison %s comme non vue').replaceAll('%s', '$seasonNumber'), (c) async {
            await mark(seasons[season].episodes, false);
            if (c.mounted) Navigator.of(c).pop();
          }),
          TvEntry(tr('Marquer toute la série comme vue'), (c) async {
            await mark([for (final s in seasons) ...s.episodes], true);
            if (c.mounted) Navigator.of(c).pop();
          }),
          TvEntry(tr('Marquer toute la série comme non vue'), (c) async {
            await mark([for (final s in seasons) ...s.episodes], false);
            if (c.mounted) Navigator.of(c).pop();
          }),
        ],
      ),
    ));
  }

  Future<void> _play(MediaItem item) async {
    if (!await confirmConnection(context, item)) return;
    if (!mounted) return;
    context.playback.play(item);
    context.library.noteRecent(item);
    setState(() => _mode = _Mode.player);
  }

  @override
  Widget build(BuildContext context) {
    if (_mode == _Mode.player) {
      return _live ? const TVView() : const DarkZone(child: PlayerPane());
    }
    return ListenableBuilder(
      listenable: Listenable.merge([context.library, context.info, context.watch, context.settings]),
      builder: (context, _) => TvBackground(
        child: switch (_mode) {
          _Mode.grid => _gridView(context),
          _Mode.all => _allGrid(context),
          _Mode.detail => _detailView(context),
          _Mode.episodes => _episodesView(context),
          _Mode.player => const SizedBox(),
        },
      ),
    );
  }

  /// Recherche limitée à cet écran (toutes les catégories de ce type).
  void _openSearch() {
    _inSearch = false;
    final title = widget.library ? tr('Mes vidéos') : (_live ? tr('Direct') : (widget.kind == MediaKind.movie ? tr('Films') : tr('Séries')));
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => TvSearchPage(kinds: widget.library ? null : {widget.kind}, libraryOnly: widget.library, scope: title)));
  }

  Widget _searchButton(String title) => TvFocusBox(
        selected: _inSearch,
        radius: 24,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          color: Colors.white.withValues(alpha: _inSearch ? 0.24 : 0.12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.search_rounded, color: Colors.white, size: 26),
            const SizedBox(width: 10),
            Text('${tr('Rechercher')} (▲)', style: kTextD(18, weight: FontWeight.w700)),
          ]),
        ),
      );

  Widget _gridView(BuildContext context) {
    final names = _chipNames;
    final items = _items;
    final title = widget.library ? tr('Mes vidéos') : (_live ? tr('Direct') : (widget.kind == MediaKind.movie ? tr('Films') : tr('Séries')));
    if (_useRails) {
      return Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(60, 20, 60, 0), child: Align(alignment: Alignment.centerRight, child: _searchButton(title))),
        Expanded(
          child: TvRails(
            key: _rails,
            kind: widget.kind,
            onOpen: (item) {
              _fromAll = false;
              _openItem(item);
            },
            onSeeAll: _openAll,
            onCategories: _pickCategory,
            onTop: () => setState(() => _inSearch = true),
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 14), child: TvHints()),
      ]);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 36, 60, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(title, style: kTextD(38, weight: FontWeight.w800)),
            const SizedBox(width: 20),
            Text('${items.length}', style: kTextD(22, color: Colors.white60)),
            const Spacer(),
            _searchButton(title),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            height: 70,
            child: ListView.separated(
              controller: _chipScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              itemCount: names.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, i) {
                final selected = i == _chip;
                final focused = selected && _inChips;
                return TvFocusBox(
                  selected: focused,
                  radius: 24,
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    color: selected ? KPalette.orange : Colors.white.withValues(alpha: 0.14),
                    child: Text(names[i], style: kTextD(19, weight: FontWeight.w700, color: selected ? Colors.black : Colors.white)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? Center(child: Text(context.library.sourcesKnown && context.library.sources.isEmpty ? tr('Aucune source : ajoutez-en une dans Réglages.') : tr('Rien à afficher.'), style: kTextD(22, color: Colors.white70)))
                : LayoutBuilder(builder: (context, box) {
                    const spacing = 22.0;
                    _columns = 6;
                    final width = (box.maxWidth - 24 - spacing * (_columns - 1)) / _columns;
                    final height = _live ? width * 0.66 : width * 1.5;
                    _rowHeight = height + 44 + spacing;
                    return GridView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 40),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _columns,
                        mainAxisSpacing: spacing,
                        crossAxisSpacing: spacing,
                        mainAxisExtent: height + 44,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final item = items[i];
                        final selected = !_inChips && i == _cell;
                        final fraction = context.watch.fraction(item.id);
                        return Column(children: [
                          TvFocusBox(
                            selected: selected,
                            radius: 14,
                            child: Stack(children: [
                              PosterImage(url: item.logo, name: item.name, width: width, height: height, fit: _live ? BoxFit.contain : BoxFit.cover),
                              if (context.watch.isWatched(item.id))
                                const Positioned(top: 8, right: 8, child: Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 28)),
                              if (fraction != null && fraction > 0 && fraction < 1)
                                Positioned(left: 0, right: 0, bottom: 0, child: LinearProgressIndicator(value: fraction, minHeight: 6, color: KPalette.orange)),
                            ]),
                          ),
                          const SizedBox(height: 8),
                          TvMarquee(item.displayName, active: selected, style: kTextD(16, weight: selected ? FontWeight.w700 : FontWeight.w500)),
                        ]);
                      },
                    );
                  }),
          ),
          const TvHints(),
        ],
      ),
    );
  }

  /// « Voir tout » : tous les contenus d'une rangée du Cinéma, en grille, avec choix du tri (▲ puis ◀ ▶).
  Widget _allGrid(BuildContext context) {
    final items = _allSorted;
    return Padding(
      padding: const EdgeInsets.fromLTRB(60, 36, 60, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Flexible(child: Text(_allTitle, style: kTextD(38, weight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 20),
          Text('${items.length}', style: kTextD(22, color: Colors.white60)),
        ]),
        const SizedBox(height: 14),
        SizedBox(
          height: 64,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: TvFocusBox(
                selected: _allInHeader,
                radius: 24,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  color: Colors.white.withValues(alpha: 0.14),
                  child: Text('◀  ${tr('Tri')} : ${tr(_sortLabels[_allSort])}  ▶', style: kTextD(19, weight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(tr('Rien à afficher.'), style: kTextD(22, color: Colors.white70)))
              : LayoutBuilder(builder: (context, box) {
                  const spacing = 22.0;
                  _columns = 6;
                  final width = (box.maxWidth - 24 - spacing * (_columns - 1)) / _columns;
                  final live = widget.kind == MediaKind.live;
                  final height = live ? width * 0.66 : width * 1.5;
                  _rowHeight = height + 44 + spacing;
                  return GridView.builder(
                    controller: _allScroll,
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 40),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _columns, mainAxisSpacing: spacing, crossAxisSpacing: spacing, mainAxisExtent: height + 44),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final item = items[i];
                      final selected = !_allInHeader && i == _allCell;
                      final fraction = context.watch.fraction(item.id);
                      return Column(children: [
                        TvFocusBox(
                          selected: selected,
                          radius: 14,
                          child: Stack(children: [
                            PosterImage(url: item.logo, name: item.name, width: width, height: height, fit: live ? BoxFit.contain : BoxFit.cover),
                            if (context.watch.isWatched(item.id)) const Positioned(top: 8, right: 8, child: Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 28)),
                            if (fraction != null && fraction > 0 && fraction < 1) Positioned(left: 0, right: 0, bottom: 0, child: LinearProgressIndicator(value: fraction, minHeight: 6, color: KPalette.orange)),
                          ]),
                        ),
                        const SizedBox(height: 8),
                        TvMarquee(item.displayName, active: selected, style: kTextD(16, weight: selected ? FontWeight.w700 : FontWeight.w500)),
                      ]);
                    },
                  );
                }),
        ),
        TvHints(items: _allInHeader
            ? [('◀ ▶', tr('Changer le tri')), ('▼', tr('Se déplacer')), ('Retour', tr('Revenir'))]
            : [('OK', tr('Ouvrir')), ('◀ ▲ ▼ ▶', tr('Se déplacer')), ('▲', tr('Tri')), ('Retour', tr('Revenir'))]),
      ]),
    );
  }

  final _buttonKeys = List.generate(8, (_) => GlobalKey());

  Widget _detailView(BuildContext context) {
    final item = _item!;
    final d = context.info.details(item.id);
    final buttons = _buttons;
    final parts = <String>[
      if ((d?.year ?? item.year) != null) '${d?.year ?? item.year}',
      if (d?.runtime != null) '${d!.runtime} min',
      if (d?.rating != null) '★ ${d!.rating!.toStringAsFixed(1)}',
      if (d != null && d.genres.isNotEmpty) d.genres.take(3).join(', '),
      if (d?.country != null && d!.country!.isNotEmpty) d.country!,
      if (d?.seasonCount != null) '${d!.seasonCount} ${tr('saisons')}',
    ];
    final directors = d == null || d.directors.isEmpty ? null : d.directors.take(3).join(', ');
    final cast = d == null || d.cast.isEmpty ? null : d.cast.take(7).map((c) => c.name).join(', ');
    // Le bouton choisi reste visible quand la rangée dépasse la largeur de l'écran.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final key = _buttonKeys[_button.clamp(0, _buttonKeys.length - 1)];
      final ctx = key.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.5, duration: const Duration(milliseconds: 150), curve: Curves.easeOut);
    });
    return Stack(children: [
      if (d?.backdrop != null)
        Positioned.fill(
          child: Opacity(opacity: 0.28, child: PosterImage(url: d!.backdrop, name: item.name, width: double.infinity, height: double.infinity, fit: BoxFit.cover)),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(80, 44, 80, 24),
        child: Column(children: [
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PosterImage(url: d?.poster ?? item.logo, name: item.name, width: 330, height: 495),
              ),
              const SizedBox(width: 44),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d?.title ?? item.displayName, style: kTextD(42, weight: FontWeight.w800), maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (d?.tagline != null && d!.tagline!.isNotEmpty)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(d.tagline!, maxLines: 1, overflow: TextOverflow.ellipsis, style: kTextD(20, color: Colors.white60).copyWith(fontStyle: FontStyle.italic))),
                  const SizedBox(height: 8),
                  Text(parts.join('  ·  '), style: kTextD(20, color: Colors.white70), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Flexible(
                        child: Text(
                          d?.plot ?? (context.info.isLoading(item.id) ? tr('Chargement…') : ''),
                          maxLines: 7,
                          overflow: TextOverflow.ellipsis,
                          style: kTextD(20, color: Colors.white).copyWith(height: 1.4),
                        ),
                      ),
                      if (directors != null) ...[
                        const SizedBox(height: 12),
                        Text('${tr('De')} : $directors', maxLines: 1, overflow: TextOverflow.ellipsis, style: kTextD(18, color: Colors.white70)),
                      ],
                      if (cast != null) ...[
                        const SizedBox(height: 6),
                        Text('${tr('Avec')} : $cast', maxLines: 2, overflow: TextOverflow.ellipsis, style: kTextD(18, color: Colors.white70)),
                      ],
                      if (!context.settings.usesTMDB) ...[
                        const SizedBox(height: 10),
                        Text(tr('Fiche limitée : ajoutez une clé TMDB (Réglages > Clé TMDB) pour l\'affiche, le résumé et la distribution.'), style: kTextD(16, color: KPalette.orange)),
                      ] else if (d != null && d.tmdbId == null && !context.info.isLoading(item.id)) ...[
                        const SizedBox(height: 10),
                        Text(tr('Aucune fiche TMDB trouvée pour ce titre.'), style: kTextD(16, color: Colors.white54)),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 92,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const NeverScrollableScrollPhysics(),
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      child: Row(children: [
                        for (var i = 0; i < buttons.length; i++) ...[
                          if (i > 0) const SizedBox(width: 16),
                          KeyedSubtree(
                            key: _buttonKeys[i],
                            child: TvFocusBox(
                              selected: _button == i,
                              radius: 20,
                              child: Container(
                                height: 72,
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                alignment: Alignment.center,
                                color: i == 0 ? KPalette.orange : Colors.white.withValues(alpha: 0.16),
                                child: Text(buttons[i], style: kTextD(20, weight: FontWeight.w800, color: i == 0 ? Colors.black : Colors.white)),
                              ),
                            ),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          const TvHints(),
        ]),
      ),
    ]);
  }

  Widget _episodesView(BuildContext context) {
    final item = _item!;
    final seasons = context.info.seasons(item.id);
    if (seasons == null || seasons.isEmpty) {
      final loading = context.info.isLoading(item.id);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(loading ? tr('Chargement…') : tr('Aucun épisode reçu du fournisseur.'), style: kTextD(26, color: Colors.white70)),
          if (!loading) ...[
            const SizedBox(height: 12),
            Text(tr('OK : réessayer. Le Journal (Réglages > Journal) indique la réponse du fournisseur.'), style: kTextD(18, color: Colors.white54)),
          ],
        ]),
      );
    }
    final s = _season.clamp(0, seasons.length - 1);
    final episodes = seasons[s].episodes;
    final selected = _episode.clamp(-1, episodes.isEmpty ? -1 : episodes.length - 1);
    final downloads = context.downloads;
    final headerSelected = selected == -1;
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(80, 36, 80, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.displayName, style: kTextD(36, weight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 10),
          SizedBox(
            width: 760,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TvFocusBox(
                selected: headerSelected,
                radius: 16,
                scale: 1.015,
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  color: Colors.white.withValues(alpha: 0.12),
                  child: Row(children: [
                    Icon(Icons.chevron_left_rounded, color: s > 0 ? Colors.white : Colors.white24, size: 32),
                    Text('${tr('Saison')} ${seasons[s].number}', style: kTextD(24, weight: FontWeight.w800, color: KPalette.orange)),
                    Icon(Icons.chevron_right_rounded, color: s < seasons.length - 1 ? Colors.white : Colors.white24, size: 32),
                    const SizedBox(width: 12),
                    Text('${episodes.length} ${tr('épisodes')}', style: kTextD(17, color: Colors.white60)),
                    const Spacer(),
                    Icon(Icons.download_rounded, color: headerSelected ? Colors.white : Colors.white54, size: 26),
                    const SizedBox(width: 6),
                    Text(tr('Télécharger la saison'), style: kTextD(16, weight: FontWeight.w700, color: headerSelected ? Colors.white : Colors.white60)),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 760,
                child: LayoutBuilder(builder: (context, box) => ListView.builder(
                  controller: _epScroll,
                  itemExtent: 76,
                  padding: EdgeInsets.fromLTRB(14, 8, 14, math.max(40.0, box.maxHeight / 2)),
                  itemCount: episodes.length,
                  itemBuilder: (context, i) {
                    final e = episodes[i];
                    final isSel = i == selected;
                    final task = downloads.tasks.where((t) => t.id == e.id).firstOrNull;
                    final icon = switch (task?.status) {
                      DownloadStatus.done => Icons.download_done_rounded,
                      DownloadStatus.running || DownloadStatus.queued => Icons.downloading_rounded,
                      _ => Icons.download_rounded,
                    };
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TvFocusBox(
                        selected: isSel && !_epIcon,
                        radius: 16,
                        scale: 1.015,
                        child: Container(
                          padding: const EdgeInsets.only(left: 20, right: 8),
                          color: Colors.white.withValues(alpha: 0.12),
                          child: Row(children: [
                            SizedBox(width: 56, child: Text('${e.number ?? i + 1}', style: kTextD(21, weight: FontWeight.w800, color: KPalette.orange))),
                            Expanded(child: TvMarquee(e.displayName, active: isSel && !_epIcon, style: kTextD(20, weight: FontWeight.w600))),
                            if (context.watch.isWatched(e.id)) const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 26)),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSel && _epIcon ? KPalette.orange : Colors.white.withValues(alpha: 0.1),
                              ),
                              child: Icon(icon, size: 26, color: isSel && _epIcon ? Colors.black : Colors.white70),
                            ),
                          ]),
                        ),
                      ),
                    );
                  },
                )),
              ),
            ),
          ),
          const TvHints(items: [('OK', 'Lire'), ('▲ ▼', 'Se déplacer'), ('▶', 'Télécharger'), ('Menu', 'Vu / non vu'), ('Retour', 'Fiche')]),
        ]),
      ),
    );
  }
}

// MARK: Pages simples (réglages, QR code, journal)

/// Ligne d'un menu TV.
class TvEntry {
  const TvEntry(this.label, this.onTap, {this.detail, this.icon = Icons.chevron_right_rounded});
  final String label;
  final String? detail;
  final IconData icon;
  final FutureOr<void> Function(BuildContext context)? onTap;
}

/// Liste de choix à la télécommande.
class TvMenuPage extends StatefulWidget {
  const TvMenuPage({super.key, required this.title, required this.entries, this.footer});
  final String title;
  final List<TvEntry> Function(BuildContext context) entries;
  final String? footer;

  @override
  State<TvMenuPage> createState() => _TvMenuPageState();
}

class _TvMenuPageState extends State<TvMenuPage> with TvKeys<TvMenuPage> {
  int _index = 0;
  final _scroll = ScrollController();
  static const _rowHeight = 86.0; // 70 de hauteur + 16 d'espace

  void _follow() {
    if (!_scroll.hasClients) return;
    // L'élément choisi reste au milieu de l'écran (sauf aux deux bouts de la liste).
    final view = _scroll.position.viewportDimension;
    final target = (10 + _index * _rowHeight - (view - _rowHeight) / 2).clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.animateTo(target, duration: const Duration(milliseconds: 110), curve: Curves.easeOut);
  }

  @override
  void initState() {
    super.initState();
    startTvKeys();
  }

  @override
  void dispose() {
    stopTvKeys();
    _scroll.dispose();
    super.dispose();
  }

  @override
  bool onTvKey(TvKey key) {
    final entries = widget.entries(context);
    switch (key) {
      case TvKey.up:
        setState(() => _index = (_index - 1 + entries.length) % entries.length);
      case TvKey.down:
        setState(() => _index = (_index + 1) % entries.length);
      case TvKey.ok:
        if (entries.isNotEmpty) entries[_index.clamp(0, entries.length - 1)].onTap?.call(context);
      case TvKey.menu:
        openTvLog(context);
      case TvKey.left:
      case TvKey.right:
        break;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([context.library, context.settings, context.playback, context.recordings]),
      builder: (context, _) {
        final entries = widget.entries(context);
        _index = _index.clamp(0, entries.isEmpty ? 0 : entries.length - 1);
        return TvBackground(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(70, 40, 70, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.title, style: kTextD(38, weight: FontWeight.w800)),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(builder: (context, box) => ListView(controller: _scroll, itemExtent: _rowHeight, padding: EdgeInsets.fromLTRB(34, 10, 34, math.max(40.0, box.maxHeight / 2)), children: [
                  for (var i = 0; i < entries.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TvFocusBox(
                        selected: i == _index,
                        radius: 18,
                        scale: 1.03,
                        child: Container(
                          height: 70,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          color: Colors.white.withValues(alpha: 0.13),
                          child: Row(children: [
                            Expanded(child: TvMarquee(entries[i].label, active: i == _index, style: kTextD(22, weight: FontWeight.w700))),
                            if (entries[i].detail != null) Flexible(child: TvMarquee(entries[i].detail!, active: i == _index, style: kTextD(18, color: Colors.white60))),
                            const SizedBox(width: 10),
                            Icon(entries[i].icon, color: Colors.white70, size: 28),
                          ]),
                        ),
                      ),
                    ),
                ])),
              ),
              if (widget.footer != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(widget.footer!, style: kTextD(17, color: Colors.white54))),
              const TvHints(items: [('OK', 'Choisir'), ('▲ ▼', 'Se déplacer'), ('Retour', 'Revenir')]),
            ]),
          ),
        );
      },
    );
  }
}

void openTvQr(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TvQrPage()));
}

/// QR code : le téléphone ouvre la page de saisie servie par la télévision sur le réseau local.
class TvQrPage extends StatefulWidget {
  const TvQrPage({super.key});

  @override
  State<TvQrPage> createState() => _TvQrPageState();
}

class _TvQrPageState extends State<TvQrPage> with TvKeys<TvQrPage> {
  TvSetupServer? _server;
  Source? _added;
  String? _received;
  bool _ready = false;
  int _choice = 0;
  bool _showHelp = false;
  Timer? _helpTimer;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final library = context.library;
      final server = TvSetupServer(library, settings: context.settings, onAdded: (source) {
        // Le catalogue se charge ici, avec un suivi visible (la page du téléphone n'attend pas).
        if (source.kind.isIptv) library.refresh(source);
        if (mounted) setState(() => _added = source);
      }, onConfig: (summary) {
        _helpTimer?.cancel();
        if (!mounted) return;
        setState(() {
          _received = summary;
          _showHelp = false;
        });
      });
      _server = server;
      server.onVisit = () {
        _helpTimer?.cancel();
        if (mounted) setState(() => _showHelp = false);
      };
      await server.start();
      if (mounted) setState(() => _ready = true);
      // Personne n'a ouvert la page au bout de 40 s : on affiche l'aide de connexion.
      _helpTimer = Timer(const Duration(seconds: 40), () {
        if (mounted && !(server.visited)) setState(() => _showHelp = true);
      });
    });
  }

  @override
  void dispose() {
    stopTvKeys();
    _helpTimer?.cancel();
    _server?.stop();
    super.dispose();
  }

  @override
  bool onTvKey(TvKey key) {
    if (key == TvKey.menu) openTvLog(context);
    if (key == TvKey.ok && _added != null) Navigator.of(context).pop();
    final count = _server?.addresses.length ?? 0;
    if (count > 1 && (key == TvKey.left || key == TvKey.right)) {
      setState(() => _choice = (_choice + (key == TvKey.right ? 1 : count - 1)) % count);
    }
    if (key == TvKey.down || key == TvKey.up) setState(() => _showHelp = key == TvKey.down);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final server = _server;
    final all = server?.addresses ?? const <String>[];
    final address = all.isEmpty ? server?.address : all[_choice % all.length];
    return TvBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(100, 32, 100, 20),
        child: Column(children: [
          Text(tr('Ajouter une source avec mon téléphone'), style: kTextD(34, weight: FontWeight.w800)),
          const SizedBox(height: 14),
          Expanded(
            child: !_ready
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : address == null
                    ? Center(
                        child: Text(tr('Impossible de se connecter au réseau local. Vérifiez que la télévision est sur le même Wi-Fi que le téléphone.'),
                            textAlign: TextAlign.center, style: kTextD(24)),
                      )
                    : LayoutBuilder(builder: (context, box) {
                        // Le code reste entièrement visible sur tout écran : le QR s'adapte à la hauteur disponible
                        // et le texte à droite se réduit au besoin.
                        final qr = (box.maxHeight - 44).clamp(180.0, 380.0);
                        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                            child: SizedBox(width: qr, height: qr, child: CustomPaint(painter: _QrPainter(address))),
                          ),
                          const SizedBox(width: 50),
                          Expanded(
                            child: LayoutBuilder(builder: (context, side) => FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: side.maxWidth,
                                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(tr('1. Branchez le téléphone sur le même Wi-Fi.'), style: kTextD(24)),
                                  const SizedBox(height: 10),
                                  Text(tr('2. Scannez le code, ou ouvrez cette adresse :'), style: kTextD(24)),
                                  const SizedBox(height: 8),
                                  Text(address, style: kTextD(26, weight: FontWeight.w800, color: KPalette.orange)),
                                  if (all.length > 1) ...[
                                    const SizedBox(height: 6),
                                    Text('${tr('Adresse')} ${_choice % all.length + 1}/${all.length} — ${tr('◀ ▶ pour essayer une autre adresse de la télévision')}',
                                        style: kTextD(18, color: Colors.white70)),
                                  ],
                                  const SizedBox(height: 10),
                                  Text(tr('3. Saisissez ce code, puis les informations de la source :'), style: kTextD(24)),
                                  const SizedBox(height: 8),
                                  Text(server!.code, style: kTextD(64, weight: FontWeight.w800)),
                                  const SizedBox(height: 10),
                                  Text(tr('Toute la configuration d\'un téléphone Android : dans Kastideo sur le téléphone, Réglages > Sauvegarde > Envoyer ma configuration à une TV, avec cette adresse et ce code.'), style: kTextD(16, color: Colors.white70)),
                                  if (_added != null) ...[
                                    const SizedBox(height: 18),
                                    _AddedStatus(source: _added!),
                                  ] else if (_received != null) ...[
                                    const SizedBox(height: 18),
                                    Text('✓ ${tr('Configuration reçue')} : $_received', style: kTextD(20, weight: FontWeight.w700, color: Colors.greenAccent)),
                                  ] else if (_showHelp) ...[
                                    const SizedBox(height: 18),
                                    const _ConnectHelp(),
                                  ],
                                ]),
                              ),
                            )),
                          ),
                        ]);
                      }),
          ),
          TvHints(items: [
            ('OK', 'Terminer'),
            if (all.length > 1) ('◀ ▶', 'Autre adresse'),
            ('▼', 'Aide'),
            ('Retour', 'Revenir'),
          ]),
        ]),
      ),
    );
  }
}

/// Aide affichée quand aucun téléphone n'a ouvert la page : les causes réseau les plus fréquentes
/// (erreur « ERR_ADDRESS_UNREACHABLE » ou « site inaccessible » sur le téléphone).
class _ConnectHelp extends StatelessWidget {
  const _ConnectHelp();

  @override
  Widget build(BuildContext context) {
    Widget line(String text) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('•  $text', style: kTextD(19, color: Colors.white)),
        );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: KPalette.orange.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Le téléphone n\'arrive pas à ouvrir la page ?'), style: kTextD(21, weight: FontWeight.w800)),
        line(tr('Même Wi-Fi que la télévision, pas le réseau « invité » de la box.')),
        line(tr('Même bande Wi-Fi (2,4 ou 5 GHz) : certaines box séparent les deux bandes.')),
        line(tr('Données mobiles et VPN coupés sur le téléphone.')),
        line(tr('L\'adresse IP du téléphone (Réglages > Wi-Fi) doit commencer comme celle de la télévision.')),
        line(tr('Sinon, désactivez l\'« isolation Wi-Fi » (isolation AP) dans les réglages de la box ou du répéteur.')),
      ]),
    );
  }
}

/// Suivi du chargement d'une source tout juste ajoutée : en cours, terminé (avec les totaux) ou en erreur.
class _AddedStatus extends StatelessWidget {
  const _AddedStatus({required this.source});
  final Source source;

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final loading = library.loadingSources.contains(source.id) || library.indexing;
        final error = library.sourceErrors[source.id];
        if (loading) {
          return Row(children: [
            const SizedBox(width: 34, height: 34, child: CircularProgressIndicator(strokeWidth: 4, color: KPalette.orange)),
            const SizedBox(width: 18),
            Expanded(
              child: Text('${tr('Source ajoutée')} : ${source.name}\n${tr('Chargement du catalogue en cours… (une à deux minutes)')}',
                  style: kTextD(22, weight: FontWeight.w700, color: KPalette.orange)),
            ),
          ]);
        }
        if (error != null) {
          return Text('${source.name} : ${error.$1}', style: kTextD(22, weight: FontWeight.w700, color: Colors.redAccent));
        }
        final live = library.items(MediaKind.live).where((i) => i.sourceId == source.id).length;
        final movies = library.items(MediaKind.movie).where((i) => i.sourceId == source.id).length;
        final series = library.items(MediaKind.series).where((i) => i.sourceId == source.id).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('✓ ${source.name} : $live ${tr('chaînes')}, $movies ${tr('films')}, $series ${tr('séries')}',
              style: kTextD(24, weight: FontWeight.w800, color: Colors.greenAccent)),
          Text(tr('OK pour terminer, ou ajoutez-en une autre.'), style: kTextD(20, color: Colors.white70)),
        ]);
      },
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);
  final String data;

  @override
  void paint(Canvas canvas, Size size) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data), errorCorrectLevel: QrErrorCorrectLevel.medium));
    final n = image.moduleCount;
    final cell = size.width / n;
    final paint = Paint()..color = Colors.black;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if (image.isDark(r, c)) canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell + 0.5, cell + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.data != data;
}

// MARK: Journal

bool _logOpen = false;

/// Journal de lecture lisible à la télécommande (touche Menu, Info ou rouge depuis n'importe quel écran).
void openTvLog(BuildContext context) {
  if (_logOpen) return;
  _logOpen = true;
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TvLogPage())).whenComplete(() => _logOpen = false);
}

class TvLogPage extends StatefulWidget {
  const TvLogPage({super.key});

  @override
  State<TvLogPage> createState() => _TvLogPageState();
}

class _TvLogPageState extends State<TvLogPage> with TvKeys<TvLogPage> {
  final _scroll = ScrollController();
  bool _errorsOnly = false;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    stopTvKeys();
    _scroll.dispose();
    super.dispose();
  }

  @override
  bool onTvKey(TvKey key) {
    if (!_scroll.hasClients) return true;
    final page = _scroll.position.viewportDimension * 0.8;
    switch (key) {
      case TvKey.up:
        _scroll.animateTo((_scroll.offset - page).clamp(0, _scroll.position.maxScrollExtent), duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
      case TvKey.down:
        _scroll.animateTo((_scroll.offset + page).clamp(0, _scroll.position.maxScrollExtent), duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
      case TvKey.ok:
        setState(() => _errorsOnly = !_errorsOnly);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
        });
      case TvKey.left:
      case TvKey.right:
      case TvKey.menu:
        break;
    }
    return true;
  }

  String _time(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}:${d.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final lines = PlaybackLog.shared.lines.where((l) => !_errorsOnly || l.level <= 1).toList();
    final shown = lines.length > 400 ? lines.sublist(lines.length - 400) : lines;
    return TvBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(60, 36, 60, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(tr('Journal de lecture'), style: kTextD(36, weight: FontWeight.w800)),
            const SizedBox(width: 24),
            Text(_errorsOnly ? tr('Erreurs et alertes seulement') : tr('Tout'), style: kTextD(20, color: KPalette.orange)),
          ]),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(16)),
              child: shown.isEmpty
                  ? Text(tr('Journal vide.'), style: kTextD(20, color: Colors.white70))
                  : ListView.builder(
                      controller: _scroll,
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final l = shown[i];
                        final color = l.level == 0 ? Colors.redAccent : (l.level == 1 ? Colors.amberAccent : Colors.white);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('${_time(l.date)} ${l.levelLabel}  ${l.text}', style: kTextD(16, color: color)),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: 14),
          const TvHints(items: [('▲ ▼', 'Défiler'), ('OK', 'Erreurs / tout'), ('Retour', 'Fermer')]),
        ]),
      ),
    );
  }
}

/// Touche Menu / Info / rouge n'importe où dans l'application (télévision) : ouvre le journal, même si l'écran ne répond plus.
class TvLogShortcut {
  static bool _installed = false;
  static GlobalKey<NavigatorState>? navigatorKey;

  static void install(BuildContext Function() context) {
    if (_installed || !Device.isTv) return;
    _installed = true;
    HardwareKeyboard.instance.addHandler((event) {
      if (event is! KeyDownEvent) return false;
      final key = event.logicalKey;
      if (key != LogicalKeyboardKey.info && key != LogicalKeyboardKey.colorF0Red) return false;
      openTvLog(context());
      return true;
    });
  }
}

/// Saisie de texte à la télécommande. Android TV : fenêtre native du système, où le clavier du boîtier s'ouvre
/// normalement ; son bouton « Clavier Kastideo » ouvre le clavier à l'écran de Kastideo (boîtiers dont le clavier ne
/// s'affiche pas). Ailleurs, ou si la fenêtre n'est pas disponible sur TV : clavier Kastideo. [onChanged] : texte mis à
/// jour à chaque lettre (recherche pendant la frappe) ; [onDone] : texte validé.
Future<void> tvEditText(BuildContext context, TextEditingController controller, FocusNode focus,
    {required String title, String hint = '', bool search = false, ValueChanged<String>? onChanged, void Function(String text)? onDone}) async {
  void apply(String t) => controller.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  Future<void> kastideo(String start) async {
    final before = controller.text;
    final t = await showTvKeyboard(context, title: title, text: start, hint: hint, search: search, onChanged: (v) {
      apply(v);
      onChanged?.call(v);
    });
    if (t != null) {
      apply(t);
      onDone?.call(t);
    } else if (!search) {
      apply(before);
    }
  }

  if (Device.isAndroid) {
    final r = await Device.textInput(title: title, text: controller.text, hint: hint, okLabel: tr('OK'), cancelLabel: tr('Annuler'), keyboardLabel: tr('Clavier Kastideo'));
    if (r.ok) {
      final t = r.text;
      const mark = '\u0001kastideo-keyboard\u0001';
      if (t != null && t.startsWith(mark)) {
        if (context.mounted) await kastideo(t.substring(mark.length));
      } else if (t != null) {
        apply(t);
        onDone?.call(t);
      }
      return;
    }
  }
  if (Device.isTv && context.mounted) return kastideo(controller.text);
  focus.requestFocus();
  Device.showKeyboard();
}

/// Menu d'un contenu de « Reprendre la lecture » (touche Menu ou appui long sur OK) : Lire, Retirer, Vider la rangée.
void openTvResumeMenu(BuildContext context, MediaItem item, List<MediaItem> all) {
  final watch = context.watch;
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => TvMenuPage(
      title: item.name,
      entries: (_) => [
        TvEntry(tr('Reprendre la lecture'), (c) {
          Navigator.of(c).pop();
          tvOpenItem(context, item);
        }, icon: Icons.play_arrow_rounded),
        TvEntry(tr('Retirer de « Reprendre la lecture »'), (c) {
          watch.hideResume([item.id]);
          Navigator.of(c).pop();
        }, icon: Icons.remove_circle_outline_rounded),
        TvEntry(tr('Vider « Reprendre la lecture »'), (c) {
          watch.hideResume([for (final i in all) i.id]);
          Navigator.of(c).pop();
        }, icon: Icons.delete_sweep_rounded),
      ],
    ),
  ));
}
