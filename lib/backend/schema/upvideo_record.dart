import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class UpvideoRecord extends FirestoreRecord {
  UpvideoRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "video" field.
  String? _video;
  String get video => _video ?? '';
  bool hasVideo() => _video != null;

  // "Titre" field.
  String? _titre;
  String get titre => _titre ?? '';
  bool hasTitre() => _titre != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _video = snapshotData['video'] as String?;
    _titre = snapshotData['Titre'] as String?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('upvideo')
          : FirebaseFirestore.instance.collectionGroup('upvideo');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('upvideo').doc(id);

  static Stream<UpvideoRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => UpvideoRecord.fromSnapshot(s));

  static Future<UpvideoRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => UpvideoRecord.fromSnapshot(s));

  static UpvideoRecord fromSnapshot(DocumentSnapshot snapshot) =>
      UpvideoRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static UpvideoRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      UpvideoRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'UpvideoRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is UpvideoRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createUpvideoRecordData({
  String? video,
  String? titre,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'video': video,
      'Titre': titre,
    }.withoutNulls,
  );

  return firestoreData;
}

class UpvideoRecordDocumentEquality implements Equality<UpvideoRecord> {
  const UpvideoRecordDocumentEquality();

  @override
  bool equals(UpvideoRecord? e1, UpvideoRecord? e2) {
    return e1?.video == e2?.video && e1?.titre == e2?.titre;
  }

  @override
  int hash(UpvideoRecord? e) => const ListEquality().hash([e?.video, e?.titre]);

  @override
  bool isValidKey(Object? o) => o is UpvideoRecord;
}
