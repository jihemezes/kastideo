import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../core/world_tv.dart';
import '../core/models.dart';
import '../core/paths.dart' show sizeText;
import '../core/settings.dart' show InterfaceStyle;
import '../core/volumes.dart';
import '../l10n.dart';
import '../theme.dart';
import '../version.dart';
import 'histories.dart';
import 'tv_home.dart';
import 'tv_panels.dart';
import 'tv_recordings.dart';
import 'tv_shell.dart';

/// Réglages de l'Android TV, à la télécommande : sources, catégories, langue, lecture, guide, TMDB, aide.
void openTvSettings(BuildContext context) {
  _push(
    context,
    TvPanelHost(
      root: TvPanelSpec(
      title: tr('Réglages'),
      footer: 'Kastideo $kVersion',
      entries: (context) {
        final s = context.settings;
        return [
          TvEntry(tr('Ajouter une source avec mon téléphone'), (c) => openTvQr(c), icon: Icons.qr_code_2_rounded),
          TvEntry(tr('Sources'), (c) => _openSources(c), detail: '${context.library.sources.length}'),
          TvEntry(tr('Catégories'), (c) => _openCategoryKinds(c)),
          TvEntry(tr('Style d\'affichage'), (c) => _openStyles(c)),
          TvEntry(tr('Page de départ'), (c) => _openStartPages(c)),
          TvEntry(tr('Contenus adultes'), (c) => _openAdult(c), detail: _yes(context.library.showAdult)),
          TvEntry(tr('Langue'), (c) => _openLanguage(c), detail: s.language == 'system' ? tr('Langue du système') : L10n.names[s.language]),
          TvEntry(tr('Lecture'), (c) => _openPlayback(c)),
          TvEntry(tr('Guide TV'), (c) => _openGuide(c)),
          TvEntry(tr('Enregistrements'), (c) => _openRecordings(c)),
          TvEntry(tr('Historiques'), (c) => _openHistories(c)),
          TvEntry(tr('Clé TMDB'), (c) => _editTmdb(c), detail: s.usesTMDB ? tr('Oui') : tr('Non')),
          TvEntry(tr('Actualiser les catalogues'), (c) => _refreshAll(c), icon: Icons.refresh_rounded),
          TvEntry(tr('Aide'), (c) => _push(c, const TvHelpPage()), icon: Icons.help_outline_rounded),
          TvEntry(tr('Journal de lecture'), (c) => openTvLog(c), icon: Icons.receipt_long_rounded),
        ];
      },
      ),
    ),
  );
}

void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

void _open(BuildContext context, TvPanelSpec spec) => TvPanelHost.open(context, spec);

String _yes(bool v) => v ? tr('Oui') : tr('Non');

void _refreshAll(BuildContext context) {
  context.library.refreshAll();
  _toast(context, tr('Actualisation en cours…'));
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(text, style: kTextD(20)), duration: const Duration(seconds: 2)));
}

/// Choix dans une liste ; le choix actuel est marqué ✓ et la page se ferme après la sélection.
void _choose(BuildContext context, String title, List<(String value, String label)> options, String current, void Function(String) pick) {
  _open(
    context,
    TvPanelSpec(
      title: title,
      entries: (_) => [
        for (final o in options)
          TvEntry(o.$2, (c) {
            pick(o.$1);
            TvPanelHost.close(c);
          }, icon: o.$1 == current ? Icons.check_circle_rounded : Icons.circle_outlined),
      ],
    ),
  );
}

// MARK: Sources

/// « Mes pays » : OK coche ou décoche un pays ; aucun coché = tous les pays.
void _openMyCountries(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Mes pays'),
      footer: tr('OK coche ou décoche. Aucun pays coché : tous sont affichés.'),
      entries: (context) {
        final world = WorldTv.shared;
        final mine = world.myCountries;
        final list = List.of(world.countries)
          ..sort((a, b) => mine.contains(a.code) != mine.contains(b.code) ? (mine.contains(a.code) ? -1 : 1) : a.name.compareTo(b.name));
        return [
          if (mine.isNotEmpty) TvEntry(tr('Tout décocher (afficher tous les pays)'), (c) => world.clearMine(), icon: Icons.public_rounded),
          for (final country in list)
            TvEntry(country.name, (c) => world.toggleMine(country.code), detail: mine.contains(country.code) ? '✓' : ''),
        ];
      },
    ),
  );
}

