import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'youtube.dart';

// Fil « Pour vous » de YouTube, comme KastideoCore/YouTubeForYou.swift et App/Sources/YouTubeFeed.swift : tout est
// calculé sur l'appareil (chaînes suivies, historique, reprises, rangées ouvertes), sans compte Google. Seules les
// tendances et les rangées thématiques passent par l'API (videos.list chart=mostPopular : 1 unité de quota par rangée),
// mises en cache 3 h.

/// Clé partagée de Kastideo, injectée à la compilation par la CI (secret YOUTUBE_API_KEY) ; vide si absente.
const youTubeSharedKey = String.fromEnvironment('YOUTUBE_API_KEY');

class YouTubeTheme {
  const YouTubeTheme(this.id, this.label);

  /// Identifiant de catégorie YouTube (videoCategoryId).
  final String id;

  /// Libellé français (clé de traduction).
  final String label;

  static const all = [
    YouTubeTheme('10', 'Musique'),
    YouTubeTheme('20', 'Jeux vidéo'),
    YouTubeTheme('25', 'Actualité'),
    YouTubeTheme('17', 'Sport'),
    YouTubeTheme('24', 'Divertissement'),
    YouTubeTheme('23', 'Humour'),
    YouTubeTheme('28', 'Sciences et techno'),
    YouTubeTheme('1', 'Films et animation'),
  ];
}

const youTubeCacheLifetime = Duration(hours: 3);

/// Région des tendances : celle de l'appareil si elle a deux lettres, la France sinon.
String youTubeRegion(String? code) => code != null && RegExp(r'^[A-Za-z]{2}$').hasMatch(code) ? code.toUpperCase() : 'FR';

Uri youTubeTrendingUrl(String apiKey, String region, {String? category, int maxResults = 24}) =>
    Uri.https('www.googleapis.com', '/youtube/v3/videos', {
      'part': 'snippet',
      'chart': 'mostPopular',
      'regionCode': region,
      'maxResults': '$maxResults',
      'key': apiKey,
      'videoCategoryId': ?category,
    });

/// Réponse de videos.list (l'identifiant est une chaîne, contrairement à search.list).
List<YouTubeVideo> parseYouTubeVideoList(String body) {
  final root = jsonDecode(body);
  if (root is! Map<String, dynamic>) throw YouTubeNotFound();
  final error = root['error'];
  if (error is Map) throw YouTubeApiError((error['code'] as num?)?.toInt() ?? 0, '${error['message'] ?? ''}');
  final out = <YouTubeVideo>[];
  for (final item in (root['items'] as List? ?? const [])) {
    if (item is! Map) continue;
    final id = item['id'];
    final snippet = item['snippet'] as Map?;
    if (id is! String || !isYouTubeVideoId(id) || snippet == null) continue;
    out.add(YouTubeVideo(
      id: id,
      title: _decode('${snippet['title'] ?? ''}'),
      channel: _decode('${snippet['channelTitle'] ?? ''}'),
      published: snippet['publishedAt'] as String?,
    ));
  }
  return out;
}

String _decode(String s) =>
    s.replaceAll('&lt;', '<').replaceAll('&gt;', '>').replaceAll('&quot;', '"').replaceAll('&#39;', "'").replaceAll('&amp;', '&');

/// « Nouveautés de mes chaînes » : vidéos récentes des chaînes suivies, pas encore regardées. Les chaînes regardées
/// souvent remontent (6 h d'avance par lecture, au plus 10) ; 3 vidéos au plus par chaîne pour garder de la variété.
List<YouTubeVideo> youTubeNewVideos({
  required List<YouTubeChannel> channels,
  required Map<String, List<YouTubeVideo>> feeds,
  required List<YouTubeVideo> history,
  DateTime? now,
  double maxAgeDays = 21,
  int perChannel = 3,
  int limit = 30,
}) {
  final plays = <String, int>{};
  for (final v in history) {
    plays[v.channel.toLowerCase()] = (plays[v.channel.toLowerCase()] ?? 0) + 1;
  }
  final seen = {for (final v in history) v.id};
  final oldest = (now ?? DateTime.now()).subtract(Duration(minutes: (maxAgeDays * 1440).round()));
  final scored = <(YouTubeVideo, double)>[];
  final ids = <String>{};
  for (final c in channels) {
    final videos = List.of(feeds[c.id] ?? const <YouTubeVideo>[])
      ..sort((a, b) => (b.date ?? DateTime(0)).compareTo(a.date ?? DateTime(0)));
    var taken = 0;
    for (final v in videos) {
      if (taken >= perChannel) break;
      final d = v.date;
      if (seen.contains(v.id) || ids.contains(v.id) || d == null || d.isBefore(oldest)) continue;
      final name = (v.channel.isEmpty ? c.title : v.channel).toLowerCase();
      final count = plays[name] ?? plays[c.title.toLowerCase()] ?? 0;
      scored.add((v, d.millisecondsSinceEpoch / 1000 + (count > 10 ? 10 : count) * 6 * 3600));
      ids.add(v.id);
      taken++;
    }
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final s in scored.take(limit)) s.$1];
}

/// « Reprendre » : vidéos commencées (au moins 10 s) et pas terminées, la plus récente d'abord.
List<YouTubeVideo> youTubeResume(List<YouTubeVideo> known, Map<String, ({double t, double d, int at})> progress, {int limit = 20}) {
  final byId = <String, YouTubeVideo>{};
  for (final v in known) {
    byId.putIfAbsent(v.id, () => v);
  }
  final entries = progress.entries.where((e) => e.value.t >= 10 && e.value.d > 0 && e.value.t / e.value.d < 0.95 && byId.containsKey(e.key)).toList()
    ..sort((a, b) => b.value.at.compareTo(a.value.at));
  return [for (final e in entries.take(limit)) byId[e.key]!];
}

