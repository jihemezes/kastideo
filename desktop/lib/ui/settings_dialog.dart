import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../core/world_tv.dart';
import '../core/multiview.dart';
import '../core/device.dart';
import '../core/cast_media.dart';
import '../core/countries.dart';
import '../core/details.dart';
import '../core/gallery.dart';
import '../core/guide.dart';
import '../core/log.dart';
import '../core/models.dart';
import '../core/settings.dart';
import '../core/system_integration.dart';
import '../core/text.dart';
import '../core/updater.dart';
import '../core/youtube.dart';
import '../core/youtube_feed.dart';
import '../l10n.dart';
import '../theme.dart';
import 'widgets.dart';
import '../version.dart';
import '../core/library.dart';
import 'adult_pin.dart';
import 'help_dialog.dart';
import 'histories.dart';
import 'log_dialog.dart';
import 'source_diag.dart';
import 'source_form.dart';
import 'legal_notice.dart';
import 'support_button.dart';
import 'update_view.dart';

enum SettingsTab { general, appearance, sources, categories, recordings, backup, about }

/// Fenêtre Réglages (Ctrl+,) : Général, Apparence, Sources, Catégories, Sauvegarde.
Future<void> showSettingsDialog(BuildContext context,
        {SettingsTab tab = SettingsTab.general, MediaKind categoryKind = MediaKind.live, bool startAdding = false}) =>
    showKDialog(
      context: context,
      builder: (_) => _SettingsDialog(initial: tab, categoryKind: categoryKind, startAdding: startAdding),
    );

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog({required this.initial, required this.categoryKind, required this.startAdding});
  final SettingsTab initial;
  final MediaKind categoryKind;
  final bool startAdding;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late SettingsTab _tab = widget.initial;

  static const _tabs = [
    (SettingsTab.general, Icons.tune_rounded, 'Général'),
    (SettingsTab.appearance, Icons.palette_outlined, 'Apparence'),
    (SettingsTab.sources, Icons.settings_input_antenna_rounded, 'Sources'),
    (SettingsTab.categories, Icons.folder_outlined, 'Catégories'),
    (SettingsTab.recordings, Icons.radio_button_checked_rounded, 'Enregistrements'),
    (SettingsTab.backup, Icons.import_export_rounded, 'Sauvegarde'),
    (SettingsTab.about, Icons.info_outline_rounded, 'À propos'),
  ];

  @override
  Widget build(BuildContext context) {
    final narrow = _narrow(context);
    return Dialog(
      backgroundColor: KPalette.panel,
      insetPadding: narrow ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(narrow ? 0 : 14)),
      child: ConstrainedBox(
        constraints: narrow ? BoxConstraints.tight(MediaQuery.sizeOf(context)) : const BoxConstraints(maxWidth: 820, maxHeight: 660),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(children: [
              Text(tr('Réglages'), style: kRounded(24, FontWeight.w800)),
              const Spacer(),
              TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Fermer'))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
              for (final (tab, icon, label) in _tabs)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    avatar: Icon(icon, size: 16),
                    label: Text(tr(label)),
                    selected: _tab == tab,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _tab = tab),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: KPalette.separator),
          Expanded(
            child: switch (_tab) {
              SettingsTab.general => const _GeneralTab(),
              SettingsTab.appearance => const _AppearanceTab(),
              SettingsTab.sources => _SourcesTab(startAdding: widget.startAdding),
              SettingsTab.categories => CategoryManager(initialKind: widget.categoryKind),
              SettingsTab.recordings => const _RecordingsTab(),
              SettingsTab.backup => const _BackupTab(),
              SettingsTab.about => const _AboutTab(),
            },
          ),
        ])),
      ),
    );
  }
}

/// Écran étroit (téléphone) : les réglages passent en pleine page et chaque ligne « libellé + contrôle » s'empile.
Widget _flexIf(BuildContext context, Widget child) => _narrow(context) ? child : Expanded(child: child);

bool _narrow(BuildContext context) => MediaQuery.sizeOf(context).width < 600;

/// Ligne de réglage : libellé à gauche et contrôle à droite ; sur écran étroit, le contrôle passe sous le libellé
/// (et se réduit si besoin) au lieu d'écraser le texte en colonne.
Widget _settingRow(BuildContext context, String label, Widget control, {double labelWidth = 120, double fontSize = 14, double vertical = 6, bool expand = false}) {
  if (!_narrow(context)) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: vertical),
      child: Row(children: [SizedBox(width: labelWidth, child: Text(label, style: kText(fontSize))), expand ? Expanded(child: control) : control]),
    );
  }
  return Padding(
    padding: EdgeInsets.symmetric(vertical: vertical + 2),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: kText(fontSize)),
      const SizedBox(height: 6),
      expand ? SizedBox(width: double.infinity, child: control) : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: control),
    ]),
  );
}

Widget _section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: kText(17, weight: FontWeight.w800, color: KPalette.accent)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ]),
    );

Widget _caption(String text) =>
    Padding(padding: const EdgeInsets.only(top: 4), child: Text(text, style: kText(12, color: KPalette.ink54)));

class _GeneralTab extends StatefulWidget {
  const _GeneralTab();

  @override
  State<_GeneralTab> createState() => _GeneralTabState();
}

class _GeneralTabState extends State<_GeneralTab> {
  late final TextEditingController _tmdb = TextEditingController(text: context.settings.tmdbKey);
  String? _tmdbStatus;
  bool _showKey = false;

  @override
  void dispose() {
    _tmdb.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    final settings = context.settings;
    final info = context.info;
    await settings.setTMDBKey(_tmdb.text);
    info.clear();
    if (!settings.usesTMDB) {
      setState(() => _tmdbStatus = tr('Clé retirée : les fiches utilisent seulement les informations du fournisseur.'));
      return;
    }
    setState(() => _tmdbStatus = tr('Vérification…'));
    final ok = await TMDBClient(settings.tmdbKey, L10n.tmdb).check();
    if (mounted) setState(() => _tmdbStatus = ok ? tr('Clé valide : les fiches sont complétées par TMDB.') : tr('Clé refusée par TMDB.'));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        _section(tr('Langue'), [
          DropdownButton<String>(
            value: settings.language,
            items: [
              DropdownMenuItem(value: 'system', child: Text(tr('Langue du système'))),
              for (final c in L10n.codes) DropdownMenuItem(value: c, child: Text(L10n.names[c]!)),
            ],
            onChanged: (v) => settings.setLanguage(v ?? 'system'),
          ),
          _caption(tr('Le changement s\'applique au prochain lancement de Kastideo.')),
        ]),
          const _StartPageSection(),
          const _ReplaySection(),
        _section(tr('Lecture'), [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Enchaîner automatiquement l\'épisode suivant d\'une série'), style: kText(14)),
            value: settings.autoNextEpisode,
            onChanged: (v) => settings.setBool('player.autoNext', v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Reprendre les films et épisodes là où vous vous êtes arrêté'), style: kText(14)),
            value: settings.resumePlayback,
            onChanged: settings.setResume,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Relais de flux pour le direct (une seule connexion au fournisseur)'), style: kText(14)),
            value: settings.relayEnabled,
            onChanged: settings.setRelay,
          ),
          if (Device.isTouch) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('Continuer la lecture en arrière-plan'), style: kText(14)),
              subtitle: Text(tr('La chaîne ou le film continue (son seul) quand l\'écran s\'éteint ou que vous changez d\'application, avec une notification pour mettre en pause ou arrêter.'), style: kText(12, color: KPalette.ink60)),
              value: settings.phoneBackground,
              onChanged: settings.setPhoneBackground,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('Image dans l\'image'), style: kText(14)),
              subtitle: Text(tr('Quand vous quittez l\'application pendant une lecture, la vidéo reste visible dans une petite fenêtre flottante.'), style: kText(12, color: KPalette.ink60)),
              value: settings.phonePip,
              onChanged: settings.setPhonePip,
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Forcer IPv4 pour joindre les fournisseurs'), style: kText(14)),
            subtitle: Text(tr('À activer si des chaînes ou la liste échouent avec une erreur 520 (ou « serveur inaccessible ») alors que le même fournisseur fonctionne ailleurs, sur iPhone par exemple. Certains serveurs répondent mal en IPv6. Kastideo se connecte alors uniquement en IPv4, sans toucher aux réglages réseau. S\'applique aux prochaines connexions : relancez la chaîne ou actualisez la liste.'), style: kText(12, color: KPalette.ink60)),
            value: settings.forceIPv4,
            onChanged: settings.setForceIPv4,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Décodage logiciel automatique quand l\'image se fige'), style: kText(14)),
            value: settings.softwareAuto,
            onChanged: settings.setSoftwareAuto,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Toujours décoder en logiciel (plus lourd pour l\'ordinateur)'), style: kText(14)),
            value: settings.softwareAlways,
            onChanged: settings.setSoftwareAlways,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              tr('Si une chaîne affiche une image puis reste figée (décodeur matériel défaillant), Kastideo la rouvre en décodage logiciel et s\'en souvient. Vous pouvez aussi l\'activer à la main : clic droit sur la chaîne > « Décodage logiciel (image figée) ».'),
              style: kText(12, color: Colors.white54),
            ),
          ),
          if (settings.softwareIds.isNotEmpty)
            Row(children: [
              OutlinedButton(
                onPressed: settings.clearSoftware,
                child: Text('${tr('Oublier les chaînes en décodage logiciel')} (${settings.softwareIds.length})'),
              ),
            ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Actualiser les sources au démarrage (si plus de 6 h)'), style: kText(14)),
            value: settings.autoRefresh,
            onChanged: settings.setAutoRefresh,
          ),
          const SizedBox(height: 12),
          const _ConnectionsRow(),
        ]),
        _section(tr('Notifications'), [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Notifications du système (alertes, fin d\'enregistrement, téléchargement terminé)'), style: kText(14)),
            value: settings.systemNotifications,
            onChanged: (v) => settings.setBool('notifications.system', v),
          ),
          _caption(tr('Affichées par Windows ou Linux même quand Kastideo est réduit ou derrière une autre fenêtre. Les messages restent aussi affichés dans Kastideo.')),
        ]),
        const _GuideSection(),
        _section(tr('Contenus adultes'), [
          ListenableBuilder(
            listenable: context.library,
            builder: (context, _) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(tr('Afficher les contenus adultes'), style: kText(14)),
              value: context.library.showAdult,
              onChanged: (v) => setAdultVisible(context, v),
            ),
          ),
          ListenableBuilder(
            listenable: context.library,
            builder: (context, _) => Row(children: [
              OutlinedButton.icon(
                onPressed: () => editAdultPin(context),
                icon: const Icon(Icons.lock_outline, size: 18),
                label: Text(context.library.hasAdultPin ? tr('Code PIN activé : modifier ou supprimer') : tr('Protéger par un code PIN')),
              ),
            ]),
          ),
          _caption(tr('Chaînes et contenus dont le nom contient « |XX| » ou rangés dans une catégorie adulte : masqués partout (listes, recherche, thèmes) tant que l\'option est désactivée. Un code PIN à 4 chiffres, facultatif, protège ce réglage.')),
        ]),
        _section(tr('Fiches des films et séries (TMDB)'), [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _tmdb,
                obscureText: !_showKey,
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  labelText: tr('Clé API TMDB (v3) ou jeton de lecture (v4)'),
                  suffixIcon: IconButton(
                    tooltip: _showKey ? tr('Masquer') : tr('Afficher'),
                    icon: Icon(_showKey ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                    onPressed: () => setState(() => _showKey = !_showKey),
                  ),
                ),
                onSubmitted: (_) => _saveKey(),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(style: FilledButton.styleFrom(backgroundColor: KPalette.accent), onPressed: _saveKey, child: Text(tr('Enregistrer'))),
          ]),
          if (_tmdbStatus != null) _caption(_tmdbStatus!),
          _caption(tr('Facultatif et gratuit : affiches, résumés, distribution et bandes-annonces plus complets. Créez un compte sur themoviedb.org, puis Paramètres > API.')),
          TextButton(
            onPressed: () => launchUrl(Uri.parse('https://www.themoviedb.org/settings/api')),
            child: Text(tr('Obtenir une clé TMDB')),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Chercher aussi les vidéos personnelles (titre exact)'), style: kText(14)),
            subtitle: _caption(tr('Pour les fichiers sans année ni qualité dans leur nom (« Sintel.mp4 ») : l\'affiche n\'est ajoutée que si le titre existe tel quel sur TMDB.')),
            value: settings.tmdbPersonal,
            onChanged: (v) => settings.setBool('tmdb.personal', v),
          ),
          const _FicheEditsList(),
        ]),
        const _CastSection(),
        const _YouTubeSection(),
        const _HistoriesSection(),
        if (!Device.isAndroid) const _StartupSection(),
        const _UpdatesSection(),
      ]),
    );
  }
}