void _openSources(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Sources'),
      footer: tr('OK ouvre les actions de la source.'),
      entries: (context) {
        final sources = context.library.sources;
        final world = WorldTv.shared;
        return [
          TvEntry(tr('Chaînes du monde (iptv-org)'), (c) => world.setEnabled(!world.enabled), detail: _yes(world.enabled), icon: Icons.public_rounded),
          if (world.enabled) ...[
            TvEntry(tr('Afficher aussi les chaînes hors ligne'), (c) => world.setShowOffline(!world.showOffline), detail: _yes(world.showOffline)),
            TvEntry(tr('Tester les chaînes affichées depuis cet appareil'), (c) => world.setCheckOnDevice(!world.checkOnDevice), detail: _yes(world.checkOnDevice)),
            TvEntry(tr('Mes pays'), (c) => _openMyCountries(c),
                detail: world.myCountries.isEmpty ? tr('Tous') : '${world.myCountries.length}', icon: Icons.flag_rounded),
            TvEntry(tr('Actualiser la liste'), (c) {
              world.refresh(force: true);
              _toast(c, tr('Actualisation en cours…'));
            }, icon: Icons.refresh_rounded),
          ],
          if (sources.isEmpty) TvEntry(tr('Aucune source'), null),
          for (final s in List.of(sources))
            TvEntry(s.name, (c) => _openSource(c, s), detail: s.enabled ? null : tr('Désactivée')),
        ];
      },
    ),
  );
}

void _openSource(BuildContext context, Source source) {
  _open(
    context,
    TvPanelSpec(
      title: source.name,
      entries: (context) => [
        TvEntry(source.enabled ? tr('Désactiver') : tr('Activer'), (c) => c.library.setSourceEnabled(source, !source.enabled), detail: _yes(source.enabled)),
        TvEntry(tr('Actualiser'), (c) {
          c.library.refresh(source);
          _toast(c, tr('Actualisation en cours…'));
        }, icon: Icons.refresh_rounded),
        if (source.kind.isIptv)
          TvEntry(tr('Connexions simultanées (MultiVue)'), (c) => _choose(c, tr('Connexions simultanées (MultiVue)'), [for (var n = 1; n <= 4; n++) ('$n', '$n')], '${c.settings.multiviewLimit(source)}',
              (v) => c.settings.setMultiviewLimit(source, int.parse(v))), detail: '${context.settings.multiviewLimit(source)}'),
        TvEntry(tr('Monter'), (c) => c.library.moveSource(source, -1), icon: Icons.arrow_upward_rounded),
        TvEntry(tr('Descendre'), (c) => c.library.moveSource(source, 1), icon: Icons.arrow_downward_rounded),
        TvEntry(tr('Retirer'), (c) async {
          await c.library.removeSource(source);
          if (c.mounted) TvPanelHost.close(c);
        }, icon: Icons.delete_outline_rounded),
      ],
    ),
  );
}

// MARK: Historiques

void _openHistories(BuildContext context) {
  void confirm(BuildContext c, String title, String message, void Function(BuildContext) clear) {
    _open(
      c,
      TvPanelSpec(
        title: title,
        footer: message,
        entries: (_) => [
          TvEntry(tr('Effacer'), (c) {
            clear(c);
            TvPanelHost.close(c);
            _toast(c, tr('Historique effacé.'));
          }, icon: Icons.delete_outline_rounded),
          TvEntry(tr('Annuler'), (c) => TvPanelHost.close(c), icon: Icons.close_rounded),
        ],
      ),
    );
  }

  _open(
    context,
    TvPanelSpec(
      title: tr('Historiques'),
      footer: tr('Les favoris, les sources et les réglages ne sont pas touchés.'),
      entries: (context) {
        final kinds = historyKinds(context);
        return [
          for (final h in kinds)
            TvEntry(h.title, h.count == 0 ? null : (c) => confirm(c, h.title, h.detail, (_) => h.clear()), detail: '${h.count}', icon: Icons.delete_outline_rounded),
          TvEntry(tr('Tout effacer'), kinds.every((h) => h.count == 0)
              ? null
              : (c) => confirm(c, tr('Tout effacer'), tr('Efface tous les historiques ci-dessus.'), clearAllHistories), icon: Icons.delete_sweep_rounded),
        ];
      },
    ),
  );
}

// MARK: Catégories

void _openCategoryKinds(BuildContext context) {
  // Le recalcul des listes (long sur un gros catalogue) attend la sortie du menu Catégories.
  final library = context.library..holdRebuild();
  _open(
    context,
    TvPanelSpec(
      title: tr('Catégories'),
      footer: tr('Les changements sont appliqués en quittant ce menu.'),
      onClose: library.releaseRebuild,
      entries: (context) => [
        TvEntry(tr('Écran au lancement'), (c) {
          _choose(c, tr('Écran au lancement'), launchScreenOptions(), c.settings.launchScreen, (v) => c.settings.setString('start.screen', v));
        }, detail: launchScreenOptions().firstWhere((o) => o.$1 == context.settings.launchScreen, orElse: () => ('home', tr('Accueil'))).$2),
        for (final (kind, label) in [(MediaKind.live, tr('Direct')), (MediaKind.movie, tr('Films')), (MediaKind.series, tr('Séries'))])
          TvEntry(label, (c) => _openCategories(c, kind, label), detail: '${context.library.allCategories(kind).length}'),
      ],
    ),
  );
}

