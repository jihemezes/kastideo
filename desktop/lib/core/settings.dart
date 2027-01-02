import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import 'device.dart';
import 'models.dart';
import 'net.dart';
import 'secrets.dart';

/// Interface d'affichage d'une section (mêmes valeurs que sur Mac : classic, cinema, tv).
enum InterfaceStyle { classic, cinema, tv }

/// Hauteur du bandeau « à la une ».
enum HeroHeight {
  compact(280),
  normal(360),
  large(460);

  const HeroHeight(this.points);
  final double points;
}

/// Réglages de l'application (équivalent des @AppStorage de la version Mac).
class AppSettings extends ChangeNotifier {
  late SharedPreferences _prefs;
  final _secrets = Secrets.shared;

  /// Clé TMDB (coffre du système). Vide : TMDB n'est pas utilisé.
  String tmdbKey = '';
  bool resumePlayback = true;
  bool relayEnabled = true;

  /// Android : continuer la lecture quand on quitte l'application (notification pause / arrêt).
  bool phoneBackground = true;

  /// Android : image dans l'image quand on quitte l'application pendant une lecture.
  bool phonePip = true;

  /// Joindre les fournisseurs en IPv4 uniquement (erreur 520 en IPv6).
  bool forceIPv4 = false;
  bool autoRefresh = true;

  /// Masquer les boutons discrets « Offrir un café » (accueil, nouveautés).
  bool hideSupport = false;

