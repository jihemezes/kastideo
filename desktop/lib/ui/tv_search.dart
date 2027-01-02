import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../core/device.dart';
import '../core/item_tags.dart';
import '../core/models.dart';
import '../core/search_history.dart';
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
  const TvSearchPage({super.key, this.kinds, this.libraryOnly = false, this.scope, this.startVoice = false});
  final Set<MediaKind>? kinds;
  final bool libraryOnly;

  /// Nom de l'écran (« Films »…) affiché dans le titre, ou null pour la recherche globale.
  final String? scope;

  /// Ouverte par la touche micro de la télécommande : lance la dictée tout de suite.
  final bool startVoice;

  /// Touche micro de la télécommande : dictée dans la recherche ouverte, sinon ouvre la recherche globale.
  static void installVoiceKey(NavigatorState? Function() navigator) {
    Device.onVoiceKey = () {
      final open = _TvSearchPageState.current;
      if (open != null && open.mounted) {
        open._dictate();
      } else {
        navigator()?.push(MaterialPageRoute<void>(builder: (_) => const TvSearchPage(startVoice: true)));
      }
    };
  }

  @override
  State<TvSearchPage> createState() => _TvSearchPageState();
}

/// Zones de l'écran : ligne de saisie (+ micro), historique des recherches, rangées de résultats.
enum _Zone { field, history, rows }

class _TvSearchPageState extends State<TvSearchPage> with TvKeys<TvSearchPage> {
  static _TvSearchPageState? current;
  final _query = TextEditingController();
  final _field = FocusNode();
  final _vertical = ScrollController();
  final _historyScroll = ScrollController();
  final _horizontal = <int, ScrollController>{};
  Timer? _debounce;
  List<SearchSection> _sections = const [];
  _Zone _zone = _Zone.field;
  int _fieldCol = 0; // 0 : ligne de saisie, 1 : micro
  int _hCol = 0;
  int _row = 0;
  int _col = 0;
  bool _voice = false;
  bool _listening = false;
  static const _cardW = 200.0;

  List<String> get _history => _query.text.trim().isEmpty ? SearchHistory.items.value : const [];