void _openCategories(BuildContext context, MediaKind kind, String label) {
  _open(
    context,
    TvPanelSpec(
      title: label,
      footer: tr('OK : afficher, masquer, monter ou descendre. Les changements sont appliqués en quittant le menu Catégories.'),
      entries: (context) {
        final library = context.library;
        final prefs = library.prefs(kind);
        return [
          TvEntry(tr('Tout afficher'), (c) {
            final names = c.library.orderedCategories(kind);
            final before = names.where((n) => c.library.prefs(kind).isHidden(n)).length;
            c.library.updateCategories(kind, (p) {
              p.hidden = <String>{};
              p.keywords = <String>[];
            });
            _toast(c, before == 0 ? tr('Toutes les catégories sont déjà affichées.') : '$before ${tr('catégories affichées')}');
          }, icon: Icons.visibility_rounded),
          TvEntry(tr('Tout masquer'), (c) {
            c.library.updateCategories(kind, (p) => p.hidden = {...c.library.orderedCategories(kind)});
            _toast(c, tr('Toutes les catégories sont masquées.'));
          }, icon: Icons.visibility_off_rounded),
          TvEntry(tr('Trier de A à Z'), (c) => c.library.updateCategories(kind, (p) {
                p.order = List.of(c.library.orderedCategories(kind))..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
              }), icon: Icons.sort_by_alpha_rounded),
          TvEntry(tr('Ordre du fournisseur'), (c) => c.library.updateCategories(kind, (p) => p.order = []), icon: Icons.restart_alt_rounded),
          for (final name in library.orderedCategories(kind))
            TvEntry(prefs.displayName(name), (c) => _openCategory(c, kind, name),
                detail: prefs.hidden.contains(name) ? tr('Masquée') : (prefs.isHidden(name) ? tr('Masquée (mot-clé)') : null)),
        ];
      },
    ),
  );
}

void _openCategory(BuildContext context, MediaKind kind, String name) {
  void move(BuildContext c, int delta) {
    final list = List.of(c.library.orderedCategories(kind));
    final from = list.indexOf(name);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= list.length) return;
    list.insert(to, list.removeAt(from));
    c.library.updateCategories(kind, (p) => p.order = list);
  }

  _open(
    context,
    TvPanelSpec(
      title: context.library.prefs(kind).displayName(name),
      entries: (context) {
        final hidden = context.library.prefs(kind).isHidden(name);
        return [
          TvEntry(hidden ? tr('Afficher') : tr('Masquer'), (c) => c.library.updateCategories(kind, (p) {
                if (hidden) {
                  p.hidden.remove(name);
                  final lower = name.toLowerCase();
                  p.keywords.removeWhere((k) => k.trim().isNotEmpty && lower.contains(k.trim().toLowerCase()));
                } else {
                  p.hidden.add(name);
                }
              }), icon: hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded),
          TvEntry(tr('Monter'), (c) => move(c, -1), icon: Icons.arrow_upward_rounded),
          TvEntry(tr('Descendre'), (c) => move(c, 1), icon: Icons.arrow_downward_rounded),
        ];
      },
    ),
  );
}

// MARK: Styles d'affichage

String _styleName(InterfaceStyle s) => switch (s) {
      InterfaceStyle.classic => tr('Classique'),
      InterfaceStyle.cinema => tr('Cinéma'),
      InterfaceStyle.tv => tr('TV'),
    };

void _openStyles(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Style d\'affichage'),
      footer: tr('Classique : grille. Cinéma : bannière et rangées. TV : chaîne en plein écran (Direct).'),
      entries: (context) => [
        for (final (kind, label) in [(MediaKind.live, tr('Direct')), (MediaKind.movie, tr('Films')), (MediaKind.series, tr('Séries'))])
          TvEntry(label, (c) {
            final options = [InterfaceStyle.classic, InterfaceStyle.cinema, if (kind == MediaKind.live) InterfaceStyle.tv];
            _choose(c, label, [for (final o in options) (o.name, _styleName(o))], c.settings.interfaceFor(kind).name,
                (v) => c.settings.setInterface(kind, InterfaceStyle.values.firstWhere((x) => x.name == v)));
          }, detail: _styleName(context.settings.interfaceFor(kind))),
        TvEntry(tr('Clavier Kastideo'), (c) {
          _choose(c, tr('Clavier Kastideo'), [('abc', tr('ABC (grille alphabétique)')), ('azerty', 'AZERTY')], c.settings.tvKeyboardLayout,
              (v) => c.settings.setString('tv.keyboard.layout', v));
        }, detail: context.settings.tvKeyboardLayout == 'azerty' ? 'AZERTY' : tr('ABC (grille alphabétique)')),
      ],
    ),
  );
}