/// Mises à jour intégrées (pré-versions Windows / Linux publiées sur GitHub) et version installée.
class _UpdatesSection extends StatelessWidget {
  const _UpdatesSection();

  @override
  Widget build(BuildContext context) {
    final updates = context.updates;
    return ListenableBuilder(
      listenable: updates,
      builder: (context, _) {
        final String status;
        switch (updates.state) {
          case UpdateState.checking:
            status = tr('Recherche en cours…');
          case UpdateState.upToDate:
            status = updates.isDevBuild ? tr('Version de développement : pas de mise à jour.') : tr('Kastideo est à jour.');
          case UpdateState.available:
            status = '${tr('Nouvelle version disponible')} : ${updates.latest!.version}';
          case UpdateState.downloading:
            status = '${tr('Téléchargement')} ${((updates.progress ?? 0) * 100).round()} %';
          case UpdateState.installing:
            status = tr('Installation…');
          case UpdateState.failed:
            status = '${tr('Recherche impossible')} : ${updates.error ?? ''}';
          case UpdateState.idle:
            status = tr('Pas encore vérifié pendant cette séance.');
        }
        final kind = switch (UpdateService.installKind) {
          InstallKind.windowsSetup => tr('installée avec l\'installateur'),
          InstallKind.windowsPortable => tr('version portable'),
          InstallKind.appImage => 'AppImage',
          InstallKind.deb => tr('paquet .deb'),
          InstallKind.androidApk => 'APK',
          InstallKind.other => tr('construction locale'),
        };
        return _section(tr('Mises à jour'), [
          Text('Kastideo $kVersion · ${Platform.operatingSystem} · $kind', style: kText(13, color: KPalette.ink70)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(status, style: kText(13))),
            if (updates.state == UpdateState.available)
              FilledButton(onPressed: () => showUpdateDialog(context), child: Text(tr('Voir la mise à jour')))
            else
              OutlinedButton(
                onPressed: updates.state == UpdateState.checking ? null : () => updates.check(manual: true),
                child: Text(tr('Rechercher maintenant')),
              ),
          ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Rechercher les mises à jour automatiquement (au lancement, puis toutes les 12 h)'), style: kText(14)),
            value: updates.autoCheck,
            onChanged: updates.setAutoCheck,
          ),
          Row(children: [
            TextButton(onPressed: () => showWhatsNew(context), child: Text(tr('Nouveautés des dernières versions'))),
            TextButton(onPressed: () => launchUrl(Uri.parse(UpdateService.releasesPage)), child: Text(tr('Page des versions sur GitHub'))),
          ]),
          _caption(Device.isAndroid
              ? tr('Les versions Android sont publiées en pré-version. Une nouvelle version est proposée en dehors du visionnage ; '
                  'Kastideo la télécharge puis ouvre l\'installateur d\'Android.')
              : tr('Les aperçus Windows et Linux sont publiés en pré-version. Une nouvelle version est proposée en dehors du visionnage ; '
                  'Kastideo la télécharge, se ferme, s\'installe puis se relance.')),
        ]);
      },
    );
  }
}

/// Lancement à l'ouverture de session et ouverture des fichiers .m3u.
class _StartupSection extends StatefulWidget {
  const _StartupSection();

  @override
  State<_StartupSection> createState() => _StartupSectionState();
}

class _StartupSectionState extends State<_StartupSection> {
  bool? _autostart;
  bool _minimized = true;
  bool? _m3u;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final a = await SystemIntegration.autostartEnabled();
    final m = a ? await SystemIntegration.autostartMinimized() : true;
    final f = await SystemIntegration.m3uAssociated();
    if (mounted) {
      setState(() {
        _autostart = a;
        _minimized = m;
        _m3u = f;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lancement à l'ouverture de session et association .m3u : Windows et Linux seulement.
    if (Platform.isMacOS) return const SizedBox.shrink();
    return _section(tr('Démarrage et fichiers'), [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('Lancer Kastideo à l\'ouverture de session'), style: kText(14)),
        value: _autostart ?? false,
        onChanged: _autostart == null
            ? null
            : (v) async {
                setState(() => _autostart = v);
                await SystemIntegration.setAutostart(v, minimized: _minimized);
                await _load();
              },
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('Démarrer réduit dans la barre des tâches'), style: kText(14)),
        value: _minimized,
        onChanged: _autostart != true
            ? null
            : (v) async {
                await SystemIntegration.setAutostart(true, minimized: v);
                await _load();
              },
      ),
      _caption(tr('Utile pour les enregistrements programmés et les alertes : ils n\'ont lieu que si Kastideo est ouvert.')),
      const SizedBox(height: 6),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('Ouvrir les fichiers .m3u et .m3u8 avec Kastideo'), style: kText(14)),
        value: _m3u ?? false,
        onChanged: _m3u == null
            ? null
            : (v) async {
                setState(() => _m3u = v);
                final error = await SystemIntegration.setM3uAssociation(v);
                setState(() => _message = error);
                await _load();
              },
      ),
      _caption(_message ??
          tr('Facultatif. Un double-clic sur une playlist propose de l\'ajouter comme source. Si Windows continue d\'ouvrir un autre programme, '
              'choisissez Kastideo avec clic droit > Ouvrir avec > Choisir une autre application.')),
    ]);
  }
}

/// Nombre de connexions simultanées de l'abonnement (MultiVue), avec détection sur les sources Xtream.
class _ConnectionsRow extends StatefulWidget {
  const _ConnectionsRow();

  @override
  State<_ConnectionsRow> createState() => _ConnectionsRowState();
}

class _ConnectionsRowState extends State<_ConnectionsRow> {
  String? _status;
  bool _busy = false;

  Future<void> _detect() async {
    setState(() {
      _busy = true;
      _status = tr('Interrogation du fournisseur…');
    });
    final library = context.library;
    final settings = context.settings;
    var found = 0;
    String? error;
    for (final source in library.sources.where((s) => s.enabled && s.kind == SourceKind.xtream)) {
      try {
        final client = await library.xtreamClient(source.id);
        final n = await client?.account();
        if (n != null) {
          settings.setMultiviewLimit(source, n.clamp(1, 4));
          found++;
        }
      } catch (e) {
        error = '$e';
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _status = found > 0
          ? '${tr('Connexions simultanées détectées pour')} $found ${tr('abonnement(s).')}'
          : error ?? tr('Le fournisseur n\'indique pas ce nombre (ou aucune source Xtream) : choisissez-le à la main.');
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: context.settings, builder: (context, _) => _content(context));

  Widget _content(BuildContext context) {
    final settings = context.settings;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(tr('Connexions simultanées de chaque abonnement'), style: kText(14, weight: FontWeight.w600))),
        OutlinedButton(onPressed: _busy ? null : _detect, child: Text(tr('Détecter'))),
      ]),
      for (final source in context.library.selectableSources)
        Row(children: [
          Expanded(child: Text(MultiViewController.accountLabel(source), style: kText(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
          DropdownButton<int>(
            value: settings.multiviewLimit(source),
            items: [for (final n in const [1, 2, 3, 4]) DropdownMenuItem(value: n, child: Text('$n', style: kText(13)))],
            onChanged: (v) => settings.setMultiviewLimit(source, v ?? 1),
          ),
        ]),
      _caption(_status ??
          tr('Indiquez pour chaque abonnement le nombre de connexions qu\'il autorise (1 pour la plupart, 4 pour une liste publique). '
              'Dans la MultiVue, choisissez ensuite le nombre d\'écrans, la disposition et la source de chaque écran.')),
    ]);
  }
}

String _accentLabel(AccentChoice c) => switch (c) {
      AccentChoice.system => tr('Par défaut'),
      AccentChoice.blue => tr('Bleu'),
      AccentChoice.purple => tr('Violet'),
      AccentChoice.pink => tr('Rose'),
      AccentChoice.red => tr('Rouge'),
      AccentChoice.orange => tr('Orange'),
      AccentChoice.green => tr('Vert'),
      AccentChoice.teal => tr('Turquoise'),
    };

