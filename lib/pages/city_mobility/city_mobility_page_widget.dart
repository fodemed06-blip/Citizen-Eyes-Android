import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'mobility_data.dart';

/// Écran « Se déplacer » : bus, carte mobilité, parkings, infos trafic et
/// fiches pratiques (façon Neocity View).
class CityMobilityPageWidget extends StatefulWidget {
  const CityMobilityPageWidget({super.key});

  static String routeName = 'CityMobilityPage';
  static String routePath = '/cityMobility';

  @override
  State<CityMobilityPageWidget> createState() => _CityMobilityPageState();
}

/// Couleur, icône, teinte de marqueur et libellé de chaque type de lieu.
const _typeStyle = <MobilityType, (Color, IconData, double, String)>{
  MobilityType.parking: (Color(0xFF1F3E5B), Icons.local_parking, gm.BitmapDescriptor.hueAzure, 'mobility_type_parking'),
  MobilityType.borne: (Color(0xFF2D6A4F), Icons.ev_station, gm.BitmapDescriptor.hueGreen, 'mobility_type_borne'),
  MobilityType.velo: (Color(0xFFB87365), Icons.pedal_bike, gm.BitmapDescriptor.hueOrange, 'mobility_type_velo'),
  MobilityType.gare: (Color(0xFF7B2D8E), Icons.train, gm.BitmapDescriptor.hueViolet, 'mobility_type_gare'),
};

class _CityMobilityPageState extends State<CityMobilityPageWidget> {
  final _busKey = GlobalKey();
  final _mapKey = GlobalKey();
  final _parkingKey = GlobalKey();
  final _trafficKey = GlobalKey();

  final Set<MobilityType> _filters = MobilityType.values.toSet();
  bool _allLines = false;

