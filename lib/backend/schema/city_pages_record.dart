import '/backend/schema/util/firestore_util.dart';

import 'index.dart';

/// Contenu municipal publié par la mairie / l'admin (collection `city_pages`).
class CityPagesRecord extends FirestoreRecord {
  CityPagesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  String get theme => snapshotData['theme'] as String? ?? '';
  String get title => snapshotData['title'] as String? ?? '';
  String get summary => snapshotData['summary'] as String? ?? '';
  String get body => snapshotData['body'] as String? ?? '';
  String get imageUrl => snapshotData['image_url'] as String? ?? '';
  String get linkUrl => snapshotData['link_url'] as String? ?? '';
  String get city => snapshotData['city'] as String? ?? '';
  int get order => (snapshotData['order'] as num?)?.toInt() ?? 0;
  void _initializeFields() {}

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('city_pages');

  static Stream<CityPagesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => CityPagesRecord.fromSnapshot(s));

  static Future<CityPagesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => CityPagesRecord.fromSnapshot(s));

  static CityPagesRecord fromSnapshot(DocumentSnapshot snapshot) => CityPagesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static CityPagesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      CityPagesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() => 'CityPagesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is CityPagesRecord && reference.path.hashCode == other.reference.path.hashCode;
}
