import 'models.dart';

/// Petites infos sous une vignette pour distinguer des titres identiques (recherche, grilles TV) : type, année,
/// qualité et langue déduites du nom ou de la catégorie du fournisseur, catégorie.
/// Même logique que KastideoCore/ItemTags.swift.
class ItemTags {
  ItemTags({required this.kind, this.year, this.quality = const [], this.language = const [], this.category = ''});

  /// « Film », « Série », « Direct »… (clé de traduction française).
  final String kind;
  final int? year;
  final List<String> quality;
  final List<String> language;
  final String category;

  /// Ligne courte : « Film · 2026 · 4K · VOSTFR ».
  String line(String kindLabel) => [kindLabel, if (year != null) '$year', ...quality, ...language].join(' · ');

  static String kindKey(MediaKind k) => switch (k) {
        MediaKind.live => 'Direct',
        MediaKind.movie => 'Film',
        MediaKind.series => 'Série',
        MediaKind.episode => 'Épisode',
      };

  static const _known = {'FR', 'EN', 'UK', 'US', 'DE', 'ES', 'IT', 'PT', 'AR', 'TR', 'NL', 'BE', 'CH', 'CA', 'QC', 'AF', 'MA', 'DZ', 'TN', 'PL', 'RU', 'IN', 'VOST', 'VF', 'MULTI'};

  static ItemTags of(MediaItem item) {
    final words = '${item.name} ${item.group}'.toUpperCase().split(RegExp(r'[^A-Z0-9À-Ý]+')).where((w) => w.isNotEmpty).toSet();
    final quality = <String>[];
    void q(String v) {
      if (!quality.contains(v)) quality.add(v);
    }

    if (words.any(const {'4K', 'UHD', '2160P'}.contains)) {
      q('4K');
    } else if (words.any(const {'FHD', '1080P', '1080'}.contains)) {
      q('FHD');
    } else if (words.any(const {'HD', '720P'}.contains)) {
      q('HD');
    } else if (words.contains('SD')) {
      q('SD');
    }
    if (words.any((w) => w.startsWith('HDR') || w == 'DV' || w == 'DOLBYVISION')) q('HDR');
    if (words.any(const {'HEVC', 'H265', 'X265'}.contains)) q('HEVC');
    if (words.contains('LIGHT')) q('Light');

    final language = <String>[];
    void l(String v) {
      if (!language.contains(v)) language.add(v);
    }

    if (words.contains('MULTI')) l('MULTI');
    if (words.any(const {'VOSTFR', 'VOST', 'SUBFRENCH'}.contains)) l('VOSTFR');
    if (words.any(const {'VF', 'VFF', 'VFQ', 'FRENCH', 'TRUEFRENCH'}.contains)) l('VF');
    if (words.contains('VO')) l('VO');
    if (language.isEmpty) {
      final p = _prefix(item.group) ?? _prefix(item.name);
      if (p != null) l(p);
    }
    return ItemTags(kind: kindKey(item.kind), year: item.year ?? _year(item.name), quality: quality, language: language, category: item.group.trim());
  }

  static String? _prefix(String text) {
    final m = RegExp(r'^[\[|(]?\s*([A-Za-z]{2,3})\s*[\]|):\-]').firstMatch(text.trim());
    final code = m?.group(1)?.toUpperCase();
    return code != null && _known.contains(code) ? code : null;
  }

  static int? _year(String text) {
    final all = RegExp(r'(?<![0-9])(19[3-9][0-9]|20[0-4][0-9])(?![0-9])').allMatches(text).toList();
    return all.isEmpty ? null : int.parse(all.last.group(0)!);
  }
}
