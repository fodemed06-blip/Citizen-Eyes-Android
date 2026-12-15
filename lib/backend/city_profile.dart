import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '/auth/firebase_auth/auth_util.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/backend/schema/users_record.dart';
import '/flutter_flow/lat_lng.dart';

/// Commune de France, issue de la liste officielle (geo.api.gouv.fr).
class CommuneHit {
  const CommuneHit({
    required this.insee,
    required this.name,
    required this.postcodes,
    this.department = '',
    this.departmentCode = '',
    this.population,
    this.lat,
    this.lng,
  });

  final String insee;
  final String name;
  final List<String> postcodes;
  final String department;
  final String departmentCode;
  final int? population;
  final double? lat;
  final double? lng;

  String get postcode => postcodes.isNotEmpty ? postcodes.first : '';

  /// « Maurepas (78310) · Yvelines ».
  String get label {
    final pc = postcode.isNotEmpty ? ' ($postcode)' : '';
    final dep = department.isNotEmpty ? ' · $department' : '';
    return '$name$pc$dep';
  }

  /// Partie « commune » de la fiche renvoyée par getCityProfile.
  factory CommuneHit.fromProfile(Map<String, dynamic> m) => CommuneHit(
        insee: '${m['insee'] ?? ''}',
        name: '${m['name'] ?? ''}',
        postcodes: ((m['postcodes'] as List?) ?? const [])
            .map((e) => '$e')
            .toList(),
        department: '${m['department'] ?? ''}',
        departmentCode: '${m['department_code'] ?? ''}',
        population: (m['population'] as num?)?.toInt(),
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
      );

  factory CommuneHit.fromGeoApi(Map<String, dynamic> m) {
    final centre = (m['centre'] as Map?)?['coordinates'] as List?;
    final dep = m['departement'] as Map?;
    return CommuneHit(
      insee: '${m['code'] ?? ''}',
      name: '${m['nom'] ?? ''}',
      postcodes: ((m['codesPostaux'] as List?) ?? const [])
          .map((e) => '$e')
          .toList(),
      department: '${dep?['nom'] ?? ''}',
      departmentCode: '${dep?['code'] ?? ''}',
      population: (m['population'] as num?)?.toInt(),
      lat: centre != null && centre.length > 1
          ? (centre[1] as num).toDouble()
          : null,
      lng: centre != null && centre.isNotEmpty
          ? (centre[0] as num).toDouble()
          : null,
    );
  }
}

const _geoFields = 'code,nom,codesPostaux,centre,departement,population';

Future<List<CommuneHit>> _geoQuery(Map<String, String> params) async {
  final uri = Uri.https('geo.api.gouv.fr', '/communes', {
    ...params,
    'fields': _geoFields,
  });
  final res = await http.get(uri).timeout(const Duration(seconds: 12));
  if (res.statusCode != 200) return [];
  final data = jsonDecode(utf8.decode(res.bodyBytes));
  if (data is! List) return [];
  return data
      .whereType<Map>()
      .map((m) => CommuneHit.fromGeoApi(Map<String, dynamic>.from(m)))
      .where((c) => c.insee.isNotEmpty && c.name.isNotEmpty)
      .toList();
}

/// Recherche par nom ou par code postal (5 chiffres).
Future<List<CommuneHit>> searchCommunes(String query) async {
  final q = query.trim();
  if (q.length < 2) return [];
  if (RegExp(r'^\d{5}$').hasMatch(q)) {
    return _geoQuery({'codePostal': q});
  }
  return _geoQuery({'nom': q, 'boost': 'population', 'limit': '12'});
}

/// Commune qui contient ce point (bouton « Ma position »).
Future<CommuneHit?> communeAt(double lat, double lng) async {
  final list = await _geoQuery({'lat': '$lat', 'lon': '$lng'});
  return list.isEmpty ? null : list.first;
}

/// Enregistre la commune choisie sur le profil de l'utilisateur.
Future<void> saveUserCommune(CommuneHit c, {String? postcode}) async {
  final ref = currentUserReference;
  if (ref == null) return;
  await ref.update(createUsersRecordData(
    cityname: c.name,
    cityInsee: c.insee,
    cityPostcode: postcode ?? c.postcode,
    city: c.lat != null && c.lng != null ? LatLng(c.lat!, c.lng!) : null,
  ));
}