// MARK: Page de départ

void _openStartPages(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Page de départ'),
      footer: tr('Ce qui s\'affiche en entrant dans Direct, Films ou Séries.'),
      entries: (context) => [
        for (final (kind, label) in [(MediaKind.live, tr('Direct')), (MediaKind.movie, tr('Films')), (MediaKind.series, tr('Séries'))])
          TvEntry(label, (c) {
            final library = c.library;
            _choose(c, label, [
              ('all', tr('Toutes')),
              ('favorites', tr('Favoris')),
              ('recents', tr('Récents')),
              ('last', tr('Dernière consultée')),
              for (final name in library.categories(kind)) ('cat:$name', library.categoryName(kind, name)),
            ], c.settings.startPage(kind), (v) => c.settings.setString('start.${kind.name}', v));
          }, detail: _startLabel(context, kind)),
      ],
    ),
  );
}

String _startLabel(BuildContext context, MediaKind kind) {
  final mode = context.settings.startPage(kind);
  return switch (mode) {
    'favorites' => tr('Favoris'),
    'recents' => tr('Récents'),
    'last' => tr('Dernière consultée'),
    _ when mode.startsWith('cat:') => context.library.categoryName(kind, mode.substring(4)),
    _ => tr('Toutes'),
  };
}

// MARK: Langue, lecture, guide

void _openLanguage(BuildContext context) {
  _choose(
    context,
    tr('Langue'),
    [('system', tr('Langue du système')), for (final c in L10n.codes) (c, L10n.names[c]!)],
    context.settings.language,
    (v) {
      context.settings.setLanguage(v);
      _toast(context, tr('Le changement s\'applique au prochain lancement de Kastideo.'));
    },
  );
}

void _openPlayback(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Lecture'),
      entries: (context) {
        final s = context.settings;
        return [
          TvEntry(tr('Enchaîner automatiquement l\'épisode suivant d\'une série'), (c) => c.settings.setBool('player.autoNext', !s.autoNextEpisode), detail: _yes(s.autoNextEpisode)),
          TvEntry(tr('Rendu vidéo direct (recommandé)'), (c) => c.settings.setTvDirectRender(!s.tvDirectRender),
              detail: s.tvDirectRender ? tr('Oui · au prochain lancement') : tr('Non')),
          TvEntry(tr('Qualité maximale des chaînes'), (c) => _choose(c, tr('Qualité maximale des chaînes'),
              [('none', tr('Aucune limite')), ('uhd', '4K'), ('fhd', 'Full HD'), ('hd', 'HD'), ('sd', 'SD')], s.maxQuality, (v) => c.settings.setString('quality.max', v)),
              detail: switch (s.maxQuality) { 'uhd' => '4K', 'fhd' => 'Full HD', 'hd' => 'HD', 'sd' => 'SD', _ => tr('Aucune limite') }),
          TvEntry(tr('Sortie audio'), (c) => _choose(c, tr('Sortie audio'),
              [('stereo', tr('Stéréo (recommandé)')), ('auto', tr('Automatique (multicanal)')), ('passthrough', tr('Passthrough Dolby / DTS'))], s.audioOutput, (v) {
            c.settings.setString('audio.output', v);
            c.playback.applyAudioOutput();
          }), detail: switch (s.audioOutput) { 'auto' => tr('Automatique (multicanal)'), 'passthrough' => tr('Passthrough Dolby / DTS'), _ => tr('Stéréo (recommandé)') }),
          TvEntry(tr('Volume du lecteur'), (c) => _choose(c, tr('Volume du lecteur'),
              [for (final v in const [100, 80, 60, 40]) ('$v', '$v %')], '${c.playback.volume.round()}', (v) => c.playback.setVolume(double.parse(v))),
              detail: '${context.playback.volume.round()} %'),
          TvEntry(tr('Diagnostic audio'), (c) => _openAudioDiag(c), icon: Icons.volume_up_rounded),
          TvEntry(tr('Sous-titres'), (c) => openTvSubtitleStyle(c)),
          TvEntry(tr('Revoir une émission (replay)'), (c) => c.settings.setBool('replay.enabled', !s.replayEnabled), detail: _yes(s.replayEnabled)),
          TvEntry(tr('Revenir au direct à la fin d\'un replay'), (c) => c.settings.setBool('replay.returnToLive', !s.replayReturnToLive), detail: _yes(s.replayReturnToLive)),
          TvEntry(tr('Toujours en décodage logiciel'), (c) => c.settings.setSoftwareAlways(!s.softwareAlways), detail: _yes(s.softwareAlways)),
          TvEntry(tr('Relais de flux'), (c) => c.settings.setRelay(!s.relayEnabled), detail: _yes(s.relayEnabled)),
          TvEntry(tr('Forcer IPv4'), (c) => c.settings.setForceIPv4(!s.forceIPv4), detail: _yes(s.forceIPv4)),
          TvEntry(tr('Mise à jour automatique des catalogues'), (c) => c.settings.setAutoRefresh(!s.autoRefresh), detail: _yes(s.autoRefresh)),
        ];
      },
    ),
  );
}