  /// « system », « fr » ou « en » (appliqué au prochain lancement).
  String language = 'system';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    resumePlayback = _prefs.getBool('resumePlayback') ?? true;
    relayEnabled = _prefs.getBool('relay.enabled') ?? true;
    forceIPv4 = _prefs.getBool('network.forceIPv4') ?? false;
    phoneBackground = _prefs.getBool('phone.background') ?? true;
    phonePip = _prefs.getBool('phone.pip') ?? true;
    Net.forceIPv4 = forceIPv4;
    autoRefresh = _prefs.getBool('autoRefresh') ?? true;
    hideSupport = _prefs.getBool('support.hide') ?? false;
    language = _prefs.getString('language') ?? 'system';
    try {
      tmdbKey = await _secrets.read('tmdb.apiKey') ?? '';
    } catch (_) {
      tmdbKey = '';
    }
  }

  bool get usesTMDB => tmdbKey.trim().isNotEmpty;

  // MARK: Différé, enregistrements, téléchargements, alertes

  /// Durée maximale du différé du direct (minutes) et vitesse de rattrapage (mêmes clés que sur Mac).
  int get timeshiftMinutes => _prefs.getInt('timeshift.maxMinutes') ?? 60;
  double get catchUpSpeed => _prefs.getDouble('timeshift.catchUpSpeed') ?? 1.5;

  /// Dossier des enregistrements et téléchargements (vide : Vidéos/Kastideo).
  String get recordingsFolder => _prefs.getString('recordings.folder') ?? '';

  /// Nettoyage automatique des enregistrements (dossier « Enregistrements » seulement) : âge maximal en jours et taille maximale en Go ; 0 = jamais.
  int get recordingsKeepDays => _prefs.getInt('recordings.keepDays') ?? 0;
  int get recordingsMaxGB => _prefs.getInt('recordings.maxGB') ?? 0;

  /// Format des enregistrements du direct : « mkv » ou « ts ».
  String get recordingFormat => _prefs.getString('recordings.format') ?? 'mkv';
  int get marginBefore => _prefs.getInt('recordings.marginBefore') ?? 2;
  int get marginAfter => _prefs.getInt('recordings.marginAfter') ?? 5;

  /// Durée (minutes) d'un enregistrement lancé à la main quand le guide ne donne pas de fin ; 0 = sans limite.
  int get recordingDefaultMinutes => _prefs.getInt('recordings.defaultMinutes') ?? 120;
  bool get pauseDownloadsDuringPlayback => _prefs.getBool('downloads.pauseDuringPlayback') ?? true;
  int get nightHour => _prefs.getInt('downloads.nightHour') ?? 1;

  /// Alertes : mots-clés, portée (« favorites » ou « all ») et avance en minutes.
  List<String> get alertKeywords => _prefs.getStringList('alerts.keywords') ?? const [];
  String get alertScope => _prefs.getString('alerts.scope') ?? 'favorites';
  int get alertLead => _prefs.getInt('alerts.lead') ?? 1;

  // MARK: Cast (diffusion vers un téléviseur)

  /// Dernier appareil choisi (JSON), mode vidéo (« auto » : copie H.264 si possible, « transcode »), hauteur maximale,
  /// façon de diffuser YouTube (« dial » : application YouTube du téléviseur, « browser » : navigateur), chemin de ffmpeg
  /// (vide : celui livré avec Kastideo ou du système) et adresses IP ajoutées à la main.
  String get castDevice => _prefs.getString('cast.device') ?? '';
  String get castVideoMode => _prefs.getString('cast.videoMode') ?? 'auto';
  int get castMaxHeight => _prefs.getInt('cast.maxHeight') ?? 1080;
  String get castYouTubeMode => _prefs.getString('cast.youtubeMode') ?? 'dial';
  String get castFfmpegPath => _prefs.getString('cast.ffmpegPath') ?? '';
  List<String> get castManualHosts => _prefs.getStringList('cast.manualHosts') ?? const [];

  // MARK: Replay (archive du fournisseur)

  /// Vidéos personnelles (sans année ni étiquette de qualité) : chercher quand même sur TMDB, titre exact seulement.
  bool get tmdbPersonal => _prefs.getBool('tmdb.personal') ?? true;
  bool get replayEnabled => _prefs.getBool('replay.enabled') ?? true;

  /// Jours de programmes passés gardés dans le guide pour les chaînes à replay (1 à 14).
  int get replayGuideDays =>
      (_prefs.getInt('replay.guideDays') ?? 3).clamp(1, 14);

  /// Correction manuelle de l'heure écrite dans l'adresse du replay (minutes).
  int get replayOffset => _prefs.getInt('replay.offsetMinutes') ?? 0;
  bool get replayReturnToLive => _prefs.getBool('replay.returnToLive') ?? true;

  /// Page de départ d'une section : « all », « favorites », « recents », « last » ou « cat: suivi du nom de la catégorie ».
  String startPage(MediaKind kind) => _prefs.getString('start.${kind.name}') ?? 'all';

  /// Écran au lancement : « home », « live », « movies », « series », « library », « world », « youtube », « guide ».
  String get launchScreen => _prefs.getString('start.screen') ?? 'home';

  /// Dernière page consultée d'une section (même codage, sans « last »).
  String startLast(MediaKind kind) => _prefs.getString('start.last.${kind.name}') ?? 'all';

  void rememberStart(MediaKind kind, String value) {
    if (startLast(kind) != value) _prefs.setString('start.last.${kind.name}', value);
  }

  /// Guide TV à l'ouverture : « now » (heure actuelle) ou « last » (heure et catégorie de la dernière visite).
  String get guideStart => _prefs.getString('guide.start') ?? 'now';

  /// Disposition du clavier Kastideo à l'écran (TV) : « abc » (grille alphabétique, la plus rapide aux flèches) ou « azerty ».
  String get tvKeyboardLayout => _prefs.getString('tv.keyboard.layout') ?? 'abc';

  /// Chaînes affichées à l'ouverture du guide : all, favorites ou recents.
  String get guideChannels => _prefs.getString('guide.channels') ?? 'all';
  int? get guideLastStart => _prefs.getInt('guide.last.start');
  String get guideLastCategory => _prefs.getString('guide.last.category') ?? '';
  void rememberGuide(int startS, String category) {
    _prefs.setInt('guide.last.start', startS);
    _prefs.setString('guide.last.category', category);
  }

  /// Vidéothèque : sens du tri et regroupement en sections (source, folder, type, year, month).
  bool get libraryReverse => _prefs.getBool('library.reverse') ?? false;
  List<String> get libraryGroupBy => (_prefs.getString('library.groupBy') ?? '').split(',').where((e) => e.isNotEmpty).toList();

  /// Enchaîner automatiquement l'épisode suivant d'une série.
  bool get autoNextEpisode => _prefs.getBool('player.autoNext') ?? true;

  void setInt(String key, int value) {
    _prefs.setInt(key, value);
    notifyListeners();
  }

  void setDouble(String key, double value) {
    _prefs.setDouble(key, value);
    notifyListeners();
  }

  void setBool(String key, bool value) {
    _prefs.setBool(key, value);
    notifyListeners();
  }

  void setString(String key, String value) {
    _prefs.setString(key, value);
    notifyListeners();
  }

  void setStringList(String key, List<String> value) {
    _prefs.setStringList(key, value);
    notifyListeners();
  }

  // MARK: Apparence (mêmes clés que sur Mac : appearance, accent, listDensity, cardSize)

  AppearanceMode get appearance => AppearanceMode.values.where((m) => m.name == _prefs.getString('appearance')).firstOrNull ?? AppearanceMode.dark;
  AccentChoice get accent => AccentChoice.values.where((m) => m.name == _prefs.getString('accent')).firstOrNull ?? AccentChoice.system;
  ListDensity get listDensity => ListDensity.values.where((m) => m.name == _prefs.getString('listDensity')).firstOrNull ?? ListDensity.standard;
  CardSize get cardSize => CardSize.values.where((m) => m.name == _prefs.getString('cardSize')).firstOrNull ?? CardSize.medium;

  static const appearanceKeys = ['appearance', 'accent', 'listDensity', 'cardSize', 'multiview.connections'];

  Map<String, String> exportedAppearance() => {for (final k in appearanceKeys) k: ?rawSetting(k)};

  void importAppearance(Map<String, dynamic> s) {
    for (final k in appearanceKeys) {
      final v = s[k];
      if (v is! String) continue;
      if (k == 'multiview.connections') {
        final n = int.tryParse(v);
        if (n != null) _prefs.setInt(k, n.clamp(1, 4));
      } else {
        _prefs.setString(k, v);
      }
    }
    notifyListeners();
  }

  // MARK: MultiVue

  /// Connexions simultanées autorisées par l'abonnement (1 : MultiVue désactivée), comme sur Mac.
  int get multiviewConnections => (_prefs.getInt('multiview.connections') ?? 1).clamp(1, 4);
  bool get multiviewAvailable => multiviewConnections >= 2;

  /// Une liste M3U avec identifiants dans l'adresse (get.php?username=…) est un abonnement à connexions limitées.
  static bool isSubscription(Source s) {
    if (s.kind == SourceKind.xtream) return true;
    if (s.kind != SourceKind.m3uUrl) return false;
    final a = s.address.toLowerCase();
    return a.contains('username=') || a.contains('get.php') || a.contains('password=');
  }

  /// Flux simultanés autorisés pour une source : valeur choisie, sinon réglage global (abonnement) ou 4 (liste publique).
  int multiviewLimit(Source? s) {
    if (s == null) return multiviewConnections;
    final stored = _prefs.getInt('multiview.max.${s.id}');
    return (stored ?? (isSubscription(s) ? multiviewConnections : 4)).clamp(1, 4);
  }

  void setMultiviewLimit(Source s, int value) {
    _prefs.setInt('multiview.max.${s.id}', value.clamp(1, 4));
    notifyListeners();
  }

  /// Vrai si au moins deux flux peuvent tourner en même temps (deux sources, ou une source qui en autorise plusieurs).
  bool multiviewAvailableFor(Iterable<Source> sources) => sources.fold<int>(0, (n, s) => n + multiviewLimit(s)) >= 2;

  /// Notifications du système (alertes, fin d'enregistrement, téléchargement terminé).
  bool get systemNotifications => _prefs.getBool('notifications.system') ?? true;

  // MARK: Bandeau « à la une » (mêmes clés que sur Mac)

  bool get heroEnabled => _prefs.getBool('hero.enabled') ?? true;
  HeroHeight get heroHeight => HeroHeight.values.where((h) => h.name == _prefs.getString('hero.height')).firstOrNull ?? HeroHeight.normal;
  double get heroInterval => _prefs.getDouble('hero.interval') ?? 8;
  bool get heroUseTrending => _prefs.getBool('hero.useTrending') ?? true;
  bool get heroUseRecent => _prefs.getBool('hero.useRecent') ?? true;
  bool get heroUseCategory => _prefs.getBool('hero.useCategory') ?? true;
  String heroCategory(MediaKind kind) => _prefs.getString(kind == MediaKind.series ? 'hero.category.series' : 'hero.category.movie') ?? '';

  void setHero({bool? enabled, HeroHeight? height, double? interval, bool? trending, bool? recent, bool? category}) {
    if (enabled != null) _prefs.setBool('hero.enabled', enabled);
    if (height != null) _prefs.setString('hero.height', height.name);
    if (interval != null) _prefs.setDouble('hero.interval', interval);
    if (trending != null) _prefs.setBool('hero.useTrending', trending);
    if (recent != null) _prefs.setBool('hero.useRecent', recent);
    if (category != null) _prefs.setBool('hero.useCategory', category);
    heroGeneration++;
    notifyListeners();
  }

  void setHeroCategory(MediaKind kind, String name) {
    _prefs.setString(kind == MediaKind.series ? 'hero.category.series' : 'hero.category.movie', name);
    heroGeneration++;
    notifyListeners();
  }

  /// Change quand les réglages du bandeau changent (le bandeau se recompose).
  int heroGeneration = 0;

  static const _heroBools = ['hero.enabled', 'hero.useTrending', 'hero.useRecent', 'hero.useCategory'];
  static const _heroStrings = ['hero.height', 'hero.category.movie', 'hero.category.series'];

  Map<String, String> exportedHero() => {
        for (final k in _heroBools)
          if (_prefs.getBool(k) case final v?) k: v ? '1' : '0',
        for (final k in _heroStrings) k: ?_prefs.getString(k),
        if (_prefs.getDouble('hero.interval') case final v?) 'hero.interval': '$v',
      };

  void importHero(Map<String, dynamic> s) {
    for (final k in _heroBools) {
      if (s[k] case final String v) _prefs.setBool(k, v == '1' || v == 'true');
    }
    for (final k in _heroStrings) {
      if (s[k] case final String v) _prefs.setString(k, v);
    }
    if (s['hero.interval'] case final String v) {
      final d = double.tryParse(v);
      if (d != null) _prefs.setDouble('hero.interval', d);
    }
    heroGeneration++;
    notifyListeners();
  }

  InterfaceStyle interfaceFor(MediaKind kind) {
    final raw = _prefs.getString('interface.${kind.name}');
    // Sur Android TV, par défaut : Direct en Classique (grille), Films et Séries en Cinéma (bannière et rangées).
    final fallback = Device.isTv && kind != MediaKind.live ? InterfaceStyle.cinema : InterfaceStyle.classic;
    final style = InterfaceStyle.values.where((s) => s.name == raw).firstOrNull ?? fallback;
    // L'interface TV n'existe que pour le direct (comme sur Mac).
    return style == InterfaceStyle.tv && kind != MediaKind.live ? InterfaceStyle.classic : style;
  }

  void setInterface(MediaKind kind, InterfaceStyle style) {
    _prefs.setString('interface.${kind.name}', style.name);
    notifyListeners();
  }

  /// Filtres et tri de la vidéothèque, gardés d'un lancement à l'autre.
  String? libraryPref(String key) => _prefs.getString('library.$key');

  void setLibraryPref(String key, String? value) {
    if (value == null) {
      _prefs.remove('library.$key');
    } else {
      _prefs.setString('library.$key', value);
    }
  }

  String? rawSetting(String key) {
    final value = _prefs.get(key);
    return value?.toString();
  }

  void setResume(bool value) {
    resumePlayback = value;
    _prefs.setBool('resumePlayback', value);
    notifyListeners();
  }

  void setHideSupport(bool value) {
    hideSupport = value;
    _prefs.setBool('support.hide', value);
    notifyListeners();
  }

  // MARK: Décodage logiciel (image figée)

  /// Tout lire en décodage logiciel (désactive le décodeur matériel).
  bool get softwareAlways => _prefs.getBool('decode.always') ?? false;

  /// Android TV : rendu vidéo direct (MediaCodec vers la surface, sans recopie dans Flutter). Activé par défaut sur téléviseur. Pris en compte au lancement.
  bool get tvDirectRender => _prefs.getBool('tv.directRender') ?? true;

  void setTvDirectRender(bool value) {
    _prefs.setBool('tv.directRender', value);
    notifyListeners();
  }

  /// Android : sortie audio. « stereo » (défaut, mélange tout en stéréo : le plus sûr en HDMI), « auto » (multicanal si l'écran l'annonce),
  /// « passthrough » (Dolby / DTS envoyés tels quels à un ampli ou une barre de son).
  String get audioOutput => _prefs.getString('audio.output') ?? 'stereo';

  /// Qualité maximale choisie pour les chaînes proposées en plusieurs versions (SD, HD, Full HD, 4K) ; « none » : aucune limite (comportement habituel).
  String get maxQuality => _prefs.getString('quality.max') ?? 'none';

  /// Sous-titres (Android TV) : taille (1 = normale), couleur, position verticale (100 = bas de l'image, plus petit = plus haut).
  double get subScale => _prefs.getDouble('sub.scale') ?? 1.0;
  /// Sous-titres au démarrage d'une lecture : « off » (aucun, défaut sur téléviseur), « ui » (langue de l'interface), « auto » (choix du lecteur).
  String get subStart => _prefs.getString('sub.start') ?? (Device.isTv ? 'off' : 'auto');
  String get subColor => _prefs.getString('sub.color') ?? '#FFFFFF';
  int get subPos => _prefs.getInt('sub.pos') ?? 100;

  /// Basculer seul en logiciel quand l'image se fige.
  bool get softwareAuto => _prefs.getBool('decode.autoFallback') ?? true;

  /// Contenus lus en décodage logiciel (choix automatique ou manuel).
  Set<String> get softwareIds => (_prefs.getStringList('decode.software') ?? const []).toSet();

  void setSoftwareAlways(bool value) {
    _prefs.setBool('decode.always', value);
    notifyListeners();
  }

  void setSoftwareAuto(bool value) {
    _prefs.setBool('decode.autoFallback', value);
    notifyListeners();
  }

  void setSoftwareFor(String id, bool on) {
    final ids = softwareIds;
    on ? ids.add(id) : ids.remove(id);
    final list = ids.toList();
    _prefs.setStringList('decode.software', list.length > 500 ? list.sublist(list.length - 500) : list);
    notifyListeners();
  }

  void clearSoftware() {
    _prefs.remove('decode.software');
    notifyListeners();
  }

  void setForceIPv4(bool value) {
    forceIPv4 = value;
    Net.forceIPv4 = value;
    _prefs.setBool('network.forceIPv4', value);
    notifyListeners();
  }

  void setPhoneBackground(bool value) {
    phoneBackground = value;
    _prefs.setBool('phone.background', value);
    notifyListeners();
  }

  void setPhonePip(bool value) {
    phonePip = value;
    _prefs.setBool('phone.pip', value);
    notifyListeners();
  }

  void setRelay(bool value) {
    relayEnabled = value;
    _prefs.setBool('relay.enabled', value);
    notifyListeners();
  }

  void setAutoRefresh(bool value) {
    autoRefresh = value;
    _prefs.setBool('autoRefresh', value);
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    _prefs.setString('language', value);
    notifyListeners();
  }

  Future<void> setTMDBKey(String value) async {
    tmdbKey = value.trim();
    if (tmdbKey.isEmpty) {
      await _secrets.delete('tmdb.apiKey');
    } else {
      await _secrets.write('tmdb.apiKey', tmdbKey);
    }
    notifyListeners();
  }
}

