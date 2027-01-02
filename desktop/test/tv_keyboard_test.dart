import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/ui/tv_keyboard.dart';

void main() {
  test('raccourcis et majuscules du clavier Kastideo', () {
    expect(TvKeyboardLayouts.addWord('', '4K'), '4K ');
    expect(TvKeyboardLayouts.addWord('dune', 'VF'), 'dune VF ');
    expect(TvKeyboardLayouts.addWord('dune ', 'VF'), 'dune VF ');
    expect(TvKeyboardLayouts.upper('é'), 'É');
    expect(TvKeyboardLayouts.upper('ç'), 'Ç');
    for (final rows in [TvKeyboardLayouts.abc, TvKeyboardLayouts.azerty, TvKeyboardLayouts.accents, TvKeyboardLayouts.symbols]) {
      expect(rows.every((r) => r.length == 10), isTrue);
    }
    final letters = TvKeyboardLayouts.azerty.expand((r) => r).toSet();
    for (final c in 'abcdefghijklmnopqrstuvwxyz'.split('')) {
      expect(letters.contains(c), isTrue, reason: c);
    }
  });
}
