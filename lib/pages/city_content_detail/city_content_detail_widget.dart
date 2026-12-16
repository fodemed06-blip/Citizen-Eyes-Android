import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import '/pages/my_space/my_space_buttons.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Détail d'une actualité (`news`), d'un événement (`event`) ou d'une fiche
/// thématique (`page`).
class CityContentDetailWidget extends StatelessWidget {
  const CityContentDetailWidget({super.key, this.kind, this.docId});

  final String? kind;
  final String? docId;

  static String routeName = 'CityContentDetail';
  static String routePath = '/cityContent';

  CollectionReference get _collection => switch (kind) {
        'event' => CityEventsRecord.collection,
        'page' => CityPagesRecord.collection,
        _ => CityNewsRecord.collection,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCityBg,
      body: (docId ?? '').isEmpty
          ? const SizedBox.shrink()
          : StreamBuilder<DocumentSnapshot>(
              stream: _collection.doc(docId).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CityLoader();
                if (!snapshot.data!.exists) {
                  return Scaffold(
                    backgroundColor: kCityBg,
                    appBar: cityAppBar(context, ''),
                    body: CityEmptyState(
                        icon: Icons.search_off,
                        message: tr(context, 'home_content_missing')),
                  );
                }
                return _buildContent(context, snapshot.data!);
              },
            ),
    );
  }

  Widget _buildContent(BuildContext context, DocumentSnapshot snap) {
    String title, body, imageUrl;
    var summary = '';
    var tags = const <String>[];
    var practical = const <({String label, String value})>[];
    final meta = <(IconData, String)>[];
    final actions = <_Action>[];
    CityEventsRecord? event;

    switch (kind) {
      case 'event':
        final e = CityEventsRecord.fromSnapshot(snap);
        event = e;
        title = e.title;
        body = e.description;
        imageUrl = e.imageUrl;
        summary = e.summary;
        tags = e.tags;
        practical = e.practicalInfo;

        // Date(s), horaire, lieu.
        if (e.endAt != null) {
          meta.add((
            Icons.event,
            '${tr(context, 'event_from')} ${fmtDate(context, e.startAt, 'EEEE d MMMM')} '
                '${tr(context, 'event_to')} ${fmtDate(context, e.endAt, 'EEEE d MMMM y')}'
          ));
        } else {
          meta.add((Icons.event, _cap(fmtDate(context, e.startAt, 'EEEE d MMMM y'))));
        }
        final time = e.timeLabel.isNotEmpty
            ? e.timeLabel
            : (hasTime(e.startAt) ? fmtDate(context, e.startAt, 'HH:mm') : '');
        if (time.isNotEmpty) meta.add((Icons.schedule, time));
        if (e.locationName.isNotEmpty) meta.add((Icons.place, e.locationName));

        // Actions (seulement si l'info existe).
        if (e.ticketUrl.isNotEmpty) {
          actions.add(_Action(Icons.confirmation_number_outlined,
              tr(context, 'event_book'), e.ticketUrl, primary: true));
        }
        if (e.phone.isNotEmpty) {
          actions.add(_Action(Icons.call_outlined, tr(context, 'event_call'),
              'tel:${e.phone.replaceAll(' ', '')}'));
        }
        if (e.email.isNotEmpty) {
          actions.add(_Action(
              Icons.mail_outline, tr(context, 'event_email'), 'mailto:${e.email}'));
        }
        if (e.videoUrl.isNotEmpty) {
          actions.add(_Action(Icons.play_circle_outline,
              tr(context, 'event_video'), e.videoUrl));
        }
        if (e.locationName.isNotEmpty) {
          final q = Uri.encodeComponent(
              e.locationName.toLowerCase().contains(e.city.toLowerCase())
                  ? e.locationName
                  : '${e.locationName}, ${e.city}');
          actions.add(_Action(Icons.directions_outlined,
              tr(context, 'event_directions'),
              'https://www.google.com/maps/search/?api=1&query=$q'));
        }
        final site = e.pageUrl.isNotEmpty ? e.pageUrl : e.linkUrl;
        if (site.isNotEmpty) {
          actions.add(_Action(
              Icons.open_in_new, tr(context, 'event_see_site'), site));
        }
      case 'page':
        final p = CityPagesRecord.fromSnapshot(snap);
        title = p.title;
        body = p.body.isNotEmpty ? p.body : p.summary;
        imageUrl = p.imageUrl;
        final t = cityThemeById(p.theme);
        meta.add((t.icon, tr(context, t.labelKey)));
        if (p.linkUrl.isNotEmpty) {
          actions.add(_Action(Icons.open_in_new, tr(context, 'home_learn_more'),
              p.linkUrl, primary: true));
        }
      default:
        final n = CityNewsRecord.fromSnapshot(snap);
        title = n.title;
        body = n.body.isNotEmpty ? n.body : n.summary;
        imageUrl = n.imageUrl;
        meta.add((Icons.calendar_today,
            fmtDate(context, n.publishedAt, 'd MMMM y')));
        if (n.linkUrl.isNotEmpty) {
          actions.add(_Action(Icons.open_in_new, tr(context, 'home_learn_more'),
              n.linkUrl, primary: true));
        }
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 240,
          backgroundColor: kCityGreen,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            background: CityImage(url: imageUrl, height: 280),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (tags.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final t in tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: kCityGreen.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            t,
                            style: GoogleFonts.readexPro(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kCityGreen),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  title,
                  style: GoogleFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: kCityText),
                ),
                const SizedBox(height: 14),
                // Bloc infos : date, horaire, lieu…
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (final (icon, text) in meta)
                        if (text.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(icon, size: 18, color: kCityGreen),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: GoogleFonts.readexPro(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: kCityText),
                                  ),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _ActionsBar(actions: actions),
                ],
                // Garder dans « Mon espace » et ajouter à l'agenda du téléphone.
                if (event != null) ...[
                  const SizedBox(height: 10),
                  MySpaceEventButtons(event: event),
                ],
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    summary,
                    style: GoogleFonts.readexPro(
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                        color: kCityText),
                  ),
                ],
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    body,
                    style: GoogleFonts.readexPro(
                        fontSize: 15, height: 1.6, color: kCityText),
                  ),
                ],
                if (practical.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _PracticalInfo(items: practical),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// Un bouton d'action vers un lien externe (billetterie, appel, vidéo…).
class _Action {
  const _Action(this.icon, this.label, this.url, {this.primary = false});
  final IconData icon;
  final String label;
  final String url;
  final bool primary;
}

/// Ouvre un lien hors de l'appli (nouvel onglet sur le web, navigateur ou
/// application dédiée sur téléphone). Les sites des mairies interdisent
/// l'affichage dans une page intégrée (X-Frame-Options).
Future<void> _open(BuildContext context, String url) async {
  try {
    await launchURL(url);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'event_open_error'))),
      );
    }
  }
}

