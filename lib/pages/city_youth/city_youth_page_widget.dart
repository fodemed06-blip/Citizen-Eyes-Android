import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import '/backend/city_profile.dart';
import 'youth_data.dart';

/// Écran « Enfance & jeunesse » : Espace Citoyens, carte, écoles, petite
/// enfance et loisirs, espace jeunes, démarches, actus (façon Neocity View).
class CityYouthPageWidget extends StatefulWidget {
  const CityYouthPageWidget({super.key});

  static String routeName = 'CityYouthPage';
  static String routePath = '/cityYouth';

  @override
  State<CityYouthPageWidget> createState() => _CityYouthPageState();
}

/// Couleur, icône, teinte de marqueur et libellé de chaque type de lieu.
const _style = <YouthType, (Color, IconData, double, String)>{
  YouthType.ecole: (Color(0xFF2D6A4F), Icons.school_outlined, gm.BitmapDescriptor.hueGreen, 'youth_type_ecole'),
  YouthType.college: (Color(0xFF1F3E5B), Icons.account_balance_outlined, gm.BitmapDescriptor.hueAzure, 'youth_type_college'),
  YouthType.lycee: (Color(0xFF1F3E5B), Icons.account_balance_outlined, gm.BitmapDescriptor.hueBlue, 'youth_type_lycee'),
  YouthType.petiteEnfance: (Color(0xFFD16BA5), Icons.child_friendly_outlined, gm.BitmapDescriptor.hueRose, 'youth_type_petite'),
  YouthType.loisirs: (Color(0xFFB87365), Icons.palette_outlined, gm.BitmapDescriptor.hueOrange, 'youth_type_loisirs'),
  YouthType.jeunes: (Color(0xFF7B2D8E), Icons.groups_outlined, gm.BitmapDescriptor.hueViolet, 'youth_type_jeunes'),
  YouthType.aireJeux: (Color(0xFFE0A100), Icons.toys_outlined, gm.BitmapDescriptor.hueYellow, 'youth_type_aire'),
};

/// Filtres de la carte : les collèges et lycées sont regroupés.
const _mapFilters = <String, List<YouthType>>{
  'ecole': [YouthType.ecole],
  'secondaire': [YouthType.college, YouthType.lycee],
  'petite': [YouthType.petiteEnfance],
  'loisirs': [YouthType.loisirs],
  'jeunes': [YouthType.jeunes],
  'aire': [YouthType.aireJeux],
};

const _mapFilterStyle = <String, (YouthType, String)>{
  'ecole': (YouthType.ecole, 'youth_type_ecole'),
  'secondaire': (YouthType.college, 'youth_filter_secondaire'),
  'petite': (YouthType.petiteEnfance, 'youth_type_petite'),
  'loisirs': (YouthType.loisirs, 'youth_type_loisirs'),
  'jeunes': (YouthType.jeunes, 'youth_type_jeunes'),
  'aire': (YouthType.aireJeux, 'youth_type_aire'),
};

class _CityYouthPageState extends State<CityYouthPageWidget> {
  final _schoolKey = GlobalKey();
  final _petiteKey = GlobalKey();
  final _jeunesKey = GlobalKey();
  final _demarchesKey = GlobalKey();

  final Set<String> _filters = _mapFilters.keys.toSet();

  /// Filtre de la liste des écoles : all, maternelle, elementaire, college,
  /// lycee, prive.
  String _schoolFilter = 'all';

  /// Nombre d'établissements affichés (les grandes villes en ont des
  /// centaines : la liste s'allonge à la demande).
  int _schoolLimit = 40;

  /// Fiche de commune (communes sans données relevées à la main).
  Future<CityProfile?>? _profile;

