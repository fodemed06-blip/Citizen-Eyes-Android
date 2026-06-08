import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class BizPagesRecord extends FirestoreRecord {
  BizPagesRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "GroupID" field.
  String? _groupID;
  String get groupID => _groupID ?? '';
  bool hasGroupID() => _groupID != null;

  // "DateCreated" field.
  DateTime? _dateCreated;
  DateTime? get dateCreated => _dateCreated;
  bool hasDateCreated() => _dateCreated != null;

  // "GroupTitle" field.
  String? _groupTitle;
  String get groupTitle => _groupTitle ?? '';
  bool hasGroupTitle() => _groupTitle != null;

  // "About" field.
  String? _about;
  String get about => _about ?? '';
  bool hasAbout() => _about != null;

  // "GroupPhoto" field.
  String? _groupPhoto;
  String get groupPhoto => _groupPhoto ?? '';
  bool hasGroupPhoto() => _groupPhoto != null;

  // "Moderators_Ref" field.
  List<DocumentReference>? _moderatorsRef;
  List<DocumentReference> get moderatorsRef => _moderatorsRef ?? const [];
  bool hasModeratorsRef() => _moderatorsRef != null;

  // "Administrators_Ref" field.
  List<DocumentReference>? _administratorsRef;
  List<DocumentReference> get administratorsRef =>
      _administratorsRef ?? const [];
  bool hasAdministratorsRef() => _administratorsRef != null;

  // "CreatedBy_Ref" field.
  DocumentReference? _createdByRef;
  DocumentReference? get createdByRef => _createdByRef;
  bool hasCreatedByRef() => _createdByRef != null;

  // "IsPrivate" field.
  bool? _isPrivate;
  bool get isPrivate => _isPrivate ?? false;
  bool hasIsPrivate() => _isPrivate != null;

  // "IsBanned" field.
  bool? _isBanned;
  bool get isBanned => _isBanned ?? false;
  bool hasIsBanned() => _isBanned != null;

  // "UsersFollowing_Ref" field.
  List<DocumentReference>? _usersFollowingRef;
  List<DocumentReference> get usersFollowingRef =>
      _usersFollowingRef ?? const [];
  bool hasUsersFollowingRef() => _usersFollowingRef != null;

  void _initializeFields() {
    _groupID = snapshotData['GroupID'] as String?;
    _dateCreated = snapshotData['DateCreated'] as DateTime?;
    _groupTitle = snapshotData['GroupTitle'] as String?;
    _about = snapshotData['About'] as String?;
    _groupPhoto = snapshotData['GroupPhoto'] as String?;
    _moderatorsRef = getDataList(snapshotData['Moderators_Ref']);
    _administratorsRef = getDataList(snapshotData['Administrators_Ref']);
    _createdByRef = snapshotData['CreatedBy_Ref'] as DocumentReference?;
    _isPrivate = snapshotData['IsPrivate'] as bool?;
    _isBanned = snapshotData['IsBanned'] as bool?;
    _usersFollowingRef = getDataList(snapshotData['UsersFollowing_Ref']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('BizPages');

  static Stream<BizPagesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => BizPagesRecord.fromSnapshot(s));

  static Future<BizPagesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => BizPagesRecord.fromSnapshot(s));

  static BizPagesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      BizPagesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static BizPagesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      BizPagesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'BizPagesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is BizPagesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBizPagesRecordData({
  String? groupID,
  DateTime? dateCreated,
  String? groupTitle,
  String? about,
  String? groupPhoto,
  DocumentReference? createdByRef,
  bool? isPrivate,
  bool? isBanned,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'GroupID': groupID,
      'DateCreated': dateCreated,
      'GroupTitle': groupTitle,
      'About': about,
      'GroupPhoto': groupPhoto,
      'CreatedBy_Ref': createdByRef,
      'IsPrivate': isPrivate,
      'IsBanned': isBanned,
    }.withoutNulls,
  );

  return firestoreData;
}

class BizPagesRecordDocumentEquality implements Equality<BizPagesRecord> {
  const BizPagesRecordDocumentEquality();

  @override
  bool equals(BizPagesRecord? e1, BizPagesRecord? e2) {
    const listEquality = ListEquality();
    return e1?.groupID == e2?.groupID &&
        e1?.dateCreated == e2?.dateCreated &&
        e1?.groupTitle == e2?.groupTitle &&
        e1?.about == e2?.about &&
        e1?.groupPhoto == e2?.groupPhoto &&
        listEquality.equals(e1?.moderatorsRef, e2?.moderatorsRef) &&
        listEquality.equals(e1?.administratorsRef, e2?.administratorsRef) &&
        e1?.createdByRef == e2?.createdByRef &&
        e1?.isPrivate == e2?.isPrivate &&
        e1?.isBanned == e2?.isBanned &&
        listEquality.equals(e1?.usersFollowingRef, e2?.usersFollowingRef);
  }

  @override
  int hash(BizPagesRecord? e) => const ListEquality().hash([
        e?.groupID,
        e?.dateCreated,
        e?.groupTitle,
        e?.about,
        e?.groupPhoto,
        e?.moderatorsRef,
        e?.administratorsRef,
        e?.createdByRef,
        e?.isPrivate,
        e?.isBanned,
        e?.usersFollowingRef
      ]);

  @override
  bool isValidKey(Object? o) => o is BizPagesRecord;
}
