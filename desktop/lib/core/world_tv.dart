import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n.dart';
import 'log.dart';
import 'models.dart';
import 'net.dart';

/// Chaîne de la liste « Chaînes du monde » (base libre iptv-org).
class WorldChannel {
  WorldChannel({
    required this.id,
    required this.name,
    required this.country,
    required this.categories,
    required this.languages,
    required this.url,
    this.logo,
    this.quality,
    this.nsfw = false,
    this.listedLive,
  }) : searchKey = name.toLowerCase();

  final String id;
  final String name;
  final String country;
  final List<String> categories;
  final List<String> languages;
  final String url;
  final String? logo;
  final String? quality;
  final bool nsfw;

  /// État donné par la vérification nocturne (null : pas vérifié).
  final bool? listedLive;
  final String searchKey;

  /// Identifiant de l'élément de bibliothèque (favoris, récents).
  String get itemId => '${WorldTv.prefix}$id';

  factory WorldChannel.fromJson(Map<String, dynamic> j) => WorldChannel(
        id: j['i'] as String,
        name: j['n'] as String,
        country: j['c'] as String? ?? '',
        categories: [for (final c in (j['g'] as List? ?? const [])) '$c'],
        languages: [for (final c in (j['l'] as List? ?? const [])) '$c'],
        url: j['u'] as String,
        logo: j['o'] as String?,
        quality: j['q'] as String?,
        nsfw: j['x'] == 1,
        listedLive: j['k'] == null ? null : j['k'] == 1,
      );
}

class WorldCountry {
  const WorldCountry(this.code, this.name, this.flag);
  final String code;
  final String name;
  final String flag;

  /// Drapeau en image (les emojis de drapeau ne s'affichent pas sous Windows).
  String get flagUrl => 'https://flagcdn.com/w80/${code.toLowerCase()}.png';
}

/// État d'une chaîne pour l'affichage : en ligne, hors ligne, ou inconnu.
enum WorldLive { online, offline, unknown }

/// « Chaînes du monde » : liste de chaînes gratuites du monde entier (base libre iptv-org), à activer dans les réglages.
///
/// La liste vient d'un fichier préparé chaque nuit par GitHub Actions (branche world-data du dépôt, flux testés) ;
/// s'il est injoignable, elle est construite directement depuis l'API iptv-org (sans état en ligne). Elle est
/// gardée 24 h en cache. Kastideo peut aussi tester lui-même les chaînes affichées (résultat gardé 24 h).
class WorldTv extends ChangeNotifier {
  WorldTv._();
  static final shared = WorldTv._();

  static const prefix = 'world:';
  static const sourceId = 'world';
  static const dataUrl = 'https://raw.githubusercontent.com/jihemezes/kastideo/world-data/world.json';
  static const _api = 'https://iptv-org.github.io/api/';
  static const _maxAge = Duration(hours: 24);

  late SharedPreferences _prefs;
  bool _ready = false;

  /// Source activée (Réglages > Sources).
  bool enabled = false;

  /// Afficher aussi les chaînes hors ligne.
  bool showOffline = false;

  /// Tester les chaînes affichées depuis l'appareil.
  bool checkOnDevice = true;

  /// Dernier pays ouvert (France par défaut).
  String country = 'FR';

  /// « Mes pays » : pays affichés dans la colonne et dans les listes par catégorie ou par langue. Vide = tous.
  Set<String> myCountries = {};

  /// « Tous les pays » : revoir temporairement la liste complète malgré « Mes pays » (non mémorisé).
  bool showAllCountries = false;

  bool isMine(String code) => myCountries.contains(code);

  /// Le pays de cette chaîne passe le filtre « Mes pays » (toujours vrai si aucun pays n'est choisi).
  bool countryAllowed(WorldChannel c) => myCountries.isEmpty || showAllCountries || myCountries.contains(c.country);

  void toggleMine(String code) {
    if (!myCountries.remove(code)) myCountries.add(code);
    _prefs.setStringList('world.myCountries', myCountries.toList()..sort());
    if (myCountries.isNotEmpty && !myCountries.contains(country)) setCountry((myCountries.toList()..sort()).first);
    notifyListeners();
  }

  void clearMine() {
    myCountries = {};
    _prefs.setStringList('world.myCountries', const []);
    notifyListeners();
  }

  void setShowAllCountries(bool value) {
    showAllCountries = value;
    notifyListeners();
  }