/// Positions de lecture des films et épisodes (reprise), enregistrées sur disque.
class WatchProgressStore extends ChangeNotifier {
  final Map<String, (double position, double duration)> _entries = {};
  File? _file;
  File? _hiddenFile;

  /// Contenus retirés de « Reprendre la lecture » (la position reste mémorisée) ; ils y reviennent dès qu'on les regarde de nouveau.
  final Set<String> hiddenResume = {};

  Future<void> load() async {
    final dir = await getApplicationSupportDirectory();
    _file = File('${dir.path}${Platform.pathSeparator}watch-progress.json');
    try {
      final map = jsonDecode(await _file!.readAsString()) as Map<String, dynamic>;
      map.forEach((k, v) {
        final list = (v as List).cast<num>();
        _entries[k] = (list[0].toDouble(), list[1].toDouble());
      });
    } catch (_) {}
    _hiddenFile = File('${dir.path}${Platform.pathSeparator}watch-resume-hidden.json');
    try {
      hiddenResume.addAll((jsonDecode(await _hiddenFile!.readAsString()) as List).cast<String>());
    } catch (_) {}
  }

  /// Faut-il afficher ce contenu dans « Reprendre la lecture » ? (entamé, non terminé, non retiré)
  bool inResume(String id) => fraction(id) != null && !hiddenResume.contains(id);

