import '/backend/schema/util/firestore_util.dart';

import 'index.dart';

/// Contenu municipal publié par la mairie / l'admin (collection `city_news`).
class CityNewsRecord extends FirestoreRecord {
  CityNewsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  String get title => snapshotData['title'] as String? ?? '';
  String get summary => snapshotData['summary'] as String? ?? '';
  String get body => snapshotData['body'] as String? ?? '';
  String get imageUrl => snapshotData['image_url'] as String? ?? '';
  String get linkUrl => snapshotData['link_url'] as String? ?? '';
  String get city => snapshotData['city'] as String? ?? '';
  DateTime? get publishedAt => snapshotData['published_at'] as DateTime?;
  void _initializeFields() {}

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('city_news');

  static Stream<CityNewsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CityNewsRecord.fromSnapshot(s));

  static Future<CityNewsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CityNewsRecord.fromSnapshot(s));

  static CityNewsRecord fromSnapshot(DocumentSnapshot snapshot) => CityNewsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CityNewsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CityNewsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() => 'CityNewsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CityNewsRecord && reference.path.hashCode == other.reference.path.hashCode;
}
