import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/core/search_history.dart';

void main() {
  test('historique : sans doublon, plus récent en tête, limité', () {
    var list = <String>[];
    list = SearchHistory.added(list, 'Mandalorian');
    list = SearchHistory.added(list, 'Dune');
    list = SearchHistory.added(list, ' mandalorian ');
    expect(list, ['mandalorian', 'Dune']);
    expect(SearchHistory.added(list, 'a'), list);
    for (var i = 0; i < 20; i++) {
      list = SearchHistory.added(list, 'titre $i');
    }
    expect(list.length, SearchHistory.max);
    expect(list.first, 'titre 19');
  });
}
