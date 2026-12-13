import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../core/discovery.dart';
import '../core/guide.dart';
import '../core/library.dart';
import '../core/media_servers.dart';
import '../core/models.dart';
import '../core/smb.dart';
import '../core/gallery.dart';
import '../l10n.dart';
import '../theme.dart';

/// Icône de chaque type de source.
IconData sourceIcon(SourceKind kind) => switch (kind) {
  SourceKind.xtream => Icons.dns_rounded,
  SourceKind.m3uUrl || SourceKind.m3uFile => Icons.playlist_play_rounded,
  SourceKind.folder => Icons.folder_rounded,
  SourceKind.jellyfin || SourceKind.emby => Icons.video_library_rounded,
  SourceKind.plex => Icons.play_circle_outline_rounded,
  SourceKind.gallery => Icons.photo_library_rounded,
};

/// Formulaire d'ajout ou de modification d'une source : IPTV (Xtream, M3U), dossiers (disque, clé USB, NAS) ou
/// serveur multimédia (Jellyfin, Emby, Plex), avec recherche des serveurs de la maison.
class SourceForm extends StatefulWidget {
  const SourceForm({super.key, this.source, required this.onDone});

  /// Source modifiée (null : nouvelle source).
  final Source? source;
  final VoidCallback onDone;

  @override
  State<SourceForm> createState() => _SourceFormState();
}

class _SourceFormState extends State<SourceForm> {
  late SourceKind _kind = widget.source?.kind == SourceKind.m3uFile ? SourceKind.m3uUrl : (widget.source?.kind ?? SourceKind.xtream);
  final _name = TextEditingController();
  final _server = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _address = TextEditingController();
  final _epg = TextEditingController();
  final _token = TextEditingController();
  final _networkPath = TextEditingController();
  final List<String> _folders = [];

  // Galerie du téléphone (Android).
  bool _galleryAll = true;
  final Set<String> _galleryIds = {};
  List<GalleryAlbum> _albums = const [];
  GalleryAccess _galleryAccess = GalleryAccess.denied;
  bool _showPassword = false;
  bool _saving = false;
  String? _error;
  String? _info;

  // Recherche sur le réseau.
  bool _scanning = false;
  List<DiscoveredServer>? _found;

  // Connexion Plex (plex.tv/link).
  PlexPin? _pin;
  Timer? _pinTimer;
  List<(String, List<String>, String)> _plexServers = const [];

  bool get _editing => widget.source != null;

  @override
  void initState() {
    super.initState();
    final s = widget.source;
    if (s != null) _load(s);
  }

