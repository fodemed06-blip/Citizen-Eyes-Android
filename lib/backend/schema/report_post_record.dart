import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ReportPostRecord extends FirestoreRecord {
  ReportPostRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "created_at" field.
  DateTime? _createdAt;
  DateTime? get createdAt => _createdAt;
  bool hasCreatedAt() => _createdAt != null;

  // "reported_by" field.
  DocumentReference? _reportedBy;
  DocumentReference? get reportedBy => _reportedBy;
  bool hasReportedBy() => _reportedBy != null;

  // "reason" field.
  String? _reason;
  String get reason => _reason ?? '';
  bool hasReason() => _reason != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _createdAt = snapshotData['created_at'] as DateTime?;
    _reportedBy = snapshotData['reported_by'] as DocumentReference?;
    _reason = snapshotData['reason'] as String?;
    _description = snapshotData['description'] as String?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('reportPost')
          : FirebaseFirestore.instance.collectionGroup('reportPost');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('reportPost').doc(id);

  static Stream<ReportPostRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ReportPostRecord.fromSnapshot(s));

  static Future<ReportPostRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ReportPostRecord.fromSnapshot(s));

  static ReportPostRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ReportPostRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ReportPostRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ReportPostRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ReportPostRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ReportPostRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createReportPostRecordData({
  DateTime? createdAt,
  DocumentReference? reportedBy,
  String? reason,
  String? description,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'created_at': createdAt,
      'reported_by': reportedBy,
      'reason': reason,
      'description': description,
    }.withoutNulls,
  );

  return firestoreData;
}

class ReportPostRecordDocumentEquality implements Equality<ReportPostRecord> {
  const ReportPostRecordDocumentEquality();

  @override
  bool equals(ReportPostRecord? e1, ReportPostRecord? e2) {
    return e1?.createdAt == e2?.createdAt &&
        e1?.reportedBy == e2?.reportedBy &&
        e1?.reason == e2?.reason &&
        e1?.description == e2?.description;
  }

  @override
  int hash(ReportPostRecord? e) => const ListEquality()
      .hash([e?.createdAt, e?.reportedBy, e?.reason, e?.description]);

  @override
  bool isValidKey(Object? o) => o is ReportPostRecord;
}