Future<void> _openAudioDiag(BuildContext context) async {
  final playback = context.playback;
  final rows = await playback.audioDiagnostics();
  if (!context.mounted) return;
  _open(
    context,
    TvPanelSpec(
      title: tr('Diagnostic audio'),
      footer: playback.current == null
          ? tr('Lancez une chaîne ou un film, puis rouvrez cette page. Si tout est correct ici mais que rien ne sort : vérifiez le câble HDMI, le volume du téléviseur et la sortie audio de la box (Paramètres Android > Son).')
          : tr('Si le flux et le format envoyé sont corrects mais que rien ne sort : vérifiez le câble HDMI, le volume du téléviseur et la sortie audio de la box (Paramètres Android > Son).'),
      entries: (_) => [for (final r in rows) TvEntry(tr(r.$1), null, detail: tr(r.$2))],
    ),
  );
}

void _openGuide(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Guide TV'),
      entries: (context) {
        final s = context.settings;
        final guide = context.guide;
        return [
          TvEntry(tr('À l\'ouverture du guide'), (c) => _choose(c, tr('À l\'ouverture du guide'), [('now', tr('Maintenant')), ('last', tr('Dernière position'))], s.guideStart,
              (v) => c.settings.setString('guide.start', v)), detail: s.guideStart == 'last' ? tr('Dernière position') : tr('Maintenant')),
          TvEntry(
              tr('Chaînes à l\'ouverture du guide'),
              (c) => _choose(c, tr('Chaînes à l\'ouverture du guide'),
                  [('all', tr('Toutes les chaînes')), ('favorites', tr('Favoris')), ('recents', tr('Récents'))], s.guideChannels,
                  (v) => c.settings.setString('guide.channels', v)),
              detail: switch (s.guideChannels) { 'favorites' => tr('Favoris'), 'recents' => tr('Récents'), _ => tr('Toutes les chaînes') }),
          TvEntry(tr('Guide TV de secours'), (c) => c.guide.setFallbackEnabled(!guide.fallbackEnabled), detail: _yes(guide.fallbackEnabled)),
          TvEntry(tr('Recharger le guide TV'), (c) {
            c.guide.refreshAll();
            _toast(c, tr('Actualisation en cours…'));
          }, icon: Icons.refresh_rounded),
        ];
      },
    ),
  );
}

// MARK: Clé TMDB

void _editTmdb(BuildContext context) {
  _push(
    context,
    TvTextPage(
      title: tr('Clé TMDB'),
      hint: tr('Collez ou saisissez la clé API TMDB'),
      initial: context.settings.tmdbKey,
      onSave: (text) async {
        await context.settings.setTMDBKey(text);
      },
    ),
  );
}

/// Saisie d'un texte avec le clavier de la télévision : OK sur le champ saisit, puis OK sur Enregistrer.
class TvTextPage extends StatefulWidget {
  const TvTextPage({super.key, required this.title, required this.hint, required this.initial, required this.onSave});
  final String title;
  final String hint;
  final String initial;
  final Future<void> Function(String text) onSave;

  @override
  State<TvTextPage> createState() => _TvTextPageState();
}

class _TvTextPageState extends State<TvTextPage> with TvKeys<TvTextPage> {
  late final _controller = TextEditingController(text: widget.initial);
  final _field = FocusNode();
  int _index = 0; // 0 champ, 1 enregistrer

  @override
  void initState() {
    super.initState();
    startTvKeys();
  }

