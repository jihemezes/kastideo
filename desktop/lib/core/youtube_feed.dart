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
      channelId: snippet['channelId'] as String?,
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

// Jalon 2 : suggestions, retours, découverte.

/// Durée de validité d'une rangée « Parce que vous avez regardé… » (une recherche coûte 100 unités).
const youTubeSuggestionLifetime = Duration(hours: 24);
const youTubeSuggestionRows = 4;

const _noise = {
  'official', 'officiel', 'officielle', 'video', 'vidéo', 'clip', 'lyrics', 'lyric', 'paroles', 'audio', 'hd', '4k', //
  'hq', 'ft', 'feat', 'full', 'version', 'remastered', 'live', 'the', 'and', 'les', 'des', 'une', 'with', 'pour', 'dans',
  'episode', 'épisode', 'ep', 'part', 'partie', 'new', 'nouveau', 'shorts',
};

/// Requête de recherche tirée d'un titre : sans crochets, parenthèses, hashtags ni mots creux, 6 mots au plus.
String? youTubeSearchQuery(String title) {
  final t = title.replaceAll(RegExp(r'\[[^\]]*\]|\([^)]*\)|#\S+|@\S+'), ' ');
  final words = t
      .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
      .where((w) => w.length >= 2 && !_noise.contains(w.toLowerCase()) && !RegExp(r'^\d+$').hasMatch(w))
      .toList();
  return words.length < 2 ? null : words.take(6).join(' ');
}

/// Vidéos de départ des suggestions : favoris et vidéos vues à 70 % au moins, en alternance, les plus récentes d'abord,
/// une seule par chaîne, et seulement si leur titre donne une requête.
List<YouTubeVideo> youTubeSeeds(List<YouTubeVideo> favorites, List<YouTubeVideo> history, Set<String> watched, {int limit = youTubeSuggestionRows}) {
  final a = favorites.reversed.toList(), b = history.where((v) => watched.contains(v.id)).toList();
  final merged = <YouTubeVideo>[];
  for (var i = 0; i < (a.length > b.length ? a.length : b.length); i++) {
    if (i < b.length) merged.add(b[i]);
    if (i < a.length) merged.add(a[i]);
  }
  final out = <YouTubeVideo>[], ids = <String>{}, channels = <String>{};
  for (final v in merged) {
    if (out.length >= limit) break;
    final c = v.channel.toLowerCase();
    if (ids.contains(v.id) || (c.isNotEmpty && channels.contains(c)) || youTubeSearchQuery(v.title) == null) continue;
    ids.add(v.id);
    if (c.isNotEmpty) channels.add(c);
    out.add(v);
  }
  return out;
}

/// Retire les vidéos « Pas intéressé », celles des chaînes à ne plus proposer et les identifiants exclus.
List<YouTubeVideo> youTubeFilter(List<YouTubeVideo> videos, Set<String> notInterested, Set<String> blocked, {Set<String> excluding = const {}}) => [
      for (final v in videos)
        if (!notInterested.contains(v.id) && !excluding.contains(v.id) && !blocked.contains(v.channel.toLowerCase())) v
    ];

class YouTubeDiscovery {
  YouTubeDiscovery(this.channel, this.sample);
  final YouTubeChannel channel;
  final YouTubeVideo sample;
  int count = 0;
}

/// Chaînes qui reviennent dans les rangées sans être suivies : les plus fréquentes d'abord.
List<YouTubeDiscovery> youTubeDiscover(List<YouTubeVideo> pool, List<YouTubeChannel> followed, Set<String> blocked, {int limit = 12}) {
  final ids = {for (final c in followed) c.id}, names = {for (final c in followed) c.title.toLowerCase()};
  final found = <String, YouTubeDiscovery>{};
  for (final v in pool) {
    final id = v.channelId;
    final name = v.channel.toLowerCase();
    if (id == null || v.channel.isEmpty || ids.contains(id) || names.contains(name) || blocked.contains(name)) continue;
    found.putIfAbsent(id, () => YouTubeDiscovery(YouTubeChannel(id: id, title: v.channel), v)).count++;
  }
  final list = found.values.toList();
  final order = {for (var i = 0; i < list.length; i++) list[i].channel.id: i};
  list.sort((x, y) => x.count != y.count ? y.count.compareTo(x.count) : order[x.channel.id]!.compareTo(order[y.channel.id]!));
  return list.take(limit).toList();
}

