import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class AnnouncementResponsesRecord extends FirestoreRecord {
  AnnouncementResponsesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "user_ref" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "response" field.
  String? _response;
  String get response => _response ?? '';
  bool hasResponse() => _response != null;

  // "comment" field.
  String? _comment;
  String get comment => _comment ?? '';
  bool hasComment() => _comment != null;

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "updated_at" field.
  DateTime? _updatedAt;
  DateTime? get updatedAt => _updatedAt;
  bool hasUpdatedAt() => _updatedAt != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _userRef = snapshotData['user_ref'] as DocumentReference?;
    _response = snapshotData['response'] as String?;
    _comment = snapshotData['comment'] as String?;
    _createdAt = snapshotData['created_at'] as DateTime?;
    _updatedAt = snapshotData['updated_at'] as DateTime?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('responses')
          : FirebaseFirestore.instance.collectionGroup('responses');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('responses').doc(id);

  static Stream<AnnouncementResponsesRecord> getDocument(
          DocumentReference ref) =>
      ref.snapshots().map((s) => AnnouncementResponsesRecord.fromSnapshot(s));

  static Future<AnnouncementResponsesRecord> getDocumentOnce(
          DocumentReference ref) =>
      ref.get().then((s) => AnnouncementResponsesRecord.fromSnapshot(s));

  static AnnouncementResponsesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      AnnouncementResponsesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static AnnouncementResponsesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      AnnouncementResponsesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'AnnouncementResponsesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is AnnouncementResponsesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createAnnouncementResponsesRecordData({
  DocumentReference? userRef,
  String? response,
  String? comment,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'user_ref': userRef,
      'response': response,
      'comment': comment,
      'created_at': createdAt,
      'updated_at': updatedAt,
    }.withoutNulls,
  );

  return firestoreData;
}

class AnnouncementResponsesRecordDocumentEquality
    implements Equality<AnnouncementResponsesRecord> {
  const AnnouncementResponsesRecordDocumentEquality();

  @override
  bool equals(AnnouncementResponsesRecord? e1, AnnouncementResponsesRecord? e2) {
    return e1?.userRef == e2?.userRef &&
        e1?.response == e2?.response &&
        e1?.comment == e2?.comment &&
        e1?.createdAt == e2?.createdAt &&
        e1?.updatedAt == e2?.updatedAt;
  }

  @override
  int hash(AnnouncementResponsesRecord? e) => const ListEquality().hash(
      [e?.userRef, e?.response, e?.comment, e?.createdAt, e?.updatedAt]);

  @override
  bool isValidKey(Object? o) => o is AnnouncementResponsesRecord;
}