  @override
  Widget build(BuildContext context) {
    final data = kCityMobility[currentCityKey()];
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'theme_deplacer')),
      body: data == null
          ? ListView(children: [
              CityEmptyState(
                  icon: Icons.directions_bus_outlined,
                  message: cityEmptyMessage(context, 'theme_soon')),
            ])
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _quickAccess(context),
                  _section(_busKey, 'mobility_bus', _busSection(context, data)),
                  _section(_mapKey, 'mobility_map', _mapSection(context, data)),
                  _section(_parkingKey, 'mobility_parkings',
                      _parkingSection(context, data)),
                  _section(_trafficKey, 'mobility_traffic',
                      _trafficSection(context)),
                  _section(null, 'mobility_practical',
                      _practicalSection(context, data)),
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

  // ── Accès rapides ─────────────────────────────────────────────────────────
  Widget _quickAccess(BuildContext context) => CityQuickRow(items: [
        (Icons.directions_bus_outlined, tr(context, 'mobility_quick_bus'), () => cityScrollTo(_busKey)),
        (Icons.map_outlined, tr(context, 'mobility_quick_map'), () => cityScrollTo(_mapKey)),
        (Icons.local_parking_outlined, tr(context, 'mobility_quick_parking'), () => cityScrollTo(_parkingKey)),
        (Icons.traffic_outlined, tr(context, 'mobility_quick_traffic'), () => cityScrollTo(_trafficKey)),
      ]);

  // ── Bus ───────────────────────────────────────────────────────────────────
  Widget _busSection(BuildContext context, CityMobility data) {
    final lines = _allLines ? data.lines : data.lines.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: kCityGreen.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.schedule, color: kCityGreen, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(context, 'mobility_realtime_soon'),
                  style: GoogleFonts.readexPro(fontSize: 12, color: kCityGreen),
                ),
              ),
            ],
          ),
        ),
        for (final l in lines)
          CityListTile(
            title: l.route.isNotEmpty
                ? l.route
                : '${tr(context, 'mobility_line')} ${l.number}',
            subtitle: l.stops.join(' · '),
            leading: _LineBadge(line: l),
            onTap: () => launchURL(l.timetableUrl),
          ),
        if (data.lines.length > 5)
          Center(
            child: TextButton(
              onPressed: () => setState(() => _allLines = !_allLines),
              child: Text(
                tr(context, _allLines ? 'mobility_less_lines' : 'mobility_all_lines')
                    .replaceAll('{n}', '${data.lines.length}'),
                style: GoogleFonts.readexPro(
                    color: kCityGreen, fontWeight: FontWeight.w500),
              ),
            ),
          ),
      ],
    );
  }

  // ── Carte ─────────────────────────────────────────────────────────────────
  Widget _mapSection(BuildContext context, CityMobility data) {
    final markers = <gm.Marker>{
      for (final p in data.places)
        if (p.hasPosition && _filters.contains(p.type))
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.lat!, p.lng!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(_typeStyle[p.type]!.$3),
            infoWindow: gm.InfoWindow(title: p.name),
            onTap: () => _showPlace(context, p),
          ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final t in MobilityType.values)
              CityChip(t.name, tr(context, _typeStyle[t]!.$4),
                  _typeStyle[t]!.$2, _typeStyle[t]!.$1),
          ],
          isSelected: (id) => _filters.contains(MobilityType.values.byName(id)),
          onSelected: (id, on) => setState(() {
            final t = MobilityType.values.byName(id);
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

  // ── Parkings ──────────────────────────────────────────────────────────────
  Widget _parkingSection(BuildContext context, CityMobility data) {
    final parkings =
        data.places.where((p) => p.type == MobilityType.parking).toList();
    return Column(
      children: [
        for (final p in parkings)
          CityListTile(
            title: p.name,
            subtitle: [p.address, ...p.details.take(2)].join(' · '),
            leading: _TypeIcon(type: p.type),
            onTap: () => _showPlace(context, p),
          ),
      ],
    );
  }

  // ── Infos trafic & travaux ────────────────────────────────────────────────
  Widget _trafficSection(BuildContext context) {
    Widget empty() => CityEmptyState(
        icon: Icons.traffic_outlined,
        message: tr(context, 'mobility_no_traffic'));
    return StreamBuilder<List<CityNewsRecord>>(
      stream: queryCityNewsRecord(city: currentCityKey(), limit: 60),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CityLoader();
        final news = snapshot.data!
            .where((n) =>
                cityNewsMatches(n.title, n.summary, kTrafficKeywords))
            .take(5)
            .toList();
        if (news.isEmpty) return empty();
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

  // ── Fiches pratiques ──────────────────────────────────────────────────────
  Widget _practicalSection(BuildContext context, CityMobility data) {
    return Column(
      children: [
        for (final info in data.infos)
          CityListTile(
            title: info.title,
            subtitle: info.summary,
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: kCityGreen.withOpacity(0.12),
              child: Icon(info.icon, color: kCityGreen),
            ),
            onTap: () => _showInfo(context, info),
          ),
        // Fiches publiées dans Firestore pour la thématique.
        StreamBuilder<List<CityPagesRecord>>(
          stream: queryCityPagesRecord(city: currentCityKey(), theme: 'deplacer'),
          builder: (context, snapshot) => Column(
            children: [
              for (final p in snapshot.data ?? const <CityPagesRecord>[])
                CityListTile(
                  title: p.title,
                  subtitle: p.summary,
                  imageUrl: p.imageUrl,
                  onTap: () => openCityContent(context, 'page', p.reference.id),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Fiches en bas d'écran ─────────────────────────────────────────────────
  void _showPlace(BuildContext context, MobilityPlace p) {
    showCityInfoSheet(
      context,
      leading: _TypeIcon(type: p.type),
      title: p.name,
      subtitle: '${tr(context, _typeStyle[p.type]!.$4)} · ${p.address}',
      lines: p.details,
      actions: [
        CitySheetAction(
          Icons.directions_outlined,
          tr(context, 'event_directions'),
          url: p.hasPosition
              ? 'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}'
              : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(p.address)}',
        ),
      ],
    );
  }

  void _showInfo(BuildContext context, MobilityInfo info) {
    showCityInfoSheet(
      context,
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: kCityGreen.withOpacity(0.12),
        child: Icon(info.icon, color: kCityGreen),
      ),
      title: info.title,
      body: info.body,
      actions: [
        if (info.link.isNotEmpty)
          CitySheetAction(Icons.open_in_new, tr(context, 'event_see_site'),
              url: info.link),
      ],
    );
  }
}

/// Pastille colorée avec le numéro de ligne (couleurs officielles IDFM).
class _LineBadge extends StatelessWidget {
  const _LineBadge({required this.line});
  final MobilityLine line;

  @override
  Widget build(BuildContext context) => Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: line.color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_bus, size: 16, color: line.textColor),
            Text(
              line.number,
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: line.textColor),
            ),
          ],
        ),
      );
}

class _TypeIcon extends StatelessWidget {
  const _TypeIcon({required this.type});
  final MobilityType type;

  @override
  Widget build(BuildContext context) {
    final (color, icon, _, _) = _typeStyle[type]!;
    return CircleAvatar(
      radius: 28,
      backgroundColor: color.withOpacity(0.12),
      child: Icon(icon, color: color),
    );
  }
}