/// Pays et langues privilégiés dans les rangées Cinéma et le bandeau (repérés dans les noms des catégories).
class _CountriesSection extends StatelessWidget {
  const _CountriesSection();

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final detected = library.detectedCountries();
        final selected = library.countries;
        return _section(tr('Pays et langues (interface Cinéma)'), [
          if (detected.isEmpty)
            Text(tr('Aucun pays repéré dans les noms des catégories de vos sources.'), style: kText(13, color: KPalette.secondaryText))
          else
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilterChip(
                label: Text(tr('Tous')),
                selected: selected.isEmpty,
                showCheckmark: false,
                onSelected: (_) => library.setCountries({}),
              ),
              for (final (code, count) in detected.take(24))
                FilterChip(
                  label: Text('${Countries.name(code)} · $count'),
                  selected: selected.contains(code),
                  onSelected: (on) {
                    final next = {...selected};
                    on ? next.add(code) : next.remove(code);
                    library.setCountries(next);
                  },
                ),
            ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Garder les catégories sans pays indiqué (ex. « Action », « Nouveautés »)'), style: kText(14)),
            value: library.countryNeutral,
            onChanged: selected.isEmpty ? null : (v) => library.setCountries(selected, neutral: v),
          ),
          _caption(tr('Les derniers ajouts, les tendances, le bandeau « à la une » et les rangées par catégorie de l\'interface Cinéma ne montrent '
              'que les pays choisis. Le pays est repéré dans le nom des catégories (« FR| », « |PT| », « FRANCE », « VOSTFR »…). '
              'Les listes et la recherche restent complètes.')),
        ]);
      },
    );
  }
}

class _AppearanceTab extends StatelessWidget {
  const _AppearanceTab();

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    Widget row(MediaKind kind, String label, {bool cinemaAvailable = true}) {
      final current = settings.interfaceFor(kind);
      return _settingRow(
        context,
        label,
        SegmentedButton<InterfaceStyle>(
            segments: [
              ButtonSegment(value: InterfaceStyle.classic, label: Text(tr('Classique')), icon: const Icon(Icons.view_list_rounded)),
              ButtonSegment(
                  value: InterfaceStyle.cinema, label: Text(tr('Cinéma')), icon: const Icon(Icons.view_module_rounded), enabled: cinemaAvailable),
              ButtonSegment(value: InterfaceStyle.tv, label: Text(tr('TV')), icon: const Icon(Icons.tv_rounded), enabled: kind == MediaKind.live),
            ],
            selected: {current},
            onSelectionChanged: (v) => settings.setInterface(kind, v.first),
          ),
      );
    }

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        _section(tr('Thème'), [
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: SegmentedButton<AppearanceMode>(
            segments: [
              ButtonSegment(value: AppearanceMode.dark, label: Text(tr('Sombre')), icon: const Icon(Icons.dark_mode_rounded)),
              ButtonSegment(value: AppearanceMode.light, label: Text(tr('Clair')), icon: const Icon(Icons.light_mode_rounded)),
              ButtonSegment(value: AppearanceMode.system, label: Text(tr('Comme le système')), icon: const Icon(Icons.brightness_auto_rounded)),
            ],
            selected: {settings.appearance},
            onSelectionChanged: (v) => settings.setString('appearance', v.first.name),
          )),
          _caption(tr('Le lecteur, l\'interface TV, la MultiVue, l\'accueil, les fiches et le bandeau « à la une » restent sombres, comme sur Mac.')),
          const SizedBox(height: 14),
          Text(tr('Couleur d\'accent'), style: kText(13, weight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final choice in AccentChoice.values)
              Tooltip(
                message: _accentLabel(choice),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => settings.setString('accent', choice.name),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: KPalette.light ? choice.light : choice.dark,
                      border: Border.all(color: settings.accent == choice ? KPalette.ink : Colors.transparent, width: 2.5),
                    ),
                    child: choice == AccentChoice.system ? const Icon(Icons.auto_awesome_rounded, size: 14, color: Colors.white) : null,
                  ),
                ),
              ),
          ]),
          _caption('${tr('Choix actuel')} : ${_accentLabel(settings.accent)}. ${tr('« Par défaut » reprend le bleu de Kastideo.')}'),
        ]),
        _section(tr('Taille des éléments'), [
          _settingRow(
            context,
            tr('Densité des listes (Classique)'),
            labelWidth: 240,
            SegmentedButton<ListDensity>(
              segments: [
                ButtonSegment(value: ListDensity.compact, label: Text(tr('Compacte'))),
                ButtonSegment(value: ListDensity.standard, label: Text(tr('Standard'))),
                ButtonSegment(value: ListDensity.spacious, label: Text(tr('Aérée'))),
              ],
              selected: {settings.listDensity},
              onSelectionChanged: (v) => settings.setString('listDensity', v.first.name),
            ),
          ),
          const SizedBox(height: 10),
          _settingRow(
            context,
            tr('Taille des vignettes (Cinéma)'),
            labelWidth: 240,
            SegmentedButton<CardSize>(
              segments: [
                ButtonSegment(value: CardSize.small, label: Text(tr('Petites'))),
                ButtonSegment(value: CardSize.medium, label: Text(tr('Moyennes'))),
                ButtonSegment(value: CardSize.large, label: Text(tr('Grandes'))),
              ],
              selected: {settings.cardSize},
              onSelectionChanged: (v) => settings.setString('cardSize', v.first.name),
            ),
          ),
        ]),
        const _CountriesSection(),
        _section(tr('Interface par type de contenu'), [
          row(MediaKind.live, tr('Direct')),
          row(MediaKind.movie, tr('Films')),
          row(MediaKind.series, tr('Séries')),
          _caption(tr('Classique : trois colonnes (catégories, liste, lecteur ou fiche). Cinéma : bandeau « à la une », affiches ou vignettes et rangées '
              '(ce qui passe par thème, ce soir, catégories). TV (direct seulement) : chaîne en plein cadre, zapping par numéro ou ↑ / ↓, panneau des chaînes (←) et bandeau d\'information.')),
        ]),
        const _HeroSection(),
      ]),
    );
  }
}

class _SourcesTab extends StatefulWidget {
  const _SourcesTab({required this.startAdding});
  final bool startAdding;

  @override
  State<_SourcesTab> createState() => _SourcesTabState();
}

class _SourcesTabState extends State<_SourcesTab> {
  late bool _adding = widget.startAdding;
  String? _galleryNote;

  /// Source en cours de modification (null : ajout d'une source).
  Source? _editing;

  void _close() => setState(() {
        _adding = false;
        _editing = null;
      });

  /// Chaînes du monde (base libre iptv-org) : source à activer ; ajoute la tuile « Chaînes du monde » à l'accueil.
  Widget _worldSource(BuildContext context) {
    final world = WorldTv.shared;
    final date = world.generated;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.public_rounded),
          title: Text(tr('Chaînes du monde (iptv-org)'), style: kText(14, weight: FontWeight.w600)),
          subtitle: Text(
              tr('Chaînes gratuites du monde entier, classées par pays, catégorie et langue, tirées de la base libre iptv-org. Ajoute la tuile « Chaînes du monde » à l\'accueil.'),
              style: kText(12, color: KPalette.ink60)),
          value: world.enabled,
          onChanged: world.setEnabled,
        ),
        if (world.enabled) ...[
          SwitchListTile(
            contentPadding: const EdgeInsets.only(left: 40),
            title: Text(tr('Afficher aussi les chaînes hors ligne'), style: kText(13)),
            value: world.showOffline,
            onChanged: world.setShowOffline,
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.only(left: 40),
            title: Text(tr('Tester les chaînes affichées depuis cet appareil'), style: kText(13)),
            subtitle: Text(tr('En plus du test fait chaque nuit : certaines chaînes ne sont visibles que depuis leur pays.'), style: kText(11, color: KPalette.ink60)),
            value: world.checkOnDevice,
            onChanged: world.setCheckOnDevice,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.flag_rounded),
              title: Text(tr('Mes pays'), style: kText(13)),
              subtitle: Text(world.myCountries.isEmpty ? tr('Tous les pays') : '${world.myCountries.length} ${tr('pays')}', style: kText(11, color: KPalette.ink60)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showDialog<void>(context: context, builder: (_) => const _MyCountriesDialog()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 40, top: 4),
            child: Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              OutlinedButton.icon(
                onPressed: world.loading ? null : () => world.refresh(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(tr('Actualiser la liste')),
              ),
              Text(
                world.loading
                    ? tr('Chargement…')
                    : world.isLoaded
                        ? '${world.channels.length} ${tr('chaînes')} · ${world.countries.length} ${tr('pays')}${date == null ? '' : ' · ${tr('liste du')} ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}'}'
                        : (world.error ?? ''),
                style: kText(12, color: KPalette.ink60),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    return ListenableBuilder(
      listenable: Listenable.merge([library, WorldTv.shared]),
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        if (!_adding) ...[
          _worldSource(context),
          if (library.sources.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                  tr('Ajoutez un abonnement IPTV (Xtream Codes ou playlist M3U), des dossiers de vidéos (disque, clé USB, NAS) ou un serveur Jellyfin, Emby ou Plex pour commencer.'),
                  style: kText(13, color: KPalette.secondaryText)),
            ),
          for (final source in library.sources) _sourceRow(source),
          if (_galleryNote != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_galleryNote!, style: kText(12, color: KPalette.orange))),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: KPalette.magenta),
              onPressed: () => setState(() {
                _editing = null;
                _adding = true;
              }),
              icon: const Icon(Icons.add_rounded),
              label: Text(tr('Ajouter une source')),
            ),
            if (Gallery.isAvailable && !library.sources.any((s) => s.kind == SourceKind.gallery)) ...[
              OutlinedButton.icon(
                onPressed: () async {
                  final access = await Gallery.request();
                  if (access == GalleryAccess.denied) {
                    setState(() => _galleryNote = tr('Kastideo n\'a pas accès à la galerie. Autorisez-le dans les réglages d\'Android (Applications > Kastideo > Autorisations).'));
                    return;
                  }
                  setState(() => _galleryNote = null);
                  await library.addGallery(name: '', albumIds: const []);
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(tr('Ajouter les vidéos de la galerie')),
              ),
            ],
            if (library.sources.isNotEmpty)
              OutlinedButton.icon(
                onPressed: library.isBusy ? null : library.refreshAll,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr('Tout actualiser')),
              ),
          ]),
          if (library.lastError != null) _caption(library.lastError!),
        ] else
          SourceForm(key: ValueKey(_editing?.id ?? 'new'), source: _editing, onDone: _close),
      ]),
    );
  }

  Widget _sourceRow(Source source) {
    final library = context.library;
    final raw = library.rawCounts(source);
    int count(MediaKind k) => switch (k) {
          MediaKind.live => raw.live,
          MediaKind.movie => source.kind.isIptv ? raw.movies : library.items(k).where((i) => i.sourceId == source.id).length,
          _ => source.kind.isIptv ? raw.series : library.items(k).where((i) => i.sourceId == source.id).length,
        };
    final counts = source.kind.isIptv
        ? '${count(MediaKind.live)} ${tr('chaînes')} · ${count(MediaKind.movie)} ${tr('films')} · ${count(MediaKind.series)} ${tr('séries')}'
        : '${count(MediaKind.movie)} ${tr('films et vidéos')} · ${count(MediaKind.series)} ${tr('séries')}';
    final where = source.kind == SourceKind.folder
        ? LibraryStore.folderPaths(source).join(' · ')
        : source.kind == SourceKind.gallery
            ? tr('Galerie du téléphone')
            : source.kind.isMediaServer
            ? (Uri.tryParse(source.address)?.authority ?? source.address)
            : null;
    final off = !source.enabled;
    final info = <Widget>[
        // Interrupteur : une source désactivée garde ses réglages mais disparaît des listes, favoris et récents.
        Switch(value: source.enabled, onChanged: (v) => library.setSourceEnabled(source, v)),
        const SizedBox(width: 6),
        Icon(sourceIcon(source.kind), color: off ? KPalette.ink38 : KPalette.orange),
        const SizedBox(width: 12),
        Expanded(
          child: Opacity(
            opacity: off ? 0.5 : 1,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text(source.name, style: kText(14, weight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              if (off) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                  child: Text(tr('Désactivée'), style: kText(11, weight: FontWeight.w600, color: KPalette.secondaryText)),
                ),
              ],
            ]),
            Text('${tr(source.kind.label)} · $counts', style: kText(12, color: KPalette.secondaryText)),
            if (where != null && where.isNotEmpty)
              Text(where, style: kText(11, color: KPalette.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis),
            if (source.kind.isIptv) _SourceGuideLine(source: source),
          ]),
          ),
        ),
    ];
    final actions = <Widget>[
        if (library.isBusy) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        if (source.kind.isIptv)
          IconButton(
            tooltip: tr('Diagnostic de la source'),
            onPressed: () => showSourceDiagnostic(context, source),
            icon: const Icon(Icons.fact_check_outlined),
          ),
        IconButton(
          tooltip: tr('Modifier'),
          onPressed: () => setState(() {
            _editing = source;
            _adding = true;
          }),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: tr('Actualiser'),
          onPressed: library.isBusy || off ? null : () => library.refresh(source),
          icon: const Icon(Icons.refresh_rounded),
        ),
        IconButton(
          tooltip: tr('Supprimer'),
          onPressed: () async {
            final ok = await showKDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: Text(tr('Supprimer cette source ?')),
                content: Text(source.name),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Annuler'))),
                  FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Supprimer'))),
                ],
              ),
            );
            if (ok == true) library.removeSource(source);
          },
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
      child: _narrow(context)
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: info),
              Align(alignment: Alignment.centerRight, child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: actions)),
            ])
          : Row(children: [...info, ...actions]),
    );
  }
}

