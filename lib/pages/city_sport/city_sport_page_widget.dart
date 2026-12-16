import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import '/pages/my_space/my_space_buttons.dart';
import 'sport_data.dart';

/// Écran « Sport » : rendez-vous entre habitants, carte des lieux, accès
/// libre, équipements, clubs, actus et fiches (façon Neocity View).
class CitySportPageWidget extends StatefulWidget {
  const CitySportPageWidget({super.key});

  static String routeName = 'CitySportPage';
  static String routePath = '/citySport';

  @override
  State<CitySportPageWidget> createState() => _CitySportPageState();
}

/// Couleur, icône, teinte de marqueur et libellé de chaque type de lieu.
const _placeStyle = <SportPlaceType, (Color, IconData, double, String)>{
  SportPlaceType.libre: (Color(0xFFB87365), Icons.fitness_center, gm.BitmapDescriptor.hueOrange, 'sport_type_libre'),
  SportPlaceType.stade: (Color(0xFF2D6A4F), Icons.stadium_outlined, gm.BitmapDescriptor.hueGreen, 'sport_type_stade'),
  SportPlaceType.gymnase: (Color(0xFF1F3E5B), Icons.sports_handball, gm.BitmapDescriptor.hueAzure, 'sport_type_gymnase'),
  SportPlaceType.tennis: (Color(0xFFA88C78), Icons.sports_tennis, gm.BitmapDescriptor.hueYellow, 'sport_type_tennis'),
  SportPlaceType.piscine: (Color(0xFF0077B6), Icons.pool, gm.BitmapDescriptor.hueCyan, 'sport_type_piscine'),
};

const _familyStyle = <ClubFamily, (IconData, String)>{
  ClubFamily.ballon: (Icons.sports_soccer, 'sport_fam_ballon'),
  ClubFamily.raquette: (Icons.sports_tennis, 'sport_fam_raquette'),
  ClubFamily.athle: (Icons.directions_run, 'sport_fam_athle'),
  ClubFamily.combat: (Icons.sports_martial_arts, 'sport_fam_combat'),
  ClubFamily.danse: (Icons.music_note, 'sport_fam_danse'),
  ClubFamily.forme: (Icons.self_improvement, 'sport_fam_forme'),
  ClubFamily.nature: (Icons.forest_outlined, 'sport_fam_nature'),
  ClubFamily.scolaire: (Icons.school_outlined, 'sport_fam_scolaire'),
};

class _CitySportPageState extends State<CitySportPageWidget> {
  final _meetKey = GlobalKey();
  final _mapKey = GlobalKey();
  final _freeKey = GlobalKey();
  final _clubKey = GlobalKey();

  final Set<SportPlaceType> _filters = SportPlaceType.values.toSet();
  ClubFamily? _family;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final data = kCitySport[currentCityKey()];
    return Scaffold(
      backgroundColor: kCityBg,
      appBar: cityAppBar(context, tr(context, 'theme_sport')),
      floatingActionButton: data == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: kCityGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(tr(context, 'sport_propose'),
                  style: GoogleFonts.readexPro()),
              onPressed: () => _proposeMeetup(context, data),
            ),
      body: data == null
          ? ListView(children: [
              CityEmptyState(
                  icon: Icons.sports_soccer_outlined,
                  message: cityEmptyMessage(context, 'theme_soon')),
            ])
          : SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CityQuickRow(items: [
                    (Icons.groups_outlined, tr(context, 'sport_quick_meetups'), () => cityScrollTo(_meetKey)),
                    (Icons.map_outlined, tr(context, 'mobility_quick_map'), () => cityScrollTo(_mapKey)),
                    (Icons.fitness_center, tr(context, 'sport_quick_free'), () => cityScrollTo(_freeKey)),
                    (Icons.emoji_events_outlined, tr(context, 'sport_quick_clubs'), () => cityScrollTo(_clubKey)),
                  ]),
                  _section(_meetKey, 'sport_meetups', _meetupsSection(context, data)),
                  _section(_mapKey, 'sport_map', _mapSection(context, data)),
                  _section(_freeKey, 'sport_free', _freeSection(context, data)),
                  _section(null, 'sport_facilities', _facilitiesSection(context, data)),
                  _section(_clubKey, 'sport_clubs', _clubsSection(context, data)),
                  _section(null, 'sport_news', _newsSection(context)),
                  _section(null, 'mobility_practical', _practicalSection(context, data)),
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

