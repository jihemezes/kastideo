import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../core/models.dart';
import '../core/device.dart';
import '../core/youtube.dart';
import '../core/youtube_feed.dart';
import '../l10n.dart';
import '../theme.dart';
import 'cast_ui.dart';
import 'catalog_screen.dart';
import 'help_dialog.dart';
import 'widgets.dart';
import 'settings_dialog.dart';

YouTubePlayerLabels youTubeLabels() => YouTubePlayerLabels(
      previous: tr('Précédente'),
      next: tr('Suivante'),
      chain: tr('Enchaîner'),
      loop: tr('Boucle'),
      mute: tr('Muet'),
      open: tr('Ouvrir sur YouTube'),
      unavailable: tr('Vidéo indisponible, passage à la suivante…'),
    );

/// Section YouTube : navigateur (chaînes suivies, recherche, favoris, historique) puis, au clic sur une vidéo, bascule
/// sur le lecteur officiel (mode confidentialité avancée) ouvert dans sa propre fenêtre.
class YouTubeScreen extends StatelessWidget {
  const YouTubeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SidebarShell(
          title: 'YouTube',
          sidebar: const Sidebar(kind: MediaKind.live, youtube: true),
          child: const YouTubeBrowser(),
        ),
      );
}

enum _Tab { forYou, channels, search, later, favorites, history }

class YouTubeBrowser extends StatefulWidget {
  const YouTubeBrowser({super.key});

  @override
  State<YouTubeBrowser> createState() => _YouTubeBrowserState();
}

class _YouTubeBrowserState extends State<YouTubeBrowser> {
  final _store = YouTubeStore.shared;
  // État conservé quand on revient de la lecture ou d'une autre section.
  static final _field = TextEditingController();
  static _Tab _tab = _Tab.forYou;
  final Set<String> _expanded = {};
  static String _query = '';
  static YouTubeOrder _order = YouTubeOrder.relevance;
  static List<YouTubeVideo> _results = [];
  static String? _next, _previous;
  bool _searching = false;
  bool _working = false;
  String? _message;
  YouTubeVideo? _nowPlaying;