class _ActionsBar extends StatelessWidget {
  const _ActionsBar({required this.actions});
  final List<_Action> actions;

  @override
  Widget build(BuildContext context) {
    final primary = actions.where((a) => a.primary).toList();
    final others = actions.where((a) => !a.primary).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in primary)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ElevatedButton.icon(
              onPressed: () => _open(context, a.url),
              icon: Icon(a.icon, size: 20),
              label: Text(a.label),
              style: ElevatedButton.styleFrom(
                backgroundColor: kCityGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: GoogleFonts.readexPro(
                    fontSize: 15, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        if (others.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in others)
                OutlinedButton.icon(
                  onPressed: () => _open(context, a.url),
                  icon: Icon(a.icon, size: 18),
                  label: Text(a.label),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kCityGreen,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: kCityGreen.withOpacity(0.35)),
                    textStyle: GoogleFonts.readexPro(
                        fontSize: 13, fontWeight: FontWeight.w500),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Encadré « Informations pratiques » (tarif, billetterie, renseignements…).
class _PracticalInfo extends StatelessWidget {
  const _PracticalInfo({required this.items});
  final List<({String label, String value})> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: kCityGreen, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: kCityGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                tr(context, 'event_practical'),
                style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: kCityText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final i in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                    text: '${i.label} : ',
                    style: GoogleFonts.readexPro(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kCityText),
                  ),
                  TextSpan(
                    text: i.value,
                    style: GoogleFonts.readexPro(
                        fontSize: 14, height: 1.5, color: kCityText),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
