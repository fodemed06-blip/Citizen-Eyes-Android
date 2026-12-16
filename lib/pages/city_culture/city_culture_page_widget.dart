import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'culture_data.dart';

/// Écran « Culture & découverte » (fusion des thèmes Découvrir et Culture) :
/// billetterie, agenda, carte, lieux culturels, patrimoine et nature,
/// vivre à Maurepas, actus (façon Neocity View).
class CityCulturePageWidget extends StatefulWidget {
  const CityCulturePageWidget({super.key});

  static String routeName = 'CityCulturePage';
  static String routePath = '/cityCulture';

  @override
  State<CityCulturePageWidget> createState() => _CityCulturePageState();
}

/// Couleur, icône, teinte de marqueur et libellé de chaque type de lieu.
const _style = <CultureType, (Color, IconData, double, String)>{
  CultureType.culture: (Color(0xFFB87365), Icons.theater_comedy_outlined, gm.BitmapDescriptor.hueOrange, 'culture_type_culture'),
  CultureType.patrimoine: (Color(0xFF1F3E5B), Icons.castle_outlined, gm.BitmapDescriptor.hueAzure, 'culture_type_patrimoine'),
  CultureType.nature: (Color(0xFF2D6A4F), Icons.park_outlined, gm.BitmapDescriptor.hueGreen, 'culture_type_nature'),
  CultureType.pratique: (Color(0xFF7B2D8E), Icons.storefront_outlined, gm.BitmapDescriptor.hueViolet, 'culture_type_pratique'),
};

class _CityCulturePageState extends State<CityCulturePageWidget> {
  final _agendaKey = GlobalKey();
  final _venuesKey = GlobalKey();
  final _discoverKey = GlobalKey();

  final Set<CultureType> _filters = CultureType.values.toSet();

  /// Filtre de la rubrique « Découvrir » : patrimoine ou nature.
  CultureType _discover = CultureType.patrimoine;