/// Gestionnaire de catégories (comme sur Mac) : ordre par glisser-déposer, masquage, renommage, mots-clés.
class CategoryManager extends StatefulWidget {
  const CategoryManager({super.key, required this.initialKind});
  final MediaKind initialKind;

  @override
  State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  late MediaKind _kind = widget.initialKind == MediaKind.episode ? MediaKind.series : widget.initialKind;
  final _keyword = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  Future<void> _rename(String name) async {
    final library = context.library;
    final controller = TextEditingController(text: library.prefs(_kind).renames[name] ?? '');
    final result = await showKDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('Renommer la catégorie')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: name, helperText: tr('Laisser vide pour revenir au nom du fournisseur')),
          onSubmitted: (v) => Navigator.pop(c, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('Annuler'))),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(tr('Enregistrer'))),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    library.updateCategories(_kind, (p) {
      if (result.trim().isEmpty) {
        p.renames.remove(name);
      } else {
        p.renames[name] = result.trim();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) {
        final prefs = library.prefs(_kind);
        final allNames = library.allCategories(_kind);
        final query = _filter.trim().searchKey;
        // Recherche : seules les catégories correspondantes sont listées (et cochées / décochées ensemble).
        final names = query.isEmpty
            ? allNames
            : allNames.where((n) => n.searchKey.contains(query) || prefs.displayName(n).searchKey.contains(query)).toList();
        final editable = names.where((n) => !prefs.isHiddenByKeyword(n)).toList();
        final shown = editable.where((n) => !prefs.isHidden(n)).length;
        final bool? allState = editable.isEmpty || shown == editable.length ? (editable.isEmpty ? false : true) : (shown == 0 ? false : null);
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 4, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, alignment: WrapAlignment.spaceBetween, children: [
              SegmentedButton<MediaKind>(
                segments: [
                  ButtonSegment(value: MediaKind.live, label: Text(tr('Direct'))),
                  ButtonSegment(value: MediaKind.movie, label: Text(tr('Films'))),
                  ButtonSegment(value: MediaKind.series, label: Text(tr('Séries'))),
                ],
                selected: {_kind},
                onSelectionChanged: (v) => setState(() => _kind = v.first),
              ),
              TextButton(
                onPressed: () => library.updateCategories(_kind, (p) => p.order = [...names]..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))),
                child: Text(tr('Trier de A à Z')),
              ),
              TextButton(
                onPressed: () => library.updateCategories(_kind, (p) {
                  p.order = [];
                  p.hidden = {};
                  p.renames = {};
                  p.keywords = [];
                  p.itemOrder = {};
                  p.moves = {};
                }),
                child: Text(tr('Rétablir')),
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _keyword,
                  decoration: InputDecoration(
                    isDense: true,
                    border: const OutlineInputBorder(),
                    labelText: tr('Masquer les catégories contenant… (ex. PAKISTAN, ARABIC)'),
                  ),
                  onSubmitted: (_) => _addKeyword(),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: _addKeyword, child: Text(tr('Ajouter'))),
            ]),
            if (prefs.keywords.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final k in prefs.keywords)
                  InputChip(label: Text(k), onDeleted: () => library.updateCategories(_kind, (p) => p.keywords.remove(k))),
              ]),
            ],
            const SizedBox(height: 10),
            Text(tr('Glissez pour changer l\'ordre ; décochez pour masquer partout ; double-clic pour renommer.'),
                style: kText(12, color: KPalette.ink54)),
            const SizedBox(height: 6),
            Flex(direction: _narrow(context) ? Axis.vertical : Axis.horizontal, crossAxisAlignment: _narrow(context) ? CrossAxisAlignment.stretch : CrossAxisAlignment.center, children: [
              _flexIf(context, Row(children: [
              if (!_narrow(context)) const SizedBox(width: 34),
              Checkbox(
                tristate: true,
                value: allState,
                onChanged: editable.isEmpty
                    ? null
                    : (_) {
                        // Tout coché → tout décocher ; sinon tout cocher.
                        final showAll = allState != true;
                        library.updateCategories(_kind, (p) => showAll ? p.hidden.removeAll(editable) : p.hidden.addAll(editable));
                      },
              ),
              Expanded(
                child: Text(
                  query.isEmpty
                      ? '${tr('Tout sélectionner / désélectionner')} ($shown / ${editable.length})'
                      : '${tr('Sélectionner / désélectionner les catégories trouvées')} ($shown / ${editable.length})',
                  style: kText(13, weight: FontWeight.w600),
                ),
              ),
              ])),
              SizedBox(
                width: _narrow(context) ? null : 240,
                height: 34,
                child: TextField(
                  onChanged: (v) => setState(() => _filter = v),
                  style: kText(13),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded, size: 16),
                    hintText: tr('Rechercher une catégorie'),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 4),
            Expanded(
              child: names.isEmpty
                  ? Center(child: Text(tr('Aucune catégorie'), style: kText(13, color: KPalette.ink54)))
                  : ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      itemCount: names.length,
                      onReorderItem: (from, to) {
                        if (query.isNotEmpty) return; // l'ordre se change sur la liste complète
                        final list = [...names];
                        final moved = list.removeAt(from);
                        list.insert(to, moved);
                        library.updateCategories(_kind, (p) => p.order = list);
                      },
                      itemBuilder: (context, i) {
                        final name = names[i];
                        final byKeyword = prefs.isHiddenByKeyword(name);
                        final visible = !prefs.isHidden(name);
                        return Container(
                          key: ValueKey(name),
                          margin: const EdgeInsets.only(bottom: 2),
                          decoration: BoxDecoration(color: KPalette.ink.withValues(alpha: 0.04), borderRadius: BorderRadius.circular(6)),
                          child: Row(children: [
                            if (query.isEmpty)
                              ReorderableDragStartListener(
                                index: i,
                                child: SizedBox(width: _narrow(context) ? 40 : 52, height: 44, child: Icon(Icons.drag_indicator_rounded, size: 26, color: KPalette.ink38)),
                              )
                            else
                              SizedBox(width: _narrow(context) ? 40 : 52),
                            Checkbox(
                              value: visible,
                              onChanged: byKeyword
                                  ? null
                                  : (v) => library.updateCategories(_kind, (p) => v == true ? p.hidden.remove(name) : p.hidden.add(name)),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onDoubleTap: () => _rename(name),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(prefs.displayName(name), style: kText(13, color: visible ? KPalette.ink : KPalette.ink38)),
                                  if (prefs.renames.containsKey(name)) Text(name, style: kText(11, color: KPalette.ink38)),
                                  if (byKeyword) Text(tr('Masquée par un mot-clé'), style: kText(11, color: KPalette.orange)),
                                ]),
                              ),
                            ),
                            Text('${library.itemsInCategory(_kind, name).length}', style: kText(12, color: KPalette.ink38)),
                            IconButton(
                              tooltip: tr('Renommer'),
                              onPressed: () => _rename(name),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                            ),
                            SizedBox(width: _narrow(context) ? 4 : 24),
                          ]),
                        );
                      },
                    ),
            ),
          ]),
        );
      },
    );
  }

  void _addKeyword() {
    final word = _keyword.text.trim();
    if (word.isEmpty) return;
    context.library.updateCategories(_kind, (p) {
      if (!p.keywords.contains(word)) p.keywords.add(word);
    });
    _keyword.clear();
  }
}

class _BackupTab extends StatefulWidget {
  const _BackupTab();

  @override
  State<_BackupTab> createState() => _BackupTabState();
}

