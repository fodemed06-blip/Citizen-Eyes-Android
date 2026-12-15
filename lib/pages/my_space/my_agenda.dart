import 'package:add_2_calendar/add_2_calendar.dart' as cal;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_common.dart' show hasTime;

/// « Mes rendez-vous » de Mon espace.
///
/// Trois sources réunies dans une seule liste :
/// - `sport`  : rendez-vous sport rejoints (collection `sport_meetups`) ;
/// - `event`  : événements de la ville gardés ;
/// - `perso`  : rendez-vous ajoutés par l'utilisateur.
/// Les deux derniers sont dans `users/{uid}/agenda_items` (lecture et écriture
/// réservées au propriétaire, voir firestore.rules).

class AgendaItem {
  AgendaItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.start,
    this.end,
    this.hasTime = true,
    this.location = '',
    this.notes = '',
    this.eventId = '',
    this.ref,
  });

  /// Identifiant stable : `sport_<id>`, `event_<id>` ou l'id du document perso.
  final String id;
  final String kind;
  final String title;
  final DateTime start;
  final DateTime? end;

  /// Faux pour un événement sur la journée (pas d'heure connue).
  final bool hasTime;
  final String location;
  final String notes;
  final String eventId;

  /// Document `agenda_items` (null pour un rendez-vous sport).
  final DocumentReference? ref;

  DateTime get endOrDefault =>
      end ?? (hasTime ? start.add(const Duration(hours: 1)) : start);

  bool get isPast => endOrDefault.isBefore(DateTime.now());

  static AgendaItem fromDoc(DocumentSnapshot snap) {
    final d = snap.data() as Map<String, dynamic>? ?? {};
    return AgendaItem(
      id: snap.id,
      kind: d['kind'] as String? ?? 'perso',
      title: d['title'] as String? ?? '',
      start: (d['start_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      end: (d['end_at'] as Timestamp?)?.toDate(),
      hasTime: d['has_time'] as bool? ?? true,
      location: d['location'] as String? ?? '',
      notes: d['notes'] as String? ?? '',
      eventId: d['event_id'] as String? ?? '',
      ref: snap.reference,
    );
  }

  static AgendaItem fromMeetup(SportMeetupsRecord m) => AgendaItem(
        id: 'sport_${m.reference.id}',
        kind: 'sport',
        title: m.title.isNotEmpty ? m.title : m.sport,
        start: m.startsAt ?? DateTime.now(),
        location: m.placeName,
        notes: [m.sport, if (m.notes.isNotEmpty) m.notes].join(' · '),
      );
}

CollectionReference<Map<String, dynamic>> _myAgenda() => FirebaseFirestore
    .instance
    .collection('users')
    .doc(currentUserUid)
    .collection('agenda_items');

/// Événements gardés et rendez-vous perso de l'utilisateur.
Stream<List<AgendaItem>> myAgendaItemsStream() => _myAgenda()
    .orderBy('start_at')
    .snapshots()
    .map((q) => q.docs.map(AgendaItem.fromDoc).toList());

/// Rendez-vous sport rejoints (à venir ou d'il y a moins de 2 h).
Stream<List<AgendaItem>> myMeetupsStream() => FirebaseFirestore.instance
        .collection('sport_meetups')
        .where('participants', arrayContains: currentUserUid)
        .snapshots()
        .map((q) {
      final limit = DateTime.now().subtract(const Duration(hours: 2));
      return q.docs
          .map(SportMeetupsRecord.fromSnapshot)
          .where((m) => m.startsAt != null && m.startsAt!.isAfter(limit))
          .map(AgendaItem.fromMeetup)
          .toList();
    });

// ── Événements gardés ──────────────────────────────────────────────────────
String _eventDocId(String eventId) => 'event_$eventId';

Stream<bool> isEventSavedStream(String eventId) => _myAgenda()
    .doc(_eventDocId(eventId))
    .snapshots()
    .map((s) => s.exists);

Future<void> setEventSaved(CityEventsRecord e, bool saved) async {
  final doc = _myAgenda().doc(_eventDocId(e.reference.id));
  if (!saved) {
    await doc.delete();
    return;
  }
  final start = e.startAt ?? DateTime.now();
  await doc.set({
    'kind': 'event',
    'title': _cut(e.title, 120),
    'start_at': Timestamp.fromDate(start),
    if (e.endAt != null) 'end_at': Timestamp.fromDate(e.endAt!),
    'has_time': hasTime(start),
    'location': _cut(e.locationName, 200),
    'notes': _cut(e.summary, 500),
    'event_id': e.reference.id,
    'created_at': FieldValue.serverTimestamp(),
  });
}

// ── Rendez-vous perso ──────────────────────────────────────────────────────
Future<void> savePersonalAppointment({
  DocumentReference? ref,
  required String title,
  required DateTime start,
  String location = '',
  String notes = '',
}) async {
  final data = {
    'kind': 'perso',
    'title': _cut(title, 120),
    'start_at': Timestamp.fromDate(start),
    'has_time': true,
    'location': _cut(location, 200),
    'notes': _cut(notes, 500),
  };
  if (ref == null) {
    await _myAgenda().add({...data, 'created_at': FieldValue.serverTimestamp()});
  } else {
    await ref.update(data);
  }
}

String _cut(String s, int max) => s.length <= max ? s : s.substring(0, max);

// ── Interrupteur général des rappels (Profil) ──────────────────────────────
const _allOffKey = 'myspace_reminders_enabled';

Future<bool> loadRemindersEnabled() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_allOffKey) ?? true;
}

