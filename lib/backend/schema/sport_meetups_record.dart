import '/backend/schema/util/firestore_util.dart';

import 'index.dart';

/// Session sportive proposée par un habitant (collection `sport_meetups`).
/// Les règles Firestore limitent ce que chacun peut écrire : voir
/// firebase/firestore.rules.
class SportMeetupsRecord extends FirestoreRecord {
  SportMeetupsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data);

  String get cityKey => snapshotData['city_key'] as String? ?? '';
  String get placeId => snapshotData['place_id'] as String? ?? '';
  String get placeName => snapshotData['place_name'] as String? ?? '';
  String get sport => snapshotData['sport'] as String? ?? '';
  String get title => snapshotData['title'] as String? ?? '';
  String get notes => snapshotData['notes'] as String? ?? '';
  DateTime? get startsAt => snapshotData['starts_at'] as DateTime?;
  int get maxParticipants =>
      (snapshotData['max_participants'] as num?)?.toInt() ?? 0;
  DocumentReference? get authorRef =>
      snapshotData['author_ref'] as DocumentReference?;
  String get authorName => snapshotData['author_name'] as String? ?? '';
  List<String> get participants =>
      ((snapshotData['participants'] as List?) ?? const [])
          .whereType<String>()
          .toList();

  bool get isFull => participants.length >= maxParticipants;

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('sport_meetups');

  static SportMeetupsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      SportMeetupsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  @override
  String toString() =>
      'SportMeetupsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is SportMeetupsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

/// Données d'une nouvelle session : l'auteur est le seul inscrit au départ.
Map<String, dynamic> createSportMeetupData({
  required String cityKey,
  required String placeId,
  required String placeName,
  required String sport,
  required String title,
  required String notes,
  required DateTime startsAt,
  required int maxParticipants,
  required DocumentReference authorRef,
  required String authorName,
}) =>
    {
      'city_key': cityKey,
      'place_id': placeId,
      'place_name': placeName,
      'sport': sport,
      'title': title,
      'notes': notes,
      'starts_at': startsAt,
      'max_participants': maxParticipants,
      'author_ref': authorRef,
      'author_name': authorName,
      'participants': [authorRef.id],
      'created_at': FieldValue.serverTimestamp(),
    };
