import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../theme.dart';
import 'tv_shell.dart';

/// Clavier Kastideo à l'écran, parcouru aux flèches (comme celui de YouTube) : secours pour les boîtiers dont le
/// clavier du système ne s'ouvre pas. Lettres (ABC ou AZERTY, au choix dans les réglages), accents, chiffres et
/// symboles, majuscules ; dans les recherches, raccourcis 4K, FHD, VF, VOSTFR… et résultats mis à jour à chaque lettre
/// ([onChanged]). Renvoie le texte validé par OK, ou null avec Retour.
Future<String?> showTvKeyboard(BuildContext context,
    {required String title, String text = '', String hint = '', bool search = false, ValueChanged<String>? onChanged}) {
  return Navigator.of(context).push<String>(PageRouteBuilder<String>(
    opaque: false,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (_, _, _) => TvKeyboard(title: title, text: text, hint: hint, search: search, onChanged: onChanged),
    transitionsBuilder: (_, animation, _, child) =>
        SlideTransition(position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(animation), child: FadeTransition(opacity: animation, child: child)),
  ));
}

enum _Mode { letters, accents, symbols }

enum _Action { none, shift, accents, symbols, space, delete, clear, done }

class _Key {
  const _Key(this.label, {this.value, this.flex = 1, this.action = _Action.none, this.icon});
  final String label;
  final String? value;
  final int flex;
  final _Action action;
  final IconData? icon;
}

/// Rangées de lettres, d'accents et de symboles (pures, testables).
class TvKeyboardLayouts {
  TvKeyboardLayouts._();

