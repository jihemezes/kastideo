import 'package:flutter/material.dart';

import '../app_state.dart';
import '../core/epg.dart';
import '../core/models.dart';
import '../l10n.dart';
import '../theme.dart';
import 'themes_view.dart' show timeRange;
import 'widgets.dart';

/// Page « Replay » : chaînes avec archive, puis jours (jusqu'à 14), puis programmes revisionnables.
/// Le guide XMLTV est complété par l'archive du fournisseur (Xtream get_simple_data_table).
Future<void> openReplay(BuildContext context) {
  final host = context;
  return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _ReplayChannelsPage(host: host)));
}

/// Au moins une chaîne a un replay (affiche l'accès « Replay »).
bool hasReplayChannels(BuildContext context) {
  final library = context.library;
  return library.items(MediaKind.live).any((i) => library.replayDays(i) > 0);
}

class _ReplayChannelsPage extends StatefulWidget {
  const _ReplayChannelsPage({required this.host});
  final BuildContext host;

  @override
  State<_ReplayChannelsPage> createState() => _ReplayChannelsPageState();
}

class _ReplayChannelsPageState extends State<_ReplayChannelsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    final q = _search.text.trim().toLowerCase();
    final channels = [
      for (final i in library.items(MediaKind.live))
        if (library.replayDays(i) > 0 && (q.isEmpty || i.name.toLowerCase().contains(q))) i,
    ];
    return Scaffold(
      backgroundColor: KPalette.window,
      appBar: AppBar(title: Text(tr('Replay')), backgroundColor: KPalette.window),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            controller: _search,
            decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search_rounded), hintText: tr('Rechercher une chaîne')),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: channels.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                        tr('Aucune chaîne avec replay. Le replay dépend de votre fournisseur (chaînes marquées « archive » dans un abonnement Xtream Codes) et du réglage Replay.'),
                        textAlign: TextAlign.center,
                        style: kText(13, color: KPalette.secondaryText)),
                  ),
                )
              : ListView.builder(
                  itemCount: channels.length,
                  itemBuilder: (context, i) {
                    final c = channels[i];
                    return ListTile(
                      leading: LogoView(url: c.logo, name: c.name, size: 40),
                      title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${tr('Replay')} ${library.replayDays(c)} ${tr('jours')}'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => _ReplayChannelPage(channel: c, host: widget.host))),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}

class _ReplayChannelPage extends StatefulWidget {
  const _ReplayChannelPage({required this.channel, required this.host});
  final MediaItem channel;
  final BuildContext host;

  @override
  State<_ReplayChannelPage> createState() => _ReplayChannelPageState();
}

class _ReplayChannelPageState extends State<_ReplayChannelPage> {
  int _day = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    context.guide.loadArchive(widget.channel, context.library).whenComplete(() {
      if (mounted) setState(() => _loading = false);
    });
  }

  String _label(int offset) {
    if (offset == 0) return tr("Aujourd'hui");
    if (offset == 1) return tr('Hier');
    final d = DateTime.now().subtract(Duration(days: offset));
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    final c = widget.channel;
    final days = library.replayDays(c).clamp(1, 14);
    return ListenableBuilder(
      listenable: context.guide,
      builder: (context, _) {
        final day = DateTime.now().subtract(Duration(days: _day));
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final List<Programme> list = [
          for (final p in context.guide.programmesOf(c))
            if (p.start.year == day.year && p.start.month == day.month && p.start.day == day.day && library.canReplay(c, p.startS, nowS: now)) p,
        ].reversed.toList();
        return Scaffold(
          backgroundColor: KPalette.window,
          appBar: AppBar(title: Text(c.name), backgroundColor: KPalette.window),
          body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var d = 0; d < days; d++)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(label: Text(_label(d)), selected: _day == d, onSelected: (_) => setState(() => _day = d)),
                    ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        if (_loading) const CircularProgressIndicator(),
                        const SizedBox(height: 10),
                        Text(_loading ? tr("Chargement de l'archive du fournisseur…") : tr('Aucun programme revisionnable ce jour-là.'),
                            style: kText(13, color: KPalette.secondaryText)),
                      ]),
                    )
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final p = list[i];
                        return ListTile(
                          leading: const Icon(Icons.replay_rounded, color: KPalette.orange),
                          title: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${timeRange(p)}${p.desc == null ? '' : '\n${p.desc}'}', maxLines: 3, overflow: TextOverflow.ellipsis),
                          onTap: () {
                            Navigator.of(context).popUntil((r) => r.isFirst);
                            watchReplay(widget.host, c, p);
                          },
                        );
                      },
                    ),
            ),
          ]),
        );
      },
    );
  }
}