bool _migrationTried = false;

/// Migration silencieuse : un ancien compte n'a que le nom de sa ville
/// (texte libre). On le résout une fois, en prenant la commune la plus
/// peuplée de ce nom ; l'utilisateur peut corriger depuis son profil.
Future<void> ensureUserCityInsee() async {
  if (_migrationTried) return;
  final user = currentUserDocument;
  if (user == null) return;
  _migrationTried = true;
  if (user.cityInsee.isNotEmpty) return;
  final name = user.cityname.split(',').first.trim();
  if (name.isEmpty) return;
  try {
    final hits = await _geoQuery({'nom': name, 'boost': 'population', 'limit': '5'});
    if (hits.isEmpty) return;
    final norm = name.toLowerCase();
    final exact = hits.where((h) => h.name.toLowerCase() == norm).toList();
    final pick = exact.isNotEmpty ? exact.first : null;
    // Sans correspondance exacte du nom, on ne devine pas.
    if (pick == null) return;
    await user.reference.update(createUsersRecordData(
      cityInsee: pick.insee,
      cityPostcode: user.zipcode > 0 &&
              pick.postcodes.contains(user.zipcode.toString().padLeft(5, '0'))
          ? user.zipcode.toString().padLeft(5, '0')
          : pick.postcode,
    ));
  } catch (e) {
    debugPrint('ensureUserCityInsee: $e');
  }
}

// ── Profil de commune (fonction getCityProfile) ───────────────────────────

class CityMairie {
  CityMairie(Map<String, dynamic> m)
      : name = '${m['name'] ?? ''}',
        address = '${m['address'] ?? ''}',
        postcode = '${m['postcode'] ?? ''}',
        city = '${m['city'] ?? ''}',
        lat = (m['lat'] as num?)?.toDouble(),
        lng = (m['lng'] as num?)?.toDouble(),
        phone = '${m['phone'] ?? ''}',
        email = '${m['email'] ?? ''}',
        website = '${m['website'] ?? ''}',
        hours = ((m['hours'] as List?) ?? const [])
            .whereType<Map>()
            .map((d) => MairieDay(Map<String, dynamic>.from(d)))
            .toList();

  final String name;
  final String address;
  final String postcode;
  final String city;
  final double? lat;
  final double? lng;
  final String phone;
  final String email;
  final String website;

  /// 7 jours, lundi en premier.
  final List<MairieDay> hours;

  String get fullAddress =>
      [address, [postcode, city].where((s) => s.isNotEmpty).join(' ')]
          .where((s) => s.isNotEmpty)
          .join(', ');

  bool get hasHours => hours.any((d) => d.slots.isNotEmpty);

  /// Horaires d'un jour (1 = lundi … 7 = dimanche, comme DateTime.weekday).
  MairieDay? day(int weekday) =>
      hours.length == 7 ? hours[weekday - 1] : null;

  /// État à l'instant [now] (heure locale de l'appareil).
  MairieStatus statusAt(DateTime now) {
    final d = day(now.weekday);
    if (d == null || !hasHours) return const MairieStatus.unknown();
    final minutes = now.hour * 60 + now.minute;
    for (final s in d.ranges) {
      if (minutes < s.$1) return MairieStatus.opensAt(_fmt(s.$1));
      if (minutes < s.$2) return MairieStatus.openUntil(_fmt(s.$2));
    }
    return const MairieStatus.closedToday();
  }

  static String _fmt(int m) =>
      '${m ~/ 60}h${(m % 60).toString().padLeft(2, '0')}';
}

class MairieDay {
  MairieDay(Map<String, dynamic> m)
      : slots = ((m['slots'] as List?) ?? const []).map((e) => '$e').toList(),
        comment = '${m['comment'] ?? ''}';

  /// « 08:30-12:30 ».
  final List<String> slots;
  final String comment;

