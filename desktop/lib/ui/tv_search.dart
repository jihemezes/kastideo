import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../core/item_tags.dart';
import '../core/models.dart';
import '../core/search_sections.dart';
import '../l10n.dart';
import '../theme.dart';
import 'tv_home.dart';
import 'tv_marquee.dart';
import 'tv_shell.dart';
import 'widgets.dart';

/// Vignette TV avec les infos qui évitent les confusions : titre (défile quand la vignette est choisie),
/// « Film · 2026 · 4K · VOSTFR » et catégorie du fournisseur.
class TvTaggedCard extends StatelessWidget {
  const TvTaggedCard({super.key, required this.item, required this.width, required this.selected});
  final MediaItem item;
  final double width;
  final bool selected;

  static double heightFor(MediaItem item, double width) => item.kind == MediaKind.live ? width * 0.66 : width * 1.5;

  /// Hauteur totale : image + trois lignes de texte.
  static double extentFor(MediaItem item, double width) => heightFor(item, width) + 86;

  @override
  Widget build(BuildContext context) {
    final tags = ItemTags.of(item);
    final fraction = context.watch.fraction(item.id);
    final height = heightFor(item, width);
    return SizedBox(
      width: width,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TvFocusBox(
          selected: selected,
          radius: 12,
          child: Stack(children: [
            PosterImage(url: item.logo, name: item.name, width: width, height: height, fit: item.kind == MediaKind.live ? BoxFit.contain : BoxFit.cover),
            if (context.watch.isWatched(item.id)) const Positioned(top: 8, right: 8, child: Icon(Icons.check_circle_rounded, color: Colors.greenAccent, size: 26)),
            if (fraction != null && fraction > 0 && fraction < 1)
              Positioned(left: 0, right: 0, bottom: 0, child: LinearProgressIndicator(value: fraction, minHeight: 5, color: KPalette.orange)),
          ]),
        ),
        const SizedBox(height: 6),
        TvMarquee(item.displayName, active: selected, style: kTextD(15, weight: selected ? FontWeight.w700 : FontWeight.w500)),
        Text(tags.line(tr(tags.kind)), maxLines: 1, overflow: TextOverflow.ellipsis, style: kTextD(13, weight: FontWeight.w600, color: KPalette.orange)),
        if (tags.category.isNotEmpty)
          Text(tags.category, maxLines: 1, overflow: TextOverflow.ellipsis, style: kTextD(12, color: Colors.white54)),
      ]),
    );
  }
}

/// Recherche TV : champ en haut, puis une rangée par type (Films, Séries, Direct, Mes vidéos) avec « Voir tout ».
/// [kinds] / [libraryOnly] : recherche limitée à l'écran d'où elle est ouverte.
class TvSearchPage extends StatefulWidget {
  const TvSearchPage({super.key, this.kinds, this.libraryOnly = false, this.scope});
  final Set<MediaKind>? kinds;
  final bool libraryOnly;

  /// Nom de l'écran (« Films »…) affiché dans le titre, ou null pour la recherche globale.
  final String? scope;

  @override
  State<TvSearchPage> createState() => _TvSearchPageState();
}