  /// Colonne des pays : filtrés par « Mes pays » (sauf « Tous les pays »), mes pays en tête (les plus fournis
  /// d'abord), puis les autres par ordre alphabétique (France d'abord quand aucun pays n'est choisi).
  List<WorldCountry> orderedCountries(Map<String, int> counts) {
    final mine = myCountries;
    final list = [
      for (final c in countries)
        if ((counts[c.code] ?? 0) > 0 && (mine.isEmpty || showAllCountries || mine.contains(c.code))) c
    ];
    list.sort((a, b) {
      final ma = mine.contains(a.code), mb = mine.contains(b.code);
      if (ma != mb) return ma ? -1 : 1;
      if (ma) return (counts[b.code] ?? 0).compareTo(counts[a.code] ?? 0);
      if (mine.isEmpty && (a.code == 'FR' || b.code == 'FR')) return a.code == 'FR' ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    return list;
  }

  List<WorldChannel> channels = const [];
  List<WorldCountry> countries = const [];
  Map<String, String> categoryNames = const {};
  Map<String, String> languageNames = const {};
  DateTime? generated;
  bool listChecked = false;
  bool loading = false;
  String? error;

  final Map<String, (bool, int)> _checks = {};
  final Set<String> _checking = {};
  Timer? _notify;
  Timer? _save;

  bool get isLoaded => channels.isNotEmpty;

  /// Source fictive des chaînes du monde : indépendante des abonnements (flux publics, 4 écrans en MultiVue).
  static final source = Source(id: sourceId, name: tr('Chaînes du monde'), kind: SourceKind.m3uUrl, address: 'https://iptv-org.github.io/');

  /// Chaînes visibles rangées pour la MultiVue : favoris, puis pays courant, puis les autres pays.
  List<({String name, List<MediaItem> items})> liveCategories({required bool adult, required bool Function(String) isFavorite}) {
    final visible = [for (final c in channels) if (visible_(c, adult)) c];
    final favorites = [for (final c in visible) if (isFavorite(c.itemId)) itemFor(c)];
    final byCountry = <String, List<MediaItem>>{};
    for (final c in visible) {
      (byCountry[c.country] ??= []).add(itemFor(c));
    }
    final codes = byCountry.keys.toList()
      ..sort((a, b) => a == country ? -1 : b == country ? 1 : (countryOf(a)?.name ?? a).compareTo(countryOf(b)?.name ?? b));
    return [
      if (favorites.isNotEmpty) (name: tr('Favoris'), items: favorites),
      for (final code in codes) (name: countryOf(code)?.name ?? code, items: byCountry[code]!),
    ];
  }

  bool visible_(WorldChannel c, bool adult) => visible(c, adult: adult);

  /// Liste affichée dans l'écran Monde : sert au zapping (chaîne précédente / suivante).
  List<WorldChannel> zapList = const [];

  /// Journal : adresse réellement lue, pour vérifier qu'une chaîne du monde ne passe jamais par un abonnement.
  void logPlay(MediaItem item) {
    final host = Uri.tryParse(item.stream ?? '')?.host ?? '?';
    PlaybackLog.shared.note('Chaînes du monde : « ${item.name} » lue depuis $host (flux public iptv-org, aucun abonnement utilisé)', topic: LogTopic.playback);
  }
  bool isWorldItem(String id) => id.startsWith(prefix);

  Future<void> load() async {
    if (_ready) return;
    _ready = true;
    _prefs = await SharedPreferences.getInstance();
    enabled = _prefs.getBool('world.enabled') ?? false;
    showOffline = _prefs.getBool('world.showOffline') ?? false;
    checkOnDevice = _prefs.getBool('world.checkOnDevice') ?? true;
    myCountries = (_prefs.getStringList('world.myCountries') ?? const []).toSet();
    country = _prefs.getString('world.country') ?? 'FR';
    try {
      final raw = jsonDecode(_prefs.getString('world.checks') ?? '{}') as Map<String, dynamic>;
      final limit = DateTime.now().subtract(_maxAge).millisecondsSinceEpoch;
      raw.forEach((k, v) {
        final l = v as List;
        if ((l[1] as int) > limit) _checks[k] = (l[0] == 1, l[1] as int);
      });
    } catch (_) {}
    if (enabled) unawaited(refresh());
  }

  void setEnabled(bool value) {
    enabled = value;
    _prefs.setBool('world.enabled', value);
    notifyListeners();
    if (value && !isLoaded) unawaited(refresh());
  }

  void setShowOffline(bool value) {
    showOffline = value;
    _prefs.setBool('world.showOffline', value);
    notifyListeners();
  }

  void setCheckOnDevice(bool value) {
    checkOnDevice = value;
    _prefs.setBool('world.checkOnDevice', value);
    notifyListeners();
  }

  void setCountry(String code) {
    country = code;
    _prefs.setString('world.country', code);
  }

  Future<File> _cacheFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}world.json');
  }

