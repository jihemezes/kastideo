import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/core/item_tags.dart';
import 'package:kastideo/core/models.dart';

MediaItem m(String name, String group, [MediaKind kind = MediaKind.movie]) =>
    MediaItem(id: name, sourceId: 's', kind: kind, name: name, group: group);

void main() {
  test('qualité, langue, année', () {
    final t = ItemTags.of(m('The Mandalorian and Grogu (2026) 4K HDR MULTI', 'FR | Films 4K'));
    expect(t.kind, 'Film');
    expect(t.year, 2026);
    expect(t.quality, ['4K', 'HDR']);
    expect(t.language, ['MULTI']);
    expect(t.line('Film'), 'Film · 2026 · 4K · HDR · MULTI');
  });

  test('préfixe de langue et série', () {
    final t = ItemTags.of(m('Star Wars: The Mandalorian', '|EN| Séries', MediaKind.series));
    expect(t.kind, 'Série');
    expect(t.language, ['EN']);
    expect(t.quality, isEmpty);
    final v = ItemTags.of(m('Film VOSTFR 1080p', 'Nouveautés'));
    expect(v.quality, ['FHD']);
    expect(v.language, ['VOSTFR']);
  });
}