  // ── Rendez-vous ───────────────────────────────────────────────────────────
  Widget _meetupsSection(BuildContext context, CitySport data) {
    return StreamBuilder<List<SportMeetupsRecord>>(
      stream: querySportMeetupsRecord(city: currentCityKey()),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return CityEmptyState(
              icon: Icons.groups_outlined,
              message: tr(context, 'sport_meetups_error'));
        }
        if (!snapshot.hasData) return const CityLoader();
        final meetups = snapshot.data!;
        if (meetups.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              children: [
                CityEmptyState(
                    icon: Icons.groups_outlined,
                    message: tr(context, 'sport_meetups_empty')),
              ],
            ),
          );
        }
        return SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: meetups.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) =>
                _MeetupCard(meetup: meetups[i], places: data.places),
          ),
        );
      },
    );
  }

  // ── Carte ─────────────────────────────────────────────────────────────────
  Widget _mapSection(BuildContext context, CitySport data) {
    final markers = <gm.Marker>{
      for (final p in data.places)
        if (p.hasPosition && _filters.contains(p.type))
          gm.Marker(
            markerId: gm.MarkerId(p.id),
            position: gm.LatLng(p.lat!, p.lng!),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
                _placeStyle[p.type]!.$3),
            infoWindow: gm.InfoWindow(title: p.name),
            onTap: () => _showPlace(context, data, p),
          ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CityChipsRow(
          chips: [
            for (final t in SportPlaceType.values)
              CityChip(t.name, tr(context, _placeStyle[t]!.$4),
                  _placeStyle[t]!.$2, _placeStyle[t]!.$1),
          ],
          isSelected: (id) =>
              _filters.contains(SportPlaceType.values.byName(id)),
          onSelected: (id, on) => setState(() {
            final t = SportPlaceType.values.byName(id);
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

  // ── Accès libre ───────────────────────────────────────────────────────────
  Widget _freeSection(BuildContext context, CitySport data) {
    final free = data.places.where((p) => p.freeAccess).toList();
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: free.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final p = free[i];
          return SizedBox(
            width: 200,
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
                      Row(
                        children: [
                          _PlaceIcon(type: p.type, radius: 18),
                          const Spacer(),
                          _Badge(text: tr(context, 'sport_free_badge')),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: kCityText)),
                      const SizedBox(height: 4),
                      Text(p.sports,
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
    );
  }

  // ── Équipements ───────────────────────────────────────────────────────────
  Widget _facilitiesSection(BuildContext context, CitySport data) {
    final list = data.places.where((p) => !p.freeAccess).toList();
    return Column(
      children: [
        for (final p in list)
          CityListTile(
            title: p.name,
            subtitle: p.sports,
            leading: _PlaceIcon(type: p.type),
            onTap: () => _showPlace(context, data, p),
          ),
      ],
    );
  }

  // ── Clubs ─────────────────────────────────────────────────────────────────
  Widget _clubsSection(BuildContext context, CitySport data) {
    final q = stripAccents(_search.trim());
    final clubs = data.clubs.where((c) {
      if (_family != null && c.family != _family) return false;
      if (q.isEmpty) return true;
      return stripAccents('${c.name} ${c.sports} ${c.where}').contains(q);
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            style: GoogleFonts.readexPro(fontSize: 14),
            decoration: InputDecoration(
              hintText: tr(context, 'sport_clubs_search'),
              hintStyle: GoogleFonts.readexPro(fontSize: 14, color: kCityMuted),
              prefixIcon: const Icon(Icons.search, color: kCityMuted),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        CityChipsRow(
          chips: [
            CityChip('all', tr(context, 'sport_fam_all'), null, kCityGreen),
            for (final f in ClubFamily.values)
              CityChip(f.name, tr(context, _familyStyle[f]!.$2),
                  _familyStyle[f]!.$1, kCityGreen),
          ],
          isSelected: (id) =>
              id == 'all' ? _family == null : _family?.name == id,
          onSelected: (id, _) => setState(() =>
              _family = id == 'all' ? null : ClubFamily.values.byName(id)),
        ),
        const SizedBox(height: 10),
        if (clubs.isEmpty)
          CityEmptyState(
              icon: Icons.search_off, message: tr(context, 'sport_clubs_none')),
        for (final c in clubs)
          CityListTile(
            title: c.name,
            subtitle: '${c.sports} · ${c.where}',
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: kCityGreen.withOpacity(0.12),
              child: Icon(_familyStyle[c.family]!.$1, color: kCityGreen),
            ),
            onTap: () => _showClub(context, c),
          ),
        if (data.directoryUrl.isNotEmpty)
          Center(
            child: TextButton.icon(
              onPressed: () => launchURL(data.directoryUrl),
              icon: const Icon(Icons.open_in_new, size: 16, color: kCityGreen),
              label: Text(tr(context, 'sport_directory'),
                  style: GoogleFonts.readexPro(
                      color: kCityGreen, fontWeight: FontWeight.w500)),
            ),
          ),
      ],
    );
  }

  // ── Actus sport ───────────────────────────────────────────────────────────
  Widget _newsSection(BuildContext context) {
    return StreamBuilder<List<CityNewsRecord>>(
      stream: queryCityNewsRecord(city: currentCityKey(), limit: 60),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CityLoader();
        final news = snapshot.data!
            .where((n) => cityNewsMatches(n.title, n.summary, kSportKeywords))
            .take(5)
            .toList();
        if (news.isEmpty) {
          return CityEmptyState(
              icon: Icons.newspaper_outlined,
              message: tr(context, 'sport_no_news'));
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

  // ── Fiches ────────────────────────────────────────────────────────────────
  Widget _practicalSection(BuildContext context, CitySport data) {
    return Column(
      children: [
        for (final info in data.infos)
          CityListTile(
            title: info.title,
            subtitle: info.summary,
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: kCityGreen.withOpacity(0.12),
              child: const Icon(Icons.child_care, color: kCityGreen),
            ),
            onTap: () => showCityInfoSheet(
              context,
              leading: CircleAvatar(
                radius: 22,
                backgroundColor: kCityGreen.withOpacity(0.12),
                child: const Icon(Icons.child_care, color: kCityGreen),
              ),
              title: info.title,
              body: info.body,
              actions: [
                if (info.link.isNotEmpty)
                  CitySheetAction(Icons.open_in_new,
                      tr(context, 'event_see_site'),
                      url: info.link),
              ],
            ),
          ),
        StreamBuilder<List<CityPagesRecord>>(
          stream: queryCityPagesRecord(city: currentCityKey(), theme: 'sport'),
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
  void _showPlace(BuildContext context, CitySport data, SportPlace p) {
    showCityInfoSheet(
      context,
      leading: _PlaceIcon(type: p.type, radius: 22),
      title: p.name,
      subtitle: '${tr(context, _placeStyle[p.type]!.$4)} · ${p.address}',
      lines: [p.sports, ...p.details],
      actions: [
        CitySheetAction(Icons.groups_outlined, tr(context, 'sport_propose_here'),
            onTap: () => _proposeMeetup(context, data, place: p)),
        if (p.hasPosition || p.freeAccess)
          CitySheetAction(
            Icons.directions_outlined,
            tr(context, 'event_directions'),
            url: p.hasPosition
                ? 'https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}'
                : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(p.address)}',
          ),
        if (p.phone.isNotEmpty)
          CitySheetAction(Icons.call_outlined,
              '${tr(context, 'event_call')} ${p.phone}',
              url: 'tel:${p.phone.replaceAll(' ', '')}'),
        if (p.email.isNotEmpty)
          CitySheetAction(Icons.mail_outline, p.email, url: 'mailto:${p.email}'),
        if (p.link.isNotEmpty)
          CitySheetAction(Icons.open_in_new, tr(context, 'event_see_site'),
              url: p.link),
      ],
    );
  }

  void _showClub(BuildContext context, SportClub c) {
    showCityInfoSheet(
      context,
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: kCityGreen.withOpacity(0.12),
        child: Icon(_familyStyle[c.family]!.$1, color: kCityGreen),
      ),
      title: c.name,
      subtitle: tr(context, _familyStyle[c.family]!.$2),
      lines: [c.sports, c.where, if (c.details.isNotEmpty) c.details],
      actions: [
        if (c.phone.isNotEmpty)
          CitySheetAction(Icons.call_outlined,
              '${tr(context, 'event_call')} ${c.phone}',
              url: 'tel:${c.phone.replaceAll(' ', '')}'),
        if (c.email.isNotEmpty)
          CitySheetAction(Icons.mail_outline, c.email, url: 'mailto:${c.email}'),
        if (c.website.isNotEmpty)
          CitySheetAction(Icons.language, tr(context, 'sport_club_site'),
              url: c.website),
      ],
    );
  }

  // ── Proposer une session ──────────────────────────────────────────────────
  void _proposeMeetup(BuildContext context, CitySport data,
      {SportPlace? place}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _MeetupForm(data: data, initialPlace: place),
    );
  }
}

/// Formulaire de création d'une session.
class _MeetupForm extends StatefulWidget {
  const _MeetupForm({required this.data, this.initialPlace});
  final CitySport data;
  final SportPlace? initialPlace;

  @override
  State<_MeetupForm> createState() => _MeetupFormState();
}

class _MeetupFormState extends State<_MeetupForm> {
  late SportPlace _place;
  String _sport = kMeetupSports.first;
  DateTime? _date;
  TimeOfDay? _time;
  int _max = 10;
  final _title = TextEditingController();
  final _notes = TextEditingController();
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final places = _orderedPlaces;
    _place = widget.initialPlace ?? places.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Lieux en accès libre d'abord.
  List<SportPlace> get _orderedPlaces => [
        ...widget.data.places.where((p) => p.freeAccess),
        ...widget.data.places.where((p) => !p.freeAccess),
      ];

  DateTime? get _startsAt => _date == null || _time == null
      ? null
      : DateTime(_date!.year, _date!.month, _date!.day, _time!.hour,
          _time!.minute);

  Future<void> _submit() async {
    final start = _startsAt;
    if (start == null) {
      setState(() => _error = tr(context, 'sport_form_need_date'));
      return;
    }
    if (!start.isAfter(DateTime.now())) {
      setState(() => _error = tr(context, 'sport_form_past'));
      return;
    }
    final me = currentUserReference;
    if (me == null) return;
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final title = _title.text.trim().isEmpty
          ? '$_sport — ${_place.name}'
          : _title.text.trim();
      await SportMeetupsRecord.collection.add(createSportMeetupData(
        cityKey: currentCityKey(),
        placeId: _place.id,
        placeName: _place.name,
        sport: _sport,
        title: title.length > 80 ? title.substring(0, 80) : title,
        notes: _notes.text.trim(),
        startsAt: start,
        maxParticipants: _max,
        authorRef: me,
        authorName: currentUserDisplayName,
      ));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = tr(context, 'sport_form_error');
        });
      }
    }
  }

  InputDecoration _deco(String label) => InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.readexPro(fontSize: 14, color: kCityMuted),
        filled: true,
        fillColor: kCityBg,
        isDense: true,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    final lang = FFLocalizations.of(context).languageCode;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr(context, 'sport_propose'),
                style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kCityText)),
            const SizedBox(height: 4),
            Text(tr(context, 'sport_form_hint'),
                style: GoogleFonts.readexPro(fontSize: 12, color: kCityMuted)),
            const SizedBox(height: 16),
            DropdownButtonFormField<SportPlace>(
              initialValue: _place,
              isExpanded: true,
              decoration: _deco(tr(context, 'sport_form_place')),
              items: [
                for (final p in _orderedPlaces)
                  DropdownMenuItem(
                    value: p,
                    child: Text(
                        p.freeAccess
                            ? '${p.name} · ${tr(context, 'sport_free_badge')}'
                            : p.name,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.readexPro(fontSize: 14)),
                  ),
              ],
              onChanged: (p) => setState(() => _place = p ?? _place),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _sport,
              decoration: _deco(tr(context, 'sport_form_sport')),
              items: [
                for (final s in kMeetupSports)
                  DropdownMenuItem(
                      value: s,
                      child: Text(s, style: GoogleFonts.readexPro(fontSize: 14))),
              ],
              onChanged: (s) => setState(() => _sport = s ?? _sport),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.event, color: kCityGreen),
                    label: Text(
                      _date == null
                          ? tr(context, 'sport_form_date')
                          : dateTimeFormat('EEE d MMM', _date, locale: lang),
                      style: GoogleFonts.readexPro(color: kCityText),
                    ),
                    onPressed: () async {
                      final now = DateTime.now();
                      final d = await showDatePicker(
                        context: context,
                        firstDate: DateTime(now.year, now.month, now.day),
                        lastDate: now.add(const Duration(days: 60)),
                        initialDate: _date ?? now,
                      );
                      if (d != null) setState(() => _date = d);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule, color: kCityGreen),
                    label: Text(
                      _time == null
                          ? tr(context, 'sport_form_time')
                          : _time!.format(context),
                      style: GoogleFonts.readexPro(color: kCityText),
                    ),
                    onPressed: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime:
                            _time ?? const TimeOfDay(hour: 18, minute: 0),
                      );
                      if (t != null) setState(() => _time = t);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(tr(context, 'sport_form_max'),
                      style: GoogleFonts.readexPro(fontSize: 14)),
                ),
                IconButton(
                  onPressed: _max > 2 ? () => setState(() => _max--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_max',
                    style: GoogleFonts.outfit(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: _max < 30 ? () => setState(() => _max++) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _title,
              maxLength: 80,
              decoration: _deco(tr(context, 'sport_form_title')),
            ),
            TextField(
              controller: _notes,
              maxLength: 280,
              maxLines: 3,
              decoration: _deco(tr(context, 'sport_form_notes')),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error,
                    style: GoogleFonts.readexPro(
                        fontSize: 13, color: Colors.red.shade700)),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kCityGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : Text(tr(context, 'sport_form_publish'),
                      style: GoogleFonts.readexPro(fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte d'une session : date, lieu, inscrits, bouton « Je viens ».
class _MeetupCard extends StatefulWidget {
  const _MeetupCard({required this.meetup, required this.places});
  final SportMeetupsRecord meetup;
  final List<SportPlace> places;

  @override
  State<_MeetupCard> createState() => _MeetupCardState();
}

class _MeetupCardState extends State<_MeetupCard> {
  bool _busy = false;

  Future<void> _toggle(bool join) async {
    setState(() => _busy = true);
    try {
      final ok = await setSportMeetupParticipation(
          widget.meetup.reference, currentUserUid, join);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'sport_meetup_full'))));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'sport_form_error'))));
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(tr(context, 'sport_meetup_delete_confirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr(context, 'sport_cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr(context, 'sport_meetup_delete'),
                  style: const TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) await widget.meetup.reference.delete();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.meetup;
    final uid = currentUserUid;
    final mine = m.authorRef?.id == uid;
    final joined = m.participants.contains(uid);
    final lang = FFLocalizations.of(context).languageCode;
    final type = widget.places
        .where((p) => p.id == m.placeId)
        .map((p) => p.type)
        .firstOrNull;
    final color = type == null ? kCityGreen : _placeStyle[type]!.$1;
    return SizedBox(
      width: 260,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(m.sport,
                      style: GoogleFonts.readexPro(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color)),
                ),
                const Spacer(),
                // Ajouter à l'agenda du téléphone (si je participe).
                if (mine || joined)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => addMeetupToCalendar(m),
                      child: const Icon(Icons.calendar_month_outlined,
                          size: 20, color: kCityGreen),
                    ),
                  ),
                if (mine)
                  InkWell(
                    onTap: _delete,
                    child: const Icon(Icons.delete_outline,
                        size: 20, color: kCityMuted),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(m.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kCityText)),
            const SizedBox(height: 4),
            _line(Icons.event,
                dateTimeFormat('EEEE d MMM · HH:mm', m.startsAt, locale: lang)),
            _line(Icons.place_outlined, m.placeName),
            _line(Icons.person_outline,
                '${tr(context, 'sport_meetup_by')} ${m.authorName.isEmpty ? '—' : m.authorName}'),
            if (m.notes.isNotEmpty) _line(Icons.notes, m.notes),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.groups_outlined, size: 18, color: kCityGreen),
                const SizedBox(width: 4),
                Text('${m.participants.length}/${m.maxParticipants}',
                    style: GoogleFonts.readexPro(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kCityText)),
                const Spacer(),
                if (!mine)
                  SizedBox(
                    height: 32,
                    child: joined
                        ? OutlinedButton(
                            onPressed: _busy ? null : () => _toggle(false),
                            child: Text(tr(context, 'sport_meetup_leave'),
                                style: GoogleFonts.readexPro(fontSize: 12)),
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: kCityGreen,
                                foregroundColor: Colors.white),
                            onPressed: _busy || m.isFull
                                ? null
                                : () => _toggle(true),
                            child: Text(
                                tr(context,
                                    m.isFull ? 'sport_meetup_full_short' : 'sport_meetup_join'),
                                style: GoogleFonts.readexPro(fontSize: 12)),
                          ),
                  )
                else
                  Text(tr(context, 'sport_meetup_mine'),
                      style: GoogleFonts.readexPro(
                          fontSize: 12, color: kCityMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(
          children: [
            Icon(icon, size: 14, color: kCityMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.readexPro(fontSize: 12, color: kCityMuted)),
            ),
          ],
        ),
      );
}

class _PlaceIcon extends StatelessWidget {
  const _PlaceIcon({required this.type, this.radius = 28});
  final SportPlaceType type;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (color, icon, _, _) = _placeStyle[type]!;
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withOpacity(0.12),
      child: Icon(icon, color: color, size: radius * 0.9),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: kCityGreen,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text,
            style: GoogleFonts.readexPro(
                fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
      );
}