  @override
  Widget build(BuildContext context) {
    final manual = kCityYouth[currentCityKey()];
    Widget empty() => ListView(children: [
          CityEmptyState(
              icon: Icons.child_care_outlined,
              message: cityEmptyMessage(context, 'home_no_theme_content')),
        ]);
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'theme_jeunesse')),
      body: manual != null
          ? _content(context, manual, generic: false)
          : FutureBuilder<CityProfile?>(
              future: _profile ??= currentCityProfile(),
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const CityLoader();
                }
                final data =
                    snap.data == null ? null : cityYouthFromProfile(snap.data!);
                return data == null
                    ? empty()
                    : _content(context, data, generic: true);
              },
            ),
    );
  }

  /// [generic] : fiche nationale (écoles seulement) ; les rubriques sans
  /// données (petite enfance, espace jeunes, démarches) sont masquées.
  Widget _content(BuildContext context, CityYouth data, {required bool generic}) {
    bool has(YouthType t) => data.places.any((p) => p.type == t);
    final petite = has(YouthType.petiteEnfance) || has(YouthType.loisirs);
    final jeunes = has(YouthType.jeunes) || has(YouthType.aireJeux);
    final demarches = data.procedures.isNotEmpty;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.portalUrl.isNotEmpty) _portalBanner(context, data, generic: generic),
          if (!generic)
            CityQuickRow(items: [
              (Icons.school_outlined, tr(context, 'youth_quick_schools'), () => cityScrollTo(_schoolKey)),
              (Icons.child_friendly_outlined, tr(context, 'youth_quick_petite'), () => cityScrollTo(_petiteKey)),
              (Icons.groups_outlined, tr(context, 'youth_quick_jeunes'), () => cityScrollTo(_jeunesKey)),
              (Icons.assignment_outlined, tr(context, 'youth_quick_demarches'), () => cityScrollTo(_demarchesKey)),
            ]),
          _section(null, 'youth_map', _mapSection(context, data)),
          _section(_schoolKey, 'youth_schools', _schoolsSection(context, data)),
          if (petite) _section(_petiteKey, 'youth_petite', _petiteSection(context, data)),
          if (jeunes) _section(_jeunesKey, 'youth_jeunes', _jeunesSection(context, data)),
          if (demarches) _section(_demarchesKey, 'youth_demarches', _demarchesSection(context, data)),
          _section(null, 'youth_news', _newsSection(context)),
          _section(null, 'mobility_practical', _pagesSection(context)),
          if (generic)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(tr(context, 'youth_source_national'),
                  style: GoogleFonts.readexPro(fontSize: 11, color: kCityMuted)),
            ),
        ],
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

  // ── Espace Citoyens ───────────────────────────────────────────────────────
  Widget _portalBanner(BuildContext context, CityYouth data, {bool generic = false}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: kCityGreen,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => launchURL(data.portalUrl),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.family_restroom, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tr(context, generic ? 'youth_portal_mairie_title' : 'youth_portal_title'),
                          style: GoogleFonts.outfit(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(tr(context, generic ? 'youth_portal_mairie_text' : 'youth_portal_text'),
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

  // ── Carte ─────────────────────────────────────────────────────────────────
  Widget _mapSection(BuildContext context, CityYouth data) {
    final visible = {for (final f in _filters) ..._mapFilters[f]!};
    final markers = <gm.Marker>{
      for (final p in data.places)
        if (p.hasPosition && visible.contains(p.type))
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.lat!, p.lng!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(_style[p.type]!.$3),
            infoWindow: gm.InfoWindow(title: p.name),
            onTap: () => _showPlace(context, data, p),
          ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final e in _mapFilterStyle.entries)
              if (data.places.any((p) => _mapFilters[e.key]!.contains(p.type)))
              CityChip(e.key, tr(context, e.value.$2), _style[e.value.$1]!.$2,
                  _style[e.value.$1]!.$1),
          ],
          isSelected: _filters.contains,
          onSelected: (id, on) =>
              setState(() => on ? _filters.add(id) : _filters.remove(id)),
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

  // ── Écoles ────────────────────────────────────────────────────────────────
  Widget _schoolsSection(BuildContext context, CityYouth data) {
    bool keep(YouthPlace p) => switch (_schoolFilter) {
          'maternelle' => p.type == YouthType.ecole && p.maternelle,
          'elementaire' => p.type == YouthType.ecole && p.elementaire,
          'college' => p.type == YouthType.college,
          'lycee' => p.type == YouthType.lycee,
          'prive' => p.prive,
          _ => true,
        };
    final schools = data.places
        .where((p) =>
            (p.type == YouthType.ecole ||
                p.type == YouthType.college ||
                p.type == YouthType.lycee) &&
            keep(p))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final (id, key) in const [
              ('all', 'sport_fam_all'),
              ('maternelle', 'youth_school_maternelle'),
              ('elementaire', 'youth_school_elementaire'),
              ('college', 'youth_type_college'),
              ('lycee', 'youth_type_lycee'),
              ('prive', 'youth_school_prive'),
            ])
              CityChip(id, tr(context, key), null, kCityGreen),
          ],
          isSelected: (id) => _schoolFilter == id,
          onSelected: (id, _) => setState(() {
            _schoolFilter = id;
            _schoolLimit = 40;
          }),
        ),
        const SizedBox(height: 10),
        for (final p in schools.take(_schoolLimit))
          CityListTile(
            title: p.name,
            subtitle: [p.address, if (p.phone.isNotEmpty) p.phone].join(' · '),
            leading: _PlaceIcon(type: p.type),
            onTap: () => _showPlace(context, data, p),
          ),
        if (schools.length > _schoolLimit)
          Center(
            child: TextButton(
              onPressed: () => setState(() => _schoolLimit += 40),
              child: Text(
                tr(context, 'youth_show_more')
                    .replaceAll('{n}', '${schools.length - _schoolLimit}'),
                style: GoogleFonts.readexPro(
                    color: kCityGreen, fontWeight: FontWeight.w600),
              ),
            ),
          ),
      ],
    );
  }

  // ── Petite enfance & loisirs ──────────────────────────────────────────────
  Widget _petiteSection(BuildContext context, CityYouth data) {
    final list = data.places
        .where((p) =>
            p.type == YouthType.petiteEnfance || p.type == YouthType.loisirs)
        .toList();
    return Column(
      children: [
        for (final p in list)
          CityListTile(
            title: p.name,
            subtitle: [if (p.ages.isNotEmpty) p.ages, p.address].join(' · '),
            leading: _PlaceIcon(type: p.type),
            onTap: () => _showPlace(context, data, p),
          ),
      ],
    );
  }

  // ── Espace jeunes ─────────────────────────────────────────────────────────
  Widget _jeunesSection(BuildContext context, CityYouth data) {
    final jeunes = data.places.where((p) => p.type == YouthType.jeunes).toList();
    final local = jeunes.where((p) => p.address.contains('Maurepas')).toList();
    final orientation =
        jeunes.where((p) => !p.address.contains('Maurepas')).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: local.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final p = local[i];
              return SizedBox(
                width: 190,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _showPlace(context, data, p),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _PlaceIcon(type: p.type, radius: 18),
                          const SizedBox(height: 10),
                          Text(p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: kCityText)),
                          const SizedBox(height: 4),
                          Text(
                              p.ages.isNotEmpty
                                  ? p.ages
                                  : (p.details.isNotEmpty ? p.details.first : ''),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.readexPro(
                                  fontSize: 12, color: kCityMuted)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(tr(context, 'youth_orientation'),
              style: GoogleFonts.outfit(
                  fontSize: 15, fontWeight: FontWeight.w600, color: kCityText)),
        ),
        for (final p in orientation)
          CityListTile(
            title: p.name,
            subtitle: [if (p.ages.isNotEmpty) p.ages, ...p.details].join(' · '),
            leading: _PlaceIcon(type: p.type),
            onTap: () => _showPlace(context, data, p),
          ),
      ],
    );
  }

  // ── Démarches ─────────────────────────────────────────────────────────────
  Widget _demarchesSection(BuildContext context, CityYouth data) {
    return Column(
      children: [
        for (final d in data.procedures)
          CityListTile(
            title: d.title,
            subtitle: d.summary,
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: kCityGreen.withOpacity(0.12),
              child: Icon(
                  d.online ? Icons.touch_app_outlined : Icons.description_outlined,
                  color: kCityGreen),
            ),
            onTap: () => showCityInfoSheet(
              context,
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: kCityGreen.withOpacity(0.12),
                child: const Icon(Icons.assignment_outlined, color: kCityGreen),
              ),
              title: d.title,
              subtitle: d.summary,
              lines: d.steps,
              body: d.body,
              actions: [
                if (d.online)
                  CitySheetAction(Icons.family_restroom,
                      tr(context, 'youth_portal_button'),
                      url: data.portalUrl),
                if (d.link.isNotEmpty)
                  CitySheetAction(Icons.open_in_new,
                      tr(context, 'event_see_site'),
                      url: d.link),
              ],
            ),
          ),
      ],
    );
  }

  // ── Actus ─────────────────────────────────────────────────────────────────
  Widget _newsSection(BuildContext context) {
    return StreamBuilder<List<CityNewsRecord>>(
      stream: queryCityNewsRecord(city: currentCityKey(), limit: 60),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CityLoader();
        final news = snapshot.data!
            .where((n) => cityNewsMatches(n.title, n.summary, kYouthKeywords))
            .take(5)
            .toList();
        if (news.isEmpty) {
          return CityEmptyState(
              icon: Icons.newspaper_outlined,
              message: tr(context, 'youth_no_news'));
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

  // ── Fiches Firestore du thème ─────────────────────────────────────────────
  Widget _pagesSection(BuildContext context) {
    return StreamBuilder<List<CityPagesRecord>>(
      stream: queryCityPagesRecord(city: currentCityKey(), theme: 'jeunesse'),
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
    );
  }

  // ── Fiche d'un lieu ───────────────────────────────────────────────────────
  void _showPlace(BuildContext context, CityYouth data, YouthPlace p) {
    final isSchool = p.type == YouthType.ecole;
    final levels = [
      if (p.maternelle) tr(context, 'youth_school_maternelle'),
      if (p.elementaire) tr(context, 'youth_school_elementaire'),
    ].join(' + ');
    showCityInfoSheet(
      context,
      leading: _PlaceIcon(type: p.type, radius: 22),
      title: p.name,
      subtitle: '${tr(context, _style[p.type]!.$4)} · ${p.address}',
      lines: [
        if (levels.isNotEmpty) levels,
        if (p.ages.isNotEmpty) p.ages,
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
        if (isSchool && !p.prive && data.canteenUrl.isNotEmpty)
          CitySheetAction(Icons.restaurant_menu, tr(context, 'youth_canteen'),
              url: data.canteenUrl),
        if (p.link.isNotEmpty)
          CitySheetAction(Icons.open_in_new, tr(context, 'event_see_site'),
              url: p.link),
      ],
    );
  }
}

class _PlaceIcon extends StatelessWidget {
  const _PlaceIcon({required this.type, this.radius = 28});
  final YouthType type;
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