class _BackupTabState extends State<_BackupTab> {
  bool _includePasswords = true;
  String? _message;
  bool _busy = false;
  final _tvAddress = TextEditingController();
  final _tvCode = TextEditingController();
  String? _tvMessage;
  bool _sending = false;

  @override
  void dispose() {
    _tvAddress.dispose();
    _tvCode.dispose();
    super.dispose();
  }

  /// Envoie sources (mots de passe compris) et réglages à l'écran « Ajouter une source avec mon téléphone »
  /// d'une Android TV, sur le même Wi-Fi ; la télévision fusionne sans rien effacer.
  Future<void> _sendToTv() async {
    var text = _tvAddress.text.trim();
    if (text.isEmpty) return;
    if (!text.startsWith('http')) text = 'http://$text';
    final base = Uri.tryParse(text);
    if (base == null || base.host.isEmpty) {
      setState(() => _tvMessage = tr('Adresse invalide : recopiez celle affichée par la télévision.'));
      return;
    }
    setState(() {
      _sending = true;
      _tvMessage = tr('Envoi en cours…');
    });
    try {
      final config = await context.library.makeExport(includePasswords: true, settings: context.settings, app: 'android');
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      try {
        final request = await client.postUrl(base.replace(path: '/config'));
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode({'code': _tvCode.text.trim(), 'config': config}));
        final response = await request.close().timeout(const Duration(seconds: 60));
        final body = jsonDecode(await response.transform(utf8.decoder).join()) as Map<String, dynamic>;
        final ok = body['ok'] == true;
        setState(() => _tvMessage = ok ? '✓ ${tr('Reçue par la télévision')} : ${body['message']}' : '${body['message']}');
      } finally {
        client.close(force: true);
      }
    } on SocketException catch (_) {
      setState(() => _tvMessage = tr('Télévision injoignable : vérifiez que son écran « Ajouter une source avec mon téléphone » est ouvert, que les deux appareils sont sur le même Wi-Fi et la même bande (2,4 ou 5 GHz), sans données mobiles ni VPN.'));
    } catch (e) {
      setState(() => _tvMessage = '${tr('Envoi impossible')} : $e');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _export() async {
    final location = await getSaveLocation(
      suggestedName: 'Kastideo-configuration.json',
      acceptedTypeGroups: [const XTypeGroup(label: 'JSON', extensions: ['json'])],
    );
    if (location == null || !mounted) return;
    final data = await context.library
        .makeExport(includePasswords: _includePasswords, settings: context.settings, app: Platform.isWindows ? 'windows' : (Platform.isMacOS ? 'macos' : 'linux'));
    await File(location.path).writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    setState(() => _message = '${tr('Configuration exportée')} : ${(data['sources'] as List).length} ${tr('source(s)')}, '
        '${(data['favorites'] as List).length} ${tr('favori(s)')}.');
  }

  Future<void> _import() async {
    final file = await openFile(acceptedTypeGroups: [const XTypeGroup(label: 'JSON', extensions: ['json'])]);
    if (file == null || !mounted) return;
    setState(() {
      _busy = true;
      _message = tr('Importation en cours…');
    });
    try {
      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (!mounted) return;
      final result = await context.library.importConfig(data, context.settings);
      if (mounted) await context.info.reloadEdits();
      setState(() => _message = result);
    } catch (e) {
      setState(() => _message = '${tr('Fichier illisible')} : $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
        _section(tr('Sauvegarde et transfert'), [
          Text(
            tr('Le fichier de configuration permet de retrouver vos sources, favoris, récents, catégories et réglages '
                'sur un autre ordinateur : Mac, Windows ou Linux. Il est compatible avec Kastideo pour Mac (Réglages > Général > Sauvegarde et transfert).'),
            style: kText(13, color: KPalette.ink70),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _includePasswords,
            onChanged: (v) => setState(() => _includePasswords = v ?? true),
            title: Text(tr('Inclure les mots de passe dans le fichier'), style: kText(14)),
          ),
          _caption(tr('S\'il contient les mots de passe, gardez-le en lieu sûr. Les playlists M3U enregistrées comme fichiers locaux ne sont pas exportées.')),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: [
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: KPalette.accent),
              onPressed: _busy ? null : _export,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(tr('Exporter la configuration…')),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _import,
              icon: const Icon(Icons.download_rounded),
              label: Text(tr('Importer une configuration…')),
            ),
          ]),
          if (_message != null) ...[const SizedBox(height: 10), Text(_message!, style: kText(13, color: KPalette.ink70))],
        ]),
        if (!Device.isTv)
          _section(tr('Envoyer ma configuration à une TV'), [
            Text(
              tr('Sur la télévision Android : Réglages > Ajouter une source avec mon téléphone. Recopiez ici l\'adresse et le code affichés. '
                  'Les sources (mots de passe compris) et les réglages sont ajoutés à ceux de la télévision, sans rien effacer ; ses favoris, catégories et sa présentation ne changent pas.'),
              style: kText(13, color: KPalette.ink70),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tvAddress,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: InputDecoration(labelText: tr('Adresse de la télévision'), hintText: 'http://192.168.1.20:34929/'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _tvCode,
              keyboardType: TextInputType.number,
              maxLength: 4,
              decoration: InputDecoration(labelText: tr('Code affiché par la télévision'), counterText: ''),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: KPalette.accent),
                onPressed: _sending ? null : _sendToTv,
                icon: const Icon(Icons.cast_rounded),
                label: Text(tr('Envoyer à la télévision')),
              ),
            ),
            if (_tvMessage != null) ...[const SizedBox(height: 10), Text(_tvMessage!, style: kText(13, color: KPalette.ink70))],
          ]),
      ]);
}

/// Guide TV d'une source (nombre de programmes ou erreur).
class _SourceGuideLine extends StatelessWidget {
  const _SourceGuideLine({required this.source});
  final Source source;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: context.guide,
        builder: (context, _) {
          final s = context.guide.status[source.id];
          final String text;
          if (s?.loading ?? false) {
            text = tr('Guide TV : chargement…');
          } else if (s?.error != null) {
            text = '${tr('Guide TV')} : ${s!.error}';
          } else if ((s?.programmes ?? 0) > 0) {
            text = '${tr('Guide TV')} : ${s!.programmes} ${tr('programmes')}';
          } else {
            text = tr('Guide TV : pas encore chargé');
          }
          return Text(text,
              style: kText(12, color: s?.error != null ? KPalette.orange : KPalette.ink38), maxLines: 2, overflow: TextOverflow.ellipsis);
        },
      );
}

/// Réglages : guide TV (fournisseurs et guide de secours).
class _GuideSection extends StatefulWidget {
  const _GuideSection();

  @override
  State<_GuideSection> createState() => _GuideSectionState();
}

class _GuideSectionState extends State<_GuideSection> {
  late final TextEditingController _url = TextEditingController(text: context.guide.fallbackUrlText);

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  /// État du guide d'une source : programmes reçus, erreur éventuelle, bouton Recharger.
  Widget _sourceGuideRow(GuideStore guide, Source source) {
    final st = guide.status[source.id];
    final count = st?.programmes ?? 0;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(source.name, style: kText(13, weight: FontWeight.w600)),
            if (st?.error != null) Text(st!.error!, style: kText(12, color: KPalette.orange)),
            Text(count > 0 ? '$count ${tr('programmes (guide du fournisseur)')}' : tr('Aucun programme du fournisseur'),
                style: kText(12, color: KPalette.ink54)),
          ]),
        ),
        if (st?.loading ?? false) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        TextButton(
          onPressed: (st?.loading ?? false) ? null : () => guide.refreshSource(source, force: true, manual: true),
          child: Text(tr('Recharger')),
        ),
      ]),
    );
  }

  String _ago(DateTime date) {
    final d = DateTime.now().difference(date);
    if (d.inMinutes < 1) return tr('à l\'instant');
    final (n, unit) = d.inHours < 1 ? (d.inMinutes, 'min') : d.inDays < 1 ? (d.inHours, 'h') : (d.inDays, 'd');
    return L10n.ago(n, unit);
  }

  @override
  Widget build(BuildContext context) {
    final guide = context.guide;
    return ListenableBuilder(
      listenable: guide,
      builder: (context, _) {
        final f = guide.fallbackStatus;
        final String status;
        if (f.error != null) {
          status = f.error!;
        } else if (f.updated != null) {
          status = '${f.channelCount} ${tr('chaînes')}, ${f.matchedChannels} ${tr('reliées à vos chaînes')} · ${tr('mis à jour')} ${_ago(f.updated!)}';
        } else {
          status = f.loading ? tr('Chargement…') : tr('Pas encore chargé.');
        }
        return _section(tr('Guide TV'), [
          Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('${guide.epg.channelCount} ${tr('chaînes ont un programme')} · ${guide.groups.length} ${tr('chaînes classées par thème')}',
                style: kText(13, color: KPalette.ink70)),
            if (guide.isLoading) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            TextButton.icon(
              onPressed: () => showLogDialog(context, topic: LogTopic.guide),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: Text(tr('Journal du guide')),
            ),
            OutlinedButton.icon(
              onPressed: guide.isLoading ? null : guide.refreshAll,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(tr('Recharger le guide')),
            ),
          ]),
          const SizedBox(height: 6),
          for (final source in context.library.sources.where((s) => s.enabled && s.kind.isIptv)) _sourceGuideRow(guide, source),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Fusionner avec un guide complémentaire'), style: kText(14)),
            value: guide.fallbackEnabled,
            onChanged: guide.setFallbackEnabled,
          ),
          if (guide.fallbackEnabled || WorldTv.shared.enabled) ...[
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _url,
                  style: kText(13),
                  decoration: InputDecoration(
                    isDense: true,
                    border: const OutlineInputBorder(),
                    labelText: tr('Adresse du guide (XMLTV, .xml ou .xml.gz)'),
                  ),
                  onSubmitted: (url) {
                    guide.remember(url);
                    guide.setFallbackUrl(url);
                  },
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: tr('Choisir'),
                color: KPalette.menu,
                onSelected: (url) {
                  _url.text = url;
                  guide.remember(url);
                  guide.setFallbackUrl(url);
                },
                itemBuilder: (_) => [
                  for (final p in GuideStore.presets) PopupMenuItem(value: p.url, child: Text(p.label, style: kText(13))),
                  if (guide.customGuides.isNotEmpty) const PopupMenuDivider(),
                  for (final u in guide.customGuides) PopupMenuItem(value: u, child: Text(u, style: kText(12), overflow: TextOverflow.ellipsis)),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(children: [Text(tr('Choisir'), style: kText(13)), const Icon(Icons.arrow_drop_down_rounded)]),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Text(status, style: kText(12, color: f.error != null ? KPalette.orange : KPalette.ink54))),
              TextButton(
                onPressed: f.loading ? null : () => guide.setFallbackUrl(_url.text),
                child: Text(tr('Actualiser maintenant')),
              ),
            ]),
          ],
          _caption(tr('Le guide de votre fournisseur reste prioritaire : le guide complémentaire remplit seulement les chaînes qui n\'ont pas de programme, en les rapprochant par leur nom (« |FR| TF1 FHD » → TF1). Il donne aussi leur programme aux chaînes du monde françaises, belges et suisses. Guide gratuit et communautaire de xmltvfr.fr, rechargé toutes les 12 heures. En cas d\'échec, le dernier guide reçu est conservé.')),
        ]);
      },
    );
  }
}