  /// Charge la liste (cache de 24 h, sinon téléchargement). [force] : ignore le cache.
  Future<void> refresh({bool force = false}) async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final file = await _cacheFile();
      String? text;
      if (!force && await file.exists() && DateTime.now().difference(await file.lastModified()) < _maxAge) {
        text = await file.readAsString();
      }
      if (text == null) {
        try {
          text = await _get(dataUrl);
          jsonDecode(text); // vérifie le fichier avant de le garder
        } catch (e) {
          PlaybackLog.shared.warn('Chaînes du monde : liste préparée injoignable ($e), construction depuis iptv-org');
          text = await _buildFromApi();
        }
        await file.writeAsString(text);
      }
      _apply(await compute(_parse, text));
    } catch (e) {
      // Dernier recours : le cache, même ancien.
      try {
        final file = await _cacheFile();
        if (!isLoaded && await file.exists()) _apply(await compute(_parse, await file.readAsString()));
      } catch (_) {}
      if (!isLoaded) error = '$e';
      PlaybackLog.shared.error('Chaînes du monde : $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _apply(_Parsed p) {
    channels = p.channels;
    countries = p.countries;
    categoryNames = p.categories;
    languageNames = p.languages;
    generated = p.generated;
    listChecked = p.checked;
  }

  static Future<String> _get(String url) async {
    final client = Net.client()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      final response = await request.close().timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
      return await response.transform(utf8.decoder).join().timeout(const Duration(seconds: 120));
    } finally {
      client.close(force: true);
    }
  }

  /// Secours : même fichier que le script scripts/world_build.py, sans test des flux.
  static Future<String> _buildFromApi() async {
    final parts = await Future.wait([
      for (final n in ['channels', 'streams', 'countries', 'categories', 'blocklist', 'logos']) _get('$_api$n.json'),
    ]);
    return compute(_assemble, parts);
  }

  // MARK: État en ligne

  WorldLive liveOf(WorldChannel c) {
    final checked = _checks[c.id];
    if (checked != null) return checked.$1 ? WorldLive.online : WorldLive.offline;
    if (c.listedLive != null) return c.listedLive! ? WorldLive.online : WorldLive.offline;
    return WorldLive.unknown;
  }

  bool isChecking(WorldChannel c) => _checking.contains(c.id);

  /// Chaînes visibles : hors ligne masquées sauf réglage contraire ; adultes selon le réglage de la bibliothèque.
  bool visible(WorldChannel c, {required bool adult}) {
    if (c.nsfw && !adult) return false;
    return showOffline || liveOf(c) != WorldLive.offline;
  }

  /// Teste depuis l'appareil les chaînes données (6 à la fois), sauf celles testées depuis moins de 24 h.
  Future<void> check(Iterable<WorldChannel> list) async {
    if (!checkOnDevice) return;
    final todo = [for (final c in list) if (!_checks.containsKey(c.id) && !_checking.contains(c.id)) c];
    if (todo.isEmpty) return;
    _checking.addAll(todo.map((c) => c.id));
    _scheduleNotify();
    var index = 0;
    Future<void> worker() async {
      while (index < todo.length) {
        final c = todo[index++];
        final ok = await probe(c.url);
        _checking.remove(c.id);
        _checks[c.id] = (ok, DateTime.now().millisecondsSinceEpoch);
        _scheduleNotify();
      }
    }

    await Future.wait([for (var i = 0; i < 6; i++) worker()]);
    _save?.cancel();
    _save = Timer(const Duration(seconds: 2), () {
      _prefs.setString('world.checks', jsonEncode({for (final e in _checks.entries) e.key: [e.value.$1 ? 1 : 0, e.value.$2]}));
    });
  }

  /// Oublie les tests faits sur l'appareil (bouton « Retester »).
  void clearChecks(Iterable<WorldChannel> list) {
    for (final c in list) {
      _checks.remove(c.id);
    }
    notifyListeners();
  }

  void _scheduleNotify() {
    if (_notify?.isActive ?? false) return;
    _notify = Timer(const Duration(milliseconds: 400), notifyListeners);
  }

  /// Le flux répond-il (HTTP < 400, début de playlist ou de vidéo) ?
  static Future<bool> probe(String url) async {
    final client = Net.client()..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.getUrl(Uri.parse(url)).timeout(const Duration(seconds: 6));
      request.headers.set(HttpHeaders.userAgentHeader, 'VLC/3.0.20 LibVLC/3.0.20');
      final response = await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode >= 400) return false;
      final type = response.headers.contentType?.mimeType.toLowerCase() ?? '';
      final head = <int>[];
      await for (final chunk in response.timeout(const Duration(seconds: 6))) {
        head.addAll(chunk);
        if (head.length >= 512) break;
      }
      final text = latin1.decode(head.take(64).toList(), allowInvalid: true);
      return text.contains('#EXTM3U') || type.contains('mpegurl') || type.contains('video') || type.contains('mp2t') ||
          type.contains('octet-stream') || (head.isNotEmpty && head.first == 0x47);
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  // MARK: Bibliothèque

  WorldCountry? countryOf(String code) {
    for (final c in countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  String categoryName(String id) => categoryNames[id] ?? id;
  String languageName(String code) => languageNames[code] ?? code;

  /// Élément lisible par le lecteur (catégorie = pays), utilisé aussi par les favoris du Direct.
  MediaItem itemFor(WorldChannel c) => MediaItem(
        id: c.itemId,
        sourceId: sourceId,
        kind: MediaKind.live,
        name: c.name,
        group: countryOf(c.country)?.name ?? c.country,
        logo: c.logo,
        stream: c.url,
        country: c.country,
        // Les identifiants iptv-org (TF1.fr, France2.fr…) sont aussi ceux de xmltvfr.fr.
        epgId: c.id,
      );

  /// Pays couverts par les guides xmltvfr.fr : leurs chaînes reçoivent un programme TV.
  static const guideCountries = {'FR', 'BE', 'CH', 'LU', 'MC'};

  /// Chaînes du monde à rapprocher du guide TV.
  List<MediaItem> get guideItems =>
      enabled ? [for (final c in channels) if (guideCountries.contains(c.country) && !c.nsfw) itemFor(c)] : const [];
}

class _Parsed {
  _Parsed(this.channels, this.countries, this.categories, this.languages, this.generated, this.checked);
  final List<WorldChannel> channels;
  final List<WorldCountry> countries;
  final Map<String, String> categories;
  final Map<String, String> languages;
  final DateTime? generated;
  final bool checked;
}

_Parsed _parse(String text) {
  final j = jsonDecode(text) as Map<String, dynamic>;
  return _Parsed(
    [for (final c in j['channels'] as List) WorldChannel.fromJson(c as Map<String, dynamic>)],
    [for (final c in j['countries'] as List) WorldCountry('${(c as List)[0]}', '${c[1]}', '${c[2]}')],
    {for (final c in (j['categories'] as List? ?? const [])) '${(c as List)[0]}': '${c[1]}'},
    {for (final e in ((j['languages'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'},
    DateTime.tryParse('${j['generated']}'),
    j['checked'] == true,
  );
}

/// Assemble les fichiers de l'API iptv-org (channels, streams, countries, categories, blocklist, logos).
String _assemble(List<String> parts) {
  final channels = {for (final c in jsonDecode(parts[0]) as List) (c as Map)['id']: c};
  final streams = jsonDecode(parts[1]) as List;
  final countries = jsonDecode(parts[2]) as List;
  final categories = jsonDecode(parts[3]) as List;
  final blocked = {for (final b in jsonDecode(parts[4]) as List) (b as Map)['channel']};
  final logos = <String, String>{};
  for (final l in jsonDecode(parts[5]) as List) {
    final m = l as Map;
    if (m['feed'] == null) logos.putIfAbsent('${m['channel']}', () => '${m['url']}');
  }
  int score(Map s) {
    var v = '${s['url']}'.startsWith('https://') ? 100 : 0;
    final labels = (s['labels'] as List? ?? const []);
    if (labels.contains('Not 24/7')) v -= 30;
    const q = {'2160p': 6, '1440p': 5, '1080p': 4, '1080i': 4, '720p': 3, '576p': 2, '576i': 2, '480p': 1, '360p': 0};
    return v + (q[s['quality']] ?? 1) * 5;
  }

  final best = <String, Map>{};
  for (final s in streams) {
    final m = s as Map;
    final id = m['channel'];
    if (id == null || !channels.containsKey(id) || blocked.contains(id) || (channels[id] as Map)['closed'] != null) continue;
    final old = best[id];
    if (old == null || score(m) > score(old)) best['$id'] = m;
  }
  final out = <Map<String, dynamic>>[];
  for (final e in best.entries) {
    final c = channels[e.key] as Map;
    out.add({
      'i': e.key,
      'n': c['name'],
      'c': c['country'] ?? '',
      'g': c['categories'] ?? const [],
      if (logos[e.key] != null) 'o': logos[e.key],
      'u': e.value['url'],
      if (e.value['quality'] != null) 'q': e.value['quality'],
      if (c['is_nsfw'] == true) 'x': 1,
    });
  }
  out.sort((a, b) => '${a['c']}${a['n']}'.toLowerCase().compareTo('${b['c']}${b['n']}'.toLowerCase()));
  final present = {for (final e in out) e['c']};
  return jsonEncode({
    'v': 1,
    'generated': DateTime.now().toUtc().toIso8601String(),
    'checked': false,
    'countries': [for (final c in countries) if (present.contains((c as Map)['code'])) [c['code'], c['name'], c['flag'] ?? '']],
    'categories': [for (final c in categories) [(c as Map)['id'], c['name']]],
    'languages': const {},
    'channels': out,
  });
}