  @override
  void initState() {
    super.initState();
    YouTubePlayerHost.shared.onVideo = (v) {
      _store.record(v);
      if (mounted) setState(() => _nowPlaying = v);
    };
    YouTubePlayerHost.shared.onProgress = _store.didProgress;
    YouTubeFeedStore.shared.refresh();
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// Lit `videos` à partir de `index` : la liste affichée devient la file. La lecture IPTV s'arrête (une seule source sonore).
  Future<void> _play(List<YouTubeVideo> videos, int index) async {
    final playback = context.playback;
    final recording = context.recordings.active?.viaPlayer == true;
    if (playback.current != null && !recording) await playback.stop();
    setState(() => _nowPlaying = videos[index]);
    await YouTubePlayerHost.shared.play(videos, index, _store, youTubeLabels());
  }

  void _submit() {
    final text = _field.text.trim();
    if (text.isEmpty) return;
    setState(() => _message = null);
    final source = parseYouTubeSource(text);
    if (source != null && (text.contains('.') || text.startsWith('@'))) {
      _open(source);
    } else {
      _query = text;
      setState(() => _tab = _Tab.search);
      _search(null);
    }
  }

  /// Ajout d'une chaîne par @nom ou lien youtube.com.
  Future<void> _addChannel() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Ajouter une chaîne')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: tr('@nom ou lien youtube.com'), helperText: tr('Exemple : @arte ou https://www.youtube.com/@arte')),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Annuler'))),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(tr('Suivre'))),
        ],
      ),
    );
    final value = text?.trim() ?? '';
    if (value.isEmpty || !mounted) return;
    final source = parseYouTubeSource(value);
    if (source == null) {
      setState(() => _message = tr('Adresse non reconnue : collez un lien youtube.com ou un @nom.'));
      return;
    }
    _open(source);
  }

  /// Lien collé : une vidéo se lit, une playlist devient la file, une chaîne est suivie.
  Future<void> _open(YouTubeSource source) async {
    setState(() => _working = true);
    try {
      switch (source.kind) {
        case YouTubeSourceKind.video:
          final video = await _store.client.describe(source.id);
          await _play([video], 0);
        case YouTubeSourceKind.playlist:
          final feed = await _store.client.playlistFeed(source.id);
          if (feed.videos.isEmpty) {
            setState(() => _message = tr('Playlist vide ou privée.'));
          } else {
            await _play(feed.videos, 0);
          }
        case YouTubeSourceKind.channel || YouTubeSourceKind.handle:
          final channel = await _store.follow(source);
          _field.clear();
          setState(() {
            _tab = _Tab.channels;
            _message = '${tr('Chaîne suivie :')} ${channel.title}';
          });
          await _store.refreshFeeds(force: true);
      }
    } catch (_) {
      setState(() => _message = tr('Adresse non reconnue ou introuvable (une chaîne privée ou une playlist supprimée ne se lit pas).'));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _search(String? token) async {
    if (_query.isEmpty) return;
    setState(() {
      _searching = true;
      _message = null;
    });
    try {
      final page = await _store.client.search(_query, order: _order, pageToken: token);
      setState(() {
        _results = page.videos;
        _next = page.next;
        _previous = page.previous;
      });
    } on YouTubeNoKey {
      setState(() => _message = tr('Clé API manquante.'));
    } on YouTubeApiError catch (e) {
      setState(() => _message = e.code == 403 ? '${tr('Quota ou clé refusés par Google :')} ${e.message}' : '${tr('Erreur de l\'API YouTube :')} ${e.message}');
    } catch (e) {
      setState(() => _message = '${tr('Recherche impossible :')} $e');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_store, YouTubeFeedStore.shared]),
      builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _header(context),
        Divider(height: 1, color: KPalette.separator),
        if (_nowPlaying != null) _nowPlayingBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => _tab == _Tab.forYou ? YouTubeFeedStore.shared.refresh(force: true) : _store.refreshFeeds(force: true),
            child: ListView(padding: EdgeInsets.all(Device.isPhone ? 14 : 20), children: [
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(children: [
                  const Icon(Icons.warning_amber_rounded, color: KPalette.orange, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_message!, style: kText(13, color: KPalette.orange))),
                ]),
              ),
            switch (_tab) {
              _Tab.forYou => _forYouTab(),
              _Tab.channels => _channelsTab(),
              _Tab.search => _searchTab(),
              _Tab.later => _laterTab(),
              _Tab.favorites => _grid(_store.favorites, tr('Ajoutez des vidéos en favoris avec l\'étoile ou le clic droit.')),
              _Tab.history => _historyTab(),
            },
          ]),
          ),
        ),
      ]),
    );
  }

  Widget _header(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(children: [
          Row(children: [
            const Icon(Icons.smart_display_rounded, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _field,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  hintText: tr('Rechercher sur YouTube ou coller un lien (vidéo, playlist, chaîne, @pseudo)'),
                  suffixIcon: IconButton(
                    tooltip: tr('Coller'),
                    icon: const Icon(Icons.content_paste_rounded, size: 18),
                    onPressed: () async {
                      final data = await Clipboard.getData(Clipboard.kTextPlain);
                      if (data?.text != null) _field.text = data!.text!.trim();
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: KPalette.accent), onPressed: _working ? null : _submit, child: const Text('OK')),
            if (_working || _store.loadingFeeds) const Padding(padding: EdgeInsets.only(left: 10), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))),
          ]),
          const SizedBox(height: 10),
          _tabs(),
        ]),
      );

  Widget _nowPlayingBar() => Container(
        color: KPalette.accent.withValues(alpha: 0.12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          Icon(Icons.play_circle_fill_rounded, color: KPalette.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text('${tr('Lecture dans la fenêtre YouTube :')} ${_nowPlaying!.title}', style: kText(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton.icon(
            onPressed: () => castYouTubeFlow(context, video: _nowPlaying!),
            icon: const Icon(Icons.cast_rounded, size: 18),
            label: Text(tr('Sur un téléviseur')),
          ),
          TextButton(onPressed: () => _play([_nowPlaying!], 0), child: Text(tr('Rouvrir la fenêtre'))),
        ]),
      );


  /// Onglets : pastilles défilantes (6 onglets ne tiennent pas sur un téléphone), 44 points de haut au moins.
  Widget _tabs() {
    String label(_Tab t) => switch (t) {
          _Tab.forYou => tr('Pour vous'),
          _Tab.channels => tr('Mes chaînes'),
          _Tab.search => tr('Recherche'),
          _Tab.later => tr('À regarder'),
          _Tab.favorites => tr('Favoris'),
          _Tab.history => tr('Historique'),
        };
    return SizedBox(
      height: 48,
      child: ListView(scrollDirection: Axis.horizontal, children: [
        for (final t in _Tab.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label(t)),
              selected: _tab == t,
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              selectedColor: KPalette.accent,
              labelStyle: kText(14, weight: FontWeight.w600, color: _tab == t ? Colors.white : null),
              onSelected: (_) => setState(() => _tab = t),
            ),
          ),
      ]),
    );
  }

  // Pour vous

  static const _collapsed = 6;

  Widget _forYouTab() {
    final feed = YouTubeFeedStore.shared;
    final resume = feed.resume;
    final fresh = feed.newVideos;
    final phone = Device.isPhone;
    Widget header(String title, IconData icon, {String? id, int count = 0, String? suffix, Widget? trailing}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Icon(icon, size: 22, color: KPalette.accent),
            const SizedBox(width: 8),
            Flexible(child: Text(title, style: kRounded(phone ? 19 : 18, FontWeight.w800), overflow: TextOverflow.ellipsis)),
            if (suffix != null) Padding(padding: const EdgeInsets.only(left: 8), child: Text(suffix, style: kText(12, color: KPalette.secondaryText))),
            const Spacer(),
            if (id != null && count > _collapsed)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => setState(() => _expanded.contains(id) ? _expanded.remove(id) : _expanded.add(id)),
                child: Text(_expanded.contains(id) ? tr('Moins') : tr('Tout afficher')),
              ),
            ?trailing,
          ]),
        );
    Widget box(List<Widget> children) => Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        );
    Widget bigButton(Widget button) => Padding(padding: const EdgeInsets.only(top: 8), child: SizedBox(width: phone ? double.infinity : null, height: 48, child: button));
    List<YouTubeVideo> shown(List<YouTubeVideo> all, String id) => _expanded.contains(id) ? all : all.take(_collapsed).toList();
    String? error = feed.error == null
        ? null
        : feed.error == 'quota'
            ? tr('Quota du jour atteint ou clé refusée par Google. Ajoutez votre propre clé dans les réglages YouTube.')
            : '${tr('Erreur de l\'API YouTube :')} ${feed.error}';

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        if (error != null) Expanded(child: Text(error, style: kText(13, color: KPalette.orange))) else const Spacer(),
        if (feed.loading) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
        if (!Device.isTouch)
          TextButton.icon(
            onPressed: feed.loading ? null : () => feed.refresh(force: true),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(tr('Actualiser')),
          ),
      ]),
      if (resume.isNotEmpty) ...[
        header(tr('Reprendre'), Icons.play_circle_outline_rounded,
            trailing: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => _confirmClearResume(context),
              child: Text(tr('Tout retirer')),
            )),
        _row(resume, null),
        const SizedBox(height: 22),
      ],
      header(tr('Nouveautés de mes chaînes'), Icons.subscriptions_rounded, id: 'new', count: fresh.length),
      if (_store.channels.isEmpty)
        box([
          Text(tr('Suivez des chaînes pour voir ici leurs dernières vidéos, classées selon ce que vous regardez le plus.'), style: kText(14, color: KPalette.secondaryText)),
          bigButton(FilledButton.icon(onPressed: _addChannel, icon: const Icon(Icons.add_rounded), label: Text(tr('Ajouter une chaîne (@nom ou lien)…')))),
          bigButton(OutlinedButton.icon(onPressed: _importSubscriptions, icon: const Icon(Icons.upload_file_rounded), label: Text(tr('Importer mes abonnements…')))),
        ])
      else if (fresh.isEmpty)
        Text(_store.loadingFeeds ? tr('Chargement…') : tr('Rien de nouveau ces trois dernières semaines.'), style: kText(14, color: KPalette.secondaryText))
      else
        _grid(shown(fresh, 'new'), '', all: fresh, large: true, feedback: true),
      if (feed.canSuggest)
        for (final s in feed.suggestions) ...[
          const SizedBox(height: 22),
          header(tr('Parce que vous avez regardé'), Icons.auto_awesome_rounded),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(s.seed.title, style: kText(13, color: KPalette.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          _row(s.videos, null, feedback: true),
        ]
      else if (_store.history.length >= 3 || _store.favorites.isNotEmpty) ...[
        const SizedBox(height: 22),
        box([
          Text(tr('Suggestions personnalisées'), style: kText(15, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(tr('« Parce que vous avez regardé… » lance des recherches d\'après vos favoris et les vidéos vues jusqu\'au bout. Elles coûtent du quota : ces rangées n\'apparaissent qu\'avec votre propre clé d\'API.'),
              style: kText(14, color: KPalette.secondaryText)),
          bigButton(OutlinedButton.icon(onPressed: () => showSettingsDialog(context), icon: const Icon(Icons.key_rounded), label: Text(tr('Ajouter ma clé d\'API YouTube')))),
        ]),
      ],
      const SizedBox(height: 22),
      header(tr('Tendances'), Icons.local_fire_department_rounded, id: 'trend', count: feed.trending.length, suffix: feed.region),
      if (!feed.hasAnyKey)
        box([
          Text(tr('Les tendances et les rangées par thème demandent une clé API Google gratuite (à saisir une fois dans les réglages YouTube).'), style: kText(14, color: KPalette.secondaryText)),
          bigButton(OutlinedButton.icon(onPressed: () => showSettingsDialog(context), icon: const Icon(Icons.key_rounded), label: Text(tr('Ajouter ma clé d\'API YouTube')))),
        ])
      else if (feed.trending.isNotEmpty)
        _grid(shown(feed.trending, 'trend'), '', all: feed.trending, large: true, feedback: true),
      if (feed.discover case final discover when discover.isNotEmpty) ...[
        const SizedBox(height: 22),
        header(tr('Chaînes à découvrir'), Icons.person_add_alt_1_rounded),
        SizedBox(
          height: (phone ? 200.0 : 190.0) * 9 / 16 + 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: discover.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _discoverCard(discover[i], phone ? 200 : 190),
          ),
        ),
      ],
      for (final theme in feed.themes)
        if (feed.videosOf(theme).isNotEmpty) ...[
          const SizedBox(height: 22),
          header(tr(theme.label), _themeIcon(theme.id),
              trailing: PopupMenuButton<String>(
                tooltip: tr('Options de la rangée'),
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (_) => feed.hide(theme),
                itemBuilder: (_) => [PopupMenuItem(value: 'hide', child: Text(tr('Masquer cette rangée')))],
              )),
          _row(feed.videosOf(theme), theme),
        ],
      if (feed.hidden.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: feed.showAllThemes,
            icon: const Icon(Icons.visibility_rounded),
            label: Text(tr('Réafficher les rangées masquées')),
          ),
        ),
      const SizedBox(height: 18),
      Text(tr('Le fil est calculé sur votre appareil à partir de vos chaînes et de votre historique Kastideo : aucun compte Google, aucun suivi. Lecteur officiel en mode confidentialité avancée : moins de publicités, sans garantie.'),
          style: kText(11, color: KPalette.secondaryText)),
    ]);
  }

  Widget _discoverCard(YouTubeDiscovery d, double width) {
    final feed = YouTubeFeedStore.shared;
    return SizedBox(
      width: width,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          onTap: () => _play([d.sample], 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(d.sample.thumbnail, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: KPalette.ink.withValues(alpha: 0.1))),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(d.channel.title, style: kText(14, weight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(d.sample.title, style: kText(12, color: KPalette.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
        const Spacer(),
        Row(children: [
          Expanded(
            child: SizedBox(
              height: 44,
              child: FilledButton.icon(onPressed: () => feed.follow(d), icon: const Icon(Icons.add_rounded, size: 18), label: Text(tr('Suivre'))),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: tr('Options de la chaîne'),
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (_) => feed.block(d.channel.title),
            itemBuilder: (_) => [PopupMenuItem(value: 'block', child: Text(tr('Ne plus proposer cette chaîne')))],
          ),
        ]),
      ]),
    );
  }

  Future<void> _confirmClearResume(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Vider « Reprendre » ?')),
        content: Text(tr('Les positions de lecture sont oubliées ; les vidéos restent dans l\'historique.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Annuler'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Tout retirer'))),
        ],
      ),
    );
    if (ok == true) _store.forgetAllProgress();
  }

  static IconData _themeIcon(String id) => switch (id) {
        '10' => Icons.music_note_rounded,
        '20' => Icons.sports_esports_rounded,
        '25' => Icons.newspaper_rounded,
        '17' => Icons.sports_soccer_rounded,
        '23' => Icons.sentiment_very_satisfied_rounded,
        '28' => Icons.science_rounded,
        '1' => Icons.movie_rounded,
        _ => Icons.auto_awesome_rounded,
      };

  /// Rangée horizontale (Reprendre, thèmes).
  Widget _row(List<YouTubeVideo> videos, YouTubeTheme? theme, {bool feedback = false}) {
    final width = Device.isPhone ? 250.0 : 230.0;
    return SizedBox(
      height: width * 9 / 16 + 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: videos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => SizedBox(
          width: width,
          child: _VideoCard(
            video: videos[i],
            feedback: feedback || theme != null,
            onTap: () {
              if (theme != null) YouTubeFeedStore.shared.playedFrom(theme);
              _play(videos, i);
            },
          ),
        ),
      ),
    );
  }

  // Mes chaînes

  Widget _channelsTab() {
    if (_store.channels.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(children: [
          Icon(Icons.live_tv_rounded, size: 52, color: KPalette.ink.withValues(alpha: 0.35)),
          const SizedBox(height: 12),
          Text(tr('Aucune chaîne suivie'), style: kRounded(18, FontWeight.w700)),
          const SizedBox(height: 6),
          Text(tr('Collez le lien d\'une chaîne ou son @pseudo dans le champ ci-dessus : ses dernières vidéos s\'afficheront ici, sans clé ni compte.'),
              textAlign: TextAlign.center, style: kText(13, color: KPalette.secondaryText)),
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilledButton.icon(
              onPressed: _addChannel,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(tr('Ajouter une chaîne (@nom ou lien)…')),
            ),
            OutlinedButton.icon(
              onPressed: _importSubscriptions,
              icon: const Icon(Icons.upload_file_rounded, size: 18),
              label: Text(tr('Importer mes abonnements…')),
            ),
            HelpLink(label: tr('Comment obtenir mon fichier ?'), page: 'youtube-import'),
          ]),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        TextButton.icon(
          onPressed: _addChannel,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(tr('Ajouter une chaîne…')),
        ),
        TextButton.icon(
          onPressed: _importSubscriptions,
          icon: const Icon(Icons.upload_file_rounded, size: 18),
          label: Text(tr('Importer mes abonnements…')),
        ),
        HelpLink(label: tr('Comment obtenir mon fichier ?'), page: 'youtube-import'),
        const Spacer(),
        TextButton.icon(
          onPressed: _store.loadingFeeds ? null : () => _store.refreshFeeds(force: true),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(tr('Actualiser')),
        ),
      ]),
      for (final channel in _store.channels) ...[
        Row(children: [
          Expanded(child: Text(channel.title, style: kRounded(17, FontWeight.w700))),
          if (_store.feedErrors[channel.id] != null)
            Flexible(child: Text(_store.feedErrors[channel.id]!, style: kText(11, color: KPalette.orange), maxLines: 1, overflow: TextOverflow.ellipsis)),
          TextButton(onPressed: () => _store.unfollow(channel), child: Text(tr('Ne plus suivre'))),
        ]),
        const SizedBox(height: 6),
        SizedBox(
          height: 190,
          child: Builder(builder: (context) {
            final videos = _store.feeds[channel.id] ?? const <YouTubeVideo>[];
            if (videos.isEmpty) return Text(_store.loadingFeeds ? tr('Chargement…') : tr('Aucune vidéo récente.'), style: kText(13, color: KPalette.secondaryText));
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: videos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, i) => SizedBox(width: 230, child: _VideoCard(video: videos[i], onTap: () => _play(videos, i))),
            );
          }),
        ),
        const SizedBox(height: 22),
      ],
    ]);
  }

  // Recherche

  Widget _searchTab() {
    if (!_store.hasKey) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('La recherche nécessite votre propre clé API Google (gratuite).'), style: kText(15, weight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(tr('Ouvrez Réglages > Général > YouTube : la marche à suivre y est expliquée en quelques étapes. Sans clé, vous pouvez suivre des chaînes et coller des liens de vidéos ou de playlists.'),
              style: kText(13, color: KPalette.secondaryText)),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => showSettingsDialog(context), child: Text(tr('Ouvrir les Réglages'))),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        if (_query.isNotEmpty) Expanded(child: Text('${tr('Résultats pour')} « $_query »', style: kRounded(16, FontWeight.w700))) else const Spacer(),
        SegmentedButton<YouTubeOrder>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: YouTubeOrder.relevance, label: Text(tr('Pertinence'))),
            ButtonSegment(value: YouTubeOrder.date, label: Text(tr('Date'))),
            ButtonSegment(value: YouTubeOrder.viewCount, label: Text(tr('Vues'))),
          ],
          selected: {_order},
          onSelectionChanged: (s) {
            setState(() => _order = s.first);
            if (_query.isNotEmpty) _search(null);
          },
        ),
      ]),
      const SizedBox(height: 14),
      if (_searching) const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
      _grid(_results, _query.isEmpty ? tr('Tapez votre recherche dans le champ ci-dessus.') : tr('Aucun résultat.')),
      if (_previous != null || _next != null)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            OutlinedButton(onPressed: _previous == null ? null : () => _search(_previous), child: Text(tr('Précédent'))),
            const SizedBox(width: 10),
            OutlinedButton(onPressed: _next == null ? null : () => _search(_next), child: Text(tr('Suivant'))),
          ]),
        ),
    ]);
  }

  Widget _laterTab() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('Mettez des vidéos de côté avec le clic droit. Une vidéo entamée reprend là où vous l\'avez laissée ; elle quitte cette liste quand vous l\'avez vue jusqu\'au bout.'),
            style: kText(12, color: KPalette.secondaryText)),
        const SizedBox(height: 10),
        _grid(_store.watchLater, tr('Aucune vidéo mise de côté.')),
      ]);

  /// Import des abonnements d'un export Google Takeout (abonnements.csv).
  Future<void> _importSubscriptions() async {
    final file = await openFile(acceptedTypeGroups: [
      XTypeGroup(label: 'Takeout', extensions: const ['csv', 'json', 'txt']),
    ]);
    if (file == null) return;
    final added = _store.importSubscriptions(await file.readAsString());
    setState(() => _message = added > 0 ? '${tr('Chaînes importées :')} $added' : tr('Aucune nouvelle chaîne trouvée dans ce fichier.'));
    _store.refreshFeeds(force: true);
  }

  Widget _historyTab() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (_store.history.isNotEmpty)
          Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _store.clearHistory, child: Text(tr('Effacer l\'historique')))),
        _grid(_store.history, tr('Les vidéos que vous regardez apparaîtront ici.')),
      ]);

  /// Grille ; sur téléphone, une vidéo par ligne en pleine largeur (comme l'appli YouTube). `all` : file de lecture
  /// si elle dépasse ce qui est affiché.
  Widget _grid(List<YouTubeVideo> videos, String empty, {List<YouTubeVideo>? all, bool large = false, bool feedback = false}) {
    if (videos.isEmpty) {
      return _searching ? const SizedBox.shrink() : Padding(padding: const EdgeInsets.symmetric(vertical: 50), child: Center(child: Text(empty, style: kText(13, color: KPalette.secondaryText))));
    }
    return LayoutBuilder(builder: (context, c) {
      final columns = (c.maxWidth / (large ? 300 : 250)).floor().clamp(1, 6);
      final width = (c.maxWidth - (columns - 1) * 16) / columns;
      return Wrap(spacing: 16, runSpacing: 18, children: [
        for (var i = 0; i < videos.length; i++) SizedBox(width: width, child: _VideoCard(video: videos[i], large: large && columns == 1, feedback: feedback, onTap: () => _play(all ?? videos, i))),
      ]);
    });
  }
}