/// Réglages : bandeau « à la une » de l'interface Cinéma.
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([context.settings, context.library]),
        builder: (context, _) => _content(context),
      );

  Widget _content(BuildContext context) {
    final settings = context.settings;
    final library = context.library;
    Widget toggle(String label, bool value, ValueChanged<bool>? onChanged) => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: Text(label, style: kText(14, color: onChanged == null ? KPalette.ink38 : KPalette.ink)),
          value: value,
          onChanged: onChanged,
        );
    Widget categoryPicker(String label, MediaKind kind) {
      final names = library.categories(kind);
      final current = settings.heroCategory(kind);
      return _settingRow(
        context,
        label,
        labelWidth: 190,
        fontSize: 13,
        vertical: 2,
        expand: true,
            DropdownButton<String>(
              isExpanded: true,
              value: names.contains(current) ? current : '',
              items: [
                DropdownMenuItem(value: '', child: Text(tr('Tout le catalogue (au hasard)'), style: kText(13))),
                for (final n in names)
                  DropdownMenuItem(value: n, child: Text(library.categoryName(kind, n), style: kText(13), overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => settings.setHeroCategory(kind, v ?? ''),
            ),
      );
    }

    return _section(tr('Bandeau « à la une » (Cinéma)'), [
      toggle(tr('Afficher le bandeau « à la une »'), settings.heroEnabled, (v) => settings.setHero(enabled: v)),
      if (settings.heroEnabled) ...[
        _settingRow(
          context,
          tr('Hauteur'),
          fontSize: 13,
          vertical: 0,
          SegmentedButton<HeroHeight>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: HeroHeight.compact, label: Text(tr('Compact'))),
              ButtonSegment(value: HeroHeight.normal, label: Text(tr('Normal'))),
              ButtonSegment(value: HeroHeight.large, label: Text(tr('Grand'))),
            ],
            selected: {settings.heroHeight},
            onSelectionChanged: (v) => settings.setHero(height: v.first),
          ),
        ),
        const SizedBox(height: 6),
        _settingRow(
          context,
          tr('Défilement'),
          fontSize: 13,
          vertical: 0,
          DropdownButton<double>(
            value: const [6.0, 8.0, 12.0, 20.0].contains(settings.heroInterval) ? settings.heroInterval : 8.0,
            items: [
              for (final s in const [6.0, 8.0, 12.0, 20.0])
                DropdownMenuItem(value: s, child: Text('${tr('Toutes les')} ${s.round()} s', style: kText(13))),
            ],
            onChanged: (v) => settings.setHero(interval: v),
          ),
        ),
        toggle(tr('Tendances de la semaine (TMDB) disponibles dans votre catalogue'), settings.heroUseTrending,
            settings.usesTMDB ? (v) => settings.setHero(trending: v) : null),
        toggle(tr('Derniers ajouts du fournisseur'), settings.heroUseRecent, (v) => settings.setHero(recent: v)),
        toggle(tr('Sélection d\'une catégorie'), settings.heroUseCategory, (v) => settings.setHero(category: v)),
        if (settings.heroUseCategory) ...[
          categoryPicker(tr('Catégorie des films'), MediaKind.movie),
          categoryPicker(tr('Catégorie des séries'), MediaKind.series),
        ],
      ],
      _caption(tr('Le bandeau fait défiler les films ou séries choisis, avec image de fond, résumé et note ; il s\'arrête quand la souris le survole. '
          'En Direct, il montre le programme en cours de vos chaînes favorites et récentes (à défaut, des grandes chaînes d\'info et de sport). '
          'Les tendances nécessitent une clé TMDB (Réglages > Général).')),
    ]);
  }
}

/// Réglages : dossier, enregistrement du direct, téléchargements, différé, alertes.
class _RecordingsTab extends StatefulWidget {
  const _RecordingsTab();

  @override
  State<_RecordingsTab> createState() => _RecordingsTabState();
}

class _RecordingsTabState extends State<_RecordingsTab> {
  final _keyword = TextEditingController();

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  Widget _row(String label, Widget child) => _settingRow(context, label, child, labelWidth: 230, vertical: 4, expand: _narrow(context));

  Widget _choice<T>(T value, List<(T, String)> options, ValueChanged<T> onChanged) => DropdownButton<T>(
        value: options.any((o) => o.$1 == value) ? value : options.first.$1,
        items: [for (final (v, l) in options) DropdownMenuItem(value: v, child: Text(l, style: kText(13)))],
        onChanged: (v) => v == null ? null : onChanged(v),
      );

  void _addKeyword() {
    final settings = context.settings;
    final word = _keyword.text.trim();
    if (word.isEmpty) return;
    settings.setStringList('alerts.keywords', [...settings.alertKeywords.where((k) => k != word), word]);
    _keyword.clear();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final recordings = context.recordings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        _section(tr('Dossier'), [
          Text(recordings.folder, style: kText(13, color: KPalette.ink70)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            OutlinedButton(
              onPressed: () async {
                final dir = await getDirectoryPath(confirmButtonText: tr('Choisir'));
                if (dir != null) {
                  settings.setString('recordings.folder', dir);
                  recordings.scanFiles();
                }
              },
              child: Text(tr('Changer…')),
            ),
            OutlinedButton(onPressed: () => launchUrl(Uri.file(recordings.folder)), child: Text(tr('Ouvrir'))),
            if (settings.recordingsFolder.isNotEmpty)
              TextButton(
                onPressed: () {
                  settings.setString('recordings.folder', '');
                  recordings.scanFiles();
                },
                child: Text(tr('Rétablir Vidéos/Kastideo')),
              ),
          ]),
          _caption(tr('Enregistrements du direct dans « Enregistrements », films dans « Films », épisodes dans « Séries/<série> ».')),
        ]),
        _section(tr('Enregistrement du direct'), [
          _row(tr('Format des fichiers'), _choice<String>(settings.recordingFormat, [('mkv', 'MKV (${tr('recommandé')})'), ('ts', 'TS')],
              (v) => settings.setString('recordings.format', v))),
          _row(tr('Commencer en avance de'), _choice<int>(settings.marginBefore, [(0, '0 min'), (2, '2 min'), (5, '5 min'), (10, '10 min')],
              (v) => settings.setInt('recordings.marginBefore', v))),
          _row(tr('Prolonger après la fin de'), _choice<int>(settings.marginAfter, [(0, '0 min'), (5, '5 min'), (10, '10 min'), (15, '15 min'), (30, '30 min')],
              (v) => settings.setInt('recordings.marginAfter', v))),
          _row(tr('Durée par défaut'), _choice<int>(settings.recordingDefaultMinutes,
              [(0, tr('Sans limite')), for (final m in [30, 60, 90, 120, 180, 240, 360, 480, 720]) (m, m % 60 == 0 ? '${m ~/ 60} h' : '${m ~/ 60} h ${m % 60} min')],
              (v) => settings.setInt('recordings.defaultMinutes', v))),
          _caption(tr('L\'enregistrement démarre tout de suite ; un bandeau permet de choisir un autre arrêt. Sans choix, il s\'arrête à la fin du programme (guide TV) ou, à défaut, après la durée par défaut.')),
          _caption(tr('Le flux est recopié tel quel en .ts, sans perte de qualité (la chaîne regardée sans seconde connexion), puis converti en MKV '
              'à la fin si ce format est choisi. Une seule connexion : enregistrer une autre chaîne que celle regardée arrête la lecture. '
              'Les enregistrements programmés ont lieu si Kastideo est ouvert (ordinateur allumé, sans mise en veille).')),
        ]),
        _section(tr('Téléchargements'), [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Mettre en pause pendant la lecture (une seule connexion)'), style: kText(14)),
            value: settings.pauseDownloadsDuringPlayback,
            onChanged: (v) => settings.setBool('downloads.pauseDuringPlayback', v),
          ),
          _row(tr('« Cette nuit » à partir de'), _choice<int>(settings.nightHour, [for (final h in const [22, 23, 0, 1, 2, 3, 4]) (h, '$h h')],
              (v) => settings.setInt('downloads.nightHour', v))),
          _caption(tr('Un téléchargement à la fois, repris là où il s\'est arrêté après une coupure.')),
        ]),
        _section(tr('Différé du direct'), [
          _row(tr('Durée maximale'), _choice<int>(settings.timeshiftMinutes, [(30, '30 min'), (60, '1 h'), (120, '2 h'), (240, '4 h')], (v) {
            settings.setInt('timeshift.maxMinutes', v);
            context.playback.applyCacheSettings();
          })),
          _row(tr('Vitesse de rattrapage'), _choice<double>(settings.catchUpSpeed, [(1.25, '×1,25'), (1.5, '×1,5'), (2.0, '×2')],
              (v) => settings.setDouble('timeshift.catchUpSpeed', v))),
          _caption(tr('Mettez le direct en pause : il continue d\'être gardé sur le disque. Rattrapez-le en accéléré ou revenez au direct depuis la barre du lecteur. '
              'Environ 1 Go d\'espace temporaire par quart d\'heure en HD.')),
        ]),
        _section(tr('Alertes de programme'), [
          Row(children: [
            Expanded(
              child: TextField(
                controller: _keyword,
                decoration: InputDecoration(
                  isDense: true,
                  border: const OutlineInputBorder(),
                  labelText: tr('M\'alerter quand un titre contient… (ex. PSG, Top Chef)'),
                ),
                onSubmitted: (_) => _addKeyword(),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: _addKeyword, child: Text(tr('Ajouter'))),
          ]),
          if (settings.alertKeywords.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final k in settings.alertKeywords)
                InputChip(
                  label: Text(k),
                  onDeleted: () => settings.setStringList('alerts.keywords', settings.alertKeywords.where((x) => x != k).toList()),
                ),
            ]),
          ],
          const SizedBox(height: 6),
          _row(tr('Chercher sur'), _choice<String>(settings.alertScope, [('favorites', tr('mes chaînes favorites')), ('all', tr('toutes les chaînes'))],
              (v) => settings.setString('alerts.scope', v))),
          _row(tr('Prévenir'), _choice<int>(settings.alertLead, [(0, tr('au début')), (1, tr('1 min avant')), (5, tr('5 min avant')), (10, tr('10 min avant'))],
              (v) => settings.setInt('alerts.lead', v))),
          _caption(tr('Pour un programme précis : « M\'alerter au début » dans sa fiche (guide TV, thèmes). L\'alerte s\'affiche en haut à droite de Kastideo, avec « Regarder ».')),
        ]),
      ]),
    );
  }
}