  @override
  void dispose() {
    stopTvKeys();
    _controller.dispose();
    _field.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await widget.onSave(_controller.text);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  bool onTvKey(TvKey key) {
    if (_field.hasFocus) return false;
    setState(() {
      switch (key) {
        case TvKey.up:
          _index = 0;
        case TvKey.down:
          _index = 1;
        case TvKey.ok:
          if (_index == 0) {
            tvEditText(context, _controller, _field, title: widget.title, hint: widget.hint, onDone: (_) {
              if (mounted) setState(() => _index = 1);
            });
          } else {
            _save();
          }
        default:
          break;
      }
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return TvBackground(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(120, 50, 120, 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: kTextD(42, weight: FontWeight.w800)),
          const SizedBox(height: 28),
          TvFocusBox(
            selected: _index == 0,
            radius: 18,
            child: Container(
              height: 82,
              padding: const EdgeInsets.symmetric(horizontal: 28),
              color: Colors.white.withValues(alpha: 0.13),
              child: Focus(
                onKeyEvent: (node, event) {
                  if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    _field.unfocus();
                    setState(() => _index = 1);
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: TextField(
                  controller: _controller,
                  focusNode: _field,
                  style: kTextD(24),
                  cursorColor: KPalette.orange,
                  decoration: InputDecoration(border: InputBorder.none, hintText: widget.hint, hintStyle: kTextD(22, color: Colors.white38)),
                  onSubmitted: (_) {
                    _field.unfocus();
                    setState(() => _index = 1);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TvFocusBox(
            selected: _index == 1,
            radius: 18,
            child: Container(
              height: 82,
              alignment: Alignment.center,
              color: Colors.white.withValues(alpha: 0.13),
              child: Text(tr('Enregistrer'), style: kTextD(24, weight: FontWeight.w700)),
            ),
          ),
          const Spacer(),
          const TvHints(items: [('OK', 'Choisir'), ('▲ ▼', 'Se déplacer'), ('Retour', 'Revenir')]),
        ]),
      ),
    );
  }
}

// MARK: Contenus adultes et code PIN

Future<String?> _askPin(BuildContext context, String title) => Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => TvPinPage(title: title)));

Future<bool> _verifyPin(BuildContext context) async {
  final library = context.library;
  if (!library.hasAdultPin) return true;
  final pin = await _askPin(context, tr('Code PIN'));
  if (pin == null) return false;
  if (library.checkAdultPin(pin)) return true;
  if (context.mounted) _toast(context, tr('Code PIN incorrect'));
  return false;
}

void _openAdult(BuildContext context) {
  _open(
    context,
    TvPanelSpec(
      title: tr('Contenus adultes'),
      footer: tr('Chaînes et contenus « |XX| » ou rangés dans une catégorie adulte. Un code PIN à 4 chiffres, facultatif, protège ce réglage.'),
      entries: (context) => [
        TvEntry(tr('Afficher les contenus adultes'), (c) async {
          final library = c.library;
          if (await _verifyPin(c)) library.setShowAdult(!library.showAdult);
        }, detail: _yes(context.library.showAdult)),
        TvEntry(tr('Code PIN'), (c) async {
          final library = c.library;
          if (library.hasAdultPin) {
            if (!await _verifyPin(c) || !c.mounted) return;
            _open(c, TvPanelSpec(title: tr('Code PIN'), entries: (_) => [
              TvEntry(tr('Modifier le code'), (c2) async {
                TvPanelHost.close(c2);
                if (c2.mounted) await _newPin(c2);
              }),
              TvEntry(tr('Supprimer le code'), (c2) {
                library.setAdultPin(null);
                TvPanelHost.close(c2);
              }),
            ]));
          } else {
            await _newPin(c);
          }
        }, detail: context.library.hasAdultPin ? tr('Activé') : tr('Désactivé')),
      ],
    ),
  );
}

Future<void> _newPin(BuildContext context) async {
  final library = context.library;
  final first = await _askPin(context, tr('Nouveau code PIN (4 chiffres)'));
  if (first == null || !context.mounted) return;
  final again = await _askPin(context, tr('Confirmez le code PIN'));
  if (again == null || !context.mounted) return;
  if (first != again) {
    _toast(context, tr('Les deux codes sont différents'));
    return;
  }
  library.setAdultPin(first);
}

/// Saisie d'un code à 4 chiffres à la télécommande : ▲ ▼ changent le chiffre, ◀ ▶ changent de case, OK valide.
class TvPinPage extends StatefulWidget {
  const TvPinPage({super.key, required this.title});
  final String title;

  @override
  State<TvPinPage> createState() => _TvPinPageState();
}

class _TvPinPageState extends State<TvPinPage> with TvKeys<TvPinPage> {
  final _digits = [0, 0, 0, 0];
  int _pos = 0;

  @override
  void initState() {
    super.initState();
    startTvKeys();
    HardwareKeyboard.instance.addHandler(_digitKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_digitKey);
    stopTvKeys();
    super.dispose();
  }

  static const _digitKeys = [
    (LogicalKeyboardKey.digit0, LogicalKeyboardKey.numpad0),
    (LogicalKeyboardKey.digit1, LogicalKeyboardKey.numpad1),
    (LogicalKeyboardKey.digit2, LogicalKeyboardKey.numpad2),
    (LogicalKeyboardKey.digit3, LogicalKeyboardKey.numpad3),
    (LogicalKeyboardKey.digit4, LogicalKeyboardKey.numpad4),
    (LogicalKeyboardKey.digit5, LogicalKeyboardKey.numpad5),
    (LogicalKeyboardKey.digit6, LogicalKeyboardKey.numpad6),
    (LogicalKeyboardKey.digit7, LogicalKeyboardKey.numpad7),
    (LogicalKeyboardKey.digit8, LogicalKeyboardKey.numpad8),
    (LogicalKeyboardKey.digit9, LogicalKeyboardKey.numpad9),
  ];

  /// Pavé numérique de la télécommande : le chiffre remplit la case, la saisie avance et valide à la 4e.
  bool _digitKey(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    final n = _digitKeys.indexWhere((k) => k.$1 == event.logicalKey || k.$2 == event.logicalKey);
    if (n < 0) return false;
    setState(() => _digits[_pos] = n);
    if (_pos < 3) {
      setState(() => _pos++);
    } else {
      Navigator.of(context).pop(_digits.join());
    }
    return true;
  }

  @override
  bool onTvKey(TvKey key) {
    setState(() {
      switch (key) {
        case TvKey.up:
          _digits[_pos] = (_digits[_pos] + 1) % 10;
        case TvKey.down:
          _digits[_pos] = (_digits[_pos] + 9) % 10;
        case TvKey.left:
          if (_pos > 0) _pos--;
        case TvKey.right:
          if (_pos < 3) _pos++;
        case TvKey.ok:
          if (_pos < 3) {
            _pos++;
          } else {
            Navigator.of(context).pop(_digits.join());
          }
        case TvKey.menu:
          break;
      }
    });
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return TvBackground(
      child: Column(children: [
        Expanded(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.title, style: kTextD(40, weight: FontWeight.w800)),
              const SizedBox(height: 36),
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: TvFocusBox(
                      selected: i == _pos,
                      radius: 18,
                      child: Container(
                        width: 100,
                        height: 120,
                        alignment: Alignment.center,
                        color: Colors.white.withValues(alpha: 0.13),
                        child: Text(i == _pos ? '${_digits[i]}' : (i < _pos ? '●' : '○'), style: kTextD(54, weight: FontWeight.w800)),
                      ),
                    ),
                  ),
              ]),
            ]),
          ),
        ),
        const Padding(padding: EdgeInsets.only(bottom: 14), child: TvHints(items: [('0-9', 'Saisir le code'), ('▲ ▼', 'Changer le chiffre'), ('◀ ▶', 'Changer de case'), ('OK', 'Valider'), ('Retour', 'Annuler')])),
      ]),
    );
  }
}

