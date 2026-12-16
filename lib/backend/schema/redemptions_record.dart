import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class RedemptionsRecord extends FirestoreRecord {
  RedemptionsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "user_ref" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "reward_ref" field.
  DocumentReference? _rewardRef;
  DocumentReference? get rewardRef => _rewardRef;
  bool hasRewardRef() => _rewardRef != null;

  // "reward_name_snapshot" field.
  String? _rewardNameSnapshot;
  String get rewardNameSnapshot => _rewardNameSnapshot ?? '';
  bool hasRewardNameSnapshot() => _rewardNameSnapshot != null;

  // "points_spent" field.
  int? _pointsSpent;
  int get pointsSpent => _pointsSpent ?? 0;
  bool hasPointsSpent() => _pointsSpent != null;

  // "status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  // "requested_at" field.
  DateTime? _requestedAt;
  DateTime? get requestedAt => _requestedAt;
  bool hasRequestedAt() => _requestedAt != null;

  // "fulfilled_at" field.
  DateTime? _fulfilledAt;
  DateTime? get fulfilledAt => _fulfilledAt;
  bool hasFulfilledAt() => _fulfilledAt != null;

  // "admin_note" field.
  String? _adminNote;
  String get adminNote => _adminNote ?? '';
  bool hasAdminNote() => _adminNote != null;

  void _initializeFields() {
    _userRef = snapshotData['user_ref'] as DocumentReference?;
    _rewardRef = snapshotData['reward_ref'] as DocumentReference?;
    _rewardNameSnapshot = snapshotData['reward_name_snapshot'] as String?;
    _pointsSpent = castToType<int>(snapshotData['points_spent']);
    _status = snapshotData['status'] as String?;
    _requestedAt = snapshotData['requested_at'] as DateTime?;
    _fulfilledAt = snapshotData['fulfilled_at'] as DateTime?;
    _adminNote = snapshotData['admin_note'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('redemptions');

  static Stream<RedemptionsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => RedemptionsRecord.fromSnapshot(s));

  static Future<RedemptionsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => RedemptionsRecord.fromSnapshot(s));

  static RedemptionsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      RedemptionsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static RedemptionsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      RedemptionsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'RedemptionsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is RedemptionsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createRedemptionsRecordData({
  DocumentReference? userRef,
  DocumentReference? rewardRef,
  String? rewardNameSnapshot,
  int? pointsSpent,
  String? status,
  DateTime? requestedAt,
  DateTime? fulfilledAt,
  String? adminNote,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'user_ref': userRef,
      'reward_ref': rewardRef,
      'reward_name_snapshot': rewardNameSnapshot,
      'points_spent': pointsSpent,
      'status': status,
      'requested_at': requestedAt,
      'fulfilled_at': fulfilledAt,
      'admin_note': adminNote,
    }.withoutNulls,
  );

  return firestoreData;
}

class RedemptionsRecordDocumentEquality
    implements Equality<RedemptionsRecord> {
  const RedemptionsRecordDocumentEquality();

  @override
  bool equals(RedemptionsRecord? e1, RedemptionsRecord? e2) {
    return e1?.userRef == e2?.userRef &&
        e1?.rewardRef == e2?.rewardRef &&
        e1?.rewardNameSnapshot == e2?.rewardNameSnapshot &&
        e1?.pointsSpent == e2?.pointsSpent &&
        e1?.status == e2?.status &&
        e1?.requestedAt == e2?.requestedAt &&
        e1?.fulfilledAt == e2?.fulfilledAt &&
        e1?.adminNote == e2?.adminNote;
  }

  @override
  int hash(RedemptionsRecord? e) => const ListEquality().hash([
        e?.userRef,
        e?.rewardRef,
        e?.rewardNameSnapshot,
        e?.pointsSpent,
        e?.status,
        e?.requestedAt,
        e?.fulfilledAt,
        e?.adminNote,
      ]);

  @override
  bool isValidKey(Object? o) => o is RedemptionsRecord;
}
