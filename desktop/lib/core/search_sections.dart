import '../l10n.dart';
import 'library.dart';
import 'models.dart';
import 'text.dart';

/// Résultats de la recherche globale rangés par type (Films, Séries, Direct, Mes vidéos) : même classement sur
/// Android TV, téléphone et ordinateur.
class SearchSection {
  SearchSection(this.key, this.title, this.items, this.total);

  /// movie, series, live ou library.
  final String key;
  final String title;

  /// Premiers résultats affichés (au plus `limit`).
  final List<MediaItem> items;

  /// Nombre total de résultats (pour « Voir tout »).
  final int total;

  /// Tous les résultats de cette rangée (recalculés pour « Voir tout »).
  List<MediaItem> all(LibraryStore library, String text) => searchAll(library, text, key);
}

/// [kinds] restreint la recherche (écran Films, Séries…) ; [libraryOnly] : seulement Mes vidéos.
List<SearchSection> searchSections(LibraryStore library, String text, {int limit = 30, Set<MediaKind>? kinds, bool libraryOnly = false}) {
  final key = text.searchKey;
  if (key.isEmpty) return const [];
  final out = <SearchSection>[];
  void add(String k, String title, Iterable<MediaItem> source) {
    final found = <MediaItem>[];
    var total = 0;
    for (final item in source) {
      if (!item.searchKey.contains(key)) continue;
      total++;
      if (found.length < limit) found.add(item);
    }
    if (total > 0) out.add(SearchSection(k, title, found, total));
  }

  if (!libraryOnly) {
    for (final (k, kind, title) in [('movie', MediaKind.movie, tr('Films')), ('series', MediaKind.series, tr('Séries')), ('live', MediaKind.live, tr('Direct'))]) {
      if (kinds == null || kinds.contains(kind)) add(k, title, library.items(kind));
    }
  }
  if (libraryOnly || kinds == null) add('library', tr('Mes vidéos'), library.libraryItems());
  return out;
}

List<MediaItem> searchAll(LibraryStore library, String text, String section) {
  final key = text.searchKey;
  final source = switch (section) {
    'movie' => library.items(MediaKind.movie),
    'series' => library.items(MediaKind.series),
    'live' => library.items(MediaKind.live),
    _ => library.libraryItems(),
  };
  return [for (final i in source) if (i.searchKey.contains(key)) i];
}
