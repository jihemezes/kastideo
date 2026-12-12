import 'package:flutter_test/flutter_test.dart';
import 'package:kastideo/core/youtube.dart';
import 'package:kastideo/core/youtube_feed.dart';

YouTubeVideo v(int n, String channel, int day) =>
    YouTubeVideo(id: 'vid${n.toString().padLeft(8, '0')}', title: 'T$n', channel: channel, published: '2026-12-${day.toString().padLeft(2, '0')}T10:00:00+00:00');

void main() {
  final now = DateTime.utc(2026, 12, 10, 12);

  test('nouveautés : tri, filtres, 3 par chaîne', () {
    final a = YouTubeChannel(id: 'A', title: 'Alpha'), b = YouTubeChannel(id: 'B', title: 'Beta');
    final feeds = {
      'A': [v(1, 'Alpha', 9), v(2, 'Alpha', 8), v(3, 'Alpha', 7), v(4, 'Alpha', 6), v(9, 'Alpha', 1)],
      'B': [v(5, 'Beta', 10), v(6, 'Beta', 9)],
    };
    final history = [v(2, 'Alpha', 8), v(20, 'Alpha', 1), v(21, 'Alpha', 1), v(22, 'Alpha', 1), v(23, 'Alpha', 1)];
    final out = youTubeNewVideos(channels: [a, b], feeds: feeds, history: history, now: now, maxAgeDays: 5);
    expect(out.first.id, 'vid00000001');
    expect(out.any((x) => x.id == 'vid00000002'), isFalse);
    expect(out.any((x) => x.id == 'vid00000009'), isFalse);
    expect(out.where((x) => x.channel == 'Alpha').length, 3);
  });

  test('reprendre', () {
    final known = [v(1, 'A', 1), v(2, 'A', 1), v(3, 'A', 1)];
    final p = {
      'vid00000001': (t: 100.0, d: 1000.0, at: 1),
      'vid00000002': (t: 990.0, d: 1000.0, at: 1),
      'vid00000003': (t: 50.0, d: 1000.0, at: 2),
      'vid00000099': (t: 50.0, d: 1000.0, at: 1),
    };
    expect(youTubeResume(known, p).map((x) => x.id), ['vid00000003', 'vid00000001']);
  });

  test('thèmes selon les habitudes', () {
    final o = youTubeOrderedThemes({'17': 3, '28': 1}, hidden: {'1'});
    expect(o.take(3).map((t) => t.id), ['17', '28', '10']);
    expect(o.any((t) => t.id == '1'), isFalse);
  });

  test('tendances', () {
    final url = youTubeTrendingUrl('K', 'FR', category: '10').toString();
    expect(url, contains('chart=mostPopular'));
    expect(url, contains('videoCategoryId=10'));
    final list = parseYouTubeVideoList('{"items":[{"id":"abcdefghijk","snippet":{"title":"Rock &amp; roll","channelTitle":"C"}},{"id":"bad"}]}');
    expect(list.single.title, 'Rock & roll');
    expect(() => parseYouTubeVideoList('{"error":{"code":403,"message":"q"}}'), throwsA(isA<YouTubeApiError>()));
    expect(youTubeRegion('be'), 'BE');
    expect(youTubeRegion(null), 'FR');
  });

  test('requête tirée du titre', () {
    expect(youTubeSearchQuery('Daft Punk - Get Lucky (Official Video) [4K] #music'), 'Daft Punk Get Lucky');
    expect(youTubeSearchQuery('Clip officiel'), isNull);
    expect(youTubeSearchQuery('Les châteaux de la Loire en drone, épisode 3'), 'châteaux de la Loire en drone');
  });

  test('graines et filtres', () {
    YouTubeVideo t(int n, String ch) => YouTubeVideo(id: 'vid${n.toString().padLeft(8, '0')}', title: 'Recette du pain maison $n', channel: ch);
    final seeds = youTubeSeeds([t(1, 'A'), t(2, 'B')], [t(3, 'C'), t(4, 'C'), t(5, 'D')], {'vid00000003', 'vid00000004'});
    expect(seeds.map((x) => x.id), ['vid00000003', 'vid00000002', 'vid00000001']);
    final f = youTubeFilter([v(1, 'A', 1), v(2, 'Spam', 1), v(3, 'C', 1)], {'vid00000001'}, {'spam'});
    expect(f.map((x) => x.id), ['vid00000003']);
  });

  test('chaînes à découvrir', () {
    YouTubeVideo c(int n, String ch, String id) => YouTubeVideo(id: 'vid$n', title: 'T', channel: ch, channelId: id);
    final pool = [c(1, 'X', 'UCx'), c(2, 'Y', 'UCy'), c(3, 'Y', 'UCy'), c(4, 'Followed', 'UCf'), c(5, 'Bad', 'UCb'), v(6, 'NoID', 1)];
    final d = youTubeDiscover(pool, [YouTubeChannel(id: 'UCf', title: 'Followed')], {'bad'});
    expect(d.map((x) => x.channel.id), ['UCy', 'UCx']);
    expect(d.first.count, 2);
  });
}