/// Réglages > Général > Page de départ de Direct, Films et Séries.
class _StartPageSection extends StatelessWidget {
  const _StartPageSection();

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Listenable.merge([context.settings, context.library]), builder: (context, _) => _content(context));

  Widget _content(BuildContext context) {
    final settings = context.settings;
    final library = context.library;
    Widget row(String label, MediaKind kind) {
      final current = settings.startPage(kind);
      final names = library.categories(kind);
      final options = <(String, String)>[
        ('all', tr('Toutes')),
        ('favorites', tr('Favoris')),
        ('recents', tr('Récents')),
        ('last', tr('Dernière consultée')),
        for (final name in names) ('cat:$name', library.categoryName(kind, name)),
      ];
      if (current.startsWith('cat:') && !options.any((o) => o.$1 == current)) options.add((current, current.substring(4)));
      return _settingRow(
        context,
        label,
        labelWidth: 230,
        vertical: 4,
        expand: true,
        PickerField<String>(
          title: label,
          value: current,
          options: options,
          onChanged: (v) => settings.setString('start.${kind.name}', v),
        ),
      );
    }

    return _section(tr('Page de départ'), [
      _settingRow(
        context,
        tr('Écran au lancement'),
        labelWidth: 230,
        vertical: 4,
        expand: true,
        PickerField<String>(
          title: tr('Écran au lancement'),
          value: settings.launchScreen,
          options: launchScreenOptions(),
          onChanged: (v) => settings.setString('start.screen', v),
        ),
      ),
      row(tr('Direct'), MediaKind.live),
      row(tr('Films'), MediaKind.movie),
      row(tr('Séries'), MediaKind.series),
      _settingRow(
        context,
        tr('À l\'ouverture du guide'),
        labelWidth: 230,
        vertical: 4,
        expand: true,
        PickerField<String>(
          title: tr('À l\'ouverture du guide'),
          value: settings.guideStart,
          options: [('now', tr('Maintenant')), ('last', tr('Dernière position'))],
          onChanged: (v) => settings.setString('guide.start', v),
        ),
      ),
      _settingRow(
        context,
        tr('Chaînes à l\'ouverture du guide'),
        labelWidth: 230,
        vertical: 4,
        expand: true,
        PickerField<String>(
          title: tr('Chaînes à l\'ouverture du guide'),
          value: settings.guideChannels,
          options: [('all', tr('Toutes les chaînes')), ('favorites', tr('Favoris')), ('recents', tr('Récents'))],
          onChanged: (v) => settings.setString('guide.channels', v),
        ),
      ),
      Text(
          tr('Page affichée en ouvrant Direct, Films ou Séries depuis une autre section. « Dernière consultée » reprend la catégorie où vous étiez. '
              'Clic droit sur une catégorie de la barre latérale : « Définir comme catégorie de départ ».'),
          style: kText(12, color: KPalette.secondaryText)),
    ]);
  }
}

/// Réglages du replay : archive du fournisseur (jusqu'à 14 jours selon l'abonnement).
class _ReplaySection extends StatelessWidget {
  const _ReplaySection();

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Listenable.merge([context.settings, context.library]), builder: (context, _) => _content(context));

  Widget _content(BuildContext context) {
    final settings = context.settings;
    final channels = context.library
        .items(MediaKind.live)
        .where((i) => (i.archiveDays ?? 0) > 0)
        .length;
    return _section(tr('Replay'), [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          tr('Proposer le replay des chaînes qui en ont un'),
          style: kText(14),
        ),
        value: settings.replayEnabled,
        onChanged: (v) => settings.setBool('replay.enabled', v),
      ),
      if (settings.replayEnabled) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                tr('Jours de programmes passés gardés dans le guide'),
                style: kText(14),
              ),
            ),
            DropdownButton<int>(
              value: [1, 2, 3, 5, 7, 10, 14].contains(settings.replayGuideDays)
                  ? settings.replayGuideDays
                  : 3,
              items: [
                for (final d in [1, 2, 3, 5, 7, 10, 14])
                  DropdownMenuItem(value: d, child: Text('$d ${tr('j')}')),
              ],
              onChanged: (v) => settings.setInt('replay.guideDays', v ?? 3),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                tr('Décalage de l\'heure du replay'),
                style: kText(14),
              ),
            ),
            IconButton(
              onPressed: () => settings.setInt(
                'replay.offsetMinutes',
                (settings.replayOffset - 5).clamp(-180, 180),
              ),
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 70,
              child: Text(
                '${settings.replayOffset} min',
                textAlign: TextAlign.center,
                style: kText(14),
              ),
            ),
            IconButton(
              onPressed: () => settings.setInt(
                'replay.offsetMinutes',
                (settings.replayOffset + 5).clamp(-180, 180),
              ),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            tr('Revenir au direct à la fin du programme revu'),
            style: kText(14),
          ),
          value: settings.replayReturnToLive,
          onChanged: (v) => settings.setBool('replay.returnToLive', v),
        ),
      ],
      _caption(
        '$channels ${tr('chaîne(s) avec replay détectée(s).')} ${tr('Plus vous gardez de jours, plus le guide pèse en mémoire : il est rechargé au prochain rafraîchissement. Si le programme revu ne correspond pas à celui choisi, corrigez l\'heure avec le décalage (le fuseau du serveur est lu automatiquement).')}',
      ),
    ]);
  }
}


/// Réglages > À propos : version, soutien volontaire (Ko-fi), liens du projet.
class _AboutTab extends StatelessWidget {
  const _AboutTab();

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
        _section(tr('Kastideo'), [
          Text('${tr('Version')} $kVersion', style: kText(14)),
        ]),
        _section(tr('Soutenir Kastideo'), [
          Text(
              tr("Kastideo est gratuit. Si l'application vous plaît et que vous souhaitez encourager son développement, "
                  "vous pouvez m'offrir un café : c'est facultatif, et chaque geste fait plaisir."),
              style: kText(14)),
          const SizedBox(height: 10),
          const Align(alignment: Alignment.centerLeft, child: SupportButton(always: true)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr('Masquer les boutons « Offrir un café » (accueil, nouveautés)'), style: kText(14)),
            value: settings.hideSupport,
            onChanged: settings.setHideSupport,
          ),
        ]),
        _section(tr('Liens'), [
          Wrap(children: [
            TextButton(onPressed: () => LegalNotice.show(context), child: Text(tr('Avertissement légal'))),
            TextButton(onPressed: () => launchUrl(Uri.parse('https://github.com/jihemezes/kastideo')), child: Text(tr('Page du projet sur GitHub'))),
            TextButton(
                onPressed: () => launchUrl(Uri.parse('https://github.com/jihemezes/kastideo/issues')),
                child: Text(tr('Signaler un problème ou proposer une idée'))),
          ]),
        ]),
      ]),
    );
  }
}


/// Réglages > Général > YouTube : clé API Google (facultative, pour la recherche).
class _YouTubeSection extends StatefulWidget {
  const _YouTubeSection();

  @override
  State<_YouTubeSection> createState() => _YouTubeSectionState();
}