class _TvSearchPageState extends State<TvSearchPage> with TvKeys<TvSearchPage> {
  final _query = TextEditingController();
  final _field = FocusNode();
  final _vertical = ScrollController();
  final _horizontal = <int, ScrollController>{};
  Timer? _debounce;
  List<SearchSection> _sections = const [];
  bool _inField = true;
  int _row = 0;
  int _col = 0;
  static const _cardW = 200.0;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _field.requestFocus() : null);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _field.dispose();
    _vertical.dispose();
    for (final c in _horizontal.values) {
      c.dispose();
    }
    stopTvKeys();
    super.dispose();
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _sections = searchSections(context.library, text, kinds: widget.kinds, libraryOnly: widget.libraryOnly);
        _row = 0;
        _col = 0;
      });
    });
  }

  void _toRows() {
    _field.unfocus();
    if (_sections.isNotEmpty) setState(() => _inField = false);
  }

  int _rowLength(int r) => _sections[r].items.length + (_sections[r].total > _sections[r].items.length ? 1 : 0);

  @override
  bool onTvKey(TvKey key) {
    if (_field.hasFocus) return false;
    setState(() {
      if (_inField) {
        if (key == TvKey.ok) _field.requestFocus();
        if (key == TvKey.down && _sections.isNotEmpty) _inField = false;
        return;
      }
      switch (key) {
        case TvKey.left:
          if (_col > 0) _col--;
        case TvKey.right:
          if (_col < _rowLength(_row) - 1) _col++;
        case TvKey.down:
          if (_row < _sections.length - 1) {
            _row++;
            _col = _col.clamp(0, _rowLength(_row) - 1);
          }
        case TvKey.up:
          if (_row > 0) {
            _row--;
            _col = _col.clamp(0, _rowLength(_row) - 1);
          } else {
            _inField = true;
          }
        case TvKey.ok:
          final s = _sections[_row];
          if (_col >= s.items.length) {
            final all = s.all(context.library, _query.text);
            Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TvItemsPage(title: '${s.title} · « ${_query.text.trim()} »', items: (_) => all)));
          } else {
            tvOpenItem(context, s.items[_col]);
          }
        case TvKey.menu:
          openTvLog(context);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    return true;
  }

  void _follow() {
    if (_inField || _sections.isEmpty) return;
    if (_vertical.hasClients) {
      const rowExtent = 420.0;
      final view = _vertical.position.viewportDimension;
      _vertical.animateTo((_row * rowExtent - (view - rowExtent) / 2).clamp(0.0, _vertical.position.maxScrollExtent),
          duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
    }
    final h = _horizontal[_row];
    if (h != null && h.hasClients) {
      const step = _cardW + 18;
      h.animateTo((_col * step - (h.position.viewportDimension - _cardW) / 2).clamp(0.0, h.position.maxScrollExtent),
          duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _sections.fold<int>(0, (n, s) => n + s.total);
    return TvBackground(
      child: ListenableBuilder(
        listenable: Listenable.merge([context.library, context.watch]),
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(60, 30, 60, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(widget.scope == null ? tr('Recherche') : '${tr('Rechercher')} · ${widget.scope}', style: kTextD(36, weight: FontWeight.w800)),
              const SizedBox(width: 18),
              if (_query.text.trim().isNotEmpty) Text('$total', style: kTextD(22, color: Colors.white60)),
            ]),
            const SizedBox(height: 14),
            TvFocusBox(
              selected: _inField,
              radius: 16,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                color: Colors.white.withValues(alpha: 0.14),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: Colors.white70, size: 30),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Focus(
                      onKeyEvent: (node, event) {
                        if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.arrowDown) {
                          _toRows();
                          return KeyEventResult.handled;
                        }
                        return KeyEventResult.ignored;
                      },
                      child: TextField(
                        controller: _query,
                        focusNode: _field,
                        style: kTextD(24),
                        cursorColor: KPalette.orange,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(border: InputBorder.none, hintText: tr('Appuyez sur OK pour saisir'), hintStyle: kTextD(22, color: Colors.white38)),
                        onChanged: _search,
                        onSubmitted: (t) {
                          _search(t);
                          Future.delayed(const Duration(milliseconds: 350), () => mounted ? _toRows() : null);
                        },
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _sections.isEmpty
                  ? Center(child: Text(_query.text.trim().isEmpty ? '' : tr('Aucun résultat'), style: kTextD(22, color: Colors.white70)))
                  : ListView.builder(
                      controller: _vertical,
                      padding: EdgeInsets.only(bottom: MediaQuery.sizeOf(context).height / 3),
                      itemCount: _sections.length,
                      itemBuilder: (context, r) {
                        final s = _sections[r];
                        final more = s.total > s.items.length;
                        final extent = s.items.map((i) => TvTaggedCard.extentFor(i, _cardW)).fold<double>(0, (a, b) => a > b ? a : b);
                        final controller = _horizontal.putIfAbsent(r, ScrollController.new);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${s.title}  ${s.total}', style: kTextD(24, weight: FontWeight.w800, color: !_inField && r == _row ? KPalette.orange : Colors.white)),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: extent + 16,
                              child: ListView.separated(
                                controller: controller,
                                scrollDirection: Axis.horizontal,
                                clipBehavior: Clip.none,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                itemCount: s.items.length + (more ? 1 : 0),
                                separatorBuilder: (_, _) => const SizedBox(width: 18),
                                itemBuilder: (context, c) {
                                  final selected = !_inField && r == _row && c == _col;
                                  if (c >= s.items.length) {
                                    return SizedBox(
                                      width: _cardW,
                                      child: Align(
                                        alignment: Alignment.topCenter,
                                        child: TvFocusBox(
                                          selected: selected,
                                          radius: 12,
                                          child: Container(
                                            width: _cardW,
                                            height: _cardW * 0.9,
                                            alignment: Alignment.center,
                                            color: Colors.white.withValues(alpha: selected ? 0.22 : 0.12),
                                            child: Text('${tr('Voir tout')}\n(${s.total})', textAlign: TextAlign.center, style: kTextD(18, weight: FontWeight.w800)),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                  return TvTaggedCard(item: s.items[c], width: _cardW, selected: selected);
                                },
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
            ),
            TvHints(items: [('OK', tr('Saisir / Ouvrir')), ('◀ ▲ ▼ ▶', tr('Se déplacer')), ('Retour', tr('Revenir'))]),
          ]),
        ),
      ),
    );
  }
}