  /// Créneaux en minutes depuis minuit.
  List<(int, int)> get ranges {
    int toMin(String s) {
      final p = s.split(':');
      return int.parse(p[0]) * 60 + int.parse(p[1]);
    }

    final out = <(int, int)>[];
    for (final s in slots) {
      final p = s.split('-');
      if (p.length != 2) continue;
      try {
        out.add((toMin(p[0]), toMin(p[1])));
      } catch (_) {}
    }
    return out;
  }

  /// « 8h30 – 12h30, 14h00 – 17h00 ».
  String get label => slots
      .map((s) => s
          .split('-')
          .map((t) => t.replaceFirst(':', 'h').replaceFirst(RegExp(r'^0'), ''))
          .join(' – '))
      .join(', ');
}

enum MairieState { unknown, open, opensLater, closed }

class MairieStatus {
  const MairieStatus._(this.state, this.time);
  const MairieStatus.unknown() : this._(MairieState.unknown, '');
  const MairieStatus.openUntil(String t) : this._(MairieState.open, t);
  const MairieStatus.opensAt(String t) : this._(MairieState.opensLater, t);
  const MairieStatus.closedToday() : this._(MairieState.closed, '');

  final MairieState state;
  final String time;
}

class CitySchool {
  CitySchool(Map<String, dynamic> m)
      : id = '${m['id'] ?? ''}',
        name = '${m['name'] ?? ''}',
        type = '${m['type'] ?? ''}',
        nature = '${m['nature'] ?? ''}',
        isPublic = m['public'] != false,
        maternelle = m['maternelle'] == true,
        elementaire = m['elementaire'] == true,
        address = '${m['address'] ?? ''}',
        postcode = '${m['postcode'] ?? ''}',
        phone = '${m['phone'] ?? ''}',
        email = '${m['email'] ?? ''}',
        website = '${m['website'] ?? ''}',
        canteen = m['canteen'] == true,
        lat = (m['lat'] as num?)?.toDouble(),
        lng = (m['lng'] as num?)?.toDouble();

  final String id;
  final String name;

  /// « Ecole », « Collège », « Lycée », « EREA »…
  final String type;
  final String nature;
  final bool isPublic;
  final bool maternelle;
  final bool elementaire;
  final String address;
  final String postcode;
  final String phone;
  final String email;
  final String website;
  final bool canteen;
  final double? lat;
  final double? lng;

  bool get isEcole => type.toLowerCase().startsWith('ecole') ||
      type.toLowerCase().startsWith('école');
  bool get isCollege => type.toLowerCase().startsWith('coll');
  bool get isLycee => type.toLowerCase().startsWith('lyc');
}

class CityProfile {
  CityProfile(Map<String, dynamic> m)
      : insee = '${m['insee'] ?? ''}',
        commune = m['commune'] is Map
            ? CommuneHit.fromProfile(Map<String, dynamic>.from(m['commune']))
            : null,
        mairie = m['mairie'] is Map
            ? CityMairie(Map<String, dynamic>.from(m['mairie']))
            : null,
        schools = ((m['schools'] as List?) ?? const [])
            .whereType<Map>()
            .map((s) => CitySchool(Map<String, dynamic>.from(s)))
            .toList();

  final String insee;
  final CommuneHit? commune;
  final CityMairie? mairie;
  final List<CitySchool> schools;
}

final _profiles = <String, Future<CityProfile?>>{};

/// Profil d'une commune, mis en cache en mémoire pour la session.
Future<CityProfile?> cityProfile(String insee) {
  if (insee.isEmpty) return Future.value(null);
  return _profiles.putIfAbsent(insee, () async {
    try {
      final data = await makeCloudCall(
        'getCityProfile',
        {'insee': insee},
        timeout: const Duration(seconds: 120),
      );
      if (data.isEmpty || data['insee'] == null) {
        _profiles.remove(insee);
        return null;
      }
      return CityProfile(data);
    } catch (e) {
      debugPrint('cityProfile($insee): $e');
      _profiles.remove(insee);
      return null;
    }
  });
}

/// Profil de la commune de l'utilisateur connecté.
Future<CityProfile?> currentCityProfile() =>
    cityProfile(currentUserDocument?.cityInsee ?? '');