/// Une rangée « Parce que vous avez regardé… ».
class YouTubeSuggestion {
  YouTubeSuggestion(this.at, this.seed, this.videos);
  final int at;
  final YouTubeVideo seed;
  final List<YouTubeVideo> videos;
}

/// Cache, habitudes et chargement du fil.
class YouTubeFeedStore extends ChangeNotifier {
  YouTubeFeedStore._();
  static final YouTubeFeedStore shared = YouTubeFeedStore._();

  final Map<String, ({int at, List<YouTubeVideo> videos})> _cache = {};
  Map<String, int> scores = {};
  Set<String> hidden = {};
  List<String> watched = [];
  List<String> notInterested = [];
  List<String> blockedChannels = [];
  final Map<String, YouTubeSuggestion> _suggest = {};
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
    watched = prefs.getStringList('youtube.watched') ?? [];
    notInterested = prefs.getStringList('youtube.notInterested') ?? [];
    blockedChannels = prefs.getStringList('youtube.blockedChannels') ?? [];
    try {
      final raw = jsonDecode(prefs.getString('youtube.forYou.suggest.v1') ?? '{}') as Map<String, dynamic>;
      for (final e in raw.entries) {
        final m = e.value as Map<String, dynamic>;
        _suggest[e.key] = YouTubeSuggestion((m['at'] as num).toInt(), YouTubeVideo.fromJson(m['seed'] as Map<String, dynamic>),
            [for (final j in m['videos'] as List) YouTubeVideo.fromJson(j as Map<String, dynamic>)]);
      }
    } catch (_) {}
    notifyListeners();
  }

  void _save() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString('youtube.forYou.cache.v1',
        jsonEncode({for (final e in _cache.entries) e.key: {'at': e.value.at, 'videos': [for (final v in e.value.videos) v.toJson()]}}));
    prefs.setString('youtube.themeScores', jsonEncode(scores));
    prefs.setStringList('youtube.hiddenThemes', hidden.toList());
    prefs.setStringList('youtube.watched', watched);
    prefs.setStringList('youtube.notInterested', notInterested);
    prefs.setStringList('youtube.blockedChannels', blockedChannels);
    prefs.setString(
        'youtube.forYou.suggest.v1',
        jsonEncode({
          for (final e in _suggest.entries)
            e.key: {'at': e.value.at, 'seed': e.value.seed.toJson(), 'videos': [for (final v in e.value.videos) v.toJson()]}
        }));
  }

  String _key(String? category) => '$region:${category ?? 'all'}';

  List<YouTubeVideo> get resume => youTubeResume([..._yt.history, ..._yt.watchLater, ..._yt.favorites], _yt.progress);
  Set<String> get _blocked => {for (final c in blockedChannels) c.toLowerCase()};
  List<YouTubeVideo> _clean(List<YouTubeVideo> v, {Set<String> excluding = const {}}) =>
      youTubeFilter(v, notInterested.toSet(), _blocked, excluding: excluding);

  List<YouTubeVideo> get newVideos => _clean(youTubeNewVideos(channels: _yt.channels, feeds: _yt.feeds, history: _yt.history));
  List<YouTubeVideo> get trending => _clean(_cache[_key(null)]?.videos ?? const []);
  List<YouTubeTheme> get themes => youTubeOrderedThemes(scores, hidden: hidden);
  List<YouTubeVideo> videosOf(YouTubeTheme t) => _clean(_cache[_key(t.id)]?.videos ?? const []);

  /// Suggestions seulement avec une clé personnelle (une recherche coûte 100 unités de quota).
  bool get canSuggest => _yt.hasKey;
  List<YouTubeVideo> get _seeds => youTubeSeeds(_yt.favorites, _yt.history, watched.toSet());

  List<YouTubeSuggestion> get suggestions {
    if (!canSuggest) return const [];
    final seen = {for (final v in _yt.history) v.id};
    return [
      for (final seed in _seeds)
        if (_suggest[seed.id] case final row?)
          if (_clean(row.videos, excluding: {...seen, seed.id}) case final videos when videos.isNotEmpty) YouTubeSuggestion(row.at, row.seed, videos)
    ];
  }

  List<YouTubeDiscovery> get discover => youTubeDiscover([
        ...?_cache[_key(null)]?.videos,
        for (final t in themes) ...?_cache[_key(t.id)]?.videos,
        for (final s in suggestions) ...s.videos,
      ], _yt.channels, _blocked);

  /// Recharge les flux des chaînes puis les tendances et les thèmes dont le cache a expiré (tout avec `force`).
  Future<void> refresh({bool force = false}) async {
    await load();
    if (loading) return;
    loading = true;
    notifyListeners();
    try {
      await _yt.refreshFeeds(force: force);
      await _refreshSuggestions(force);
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

  Future<void> _refreshSuggestions(bool force) async {
    if (!canSuggest) return;
    final current = _seeds;
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final seed in current) {
      final row = _suggest[seed.id];
      if (!force && row != null && now - row.at < youTubeSuggestionLifetime.inMilliseconds) continue;
      final query = youTubeSearchQuery(seed.title);
      if (query == null) continue;
      try {
        final page = await _yt.client.search(query);
        _suggest[seed.id] = YouTubeSuggestion(DateTime.now().millisecondsSinceEpoch, seed, page.videos);
      } on YouTubeApiError catch (e) {
        if (e.code == 403) {
          error = 'quota';
          break;
        }
      } catch (_) {}
    }
    final keep = {for (final s in current) s.id};
    _suggest.removeWhere((k, _) => !keep.contains(k));
    _save();
  }

  /// Appelé par la lecture : une vidéo vue à 70 % au moins peut servir de point de départ aux suggestions.
  void markWatched(String id) {
    if (watched.isNotEmpty && watched.last == id) return;
    watched
      ..remove(id)
      ..add(id);
    if (watched.length > 300) watched.removeRange(0, watched.length - 300);
    _save();
  }

  /// « Pas intéressé » : la vidéo quitte le fil et ne sert plus de point de départ.
  void markNotInterested(YouTubeVideo v) {
    if (notInterested.contains(v.id)) return;
    notInterested.add(v.id);
    if (notInterested.length > 500) notInterested.removeRange(0, notInterested.length - 500);
    watched.remove(v.id);
    _suggest.remove(v.id);
    _save();
    notifyListeners();
  }

  /// « Ne plus proposer cette chaîne » (réversible dans les réglages YouTube).
  void block(String channel) {
    final name = channel.trim();
    if (name.isEmpty || _blocked.contains(name.toLowerCase())) return;
    blockedChannels.add(name);
    _save();
    notifyListeners();
  }

  void unblock(String channel) {
    blockedChannels.removeWhere((c) => c.toLowerCase() == channel.toLowerCase());
    _save();
    notifyListeners();
  }

  /// Suit une chaîne proposée dans « Chaînes à découvrir ».
  Future<void> follow(YouTubeDiscovery d) async {
    try {
      await _yt.follow(YouTubeSource(YouTubeSourceKind.channel, d.channel.id));
    } catch (_) {}
    await _yt.refreshFeeds();
    notifyListeners();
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

  /// Oublie les habitudes (ordre des thèmes, vidéos vues, « Pas intéressé »), réaffiche les rangées et vide les caches.
  /// Les chaînes à ne plus proposer restent : elles se gèrent une par une dans les réglages.
  void reset() {
    scores.clear();
    hidden.clear();
    _cache.clear();
    watched.clear();
    notInterested.clear();
    _suggest.clear();
    _save();
    notifyListeners();
  }
}