Future<void> saveRemindersEnabled(bool on) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_allOffKey, on);
}

// ── Rappels désactivés (préférence locale) ─────────────────────────────────
const _offKey = 'myspace_reminders_off';

Future<Set<String>> loadRemindersOff() async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(_offKey) ?? const []).toSet();
}

Future<void> saveRemindersOff(Set<String> ids) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_offKey, ids.toList());
}

// ── Ajouter à l'agenda du téléphone ────────────────────────────────────────
/// Ouvre le calendrier du téléphone pré-rempli (Android, iOS), ou Google
/// Agenda dans un nouvel onglet sur le web.
Future<void> addToDeviceCalendar({
  required String title,
  required DateTime start,
  DateTime? end,
  bool allDay = false,
  String location = '',
  String notes = '',
}) async {
  final stop = end ??
      (allDay ? start : start.add(const Duration(hours: 1)));
  if (kIsWeb) {
    await launchURL(googleCalendarUrl(
        title: title,
        start: start,
        end: stop,
        allDay: allDay,
        location: location,
        notes: notes));
    return;
  }
  await cal.Add2Calendar.addEvent2Cal(cal.Event(
    title: title,
    description: notes,
    location: location,
    startDate: start,
    endDate: stop,
    allDay: allDay,
    timeZone: 'Europe/Paris',
  ));
}

Future<void> addItemToDeviceCalendar(AgendaItem item) => addToDeviceCalendar(
      title: item.title,
      start: item.start,
      end: item.end,
      allDay: !item.hasTime,
      location: item.location,
      notes: item.notes,
    );

/// Lien « Ajouter à Google Agenda » (heures en UTC).
String googleCalendarUrl({
  required String title,
  required DateTime start,
  required DateTime end,
  bool allDay = false,
  String location = '',
  String notes = '',
}) {
  String two(int n) => n.toString().padLeft(2, '0');
  String day(DateTime d) => '${d.year}${two(d.month)}${two(d.day)}';
  String utc(DateTime d) {
    final u = d.toUtc();
    return '${day(u)}T${two(u.hour)}${two(u.minute)}00Z';
  }

  final dates = allDay
      ? '${day(start)}/${day((end.isAfter(start) ? end : start).add(const Duration(days: 1)))}'
      : '${utc(start)}/${utc(end)}';
  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': title,
    'dates': dates,
    if (location.isNotEmpty) 'location': location,
    if (notes.isNotEmpty) 'details': notes,
  }).toString();
}