// MARK: Enregistrements

Future<void> _openRecordings(BuildContext context) async {
  final volumes = await storageVolumes();
  if (!context.mounted) return;
  String minutes(int m) => m == 0 ? tr('Sans limite') : (m < 60 ? '$m min' : '${m ~/ 60} h');
  String days(int d) => d == 0 ? tr('Toujours') : '$d ${tr('jours')}';
  String volumeName(StorageVolume v) => v.removable ? v.label : tr('Mémoire interne');
  _open(
    context,
    TvPanelSpec(
      title: tr('Enregistrements'),
      footer: context.recordings.folder,
      entries: (context) {
        final s = context.settings;
        final current = context.recordings.folder;
        final where = volumes.where((v) => v.path == current).firstOrNull;
        return [
          TvEntry(tr('Voir les enregistrements'), (c) => openTvRecordings(c), icon: Icons.video_library_rounded),
          TvEntry(tr('Support de stockage'), (c) {
            _open(
              c,
              TvPanelSpec(
                title: tr('Support de stockage'),
                footer: tr('Les enregistrements sont placés dans le dossier Kastideo du support choisi (clé USB, disque, carte SD).'),
                entries: (_) => [
                  TvEntry(tr('Par défaut (dossier Vidéos)'), (c) {
                    c.settings.setString('recordings.folder', '');
                    c.recordings.scanFiles();
                    TvPanelHost.close(c);
                  }, icon: s.recordingsFolder.isEmpty ? Icons.check_circle_rounded : Icons.circle_outlined),
                  for (final v in volumes)
                    TvEntry(volumeName(v), (c) {
                      c.settings.setString('recordings.folder', v.path);
                      c.recordings.scanFiles();
                      TvPanelHost.close(c);
                    }, detail: v.freeBytes == null ? null : '${sizeText(v.freeBytes!)} ${tr('libres')}', icon: v.path == current ? Icons.check_circle_rounded : Icons.circle_outlined),
                  if (volumes.isEmpty) TvEntry(tr('Aucun support détecté'), null, icon: Icons.info_outline_rounded),
                ],
              ),
            );
          }, detail: where != null ? volumeName(where) : (s.recordingsFolder.isEmpty ? tr('Par défaut') : tr('Personnalisé'))),
          TvEntry(tr('Durée par défaut'), (c) => _choose(c, tr('Durée par défaut'), [for (final m in const [30, 60, 120, 180, 240, 0]) ('$m', minutes(m))], '${s.recordingDefaultMinutes}',
              (v) => c.settings.setInt('recordings.defaultMinutes', int.parse(v))), detail: minutes(s.recordingDefaultMinutes)),
          TvEntry(tr('Format des fichiers'), (c) => _choose(c, tr('Format des fichiers'), [('mkv', 'MKV'), ('ts', 'TS')], s.recordingFormat, (v) => c.settings.setString('recordings.format', v)),
              detail: s.recordingFormat.toUpperCase()),
          TvEntry(tr('Supprimer les anciens après'), (c) => _choose(c, tr('Supprimer les anciens après'), [for (final d in const [0, 7, 15, 30, 90]) ('$d', days(d))], '${s.recordingsKeepDays}',
              (v) {
            c.settings.setInt('recordings.keepDays', int.parse(v));
            c.recordings.scanFiles();
          }), detail: days(s.recordingsKeepDays)),
          TvEntry(tr('Espace maximal'), (c) => _choose(c, tr('Espace maximal'), [for (final g in const [0, 10, 20, 50, 100]) ('$g', g == 0 ? tr('Sans limite') : '$g ${tr('Go')}')], '${s.recordingsMaxGB}',
              (v) {
            c.settings.setInt('recordings.maxGB', int.parse(v));
            c.recordings.scanFiles();
          }), detail: s.recordingsMaxGB == 0 ? tr('Sans limite') : '${s.recordingsMaxGB} ${tr('Go')}'),
        ];
      },
    ),
  );
}

