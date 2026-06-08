import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MyReportingsRecord extends FirestoreRecord {
  MyReportingsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "reporting_ref" field.
  DocumentReference? _reportingRef;
  DocumentReference? get reportingRef => _reportingRef;
  bool hasReportingRef() => _reportingRef != null;

  // "date_time" field.
  DateTime? _dateTime;
  DateTime? get dateTime => _dateTime;
  bool hasDateTime() => _dateTime != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _reportingRef = snapshotData['reporting_ref'] as DocumentReference?;
    _dateTime = snapshotData['date_time'] as DateTime?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('my_reportings')
          : FirebaseFirestore.instance.collectionGroup('my_reportings');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('my_reportings').doc(id);

  static Stream<MyReportingsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => MyReportingsRecord.fromSnapshot(s));

  static Future<MyReportingsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => MyReportingsRecord.fromSnapshot(s));

  static MyReportingsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      MyReportingsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static MyReportingsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      MyReportingsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'MyReportingsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is MyReportingsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createMyReportingsRecordData({
  DocumentReference? reportingRef,
  DateTime? dateTime,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'reporting_ref': reportingRef,
      'date_time': dateTime,
    }.withoutNulls,
  );

  return firestoreData;
}

class MyReportingsRecordDocumentEquality
    implements Equality<MyReportingsRecord> {
  const MyReportingsRecordDocumentEquality();

  @override
  bool equals(MyReportingsRecord? e1, MyReportingsRecord? e2) {
    return e1?.reportingRef == e2?.reportingRef && e1?.dateTime == e2?.dateTime;
  }

  @override
  int hash(MyReportingsRecord? e) =>
      const ListEquality().hash([e?.reportingRef, e?.dateTime]);

  @override
  bool isValidKey(Object? o) => o is MyReportingsRecord;
}