  @override
  Widget build(BuildContext context) {
    final data = kCityCulture[currentCityKey()];
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'theme_culture_discover')),
      body: data == null
          ? ListView(children: [
              CityEmptyState(
                  icon: Icons.theater_comedy_outlined,
                  message: cityEmptyMessage(context, 'theme_soon')),
            ])
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ticketBanner(context, data),
                  CityQuickRow(items: [
                    (Icons.event_outlined, tr(context, 'home_agenda'), () => cityScrollTo(_agendaKey)),
                    (Icons.theater_comedy_outlined, tr(context, 'culture_quick_venues'), () => cityScrollTo(_venuesKey)),
                    (Icons.castle_outlined, tr(context, 'culture_type_patrimoine'), () {
                      setState(() => _discover = CultureType.patrimoine);
                      cityScrollTo(_discoverKey);
                    }),
                    (Icons.park_outlined, tr(context, 'culture_type_nature'), () {
                      setState(() => _discover = CultureType.nature);
                      cityScrollTo(_discoverKey);
                    }),
                  ]),
                  _agendaSection(context),
                  _section(null, 'culture_map', _mapSection(context, data)),
                  _section(_venuesKey, 'culture_venues', _venuesSection(context, data)),
                  _section(_discoverKey, 'culture_discover', _discoverSection(context, data)),
                  _section(null, 'culture_living', _placesList(context, data, CultureType.pratique)),
                  _section(null, 'culture_news', _newsSection(context)),
                  _section(null, 'mobility_practical', _pagesSection(context)),
                ],
              ),
            ),
    );
  }

  Widget _section(GlobalKey? key, String titleKey, Widget child) => Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          CitySectionHeader(title: tr(context, titleKey)),
          child,
        ],
      );

  // ── Billetterie ───────────────────────────────────────────────────────────
  Widget _ticketBanner(BuildContext context, CityCulture data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: const Color(0xFFB87365),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => launchURL(data.ticketingUrl),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.confirmation_number_outlined,
                      color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(context, 'culture_ticket_title'),
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(tr(context, 'culture_ticket_text'),
                          style: GoogleFonts.readexPro(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.85))),
                    ],
                  ),
                ),
                const Icon(Icons.open_in_new, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Agenda ────────────────────────────────────────────────────────────────
  Widget _agendaSection(BuildContext context) {
    return Column(
      key: _agendaKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        CitySectionHeader(
          title: tr(context, 'culture_agenda'),
          onSeeAll: () => context.pushNamed(CityEventsListWidget.routeName),
        ),
        StreamBuilder<List<CityEventsRecord>>(
          stream: queryCityEventsRecord(city: currentCityKey(), limit: 6),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CityLoader();
            final events = snapshot.data!;
            if (events.isEmpty) {
              return CityEmptyState(
                  icon: Icons.event_outlined,
                  message: cityEmptyMessage(context, 'home_no_events'));
            }
            return Column(
                children: [for (final e in events) CityEventTile(event: e)]);
          },
        ),
      ],
    );
  }

  // ── Carte ─────────────────────────────────────────────────────────────────
  Widget _mapSection(BuildContext context, CityCulture data) {
    final markers = <gm.Marker>{
      for (final p in data.places)
        if (p.hasPosition && _filters.contains(p.type))
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.lat!, p.lng!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(_style[p.type]!.$3),
            infoWindow: gm.InfoWindow(title: p.name),
            onTap: () => _showPlace(context, p),
          ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final t in CultureType.values)
              CityChip(t.name, tr(context, _style[t]!.$4), _style[t]!.$2,
                  _style[t]!.$1),
          ],
          isSelected: (id) => _filters.contains(CultureType.values.byName(id)),
          onSelected: (id, on) => setState(() {
            final t = CultureType.values.byName(id);
            on ? _filters.add(t) : _filters.remove(t);
          }),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 300,
              child: gm.GoogleMap(
                initialCameraPosition: gm.CameraPosition(
                    target: gm.LatLng(data.centerLat, data.centerLng),
                    zoom: 13.5),
                markers: markers,
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
                zoomControlsEnabled: kIsWeb,
                gestureRecognizers: {
                  Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer()),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Lieux culturels ───────────────────────────────────────────────────────
  Widget _venuesSection(BuildContext context, CityCulture data) {
    final venues =
        data.places.where((p) => p.type == CultureType.culture).toList();
    return Column(
      children: [
        for (final p in venues)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _showPlace(context, p),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _PlaceIcon(type: p.type, radius: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: GoogleFonts.outfit(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: kCityText)),
                                if (p.address.isNotEmpty)
                                  Text(p.address,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.readexPro(
                                          fontSize: 12, color: kCityMuted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (p.summary.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(p.summary,
                            style: GoogleFonts.readexPro(
                                fontSize: 13, color: kCityText)),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (p.phone.isNotEmpty)
                            _pill(Icons.call_outlined, p.phone,
                                'tel:${p.phone.replaceAll(' ', '')}'),
                          for (final l in p.links.take(1))
                            _pill(Icons.open_in_new, l.label, l.url),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _pill(IconData icon, String label, String url) => ActionChip(
        avatar: Icon(icon, size: 16, color: kCityGreen),
        label: Text(label,
            style: GoogleFonts.readexPro(fontSize: 12, color: kCityGreen)),
        backgroundColor: kCityGreen.withOpacity(0.08),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onPressed: () => launchURL(url),
      );

  // ── Découvrir ─────────────────────────────────────────────────────────────
  Widget _discoverSection(BuildContext context, CityCulture data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final t in [CultureType.patrimoine, CultureType.nature])
              CityChip(t.name, tr(context, _style[t]!.$4), _style[t]!.$2,
                  _style[t]!.$1),
          ],
          isSelected: (id) => _discover.name == id,
          onSelected: (id, _) =>
              setState(() => _discover = CultureType.values.byName(id)),
        ),
        const SizedBox(height: 10),
        _placesList(context, data, _discover),
        _newcomersCard(context, data),
      ],
    );
  }

  Widget _placesList(BuildContext context, CityCulture data, CultureType type) {
    return Column(
      children: [
        for (final p in data.places.where((p) => p.type == type))
          CityListTile(
            title: p.name,
            subtitle: p.summary.isNotEmpty ? p.summary : p.address,
            leading: _PlaceIcon(type: p.type),
            onTap: () => _showPlace(context, p),
          ),
      ],
    );
  }

  Widget _newcomersCard(BuildContext context, CityCulture data) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: const Color(0xFF1F3E5B).withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showCityInfoSheet(
            context,
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFF1F3E5B).withOpacity(0.12),
              child: const Icon(Icons.waving_hand_outlined,
                  color: Color(0xFF1F3E5B)),
            ),
            title: tr(context, 'culture_newcomers_title'),
            subtitle: tr(context, 'culture_newcomers_text'),
            lines: data.newcomers,
            actions: [
              CitySheetAction(Icons.how_to_reg_outlined,
                  tr(context, 'culture_newcomers_signup'),
                  url: data.newcomersUrl),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.waving_hand_outlined,
                    color: Color(0xFF1F3E5B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(context, 'culture_newcomers_title'),
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: kCityText)),
                      Text(tr(context, 'culture_newcomers_text'),
                          style: GoogleFonts.readexPro(
                              fontSize: 12, color: kCityMuted)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: kCityMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Actus ─────────────────────────────────────────────────────────────────
  Widget _newsSection(BuildContext context) {
    return StreamBuilder<List<CityNewsRecord>>(
      stream: queryCityNewsRecord(city: currentCityKey(), limit: 60),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CityLoader();
        final news = snapshot.data!
            .where((n) => cityNewsMatches(n.title, n.summary, kCultureKeywords))
            .take(5)
            .toList();
        if (news.isEmpty) {
          return CityEmptyState(
              icon: Icons.newspaper_outlined,
              message: tr(context, 'culture_no_news'));
        }
        return Column(
          children: [
            for (final n in news)
              CityListTile(
                title: n.title,
                subtitle: fmtDate(context, n.publishedAt, 'd MMMM y'),
                imageUrl: n.imageUrl,
                onTap: () => openCityContent(context, 'news', n.reference.id),
              ),
          ],
        );
      },
    );
  }

  // ── Fiches Firestore des deux anciens thèmes ──────────────────────────────
  Widget _pagesSection(BuildContext context) {
    return Column(
      children: [
        for (final theme in const ['culture', 'decouvrir'])
          StreamBuilder<List<CityPagesRecord>>(
            stream: queryCityPagesRecord(city: currentCityKey(), theme: theme),
            builder: (context, snapshot) => Column(
              children: [
                for (final p in snapshot.data ?? const <CityPagesRecord>[])
                  CityListTile(
                    title: p.title,
                    subtitle: p.summary,
                    imageUrl: p.imageUrl,
                    onTap: () =>
                        openCityContent(context, 'page', p.reference.id),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // ── Fiche d'un lieu ───────────────────────────────────────────────────────
  void _showPlace(BuildContext context, CulturePlace p) {
    showCityInfoSheet(
      context,
      leading: _PlaceIcon(type: p.type, radius: 22),
      title: p.name,
      subtitle: [tr(context, _style[p.type]!.$4), if (p.address.isNotEmpty) p.address]
          .join(' · '),
      lines: [
        if (p.summary.isNotEmpty) p.summary,
        ...p.hours,
        ...p.details,
      ],
      actions: [
        if (p.hasPosition)
          CitySheetAction(Icons.directions_outlined,
              tr(context, 'event_directions'),
              url:
                  'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}'),
        if (p.phone.isNotEmpty)
          CitySheetAction(Icons.call_outlined,
              '${tr(context, 'event_call')} ${p.phone}',
              url: 'tel:${p.phone.replaceAll(' ', '')}'),
        if (p.email.isNotEmpty)
          CitySheetAction(Icons.mail_outline, p.email, url: 'mailto:${p.email}'),
        for (final l in p.links)
          CitySheetAction(Icons.open_in_new, l.label, url: l.url),
        if (p.link.isNotEmpty)
          CitySheetAction(Icons.public, tr(context, 'event_see_site'),
              url: p.link),
      ],
    );
  }
}

class _PlaceIcon extends StatelessWidget {
  const _PlaceIcon({required this.type, this.radius = 28});
  final CultureType type;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (color, icon, _, _) = _style[type]!;
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withOpacity(0.12),
      child: Icon(icon, color: color, size: radius * 0.9),
    );
  }
}