// MARK: Sous-titres

/// Taille, couleur et position des sous-titres (réglages mémorisés, appliqués tout de suite) et décalage de la lecture en cours.
void openTvSubtitleStyle(BuildContext context) {
  final playback = context.playback;
  const colors = [('#FFFFFF', 'Blanc'), ('#FFE066', 'Jaune'), ('#7FE9FF', 'Cyan'), ('#9BFF9B', 'Vert')];
  const sizes = [0.7, 0.85, 1.0, 1.25, 1.5, 2.0];
  const positions = [(100, 'Bas'), (92, 'Un peu plus haut'), (84, 'Plus haut'), (70, 'Milieu bas')];
  void apply(BuildContext c) => playback.applySubtitleStyle();
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => TvMenuPage(
      title: tr('Sous-titres'),
      footer: tr('Les sous-titres ne s\'affichent pas en rendu vidéo direct (Réglages > Lecture).'),
      entries: (c) {
        final s = c.settings;
        return [
          TvEntry(tr('Au démarrage'), (c) => _choose(c, tr('Au démarrage'),
              [('off', tr('Aucun sous-titre')), ('ui', tr('Langue de l\'interface')), ('auto', tr('Automatique'))], s.subStart, (v) => c.settings.setString('sub.start', v)),
              detail: switch (s.subStart) { 'ui' => tr('Langue de l\'interface'), 'auto' => tr('Automatique'), _ => tr('Aucun sous-titre') }),
          TvEntry(tr('Taille'), (c) {
            final i = sizes.indexWhere((x) => x >= s.subScale - 0.01);
            c.settings.setDouble('sub.scale', sizes[((i < 0 ? 2 : i) + 1) % sizes.length]);
            apply(c);
          }, detail: '${(s.subScale * 100).round()} %'),
          TvEntry(tr('Couleur'), (c) {
            final i = colors.indexWhere((x) => x.$1 == s.subColor);
            c.settings.setString('sub.color', colors[((i < 0 ? 0 : i) + 1) % colors.length].$1);
            apply(c);
          }, detail: tr(colors.firstWhere((x) => x.$1 == s.subColor, orElse: () => colors.first).$2)),
          TvEntry(tr('Position'), (c) {
            final i = positions.indexWhere((x) => x.$1 == s.subPos);
            c.settings.setInt('sub.pos', positions[((i < 0 ? 0 : i) + 1) % positions.length].$1);
            apply(c);
          }, detail: tr(positions.firstWhere((x) => x.$1 == s.subPos, orElse: () => positions.first).$2)),
          if (playback.current != null) ...[
            TvEntry(tr('Décalage : plus tôt (−0,5 s)'), (c) => playback.setSubDelay(playback.subDelay - 0.5), detail: '${playback.subDelay} s'),
            TvEntry(tr('Décalage : plus tard (+0,5 s)'), (c) => playback.setSubDelay(playback.subDelay + 0.5), detail: '${playback.subDelay} s'),
            TvEntry(tr('Décalage : remettre à zéro'), (c) => playback.setSubDelay(0)),
          ],
        ];
      },
    ),
  ));
}