  Future<void> _load(Source s) async {
    final library = context.library;
    _name.text = s.name;
    _epg.text = s.epgUrl ?? '';
    _user.text = s.username ?? '';
    switch (s.kind) {
      case SourceKind.xtream:
        _server.text = s.address;
        _pass.text = await library.password(s.id) ?? '';
      case SourceKind.m3uUrl || SourceKind.m3uFile:
        _address.text = s.address;
      case SourceKind.folder:
        _folders.addAll(LibraryStore.folderPaths(s));
        _user.text = s.username ?? '';
        _pass.text = await library.password(s.id) ?? '';
      case SourceKind.gallery:
        _galleryIds.addAll(LibraryStore.galleryIds(s));
        _galleryAll = _galleryIds.isEmpty;
        await _loadGallery();
      case SourceKind.jellyfin || SourceKind.emby:
        _server.text = s.address;
        _pass.text = await library.password(s.id) ?? '';
      case SourceKind.plex:
        _server.text = s.address;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _pinTimer?.cancel();
    for (final c in [_name, _server, _user, _pass, _address, _epg, _token, _networkPath]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _field(String label, {String? hint, Widget? suffix}) =>
      InputDecoration(labelText: label, hintText: hint, isDense: true, border: const OutlineInputBorder(), suffixIcon: suffix);

  /// Menu des guides : fournisseur (automatique), xmltvfr.fr et adresses personnelles déjà utilisées.
  Widget get _guideMenu => PopupMenuButton<String>(
        tooltip: tr('Choisir un guide…'),
        icon: const Icon(Icons.arrow_drop_down_circle_outlined, size: 20),
        color: KPalette.menu,
        onSelected: (url) => setState(() => _epg.text = url),
        itemBuilder: (_) => [
          PopupMenuItem(value: '', child: Text(tr('Guide du fournisseur (automatique)'), style: kText(13))),
          const PopupMenuDivider(),
          for (final p in GuideStore.presets) PopupMenuItem(value: p.url, child: Text(p.label, style: kText(13))),
          if (context.guide.customGuides.isNotEmpty) const PopupMenuDivider(),
          for (final u in context.guide.customGuides) PopupMenuItem(value: u, child: Text(u, style: kText(12), overflow: TextOverflow.ellipsis)),
        ],
      );

  Widget get _eye => IconButton(
    tooltip: _showPassword ? tr('Masquer') : tr('Afficher'),
    icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
    onPressed: () => setState(() => _showPassword = !_showPassword),
  );

  // MARK: Actions

  /// Message d'erreur, avec la réponse exacte du serveur (diagnostic de connexion).
  static String _describe(Object e) => e is MediaServerException && e.detail != null ? '$e\n${e.detail}' : '$e';

  Future<void> _save() async {
    // Chemin saisi sans avoir cliqué sur « + » : ajouté quand même.
    if (_networkPath.text.trim().isNotEmpty) _addNetworkPath();
    setState(() {
      _saving = true;
      _error = null;
    });
    final library = context.library;
    context.guide.remember(_epg.text);
    try {
      final editing = widget.source;
      if (editing != null) {
        await library.updateSource(
          editing,
          name: _name.text,
          address: switch (editing.kind) {
            SourceKind.xtream || SourceKind.jellyfin || SourceKind.emby || SourceKind.plex => _server.text,
            SourceKind.folder => _folders.join('\n'),
            SourceKind.gallery => _galleryAll ? '' : _galleryIds.join('\n'),
            _ => _address.text,
          },
          username: editing.kind == SourceKind.xtream || editing.kind == SourceKind.jellyfin || editing.kind == SourceKind.emby || editing.kind == SourceKind.folder ? _user.text : null,
          password: editing.kind == SourceKind.xtream || editing.kind == SourceKind.jellyfin || editing.kind == SourceKind.emby || editing.kind == SourceKind.folder ? _pass.text : null,
          token: editing.kind == SourceKind.plex && _token.text.trim().isNotEmpty ? _token.text : null,
          epgUrl: _epg.text,
        );
      } else {
        switch (_kind) {
          case SourceKind.xtream:
            await library.addXtream(name: _name.text, server: _server.text, username: _user.text, password: _pass.text, epgUrl: _epg.text);
          case SourceKind.m3uUrl || SourceKind.m3uFile:
            await library.addM3U(name: _name.text, address: _address.text, epgUrl: _epg.text);
          case SourceKind.folder:
            await library.addFolders(name: _name.text, paths: _folders, username: _user.text, password: _pass.text);
          case SourceKind.gallery:
            if (!_galleryAll && _galleryIds.isEmpty) throw MediaServerException(tr('Choisissez au moins un album.'));
            await library.addGallery(name: _name.text, albumIds: _galleryAll ? const [] : _galleryIds.toList());
          case SourceKind.jellyfin || SourceKind.emby:
            await library.addMediaServer(kind: _kind, name: _name.text, address: _server.text, username: _user.text, password: _pass.text);
          case SourceKind.plex:
            await library.addMediaServer(kind: _kind, name: _name.text, address: _server.text, token: _token.text);
        }
      }
      if (library.lastError != null) {
        setState(() => _error = library.lastError);
      } else {
        widget.onDone();
      }
    } catch (e) {
      setState(() => _error = _describe(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickFile() async {
    final file = await openFile(
      acceptedTypeGroups: [
        const XTypeGroup(label: 'M3U', extensions: ['m3u', 'm3u8', 'txt']),
      ],
    );
    if (file != null) setState(() => _address.text = file.path);
  }

  Future<void> _addFolder() async {
    final dir = await getDirectoryPath(confirmButtonText: tr('Choisir'));
    if (dir != null && !_folders.contains(dir)) setState(() => _folders.add(dir));
  }

  void _addNetworkPath() {
    final p = _networkPath.text.trim();
    if (p.isEmpty || _folders.contains(p)) return;
    setState(() {
      _folders.add(p);
      _networkPath.clear();
    });
  }

  Future<void> _discover() async {
    setState(() {
      _scanning = true;
      _found = null;
    });
    final found = await ServerDiscovery.scan();
    if (mounted) {
      setState(() {
        _scanning = false;
        _found = found;
      });
    }
  }

  Future<void> _test() async {
    setState(() {
      _info = tr('Vérification…');
      _error = null;
    });
    try {
      final server = MediaServerClient.normalizeFor(_kind, _server.text);
      final String? name;
      if (_kind == SourceKind.plex) {
        name = _token.text.trim().isEmpty ? null : await PlexClient(server, '', token: _token.text.trim()).identity();
      } else {
        name = await JellyfinClient.publicInfo(server);
      }
      setState(() => _info = name == null ? tr('Le serveur répond.') : '${tr('Serveur trouvé')} : $name');
    } catch (e) {
      setState(() {
        _info = null;
        _error = _describe(e);
      });
    }
  }

  Future<void> _plexSignIn() async {
    setState(() {
      _error = null;
      _info = tr('Ouverture de plex.tv…');
    });
    try {
      final pin = await PlexClient.createPin();
      setState(() {
        _pin = pin;
        _info = tr('Autorisez Kastideo dans la page plex.tv qui vient de s\'ouvrir, puis revenez ici.');
      });
      await launchUrl(Uri.parse(pin.url));
      var tries = 0;
      _pinTimer?.cancel();
      _pinTimer = Timer.periodic(const Duration(seconds: 2), (t) async {
        tries++;
        if (tries > 150 || !mounted) {
          t.cancel();
          return;
        }
        final token = await pin.poll().catchError((_) => null);
        if (token == null) return;
        t.cancel();
        _token.text = token;
        final servers = await PlexClient.accountServers(token).catchError((_) => <(String, List<String>, String)>[]);
        if (!mounted) return;
        setState(() {
          _pin = null;
          _plexServers = servers;
          _info = servers.isEmpty ? tr('Connecté à Plex. Indiquez l\'adresse du serveur.') : tr('Connecté à Plex : choisissez le serveur.');
          if (servers.length == 1 && servers.first.$2.isNotEmpty) _choosePlex(servers.first);
        });
      });
    } catch (e) {
      setState(() {
        _info = null;
        _error = _describe(e);
      });
    }
  }

  void _choosePlex((String, List<String>, String) server) {
    setState(() {
      _server.text = server.$2.first;
      _token.text = server.$3;
      if (_name.text.trim().isEmpty) _name.text = server.$1;
    });
  }

  // MARK: Affichage

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_editing)
          Text('${tr('Modifier la source')} « ${widget.source!.name} »', style: kText(16, weight: FontWeight.w700))
        else ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (kind, label) in [
                (SourceKind.xtream, 'Xtream Codes'),
                (SourceKind.m3uUrl, tr('Playlist M3U')),
                (SourceKind.folder, tr('Dossiers')),
                if (Gallery.isAvailable) (SourceKind.gallery, tr('Galerie')),
                (SourceKind.jellyfin, 'Jellyfin'),
                (SourceKind.emby, 'Emby'),
                (SourceKind.plex, 'Plex'),
              ])
                ChoiceChip(
                  avatar: Icon(sourceIcon(kind), size: 16),
                  label: Text(label),
                  selected: _kind == kind,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _kind = kind;
                      _error = null;
                      _info = null;
                    });
                    if (kind == SourceKind.gallery) _loadGallery();
                  },
                ),
            ],
          ),
          if (_kind.isMediaServer) ...[const SizedBox(height: 10), _discovery()],
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          decoration: _field(tr('Nom'), hint: _kind == SourceKind.folder ? tr('Mon disque') : (_kind == SourceKind.gallery ? tr('Vidéos locales') : tr('Mon abonnement'))),
        ),
        const SizedBox(height: 12),
        ...switch (_kind) {
          SourceKind.xtream => _xtream(),
          SourceKind.m3uUrl || SourceKind.m3uFile => _m3u(),
          SourceKind.folder => _folderForm(),
          SourceKind.gallery => _galleryForm(),
          SourceKind.jellyfin || SourceKind.emby => _jellyfin(),
          SourceKind.plex => _plex(),
        },
        if (_info != null) ...[const SizedBox(height: 10), Text(_info!, style: kText(13, color: KPalette.accent))],
        if (_error != null) ...[const SizedBox(height: 10), Text(_error!, style: kText(13, color: KPalette.orange))],
        const SizedBox(height: 18),
        Row(
          children: [
            if (_saving) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            if (_saving && (_kind.isLocalFiles || _kind.isMediaServer)) ...[
              const SizedBox(width: 8),
              Text(
                _kind.isLocalFiles ? tr('Examen des dossiers…') : tr('Chargement des bibliothèques…'),
                style: kText(12, color: KPalette.secondaryText),
              ),
            ],
            const Spacer(),
            TextButton(onPressed: _saving ? null : widget.onDone, child: Text(tr('Annuler'))),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: KPalette.magenta),
              onPressed: _saving ? null : _save,
              child: Text(_editing ? tr('Enregistrer') : tr('Ajouter')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _discovery() {
    final found = _found;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(tr('Serveurs Jellyfin, Emby ou Plex de la maison'), style: kText(13, weight: FontWeight.w600)),
              ),
              OutlinedButton.icon(
                onPressed: _scanning ? null : _discover,
                icon: _scanning
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.wifi_find_rounded, size: 18),
                label: Text(_scanning ? tr('Recherche…') : tr('Rechercher sur le réseau')),
              ),
            ],
          ),
          if (found != null && found.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                tr('Aucun serveur trouvé. Saisissez son adresse (ex. http://192.168.1.10:8096), ou vérifiez qu\'il est allumé et sur le même réseau.'),
                style: kText(12, color: KPalette.secondaryText),
              ),
            ),
          if (found != null && found.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in found)
                    ActionChip(
                      avatar: Icon(sourceIcon(s.kind), size: 16),
                      label: Text('${s.name} · ${s.kind.label} · ${Uri.tryParse(s.address)?.authority ?? s.address}'),
                      onPressed: () => setState(() {
                        _kind = s.kind;
                        _server.text = s.address;
                        if (_name.text.trim().isEmpty) _name.text = s.name;
                        _error = null;
                        _info = '${s.kind.label} : ${s.address}';
                      }),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _xtream() => [
    TextField(
      controller: _server,
      decoration: _field(tr('Serveur'), hint: 'http://exemple.com:8080'),
    ),
    const SizedBox(height: 12),
    TextField(controller: _user, decoration: _field(tr('Identifiant'))),
    const SizedBox(height: 12),
    TextField(
      controller: _pass,
      obscureText: !_showPassword,
      decoration: _field(tr('Mot de passe'), suffix: _eye),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _epg,
      decoration: _field(tr('Guide TV (XMLTV) — facultatif'), hint: tr('Guide du fournisseur (automatique)'), suffix: _guideMenu),
    ),
  ];

  List<Widget> _m3u() => [
    Row(
      children: [
        Expanded(
          child: TextField(
            controller: _address,
            decoration: _field(tr('Adresse de la playlist ou chemin du fichier'), hint: 'http://…/get.php?username=…&password=…'),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: _pickFile, child: Text(tr('Choisir un fichier…'))),
      ],
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _epg,
      decoration: _field(tr('Guide TV (XMLTV) — facultatif'), hint: tr('Guide du fournisseur (automatique)'), suffix: _guideMenu),
    ),
  ];

  Future<void> _loadGallery() async {
    var access = await Gallery.status();
    if (access == GalleryAccess.denied) access = await Gallery.request();
    final albums = access == GalleryAccess.denied ? const <GalleryAlbum>[] : await Gallery.albums();
    if (!mounted) return;
    setState(() {
      _galleryAccess = access;
      _albums = albums;
    });
  }

  List<Widget> _galleryForm() => [
    if (_galleryAccess == GalleryAccess.denied) ...[
      Text(tr('Kastideo n\'a pas accès à la galerie. Autorisez-le dans les réglages d\'Android (Applications > Kastideo > Autorisations).'),
          style: kText(13, color: KPalette.orange)),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _loadGallery,
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(tr('Autoriser l\'accès aux vidéos')),
      ),
    ] else ...[
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        title: Text(tr('Toutes les vidéos'), style: kText(13, weight: FontWeight.w600)),
        value: _galleryAll,
        onChanged: (v) => setState(() => _galleryAll = v),
      ),
      if (!_galleryAll) ...[
        if (_albums.isEmpty) Text(tr('Aucun album avec des vidéos.'), style: kText(12, color: KPalette.secondaryText)),
        for (final album in _albums)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(album.name, style: kText(13)),
            secondary: Text('${album.count}', style: kText(12, color: KPalette.secondaryText)),
            value: _galleryIds.contains(album.id),
            onChanged: (v) => setState(() => v == true ? _galleryIds.add(album.id) : _galleryIds.remove(album.id)),
          ),
      ],
      if (_galleryAccess == GalleryAccess.limited) ...[
        const SizedBox(height: 6),
        Text(tr('Vous n\'avez autorisé qu\'une sélection de vidéos : seules celles-ci apparaissent.'),
            style: kText(12, color: KPalette.secondaryText)),
        TextButton.icon(
          onPressed: () async {
            await Gallery.request();
            await _loadGallery();
          },
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: Text(tr('Choisir d\'autres vidéos…')),
        ),
      ],
      const SizedBox(height: 4),
      Text(tr('Les films nommés correctement (titre exact) reçoivent une affiche et un résumé TMDB ; les vidéos de la caméra gardent leur miniature.'),
          style: kText(12, color: KPalette.secondaryText)),
    ],
  ];

  List<Widget> _folderForm() => [
    Text(tr('Dossiers à examiner'), style: kText(13, weight: FontWeight.w600)),
    const SizedBox(height: 6),
    if (_folders.isEmpty)
      Text(tr('Aucun dossier pour l\'instant.'), style: kText(12, color: KPalette.secondaryText))
    else
      for (final f in _folders)
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(6)),
          child: Row(
            children: [
              Icon(Icons.folder_outlined, size: 18, color: KPalette.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Text(f, style: kText(13), overflow: TextOverflow.ellipsis),
              ),
              IconButton(tooltip: tr('Retirer'), iconSize: 18, onPressed: () => setState(() => _folders.remove(f)), icon: const Icon(Icons.close_rounded)),
            ],
          ),
        ),
    const SizedBox(height: 8),
    Row(
      children: [
        OutlinedButton.icon(onPressed: _addFolder, icon: const Icon(Icons.create_new_folder_outlined, size: 18), label: Text(tr('Ajouter un dossier…'))),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _networkPath,
            decoration: _field(tr('ou chemin réseau'), hint: r'smb://NAS/Vidéos  —  \\NAS\Vidéos  —  /mnt/nas/videos'),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _addNetworkPath(),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(tooltip: tr('Ajouter'), onPressed: _addNetworkPath, icon: const Icon(Icons.add_rounded)),
      ],
    ),
    if (_folders.any(SmbLocation.isSmb) || _networkPath.text.trim().toLowerCase().startsWith('smb://')) ...[
      const SizedBox(height: 8),
      Text(tr('Identifiants du partage réseau (SMB)'), style: kText(13, weight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextField(controller: _user, decoration: _field(tr('Identifiant'), hint: tr('vide : accès invité')), autocorrect: false),
      const SizedBox(height: 6),
      TextField(controller: _pass, obscureText: true, decoration: _field(tr('Mot de passe'))),
    ],
    const SizedBox(height: 8),
    Text(
      tr(
        'Disque interne, clé ou disque USB, ou partage d\'un NAS déjà connecté à l\'ordinateur (lecteur réseau sous Windows, partage monté sous Linux). '
        'Les films (« Titre (2020).mkv »), les séries (« Série S01E02 ») et les autres vidéos sont reconnus d\'après leur nom ; '
        'avec une clé TMDB, ils reçoivent affiches et fiches. Les sous-titres .srt placés à côté sont chargés à la lecture.',
      ),
      style: kText(12, color: KPalette.secondaryText),
    ),
  ];

  List<Widget> _jellyfin() => [
    Row(
      children: [
        Expanded(
          child: TextField(
            controller: _server,
            decoration: _field(tr('Adresse du serveur'), hint: 'http://192.168.1.10:8096'),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: _test, child: Text(tr('Tester'))),
      ],
    ),
    const SizedBox(height: 12),
    TextField(controller: _user, decoration: _field(tr('Identifiant'))),
    const SizedBox(height: 12),
    TextField(
      controller: _pass,
      obscureText: !_showPassword,
      decoration: _field(tr('Mot de passe (ou clé d\'API)'), suffix: _eye),
    ),
    const SizedBox(height: 8),
    Text(
      tr(
        'Les bibliothèques de films, de séries et de vidéos du serveur apparaissent dans Films et Séries. La lecture est directe (sans conversion) '
        'et la reprise de lecture ainsi que les contenus vus sont partagés avec le serveur et ses autres appareils.',
      ),
      style: kText(12, color: KPalette.secondaryText),
    ),
  ];

  List<Widget> _plex() => [
    Row(
      children: [
        FilledButton.icon(
          onPressed: _pin != null ? null : _plexSignIn,
          icon: const Icon(Icons.login_rounded, size: 18),
          label: Text(_pin != null ? '${tr('En attente de plex.tv')} (${_pin!.code})' : tr('Se connecter avec Plex')),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(tr('ou saisissez le jeton du serveur ci-dessous.'), style: kText(12, color: KPalette.secondaryText)),
        ),
      ],
    ),
    if (_plexServers.isNotEmpty) ...[
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in _plexServers)
            ChoiceChip(
              label: Text('${s.$1} · ${s.$2.isEmpty ? '?' : Uri.tryParse(s.$2.first)?.authority ?? s.$2.first}'),
              selected: s.$2.contains(_server.text),
              onSelected: s.$2.isEmpty ? null : (_) => _choosePlex(s),
            ),
        ],
      ),
    ],
    const SizedBox(height: 12),
    Row(
      children: [
        Expanded(
          child: TextField(
            controller: _server,
            decoration: _field(tr('Adresse du serveur'), hint: 'http://192.168.1.10:32400'),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: _test, child: Text(tr('Tester'))),
      ],
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _token,
      obscureText: !_showPassword,
      decoration: _field(_editing ? tr('Jeton Plex (laisser vide : inchangé)') : tr('Jeton Plex (X-Plex-Token)'), suffix: _eye),
    ),
    const SizedBox(height: 8),
    Text(
      tr(
        '« Se connecter avec Plex » ouvre plex.tv dans le navigateur : autorisez Kastideo, et les serveurs de votre compte sont proposés. '
        'Les bibliothèques de films et de séries apparaissent dans Films et Séries, avec la reprise de lecture partagée.',
      ),
      style: kText(12, color: KPalette.secondaryText),
    ),
  ];
}