/// Vignette d'une vidéo : clic = lecture (la liste affichée devient la file), clic droit = favori, copie du lien.
class _VideoCard extends StatelessWidget {
  const _VideoCard({required this.video, required this.onTap, this.large = false, this.feedback = false});
  final YouTubeVideo video;
  final bool large;

  /// Gestes du fil « Pour vous » (Pas intéressé, Ne plus proposer cette chaîne).
  final bool feedback;
  final VoidCallback onTap;

  String? _date() {
    final d = video.date;
    if (d == null) return null;
    final days = DateTime.now().difference(d).inDays;
    if (days < 1) return tr('aujourd\'hui');
    if (days < 30) return L10n.ago(days, 'd');
    if (days < 365) return L10n.ago(days ~/ 30, 'mo');
    return L10n.ago(days ~/ 365, 'y');
  }

  @override
  Widget build(BuildContext context) {
    final store = YouTubeStore.shared;
    final date = _date();
    return MenuTap(
      onMenu: (d) => _menu(context, d.globalPosition),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(fit: StackFit.expand, children: [
                Image.network(video.thumbnail, fit: BoxFit.cover, errorBuilder: (_, _, _) => Container(color: KPalette.ink.withValues(alpha: 0.08))),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (store.isLater(video)) const Icon(Icons.schedule_rounded, color: Colors.white, size: 18),
                    if (store.isFavorite(video)) const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                  ]),
                ),
                if (store.fractionOf(video) > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(value: store.fractionOf(video), minHeight: 3, color: Colors.red, backgroundColor: Colors.black54),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 6),
          Text(video.title, style: kText(large ? 16 : 13, weight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
          Text([video.channel, ?date].where((s) => s.isNotEmpty).join(' · '),
              style: kText(large ? 13 : 11, color: KPalette.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }

  void _menu(BuildContext context, Offset position) {
    final store = YouTubeStore.shared;
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(position.dx, position.dy, position.dx, position.dy),
      items: [
        PopupMenuItem(value: 'later', child: Text(store.isLater(video) ? tr('Retirer de « À regarder »') : tr('À regarder plus tard'))),
        PopupMenuItem(value: 'fav', child: Text(store.isFavorite(video) ? tr('Retirer des favoris') : tr('Ajouter aux favoris'))),
        PopupMenuItem(value: 'cast', child: Text(tr('Lire sur un téléviseur…'))),
        PopupMenuItem(value: 'open', child: Text(tr('Ouvrir sur YouTube'))),
        PopupMenuItem(value: 'copy', child: Text(tr('Copier le lien'))),
        if (store.progress.containsKey(video.id)) PopupMenuItem(value: 'forget', child: Text(tr('Retirer de « Reprendre »'))),
        if (feedback) ...[
          const PopupMenuDivider(),
          PopupMenuItem(value: 'nope', child: Text(tr('Pas intéressé'))),
          if (video.channel.isNotEmpty) PopupMenuItem(value: 'block', child: Text(tr('Ne plus proposer cette chaîne'))),
        ],
      ],
    ).then((v) {
      switch (v) {
        case 'later':
          store.toggleLater(video);
        case 'fav':
          store.toggleFavorite(video);
        case 'cast':
          if (context.mounted) castYouTubeFlow(context, video: video);
        case 'open':
          launchUrl(video.watchUrl);
        case 'copy':
          Clipboard.setData(ClipboardData(text: video.watchUrl.toString()));
        case 'forget':
          store.forgetProgress(video);
        case 'nope':
          YouTubeFeedStore.shared.markNotInterested(video);
        case 'block':
          YouTubeFeedStore.shared.block(video.channel);
      }
    });
  }
}