  static const digits = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'];
  static const abc = [
    ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'j'],
    ['k', 'l', 'm', 'n', 'o', 'p', 'q', 'r', 's', 't'],
    ['u', 'v', 'w', 'x', 'y', 'z', "'", '-', '.', ','],
  ];
  static const azerty = [
    ['a', 'z', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p'],
    ['q', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', 'm'],
    ['w', 'x', 'c', 'v', 'b', 'n', "'", '-', '.', ','],
  ];
  static const accents = [
    ['é', 'è', 'ê', 'ë', 'à', 'â', 'ä', 'î', 'ï', 'ô'],
    ['ö', 'ù', 'û', 'ü', 'ç', 'œ', 'æ', 'ñ', 'ÿ', 'ß'],
    ['á', 'í', 'ó', 'ú', 'ã', 'õ', 'å', 'ø', "'", '-'],
  ];
  static const symbols = [
    ['.', ':', '/', '@', '_', '-', '&', '?', '=', '+'],
    ['#', '%', '!', ',', ';', '(', ')', "'", '"', '*'],
    ['~', r'$', '€', '[', ']', '{', '}', '<', '>', r'\'],
  ];
  static const shortcuts = ['4K', 'FHD', 'HD', 'HDR', 'VF', 'VOSTFR', 'MULTI', 'VO'];

  /// Ajoute un raccourci (« 4K ») au texte, séparé par une espace.
  static String addWord(String text, String word) {
    final t = text.trimRight();
    return t.isEmpty ? '$word ' : '$t $word ';
  }

  static String upper(String c) => c == 'ß' ? 'ẞ' : c.toUpperCase();
}

class TvKeyboard extends StatefulWidget {
  const TvKeyboard({super.key, required this.title, this.text = '', this.hint = '', this.search = false, this.onChanged});
  final String title;
  final String text;
  final String hint;
  final bool search;
  final ValueChanged<String>? onChanged;

  @override
  State<TvKeyboard> createState() => _TvKeyboardState();
}

class _TvKeyboardState extends State<TvKeyboard> with TvKeys<TvKeyboard> {
  late String _text = widget.text;
  _Mode _mode = _Mode.letters;
  bool _shift = false;
  int _row = 1;
  int _col = 0;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    HardwareKeyboard.instance.addHandler(_typed);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_typed);
    stopTvKeys();
    super.dispose();
  }

  /// Clavier physique branché : les lettres tapées s'ajoutent aussi.
  bool _typed(KeyEvent event) {
    if (!mounted || event is KeyUpEvent || !(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _set(_text.isEmpty ? '' : _text.substring(0, _text.length - 1));
      return true;
    }
    final c = event.character;
    if (c == null || c.isEmpty || c.codeUnitAt(0) < 32 || tvKeyOf(event) != null) return false;
    _set(_text + c);
    return true;
  }

  void _set(String text) {
    setState(() => _text = text);
    widget.onChanged?.call(text);
  }

  List<List<_Key>> _rows(BuildContext context) {
    final letters = switch (_mode) {
      _Mode.letters => context.settings.tvKeyboardLayout == 'azerty' ? TvKeyboardLayouts.azerty : TvKeyboardLayouts.abc,
      _Mode.accents => TvKeyboardLayouts.accents,
      _Mode.symbols => TvKeyboardLayouts.symbols,
    };
    String shown(String c) => _shift ? TvKeyboardLayouts.upper(c) : c;
    return [
      if (widget.search) [for (final w in TvKeyboardLayouts.shortcuts) _Key(w, value: '\u0001$w')],
      [for (final d in TvKeyboardLayouts.digits) _Key(d, value: d)],
      for (final row in letters) [for (final c in row) _Key(shown(c), value: shown(c))],
      [
        _Key(tr('Maj'), action: _Action.shift, icon: _shift ? Icons.keyboard_capslock_rounded : Icons.arrow_upward_rounded),
        _Key(_mode == _Mode.accents ? 'abc' : 'àéç', action: _Action.accents),
        _Key(_mode == _Mode.symbols ? 'abc' : '&@#', action: _Action.symbols),
        _Key(tr('Espace'), action: _Action.space, flex: 3, icon: Icons.space_bar_rounded),
        _Key('', action: _Action.delete, icon: Icons.backspace_outlined),
        _Key(tr('Effacer'), action: _Action.clear),
        _Key(tr('OK'), action: _Action.done, flex: 2, icon: widget.search ? Icons.search_rounded : Icons.check_rounded),
      ],
    ];
  }

  /// Centre (0…1) d'une touche dans sa rangée, pour monter ou descendre vers la touche la plus proche.
  double _center(List<_Key> row, int c) {
    final total = row.fold<int>(0, (n, k) => n + k.flex);
    var before = 0;
    for (var i = 0; i < c; i++) {
      before += row[i].flex;
    }
    return (before + row[c].flex / 2) / total;
  }

  int _nearest(List<_Key> row, double x) {
    var best = 0;
    var distance = double.infinity;
    for (var i = 0; i < row.length; i++) {
      final d = (_center(row, i) - x).abs();
      if (d < distance) {
        distance = d;
        best = i;
      }
    }
    return best;
  }

  void _press(_Key key) {
    switch (key.action) {
      case _Action.none:
        final v = key.value ?? key.label;
        if (v.startsWith('\u0001')) {
          _set(TvKeyboardLayouts.addWord(_text, v.substring(1)));
        } else {
          _set(_text + v);
        }
      case _Action.shift:
        setState(() => _shift = !_shift);
      case _Action.accents:
        setState(() => _mode = _mode == _Mode.accents ? _Mode.letters : _Mode.accents);
      case _Action.symbols:
        setState(() => _mode = _mode == _Mode.symbols ? _Mode.letters : _Mode.symbols);
      case _Action.space:
        _set('$_text ');
      case _Action.delete:
        if (_text.isNotEmpty) _set(_text.substring(0, _text.length - 1));
      case _Action.clear:
        _set('');
      case _Action.done:
        Navigator.of(context).pop(_text.trim().isEmpty && !widget.search ? _text : _text.trim());
    }
  }

  @override
  bool onTvKey(TvKey key) {
    final rows = _rows(context);
    setState(() {
      _row = _row.clamp(0, rows.length - 1);
      _col = _col.clamp(0, rows[_row].length - 1);
      switch (key) {
        case TvKey.left:
          _col = _col > 0 ? _col - 1 : rows[_row].length - 1;
        case TvKey.right:
          _col = _col < rows[_row].length - 1 ? _col + 1 : 0;
        case TvKey.up:
          if (_row > 0) {
            final x = _center(rows[_row], _col);
            _row--;
            _col = _nearest(rows[_row], x);
          }
        case TvKey.down:
          if (_row < rows.length - 1) {
            final x = _center(rows[_row], _col);
            _row++;
            _col = _nearest(rows[_row], x);
          }
        case TvKey.ok:
          _press(rows[_row][_col]);
        case TvKey.menu:
          // Menu : efface la dernière lettre (raccourci pratique à la télécommande).
          if (_text.isNotEmpty) _set(_text.substring(0, _text.length - 1));
      }
    });
    return true;
  }

  Widget _keyView(_Key k, bool selected) {
    final special = k.action != _Action.none;
    final active = (k.action == _Action.shift && _shift) ||
        (k.action == _Action.accents && _mode == _Mode.accents) ||
        (k.action == _Action.symbols && _mode == _Mode.symbols);
    final shortcut = k.value?.startsWith('\u0001') ?? false;
    return TvFocusBox(
      selected: selected,
      radius: 10,
      scale: 1.08,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        color: k.action == _Action.done
            ? KPalette.orange.withValues(alpha: selected ? 1 : 0.8)
            : Colors.white.withValues(alpha: selected ? 0.3 : (active ? 0.24 : (special || shortcut ? 0.1 : 0.15))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (k.icon != null) Icon(k.icon, size: 22, color: k.action == _Action.done ? Colors.black : Colors.white),
          if (k.icon != null && k.label.isNotEmpty) const SizedBox(width: 6),
          if (k.label.isNotEmpty)
            Flexible(
              child: Text(k.label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: kTextD(special || shortcut ? 17 : 22,
                      weight: FontWeight.w700, color: k.action == _Action.done ? Colors.black : (shortcut ? KPalette.orange : Colors.white))),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context);
    final row = _row.clamp(0, rows.length - 1);
    final col = _col.clamp(0, rows[row].length - 1);
    final width = math.min(MediaQuery.sizeOf(context).width - 60, 980.0);
    return Material(
      type: MaterialType.transparency,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: width,
          margin: const EdgeInsets.only(bottom: 18),
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
          decoration: BoxDecoration(
            color: const Color(0xF2141018),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(widget.search ? Icons.search_rounded : Icons.keyboard_rounded, color: KPalette.orange, size: 24),
              const SizedBox(width: 10),
              Text(widget.title, style: kTextD(18, weight: FontWeight.w700, color: Colors.white70)),
            ]),
            const SizedBox(height: 8),
            Container(
              height: 52,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: _text.isEmpty
                  ? Text(widget.hint, style: kTextD(22, color: Colors.white38))
                  : Row(children: [
                      Flexible(
                        child: Text(_text, maxLines: 1, overflow: TextOverflow.ellipsis, style: kTextD(24, weight: FontWeight.w600)),
                      ),
                      Container(width: 2, height: 28, margin: const EdgeInsets.only(left: 2), color: KPalette.orange),
                    ]),
            ),
            const SizedBox(height: 12),
            for (var r = 0; r < rows.length; r++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  for (var c = 0; c < rows[r].length; c++) ...[
                    if (c > 0) const SizedBox(width: 8),
                    Expanded(flex: rows[r][c].flex, child: _keyView(rows[r][c], r == row && c == col)),
                  ],
                ]),
              ),
            const SizedBox(height: 2),
            TvHints(items: [
              ('OK', tr('Taper')),
              ('◀ ▲ ▼ ▶', tr('Se déplacer')),
              ('Menu', tr('Effacer une lettre')),
              (tr('Retour'), tr('Fermer le clavier')),
            ]),
          ]),
        ),
      ),
    );
  }
}
