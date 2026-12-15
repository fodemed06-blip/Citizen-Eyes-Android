import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class RewardsRecord extends FirestoreRecord {
  RewardsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "name" field.
  String? _name;
  String get name => _name ?? '';
  bool hasName() => _name != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "image_url" field.
  String? _imageUrl;
  String get imageUrl => _imageUrl ?? '';
  bool hasImageUrl() => _imageUrl != null;

  // "cost_points" field.
  int? _costPoints;
  int get costPoints => _costPoints ?? 0;
  bool hasCostPoints() => _costPoints != null;

  // "type" field.
  String? _type;
  String get type => _type ?? '';
  bool hasType() => _type != null;

  // "partner_name" field.
  String? _partnerName;
  String get partnerName => _partnerName ?? '';
  bool hasPartnerName() => _partnerName != null;

  // "is_active" field.
  bool? _isActive;
  bool get isActive => _isActive ?? false;
  bool hasIsActive() => _isActive != null;

  // "stock" field.
  int? _stock;
  int? get stock => _stock;
  bool hasStock() => _stock != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  void _initializeFields() {
    _name = snapshotData['name'] as String?;
    _description = snapshotData['description'] as String?;
    _imageUrl = snapshotData['image_url'] as String?;
    _costPoints = castToType<int>(snapshotData['cost_points']);
    _type = snapshotData['type'] as String?;
    _partnerName = snapshotData['partner_name'] as String?;
    _isActive = snapshotData['is_active'] as bool?;
    _stock = castToType<int>(snapshotData['stock']);
    _createdTime = snapshotData['created_time'] as DateTime?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('rewards');

  static Stream<RewardsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => RewardsRecord.fromSnapshot(s));

  static Future<RewardsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => RewardsRecord.fromSnapshot(s));

  static RewardsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      RewardsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static RewardsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      RewardsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'RewardsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is RewardsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createRewardsRecordData({
  String? name,
  String? description,
  String? imageUrl,
  int? costPoints,
  String? type,
  String? partnerName,
  bool? isActive,
  int? stock,
  DateTime? createdTime,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'cost_points': costPoints,
      'type': type,
      'partner_name': partnerName,
      'is_active': isActive,
      'stock': stock,
      'created_time': createdTime,
    }.withoutNulls,
  );

  return firestoreData;
}

class RewardsRecordDocumentEquality implements Equality<RewardsRecord> {
  const RewardsRecordDocumentEquality();

  @override
  bool equals(RewardsRecord? e1, RewardsRecord? e2) {
    return e1?.name == e2?.name &&
        e1?.description == e2?.description &&
        e1?.imageUrl == e2?.imageUrl &&
        e1?.costPoints == e2?.costPoints &&
        e1?.type == e2?.type &&
        e1?.partnerName == e2?.partnerName &&
        e1?.isActive == e2?.isActive &&
        e1?.stock == e2?.stock &&
        e1?.createdTime == e2?.createdTime;
  }

  @override
  int hash(RewardsRecord? e) => const ListEquality().hash([
        e?.name,
        e?.description,
        e?.imageUrl,
        e?.costPoints,
        e?.type,
        e?.partnerName,
        e?.isActive,
        e?.stock,
        e?.createdTime,
      ]);

  @override
  bool isValidKey(Object? o) => o is RewardsRecord;
}