class _YouTubeSectionState extends State<_YouTubeSection> {
  final _store = YouTubeStore.shared;
  final _controller = TextEditingController();
  bool _show = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _store.load().then((_) {
      if (mounted) _controller.text = _store.apiKey;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    await _store.setApiKey(key);
    if (key.isEmpty) {
      setState(() => _status = null);
      return;
    }
    setState(() => _status = tr('Vérification…'));
    try {
      await YouTubeClient(key).search('kastideo');
      if (mounted) setState(() => _status = tr('Clé valide ✓'));
    } on YouTubeApiError catch (e) {
      if (mounted) setState(() => _status = '${tr('Clé refusée :')} ${e.message}');
    } catch (e) {
      if (mounted) setState(() => _status = '${tr('Vérification impossible :')} $e');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: context.settings, builder: (context, _) => _content(context));

  Widget _content(BuildContext context) => _section('YouTube', [
        Row(children: [
          Expanded(
            child: TextField(
              controller: _controller,
              obscureText: !_show,
              decoration: InputDecoration(
                isDense: true,
                border: const OutlineInputBorder(),
                labelText: tr('Clé API Google (facultative, pour la recherche)'),
                suffixIcon: IconButton(
                  tooltip: _show ? tr('Masquer') : tr('Afficher'),
                  icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: KPalette.accent), onPressed: _save, child: Text(tr('Enregistrer'))),
        ]),
        if (_status != null) _caption(_status!),
        _caption(tr('Sans clé, vous pouvez suivre des chaînes (collez leur lien ou @pseudo) et lire des vidéos ou playlists collées. La recherche demande votre clé API Google, gratuite (environ 100 recherches par jour). Le fil « Pour vous » (tendances, rangées par thème) l\'utilise aussi, ou à défaut la clé partagée de Kastideo, dont le quota commun peut être épuisé en fin de journée :\n1. Ouvrez console.cloud.google.com, créez un projet.\n2. Activez « YouTube Data API v3 ».\n3. Créez des identifiants > Clé API, puis collez-la ici.\nLa clé reste dans le coffre du système et n\'est jamais publiée.')),
        TextButton(
          onPressed: () => launchUrl(Uri.parse('https://console.cloud.google.com/apis/library/youtube.googleapis.com')),
          child: Text(tr('Ouvrir la console Google Cloud')),
        ),
        TextButton(onPressed: YouTubeFeedStore.shared.reset, child: Text(tr('Réinitialiser le fil « Pour vous »'))),
        ListenableBuilder(
          listenable: YouTubeFeedStore.shared,
          builder: (context, _) {
            final blocked = YouTubeFeedStore.shared.blockedChannels;
            if (blocked.isEmpty) return const SizedBox.shrink();
            return ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('${tr('Chaînes à ne plus proposer')} (${blocked.length})', style: kText(14)),
              children: [
                for (final name in List.of(blocked))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(name),
                    trailing: TextButton(onPressed: () => YouTubeFeedStore.shared.unblock(name), child: Text(tr('Réautoriser'))),
                  ),
              ],
            );
          },
        ),
        _caption(tr('La lecture utilise le lecteur officiel de YouTube en « mode confidentialité avancée » : pas de cookie de suivi, donc le plus souvent aucune publicité personnalisée. Ce n\'est pas un bloqueur de publicités et rien n\'est garanti : YouTube reste libre d\'y diffuser des annonces, qui financent les créateurs. La vidéo s\'ouvre dans une fenêtre dédiée de votre navigateur (Edge, Chrome ou Chromium).')),
      ]);
}


/// Réglages > Général > Cast : vidéo envoyée au téléviseur, YouTube, ffmpeg, adresses ajoutées à la main.
class _CastSection extends StatefulWidget {
  const _CastSection();

  @override
  State<_CastSection> createState() => _CastSectionState();
}

class _CastSectionState extends State<_CastSection> {
  late final _ffmpeg = TextEditingController(text: context.settings.castFfmpegPath);
  final _host = TextEditingController();
  String? _ffmpegStatus;

  @override
  void dispose() {
    _ffmpeg.dispose();
    _host.dispose();
    super.dispose();
  }

  Future<void> _checkFfmpeg() async {
    final settings = context.settings;
    settings.setString('cast.ffmpegPath', _ffmpeg.text.trim());
    final path = await findFfmpeg(custom: _ffmpeg.text);
    if (!mounted) return;
    setState(() => _ffmpegStatus = path == null ? tr('ffmpeg introuvable.') : '${tr('ffmpeg trouvé :')} $path');
  }

  void _addHost() {
    final settings = context.settings;
    final host = _host.text.trim();
    if (!RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) return;
    final hosts = [...settings.castManualHosts];
    if (!hosts.contains(host)) hosts.add(host);
    settings.setStringList('cast.manualHosts', hosts);
    _host.clear();
    context.cast.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => _section(tr('Cast (diffusion sur un téléviseur)'), [
        _settingRow(
          context,
          tr('Préparation de la vidéo'),
          labelWidth: 240,
          expand: _narrow(context),
          DropdownButton<String>(
            isExpanded: _narrow(context),
            value: settings.castVideoMode,
            items: [
              DropdownMenuItem(value: 'auto', child: Text(tr('Automatique (légère)'))),
              DropdownMenuItem(value: 'transcode', child: Text(tr('Toujours convertir (compatible)'))),
            ],
            onChanged: (v) => settings.setString('cast.videoMode', v ?? 'auto'),
          )
        ),
        _settingRow(
          context,
          tr('Définition maximale envoyée'),
          labelWidth: 240,
          expand: _narrow(context),
          DropdownButton<int>(
            isExpanded: _narrow(context),
            value: [720, 1080].contains(settings.castMaxHeight) ? settings.castMaxHeight : 1080,
            items: const [DropdownMenuItem(value: 720, child: Text('720p')), DropdownMenuItem(value: 1080, child: Text('1080p'))],
            onChanged: (v) => settings.setInt('cast.maxHeight', v ?? 1080),
          )
        ),
        _settingRow(
          context,
          tr('YouTube sur le téléviseur'),
          labelWidth: 240,
          expand: _narrow(context),
          DropdownButton<String>(
            isExpanded: _narrow(context),
            value: settings.castYouTubeMode,
            items: [
              DropdownMenuItem(value: 'dial', child: Text(tr('Application YouTube du téléviseur'))),
              DropdownMenuItem(value: 'browser', child: Text(tr('Navigateur (bouton Diffuser de Chrome)'))),
            ],
            onChanged: (v) => settings.setString('cast.youtubeMode', v ?? 'dial'),
          )
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _ffmpeg,
              decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: tr('Chemin de ffmpeg (vide : automatique)')),
              onSubmitted: (_) => _checkFfmpeg(),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(onPressed: _checkFfmpeg, child: Text(tr('Vérifier'))),
        ]),
        if (_ffmpegStatus != null) _caption(_ffmpegStatus!),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _host,
              decoration: InputDecoration(isDense: true, border: const OutlineInputBorder(), labelText: tr('Ajouter un téléviseur par son adresse IP (ex. 192.168.1.40)')),
              onSubmitted: (_) => _addHost(),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(onPressed: _addHost, child: Text(tr('Ajouter'))),
        ]),
        for (final host in settings.castManualHosts)
          Row(children: [
            Expanded(child: Text(host, style: kText(13))),
            IconButton(
              tooltip: tr('Retirer'),
              onPressed: () => settings.setStringList('cast.manualHosts', [...settings.castManualHosts]..remove(host)),
              icon: const Icon(Icons.close_rounded, size: 18),
            ),
          ]),
        _caption(Device.isAndroid ? tr('Le bouton Diffuser de la barre de lecture envoie la chaîne, le film, la série ou la vidéo en cours vers un Chromecast, un Google TV ou une TV Android du même réseau. Sur Android, l\'adresse du flux est envoyée directement à la TV, sans conversion.') : tr('Le bouton Diffuser de la barre de lecture envoie la chaîne, le film, la série ou la vidéo en cours vers un Chromecast, un Google TV ou une TV Android du même réseau. ffmpeg convertit la vidéo ; il est livré avec Kastideo sous Windows et Linux (AppImage).')),
        TextButton(onPressed: () => showHelpDialog(context, page: 'cast'), child: Text(tr('Aide : diffuser sur un téléviseur'))),
      ]),
    );
  }
}


/// Liste des fiches corrigées à la main (Réglages > Général, fiches TMDB) avec un bouton pour retirer chaque correction.
class _FicheEditsList extends StatefulWidget {
  const _FicheEditsList();

  @override
  State<_FicheEditsList> createState() => _FicheEditsListState();
}

class _FicheEditsListState extends State<_FicheEditsList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.info.reloadEdits());
  }

  @override
  Widget build(BuildContext context) {
    final info = context.info;
    return ListenableBuilder(
      listenable: info,
      builder: (context, _) {
        final edits = info.edits;
        if (edits.isEmpty) return const SizedBox.shrink();
        final ids = edits.keys.toList()..sort();
        return ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('${tr('Fiches corrigées à la main')} (${ids.length})', style: kText(14)),
          children: [
            for (final id in ids)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(context.library.item(id)?.name ?? tr('Contenu absent du catalogue'), style: kText(13), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  [
                    if (edits[id]!.tmdbId != null) 'TMDB ${edits[id]!.tmdbId}',
                    if (edits[id]!.title != null) edits[id]!.title!,
                    if (edits[id]!.year != null) '${edits[id]!.year}',
                  ].join(' · '),
                  style: kText(12, color: KPalette.secondaryText),
                ),
                trailing: TextButton(
                  onPressed: () async {
                    final item = context.library.item(id);
                    if (item != null) {
                      await info.setEdit(item, null);
                    } else {
                      info.edits.remove(id);
                      await FicheEdits.save(info.edits);
                      await info.reloadEdits();
                    }
                  },
                  child: Text(tr('Retirer')),
                ),
              ),
          ],
        );
      },
    );
  }
}


/// Réglages > Historiques : vider les récents, les positions de reprise et l'historique YouTube.
class _HistoriesSection extends StatelessWidget {
  const _HistoriesSection();

  Future<void> _confirm(BuildContext context, String title, String message, VoidCallback clear) async {
    final ok = await showKDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Annuler'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('Effacer'))),
        ],
      ),
    );
    if (ok == true) clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([context.library, context.watch, YouTubeStore.shared]),
      builder: (context, _) {
        final kinds = historyKinds(context);
        return _section(tr('Historiques'), [
          for (final h in kinds)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${h.title} (${h.count})', style: kText(14, weight: FontWeight.w600)),
                    Text(h.detail, style: kText(12, color: KPalette.ink54)),
                  ]),
                ),
                OutlinedButton(onPressed: h.count == 0 ? null : () => _confirm(context, h.title, tr('Effacer cet historique ?'), h.clear), child: Text(tr('Effacer'))),
              ]),
            ),
          const SizedBox(height: 8),
          Row(children: [
            FilledButton.tonal(
              onPressed: kinds.every((h) => h.count == 0) ? null : () => _confirm(context, tr('Tout effacer'), tr('Efface tous les historiques ci-dessus.'), () => clearAllHistories(context)),
              child: Text(tr('Tout effacer')),
            ),
          ]),
          const SizedBox(height: 6),
          Text(tr('Les favoris, les sources et les réglages ne sont pas touchés.'), style: kText(12, color: KPalette.ink54)),
        ]);
      },
    );
  }
}

/// « Mes pays » : pays à afficher dans les Chaînes du monde ; aucun coché = tous les pays.
class _MyCountriesDialog extends StatefulWidget {
  const _MyCountriesDialog();

  @override
  State<_MyCountriesDialog> createState() => _MyCountriesDialogState();
}

class _MyCountriesDialogState extends State<_MyCountriesDialog> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final world = WorldTv.shared;
    return ListenableBuilder(
      listenable: world,
      builder: (context, _) {
        final mine = world.myCountries;
        final list = [
          for (final c in world.countries)
            if (_filter.isEmpty || c.name.toLowerCase().contains(_filter.toLowerCase())) c
        ]..sort((a, b) => mine.contains(a.code) != mine.contains(b.code) ? (mine.contains(a.code) ? -1 : 1) : a.name.compareTo(b.name));
        return AlertDialog(
          title: Text(tr('Mes pays')),
          content: SizedBox(
            width: dialogWidth(460),
            height: 480,
            child: Column(children: [
              Text(tr('Cochez les pays qui vous intéressent : les autres disparaissent de la colonne des pays et des listes par catégorie ou par langue. Aucun pays coché : tous sont affichés.'),
                  style: kText(12, color: KPalette.ink60)),
              TextField(
                decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search_rounded, size: 18), hintText: tr('Rechercher un pays')),
                onChanged: (v) => setState(() => _filter = v),
              ),
              Expanded(
                child: ListView(children: [
                  for (final c in list)
                    CheckboxListTile(
                      dense: true,
                      value: mine.contains(c.code),
                      title: Text(c.name, style: kText(13)),
                      onChanged: (_) => world.toggleMine(c.code),
                    ),
                ]),
              ),
            ]),
          ),
          actions: [
            if (mine.isNotEmpty) TextButton(onPressed: world.clearMine, child: Text(tr('Tout décocher'))),
            FilledButton(onPressed: () => Navigator.pop(context), child: Text(tr('OK'))),
          ],
        );
      },
    );
  }
}