  /// Retire des contenus de « Reprendre la lecture » sans effacer leur position.
  void hideResume(Iterable<String> ids) {
    hiddenResume.addAll(ids);
    notifyListeners();
    _saveHidden();
  }

  void unhideResume(Iterable<String> ids) {
    hiddenResume.removeAll(ids);
    notifyListeners();
    _saveHidden();
  }

  Future<void> _saveHidden() async {
    try {
      await _hiddenFile?.writeAsString(jsonEncode(hiddenResume.toList()));
    } catch (_) {}
  }

  /// Position et durée mémorisées (secondes), quelle que soit la fraction lue.
  (double, double)? fractionRaw(String id) => _entries[id];

  /// Contenu vu jusqu'au bout (ou marqué comme vu).
  bool isWatched(String id) {
    final e = _entries[id];
    return e != null && e.$2 > 0 && e.$1 / e.$2 >= 0.92;
  }

  /// Fraction lue (entre 2 % et 95 %), sinon null.
  double? fraction(String id) {
    final e = _entries[id];
    if (e == null || e.$2 <= 0) return null;
    final f = e.$1 / e.$2;
    return (f > 0.02 && f < 0.95) ? f : null;
  }

  /// Position de reprise (quelques secondes avant), si le contenu est entamé.
  double? resumePoint(String id) {
    if (fraction(id) == null) return null;
    final p = _entries[id]!.$1 - 5;
    return p > 0 ? p : 0;
  }

