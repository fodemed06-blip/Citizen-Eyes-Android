import 'dart:async';

import '/backend/algolia/serialization_util.dart';
import '/backend/algolia/algolia_manager.dart';
import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ReportingsRecord extends FirestoreRecord {
  ReportingsRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "category_ref" field.
  DocumentReference? _categoryRef;
  DocumentReference? get categoryRef => _categoryRef;
  bool hasCategoryRef() => _categoryRef != null;

  // "photos_path" field.
  List<String>? _photosPath;
  List<String> get photosPath => _photosPath ?? const [];
  bool hasPhotosPath() => _photosPath != null;

  // "videos_path" field.
  List<String>? _videosPath;
  List<String> get videosPath => _videosPath ?? const [];
  bool hasVideosPath() => _videosPath != null;

  // "location" field.
  LatLng? _location;
  LatLng? get location => _location;
  bool hasLocation() => _location != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  // "author_ref" field.
  DocumentReference? _authorRef;
  DocumentReference? get authorRef => _authorRef;
  bool hasAuthorRef() => _authorRef != null;

  // "dropdownReport" field.
  String? _dropdownReport;
  String get dropdownReport => _dropdownReport ?? '';
  bool hasDropdownReport() => _dropdownReport != null;

  // "likes" field.
  List<DocumentReference>? _likes;
  List<DocumentReference> get likes => _likes ?? const [];
  bool hasLikes() => _likes != null;

  // "num_likes" field.
  int? _numLikes;
  int get numLikes => _numLikes ?? 0;
  bool hasNumLikes() => _numLikes != null;

  // "num_comment" field.
  int? _numComment;
  int get numComment => _numComment ?? 0;
  bool hasNumComment() => _numComment != null;

  void _initializeFields() {
    _title = snapshotData['title'] as String?;
    _description = snapshotData['description'] as String?;
    _categoryRef = snapshotData['category_ref'] as DocumentReference?;
    _photosPath = getDataList(snapshotData['photos_path']);
    _videosPath = getDataList(snapshotData['videos_path']);
    _location = snapshotData['location'] as LatLng?;
    _createdTime = snapshotData['created_time'] as DateTime?;
    _authorRef = snapshotData['author_ref'] as DocumentReference?;
    _dropdownReport = snapshotData['dropdownReport'] as String?;
    _likes = getDataList(snapshotData['likes']);
    _numLikes = castToType<int>(snapshotData['num_likes']);
    _numComment = castToType<int>(snapshotData['num_comment']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('reportings');

  static Stream<ReportingsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ReportingsRecord.fromSnapshot(s));

  static Future<ReportingsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ReportingsRecord.fromSnapshot(s));

  static ReportingsRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ReportingsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ReportingsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ReportingsRecord._(reference, mapFromFirestore(data));

  static ReportingsRecord fromAlgolia(AlgoliaObjectSnapshot snapshot) =>
      ReportingsRecord.getDocumentFromData(
        {
          'title': snapshot.data['title'],
          'description': snapshot.data['description'],
          'category_ref': convertAlgoliaParam(
            snapshot.data['category_ref'],
            ParamType.DocumentReference,
            false,
          ),
          'photos_path': safeGet(
            () => snapshot.data['photos_path'].toList(),
          ),
          'videos_path': safeGet(
            () => snapshot.data['videos_path'].toList(),
          ),
          'location': convertAlgoliaParam(
            snapshot.data,
            ParamType.LatLng,
            false,
          ),
          'created_time': convertAlgoliaParam(
            snapshot.data['created_time'],
            ParamType.DateTime,
            false,
          ),
          'author_ref': convertAlgoliaParam(
            snapshot.data['author_ref'],
            ParamType.DocumentReference,
            false,
          ),
          'dropdownReport': snapshot.data['dropdownReport'],
          'likes': safeGet(
            () => convertAlgoliaParam<DocumentReference>(
              snapshot.data['likes'],
              ParamType.DocumentReference,
              true,
            ).toList(),
          ),
          'num_likes': convertAlgoliaParam(
            snapshot.data['num_likes'],
            ParamType.int,
            false,
          ),
          'num_comment': convertAlgoliaParam(
            snapshot.data['num_comment'],
            ParamType.int,
            false,
          ),
        },
        ReportingsRecord.collection.doc(snapshot.objectID),
      );

  static Future<List<ReportingsRecord>> search({
    String? term,
    FutureOr<LatLng>? location,
    int? maxResults,
    double? searchRadiusMeters,
    bool useCache = false,
  }) =>
      FFAlgoliaManager.instance
          .algoliaQuery(
            index: 'reportings',
            term: term,
            maxResults: maxResults,
            location: location,
            searchRadiusMeters: searchRadiusMeters,
            useCache: useCache,
          )
          .then((r) => r.map(fromAlgolia).toList());

  @override
  String toString() =>
      'ReportingsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ReportingsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createReportingsRecordData({
  String? title,
  String? description,
  DocumentReference? categoryRef,
  LatLng? location,
  DateTime? createdTime,
  DocumentReference? authorRef,
  String? dropdownReport,
  int? numLikes,
  int? numComment,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'title': title,
      'description': description,
      'category_ref': categoryRef,
      'location': location,
      'created_time': createdTime,
      'author_ref': authorRef,
      'dropdownReport': dropdownReport,
      'num_likes': numLikes,
      'num_comment': numComment,
    }.withoutNulls,
  );

  return firestoreData;
}

class ReportingsRecordDocumentEquality implements Equality<ReportingsRecord> {
  const ReportingsRecordDocumentEquality();

  @override
  bool equals(ReportingsRecord? e1, ReportingsRecord? e2) {
    const listEquality = ListEquality();
    return e1?.title == e2?.title &&
        e1?.description == e2?.description &&
        e1?.categoryRef == e2?.categoryRef &&
        listEquality.equals(e1?.photosPath, e2?.photosPath) &&
        listEquality.equals(e1?.videosPath, e2?.videosPath) &&
        e1?.location == e2?.location &&
        e1?.createdTime == e2?.createdTime &&
        e1?.authorRef == e2?.authorRef &&
        e1?.dropdownReport == e2?.dropdownReport &&
        listEquality.equals(e1?.likes, e2?.likes) &&
        e1?.numLikes == e2?.numLikes &&
        e1?.numComment == e2?.numComment;
  }

  @override
  int hash(ReportingsRecord? e) => const ListEquality().hash([
        e?.title,
        e?.description,
        e?.categoryRef,
        e?.photosPath,
        e?.videosPath,
        e?.location,
        e?.createdTime,
        e?.authorRef,
        e?.dropdownReport,
        e?.likes,
        e?.numLikes,
        e?.numComment
      ]);

  @override
  bool isValidKey(Object? o) => o is ReportingsRecord;
}
