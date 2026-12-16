import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'city_common.dart';

export 'city_common.dart';
export 'city_sheet.dart';

/// Ouvre le détail d'une actu (`news`), d'un événement (`event`) ou d'une
/// fiche thématique (`page`).
void openCityContent(BuildContext context, String kind, String docId) =>
    context.pushNamed(
      CityContentDetailWidget.routeName,
      queryParameters: {'kind': kind, 'docId': docId},
    );

/// Rangée « Accès rapides » : Signaler, Carte, Annonces, Agenda.
class CityQuickAccess extends StatelessWidget {
  const CityQuickAccess({
    super.key,
    required this.onReport,
    required this.onAgenda,
  });
  final VoidCallback onReport;
  final VoidCallback onAgenda;

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, VoidCallback)>[
      (Icons.campaign_outlined, 'home_qa_report', onReport),
      (Icons.map_outlined, 'home_qa_map',
          () => context.goNamed(MapPageWidget.routeName)),
      (Icons.how_to_vote_outlined, 'home_qa_announcements',
          () => context.pushNamed(AnnouncementsListWidget.routeName)),
      (Icons.event_outlined, 'home_qa_agenda', onAgenda),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          for (final (icon, key, onTap) in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: kCityGreen.withOpacity(0.12),
                            child: Icon(icon, color: kCityGreen, size: 22),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(context, key),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.readexPro(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kCityText),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carrousel des dernières actualités de la ville.
class CityNewsCarousel extends StatelessWidget {
  const CityNewsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    final city = currentCityName();
    final header = CitySectionHeader(
      title: tr(context, 'home_city_news'),
      onSeeAll: () => context.pushNamed(CityNewsListWidget.routeName),
    );
    if (city.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          CityEmptyState(
              icon: Icons.newspaper,
              message: cityEmptyMessage(context, 'home_no_news')),
        ],
      );
    }
    // Rubrique masquée tant que la ville n'a aucune actu (flux RSS ou
    // publication de l'équipe).
    return StreamBuilder<List<CityNewsRecord>>(
      stream: queryCityNewsRecord(city: currentCityKey(), limit: 8),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final news = snapshot.data!;
        if (news.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: news.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _NewsCard(news: news[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.news});
  final CityNewsRecord news;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openCityContent(context, 'news', news.reference.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CityImage(
                  url: news.imageUrl,
                  height: 120,
                  width: 240,
                  icon: Icons.newspaper),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmtDate(context, news.publishedAt, 'd MMMM y'),
                      style: GoogleFonts.readexPro(
                          fontSize: 11,
                          color: kCityGreen,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      news.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: kCityText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Les prochains événements de la ville.
class CityAgendaPreview extends StatelessWidget {
  const CityAgendaPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final city = currentCityName();
    final header = CitySectionHeader(
      title: tr(context, 'home_agenda'),
      onSeeAll: () => context.pushNamed(CityEventsListWidget.routeName),
    );
    if (city.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          CityEmptyState(
              icon: Icons.event_outlined,
              message: cityEmptyMessage(context, 'home_no_events')),
        ],
      );
    }
    // Rubrique masquée tant que la ville n'a aucun événement à venir.
    return StreamBuilder<List<CityEventsRecord>>(
      stream: queryCityEventsRecord(city: currentCityKey(), limit: 5),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final events = snapshot.data!;
        if (events.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            for (final e in events) CityEventTile(event: e),
            const SizedBox(height: 6),
          ],
        );
      },
    );
  }
}

/// Ligne d'agenda : pastille de date, titre, heure et lieu.
class CityEventTile extends StatelessWidget {
  const CityEventTile({super.key, required this.event});
  final CityEventsRecord event;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      if (event.timeLabel.isNotEmpty)
        event.timeLabel
      else if (hasTime(event.startAt))
        fmtDate(context, event.startAt, 'HH:mm'),
      if (event.endAt != null)
        '${tr(context, 'home_until')} ${fmtDate(context, event.endAt, 'd MMMM')}',
      if (event.locationName.isNotEmpty) event.locationName,
    ].join(' · ');
    return CityListTile(
      title: event.title,
      subtitle: subtitle,
      // Visuel de l'événement avec la date en surimpression.
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 76,
          height: 76,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CityImage(
                  url: event.imageUrl, width: 76, height: 76, icon: Icons.event),
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: const BoxDecoration(
                    color: kCityGreen,
                    borderRadius:
                        BorderRadius.only(topRight: Radius.circular(8)),
                  ),
                  child: Text(
                    fmtDate(context, event.startAt, 'd MMM'),
                    style: GoogleFonts.readexPro(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      onTap: () => openCityContent(context, 'event', event.reference.id),
    );
  }
}

/// Grille des thématiques (Démarches, Découvrir, Culture…).
class CityThemesGrid extends StatelessWidget {
  const CityThemesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CitySectionHeader(title: tr(context, 'home_themes')),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1,
            children: [
              for (final t in kCityThemes)
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => t.id == 'deplacer'
                        ? context.pushNamed(CityMobilityPageWidget.routeName)
                        : t.id == 'sport'
                        ? context.pushNamed(CitySportPageWidget.routeName)
                        : t.id == 'jeunesse'
                        ? context.pushNamed(CityYouthPageWidget.routeName)
                        : t.id == 'culture'
                        ? context.pushNamed(CityCulturePageWidget.routeName)
                        : context.pushNamed(
                            CityThemePageWidget.routeName,
                            queryParameters: {'theme': t.id},
                          ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: t.color.withOpacity(0.12),
                            child: Icon(t.icon, color: t.color, size: 24),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tr(context, t.labelKey),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.readexPro(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kCityText),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
