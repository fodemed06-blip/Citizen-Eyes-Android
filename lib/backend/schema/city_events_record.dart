import '/backend/schema/util/firestore_util.dart';

import 'index.dart';

/// Contenu municipal publié par la mairie / l'admin (collection `city_events`).
class CityEventsRecord extends FirestoreRecord {
  CityEventsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  String get title => snapshotData['title'] as String? ?? '';
  String get description => snapshotData['description'] as String? ?? '';
  String get imageUrl => snapshotData['image_url'] as String? ?? '';
  String get locationName => snapshotData['location_name'] as String? ?? '';
  String get linkUrl => snapshotData['link_url'] as String? ?? '';
  String get city => snapshotData['city'] as String? ?? '';
  DateTime? get startAt => snapshotData['start_at'] as DateTime?;
  DateTime? get endAt => snapshotData['end_at'] as DateTime?;
  LatLng? get location => snapshotData['location'] as LatLng?;

  // Détails extraits de la page de l'événement (voir city_feeds.js).
  String get summary => snapshotData['summary'] as String? ?? '';
  String get timeLabel => snapshotData['time_label'] as String? ?? '';
  List<String> get tags =>
      (snapshotData['tags'] as List?)?.map((e) => '$e').toList() ?? const [];
  List<({String label, String value})> get practicalInfo =>
      (snapshotData['practical_info'] as List?)
          ?.whereType<Map>()
          .map((m) => (label: '${m['label'] ?? ''}', value: '${m['value'] ?? ''}'))
          .where((e) => e.label.isNotEmpty && e.value.isNotEmpty)
          .toList() ??
      const [];
  String get phone => snapshotData['phone'] as String? ?? '';
  String get email => snapshotData['email'] as String? ?? '';
  String get ticketUrl => snapshotData['ticket_url'] as String? ?? '';
  String get videoUrl => snapshotData['video_url'] as String? ?? '';
  String get pageUrl => snapshotData['page_url'] as String? ?? '';
  void _initializeFields() {}

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('city_events');

  static Stream<CityEventsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CityEventsRecord.fromSnapshot(s));

  static Future<CityEventsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CityEventsRecord.fromSnapshot(s));

  static CityEventsRecord fromSnapshot(DocumentSnapshot snapshot) => CityEventsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CityEventsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CityEventsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() => 'CityEventsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CityEventsRecord && reference.path.hashCode == other.reference.path.hashCode;
}