  void update(String id, double position, double duration) {
    if (duration <= 0) return;
    _entries[id] = (position, duration);
    // Regardé de nouveau : le contenu réapparaît dans « Reprendre la lecture ».
    if (hiddenResume.remove(id)) _saveHidden();
    notifyListeners();
  }

  /// Nombre de contenus dont la position ou l'état « vu » est mémorisé.
  int get count => _entries.length;

  /// Efface toutes les positions de reprise et les marques « vu » (et les retraits de « Reprendre la lecture »).
  void clearAll() {
    _entries.clear();
    hiddenResume.clear();
    notifyListeners();
    flush();
    _saveHidden();
  }

  void clear(String id) {
    _entries.remove(id);
    notifyListeners();
    flush();
  }

  Future<void> flush() async {
    final file = _file;
    if (file == null) return;
    await file.writeAsString(jsonEncode({for (final e in _entries.entries) e.key: [e.value.$1, e.value.$2]}));
  }
}

/// Ordre, masquage, noms personnalisés et mots-clés des catégories (comme CategoryPrefs sur Mac).
class CategoryPrefs {
  List<String> order = [];
  Set<String> hidden = {};
  Map<String, String> renames = {};
  List<String> keywords = [];

  /// Ordre personnalisé des contenus d'une catégorie (nom d'origine → identifiants), mode « Arranger ».
  Map<String, List<String>> itemOrder = {};