  @override
  void initState() {
    super.initState();
    current = this;
    startTvKeys();
    SearchHistory.load().then((_) => mounted ? setState(() {}) : null);
    Device.voiceAvailable().then((ok) {
      if (!mounted) return;
      setState(() => _voice = ok);
      if (ok && widget.startVoice) _dictate();
    });
    if (!widget.startVoice) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _edit() : null);
  }

  @override
  void dispose() {
    if (current == this) current = null;
    _debounce?.cancel();
    _query.dispose();
    _field.dispose();
    _vertical.dispose();
    _historyScroll.dispose();
    for (final c in _horizontal.values) {
      c.dispose();
    }
    stopTvKeys();
    super.dispose();
  }

  /// Entre dans la ligne de saisie et ouvre le clavier virtuel.
  void _edit() {
    setState(() {
      _zone = _Zone.field;
      _fieldCol = 0;
    });
    tvEditText(context, _query, _field, search: true, onChanged: (t) {
      if (!mounted) return;
      setState(() {});
      _search(t);
    }, title: widget.scope == null ? tr('Rechercher') : '${tr('Rechercher')} · ${widget.scope}',
        hint: tr('Titre, chaîne, acteur…'), onDone: (t) {
      if (!mounted) return;
      setState(() {});
      _run(t, remember: true, thenRows: true);
    });
  }

  Future<void> _dictate() async {
    if (_listening) return;
    _field.unfocus();
    setState(() {
      _listening = true;
      _zone = _Zone.field;
      _fieldCol = 1;
    });
    final text = await Device.dictate(language: _speechLanguage());
    if (!mounted) return;
    setState(() => _listening = false);
    if (text == null) return;
    _query.text = text;
    _run(text, remember: true, thenRows: true);
  }

  void _search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _run(text));
  }

  void _run(String text, {bool remember = false, bool thenRows = false}) {
    if (!mounted) return;
    if (remember) SearchHistory.add(text);
    setState(() {
      _sections = searchSections(context.library, text, kinds: widget.kinds, libraryOnly: widget.libraryOnly);
      _row = 0;
      _col = 0;
      if (thenRows && _sections.isNotEmpty) _zone = _Zone.rows;
    });
  }

  void _leaveField() {
    _field.unfocus();
    setState(() {
      if (_history.isNotEmpty) {
        _zone = _Zone.history;
      } else if (_sections.isNotEmpty) {
        _zone = _Zone.rows;
      }
    });
  }

  int _rowLength(int r) => _sections[r].items.length + (_sections[r].total > _sections[r].items.length ? 1 : 0);

  @override
  bool onTvKey(TvKey key) {
    if (_field.hasFocus) return false;
    if (_listening) return true;
    final history = _history;
    setState(() {
      switch (_zone) {
        case _Zone.field:
          switch (key) {
            case TvKey.ok:
              if (_fieldCol == 1) {
                _dictate();
              } else {
                _edit();
              }
            case TvKey.right:
              if (_voice) _fieldCol = 1;
            case TvKey.left:
              _fieldCol = 0;
            case TvKey.down:
              if (history.isNotEmpty) {
                _zone = _Zone.history;
                _hCol = 0;
              } else if (_sections.isNotEmpty) {
                _zone = _Zone.rows;
              }
            case TvKey.menu:
              openTvLog(context);
            case TvKey.up:
              break;
          }
        case _Zone.history:
          if (history.isEmpty) {
            _zone = _Zone.field;
            return;
          }
          final n = history.length + 1; // + « Effacer l'historique »
          switch (key) {
            case TvKey.left:
              if (_hCol > 0) _hCol--;
            case TvKey.right:
              if (_hCol < n - 1) _hCol++;
            case TvKey.up:
              _zone = _Zone.field;
            case TvKey.down:
              if (_sections.isNotEmpty) _zone = _Zone.rows;
            case TvKey.ok:
              if (_hCol >= history.length) {
                SearchHistory.clear();
                _zone = _Zone.field;
              } else {
                _query.text = history[_hCol];
                _run(history[_hCol], remember: true, thenRows: true);
              }
            case TvKey.menu:
              // Menu sur une recherche : la retire de l'historique.
              if (_hCol < history.length) {
                SearchHistory.remove(history[_hCol]);
                _hCol = _hCol.clamp(0, (SearchHistory.items.value.length).clamp(0, 99));
              }
          }
        case _Zone.rows:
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
                _zone = history.isNotEmpty ? _Zone.history : _Zone.field;
              }
            case TvKey.ok:
              SearchHistory.add(_query.text);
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
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    return true;
  }

  void _follow() {
    if (_zone == _Zone.history && _historyScroll.hasClients) {
      _historyScroll.animateTo((_hCol * 180.0 - 300).clamp(0.0, _historyScroll.position.maxScrollExtent),
          duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
    }
    if (_zone != _Zone.rows || _sections.isEmpty) return;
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

  Widget _chip(String label, bool selected, {IconData? icon}) => TvFocusBox(
        selected: selected,
        radius: 24,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          color: Colors.white.withValues(alpha: selected ? 0.24 : 0.12),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon ?? Icons.history_rounded, size: 20, color: Colors.white70),
            const SizedBox(width: 8),
            Text(label, style: kTextD(18, weight: FontWeight.w600)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = _sections.fold<int>(0, (n, s) => n + s.total);
    return TvBackground(
      child: ListenableBuilder(
        listenable: Listenable.merge([context.library, context.watch, SearchHistory.items]),
        builder: (context, _) {
          final history = _history;
          final inRows = _zone == _Zone.rows;
          return Padding(
            padding: const EdgeInsets.fromLTRB(60, 30, 60, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(widget.scope == null ? tr('Recherche') : '${tr('Rechercher')} · ${widget.scope}', style: kTextD(36, weight: FontWeight.w800)),
                const SizedBox(width: 18),
                if (_query.text.trim().isNotEmpty) Text('$total', style: kTextD(22, color: Colors.white60)),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: TvFocusBox(
                    selected: _zone == _Zone.field && _fieldCol == 0,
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
                              // OK dans la ligne déjà active : rouvre le clavier s'il a été fermé.
                              if (event is KeyDownEvent && (event.logicalKey == LogicalKeyboardKey.select || event.logicalKey == LogicalKeyboardKey.gameButtonA)) {
                                Device.showKeyboard();
                                return KeyEventResult.handled;
                              }
                              if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.arrowDown) {
                                _leaveField();
                                return KeyEventResult.handled;
                              }
                              if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.arrowRight && _voice &&
                                  _query.selection.baseOffset >= _query.text.length) {
                                _field.unfocus();
                                setState(() => _fieldCol = 1);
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
                              onTap: Device.showKeyboard,
                              decoration: InputDecoration(border: InputBorder.none, hintText: tr('Appuyez sur OK pour saisir'), hintStyle: kTextD(22, color: Colors.white38)),
                              onChanged: (t) {
                                setState(() {});
                                _search(t);
                              },
                              onSubmitted: (t) {
                                _run(t, remember: true);
                                Future.delayed(const Duration(milliseconds: 350), () {
                                  if (!mounted) return;
                                  _field.unfocus();
                                  if (_sections.isNotEmpty) setState(() => _zone = _Zone.rows);
                                });
                              },
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
                if (_voice) ...[
                  const SizedBox(width: 14),
                  TvFocusBox(
                    selected: _zone == _Zone.field && _fieldCol == 1,
                    radius: 32,
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      color: _listening ? KPalette.orange : Colors.white.withValues(alpha: 0.14),
                      child: Icon(Icons.mic_rounded, size: 32, color: _listening ? Colors.black : Colors.white),
                    ),
                  ),
                ],
              ]),
              if (history.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(tr('Recherches récentes'), style: kTextD(18, weight: FontWeight.w700, color: Colors.white70)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    controller: _historyScroll,
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.all(4),
                    itemCount: history.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, c) => c >= history.length
                        ? _chip(tr("Effacer l'historique"), _zone == _Zone.history && c == _hCol, icon: Icons.delete_sweep_rounded)
                        : _chip(history[c], _zone == _Zone.history && c == _hCol),
                  ),
                ),
              ],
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
                              Text('${s.title}  ${s.total}', style: kTextD(24, weight: FontWeight.w800, color: inRows && r == _row ? KPalette.orange : Colors.white)),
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
                                    final selected = inRows && r == _row && c == _col;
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
              TvHints(items: [
                ('OK', _listening ? tr('Parlez…') : tr('Saisir / Ouvrir')),
                ('◀ ▲ ▼ ▶', tr('Se déplacer')),
                if (_zone == _Zone.history) ('Menu', tr('Retirer')),
                if (_voice) ('🎤', tr('Dictée')),
                ('Retour', tr('Revenir')),
              ]),
            ]),
          );
        },
      ),
    );
  }
}

/// Langue de la dictée : celle de l'interface de Kastideo (fr-FR, en-US…).
String _speechLanguage() => const {'fr': 'fr-FR', 'en': 'en-US', 'es': 'es-ES', 'de': 'de-DE', 'it': 'it-IT', 'pt-PT': 'pt-PT', 'pt-BR': 'pt-BR'}[L10n.lang] ?? '';
