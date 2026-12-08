import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/core/world_tv.dart';

void main() {
  test('Chaîne du monde : lecture du format compact', () {
    final c = WorldChannel.fromJson({
      'i': 'TF1.fr',
      'n': 'TF1',
      'c': 'FR',
      'g': ['general'],
      'l': ['fra'],
      'u': 'https://example.com/tf1.m3u8',
      'q': '1080p',
      'k': 1,
    });
    expect(c.itemId, 'world:TF1.fr');
    expect(c.listedLive, isTrue);
    expect(WorldTv.shared.liveOf(c), WorldLive.online);
    final item = WorldTv.shared.itemFor(c);
    expect(item.stream, 'https://example.com/tf1.m3u8');
    expect(item.sourceId, WorldTv.sourceId);
  });

  test('Chaîne sans état : inconnue, et adulte masquée par défaut', () {
    final c = WorldChannel.fromJson({'i': 'x.us', 'n': 'X', 'c': 'US', 'u': 'http://a/b', 'x': 1});
    expect(WorldTv.shared.liveOf(c), WorldLive.unknown);
    expect(WorldTv.shared.visible(c, adult: false), isFalse);
    expect(WorldTv.shared.visible(c, adult: true), isTrue);
  });
}