  /// Contenus déplacés vers une autre catégorie ou une liste personnelle (identifiant → catégorie).
  Map<String, String> moves = {};

  bool isHidden(String name) {
    if (hidden.contains(name)) return true;
    final lower = name.toLowerCase();
    return keywords.any((k) => k.trim().isNotEmpty && lower.contains(k.trim().toLowerCase()));
  }

  bool isHiddenByKeyword(String name) => !hidden.contains(name) && isHidden(name);

  String displayName(String name) {
    final r = renames[name];
    return (r != null && r.trim().isNotEmpty) ? r : name;
  }

  List<String> apply(List<String> provider) {
    if (order.isEmpty) return provider;
    final available = provider.toSet();
    final result = order.where(available.contains).toList();
    final placed = result.toSet();
    result.addAll(provider.where((n) => !placed.contains(n)));
    return result;
  }

  Map<String, dynamic> toJson() => {
        'order': order,
        'hidden': hidden.toList(),
        'renames': renames,
        'keywords': keywords,
        if (itemOrder.isNotEmpty) 'itemOrder': itemOrder,
        if (moves.isNotEmpty) 'moves': moves,
      };

  static CategoryPrefs fromJson(Map<String, dynamic> j) => CategoryPrefs()
    ..order = List<String>.from(j['order'] as List? ?? const [])
    ..hidden = Set<String>.from(j['hidden'] as List? ?? const [])
    ..renames = Map<String, String>.from(j['renames'] as Map? ?? const {})
    ..keywords = List<String>.from(j['keywords'] as List? ?? const [])
    ..itemOrder = {
      for (final e in (j['itemOrder'] as Map? ?? const {}).entries) e.key as String: List<String>.from(e.value as List),
    }
    ..moves = Map<String, String>.from(j['moves'] as Map? ?? const {});
}