/// Rangées thématiques triées selon les lectures faites depuis chacune (ordre par défaut à égalité).
List<YouTubeTheme> youTubeOrderedThemes(Map<String, int> scores, {Set<String> hidden = const {}}) {
  final base = [for (var i = 0; i < YouTubeTheme.all.length; i++) if (!hidden.contains(YouTubeTheme.all[i].id)) (i, YouTubeTheme.all[i])];
  base.sort((a, b) {
    final sa = scores[a.$2.id] ?? 0, sb = scores[b.$2.id] ?? 0;
    return sa != sb ? sb.compareTo(sa) : a.$1.compareTo(b.$1);
  });
  return [for (final e in base) e.$2];
}

/// Cache, habitudes et chargement du fil.
class YouTubeFeedStore extends ChangeNotifier {
  YouTubeFeedStore._();
  static final YouTubeFeedStore shared = YouTubeFeedStore._();

  final Map<String, ({int at, List<YouTubeVideo> videos})> _cache = {};
  Map<String, int> scores = {};
  Set<String> hidden = {};
  bool loading = false;
  String? error;
  bool _loaded = false;
  SharedPreferences? _prefs;

  YouTubeStore get _yt => YouTubeStore.shared;

  String get effectiveKey => _yt.hasKey ? _yt.apiKey.trim() : youTubeSharedKey.trim();
  bool get hasAnyKey => effectiveKey.isNotEmpty;
  String get region => youTubeRegion(PlatformDispatcher.instance.locale.countryCode);

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    await _yt.load();
    final prefs = _prefs = await SharedPreferences.getInstance();
    try {
      final raw = jsonDecode(prefs.getString('youtube.forYou.cache.v1') ?? '{}') as Map<String, dynamic>;
      for (final e in raw.entries) {
        final m = e.value as Map<String, dynamic>;
        _cache[e.key] = (at: (m['at'] as num).toInt(), videos: [for (final j in m['videos'] as List) YouTubeVideo.fromJson(j as Map<String, dynamic>)]);
      }
      scores = (jsonDecode(prefs.getString('youtube.themeScores') ?? '{}') as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {}
    hidden = (prefs.getStringList('youtube.hiddenThemes') ?? const []).toSet();
    notifyListeners();
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString('youtube.forYou.cache.v1',
        jsonEncode({for (final e in _cache.entries) e.key: {'at': e.value.at, 'videos': [for (final v in e.value.videos) v.toJson()]}}));
    prefs.setString('youtube.themeScores', jsonEncode(scores));
    prefs.setStringList('youtube.hiddenThemes', hidden.toList());
  }

  String _key(String? category) => '$region:${category ?? 'all'}';

  List<YouTubeVideo> get resume => youTubeResume([..._yt.history, ..._yt.watchLater, ..._yt.favorites], _yt.progress);
  List<YouTubeVideo> get newVideos => youTubeNewVideos(channels: _yt.channels, feeds: _yt.feeds, history: _yt.history);
  List<YouTubeVideo> get trending => _cache[_key(null)]?.videos ?? const [];
  List<YouTubeTheme> get themes => youTubeOrderedThemes(scores, hidden: hidden);
  List<YouTubeVideo> videosOf(YouTubeTheme t) => _cache[_key(t.id)]?.videos ?? const [];

  /// Recharge les flux des chaînes puis les tendances et les thèmes dont le cache a expiré (tout avec `force`).
  Future<void> refresh({bool force = false}) async {
    await load();
    if (loading) return;
    loading = true;
    notifyListeners();
    try {
      await _yt.refreshFeeds(force: force);
      if (!hasAnyKey) return;
      final key = effectiveKey;
      final now = DateTime.now().millisecondsSinceEpoch;
      final wanted = <String?>[null, for (final t in themes) t.id];
      final stale = [
        for (final c in wanted)
          if (force || _cache[_key(c)] == null || now - _cache[_key(c)]!.at > youTubeCacheLifetime.inMilliseconds) c
      ];
      if (stale.isEmpty) return;
      error = null;
      await Future.wait([
        for (final c in stale)
          () async {
            try {
              final r = await http.get(youTubeTrendingUrl(key, region, category: c)).timeout(const Duration(seconds: 15));
              // Une catégorie absente dans ce pays renvoie une liste vide : la rangée disparaît simplement.
              _cache[_key(c)] = (at: DateTime.now().millisecondsSinceEpoch, videos: parseYouTubeVideoList(utf8.decode(r.bodyBytes)));
            } on YouTubeApiError catch (e) {
              error = e.code == 403
                  ? 'quota'
                  : e.message;
            } catch (e) {
              if (c == null) error = '$e';
            }
          }(),
      ]);
      _save();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void playedFrom(YouTubeTheme t) {
    scores[t.id] = (scores[t.id] ?? 0) + 1;
    _save();
  }

  void hide(YouTubeTheme t) {
    hidden.add(t.id);
    _save();
    notifyListeners();
  }

  void showAllThemes() {
    hidden.clear();
    _save();
    notifyListeners();
  }

  /// Oublie les habitudes (ordre des thèmes), réaffiche les rangées et vide le cache.
  void reset() {
    scores.clear();
    hidden.clear();
    _cache.clear();
    _save();
    notifyListeners();
  }
}
