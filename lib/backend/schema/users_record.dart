import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class UsersRecord extends FirestoreRecord {
  UsersRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "email" field.
  String? _email;
  String get email => _email ?? '';
  bool hasEmail() => _email != null;

  // "display_name" field.
  String? _displayName;
  String get displayName => _displayName ?? '';
  bool hasDisplayName() => _displayName != null;

  // "uid" field.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  // "created_time" field.
  DateTime? _createdTime;
  DateTime? get createdTime => _createdTime;
  bool hasCreatedTime() => _createdTime != null;

  // "phone_number" field.
  String? _phoneNumber;
  String get phoneNumber => _phoneNumber ?? '';
  bool hasPhoneNumber() => _phoneNumber != null;

  // "first_name" field.
  String? _firstName;
  String get firstName => _firstName ?? '';
  bool hasFirstName() => _firstName != null;

  // "last_name" field.
  String? _lastName;
  String get lastName => _lastName ?? '';
  bool hasLastName() => _lastName != null;

  // "photo_url" field.
  String? _photoUrl;
  String get photoUrl => _photoUrl ?? '';
  bool hasPhotoUrl() => _photoUrl != null;

  // "biographie" field.
  String? _biographie;
  String get biographie => _biographie ?? '';
  bool hasBiographie() => _biographie != null;

  // "Dropdown" field.
  String? _dropdown;
  String get dropdown => _dropdown ?? '';
  bool hasDropdown() => _dropdown != null;

  // "zipcode" field.
  int? _zipcode;
  int get zipcode => _zipcode ?? 0;
  bool hasZipcode() => _zipcode != null;

  // "state" field.
  String? _state;
  String get state => _state ?? '';
  bool hasState() => _state != null;

  // "usersbeingfollowed" field.
  List<DocumentReference>? _usersbeingfollowed;
  List<DocumentReference> get usersbeingfollowed =>
      _usersbeingfollowed ?? const [];
  bool hasUsersbeingfollowed() => _usersbeingfollowed != null;

  // "userfollowingme" field.
  List<DocumentReference>? _userfollowingme;
  List<DocumentReference> get userfollowingme => _userfollowingme ?? const [];
  bool hasUserfollowingme() => _userfollowingme != null;

  // "IsAccuountSuspended" field.
  bool? _isAccuountSuspended;
  bool get isAccuountSuspended => _isAccuountSuspended ?? false;
  bool hasIsAccuountSuspended() => _isAccuountSuspended != null;

  // "IsAccountBanned" field.
  bool? _isAccountBanned;
  bool get isAccountBanned => _isAccountBanned ?? false;
  bool hasIsAccountBanned() => _isAccountBanned != null;

  // "IsAccountVerified" field.
  bool? _isAccountVerified;
  bool get isAccountVerified => _isAccountVerified ?? false;
  bool hasIsAccountVerified() => _isAccountVerified != null;

  // "isVideo" field.
  bool? _isVideo;
  bool get isVideo => _isVideo ?? false;
  bool hasIsVideo() => _isVideo != null;

  // "shortDescription" field.
  String? _shortDescription;
  String get shortDescription => _shortDescription ?? '';
  bool hasShortDescription() => _shortDescription != null;

  // "last_active_time" field.
  DateTime? _lastActiveTime;
  DateTime? get lastActiveTime => _lastActiveTime;
  bool hasLastActiveTime() => _lastActiveTime != null;

  // "role" field.
  String? _role;
  String get role => _role ?? '';
  bool hasRole() => _role != null;

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "city" field.
  LatLng? _city;
  LatLng? get city => _city;
  bool hasCity() => _city != null;

  // "Cityname" field.
  String? _cityname;
  String get cityname => _cityname ?? '';
  bool hasCityname() => _cityname != null;

  // "city_insee" field : code INSEE de la commune (choisie dans la liste
  // officielle, ce qui distingue les homonymes).
  String? _cityInsee;
  String get cityInsee => _cityInsee ?? '';
  bool hasCityInsee() => _cityInsee != null;

  // "city_postcode" field : code postal de la commune choisie.
  String? _cityPostcode;
  String get cityPostcode => _cityPostcode ?? '';
  bool hasCityPostcode() => _cityPostcode != null;

  // "game_city_name" field : nom de la ville du jeu « Ma ville ».
  String? _gameCityName;
  String get gameCityName => _gameCityName ?? '';
  bool hasGameCityName() => _gameCityName != null;

  // "city_notifications_enabled" field : notifications du jeu (oui par défaut).
  bool? _cityNotificationsEnabled;
  bool get cityNotificationsEnabled => _cityNotificationsEnabled ?? true;
  bool hasCityNotificationsEnabled() => _cityNotificationsEnabled != null;

  // "points" field.
  int? _points;
  int get points => _points ?? 0;
  bool hasPoints() => _points != null;

  // "rank" field.
  int? _rank;
  int get rank => _rank ?? 0;
  bool hasRank() => _rank != null;

  // "redeemable_points" field.
  int? _redeemablePoints;
  int get redeemablePoints => _redeemablePoints ?? 0;
  bool hasRedeemablePoints() => _redeemablePoints != null;

  // "locale" field.
  String? _locale;
  String get locale => _locale ?? '';
  bool hasLocale() => _locale != null;

  // "news_notifications_enabled" field.
  bool? _newsNotificationsEnabled;
  bool get newsNotificationsEnabled => _newsNotificationsEnabled ?? true;
  bool hasNewsNotificationsEnabled() => _newsNotificationsEnabled != null;

  void _initializeFields() {
    _email = snapshotData['email'] as String?;
    _displayName = snapshotData['display_name'] as String?;
    _uid = snapshotData['uid'] as String?;
    _createdTime = snapshotData['created_time'] as DateTime?;
    _phoneNumber = snapshotData['phone_number'] as String?;
    _firstName = snapshotData['first_name'] as String?;
    _lastName = snapshotData['last_name'] as String?;
    _photoUrl = snapshotData['photo_url'] as String?;
    _biographie = snapshotData['biographie'] as String?;
    _dropdown = snapshotData['Dropdown'] as String?;
    _zipcode = castToType<int>(snapshotData['zipcode']);
    _state = snapshotData['state'] as String?;
    _usersbeingfollowed = getDataList(snapshotData['usersbeingfollowed']);
    _userfollowingme = getDataList(snapshotData['userfollowingme']);
    _isAccuountSuspended = snapshotData['IsAccuountSuspended'] as bool?;
    _isAccountBanned = snapshotData['IsAccountBanned'] as bool?;
    _isAccountVerified = snapshotData['IsAccountVerified'] as bool?;
    _isVideo = snapshotData['isVideo'] as bool?;
    _shortDescription = snapshotData['shortDescription'] as String?;
    _lastActiveTime = snapshotData['last_active_time'] as DateTime?;
    _role = snapshotData['role'] as String?;
    _title = snapshotData['title'] as String?;
    _city = snapshotData['city'] as LatLng?;
    _cityname = snapshotData['Cityname'] as String?;
    _cityInsee = snapshotData['city_insee'] as String?;
    _cityPostcode = snapshotData['city_postcode'] as String?;
    _gameCityName = snapshotData['game_city_name'] as String?;
    _cityNotificationsEnabled = snapshotData['city_notifications_enabled'] as bool?;
    _points = castToType<int>(snapshotData['points']);
    _rank = castToType<int>(snapshotData['rank']);
    _redeemablePoints = castToType<int>(snapshotData['redeemable_points']);
    _locale = snapshotData['locale'] as String?;
    _newsNotificationsEnabled =
        snapshotData['news_notifications_enabled'] as bool?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('users');

  static Stream<UsersRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => UsersRecord.fromSnapshot(s));

  static Future<UsersRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => UsersRecord.fromSnapshot(s));

  static UsersRecord fromSnapshot(DocumentSnapshot snapshot) => UsersRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static UsersRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      UsersRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'UsersRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is UsersRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createUsersRecordData({
  String? email,
  String? displayName,
  String? uid,
  DateTime? createdTime,
  String? phoneNumber,
  String? firstName,
  String? lastName,
  String? photoUrl,
  String? biographie,
  String? dropdown,
  int? zipcode,
  String? state,
  bool? isAccuountSuspended,
  bool? isAccountBanned,
  bool? isAccountVerified,
  bool? isVideo,
  String? shortDescription,
  DateTime? lastActiveTime,
  String? role,
  String? title,
  LatLng? city,
  String? cityname,
  String? cityInsee,
  String? cityPostcode,
  String? gameCityName,
  bool? cityNotificationsEnabled,
  int? points,
  int? rank,
  int? redeemablePoints,
  String? locale,
  bool? newsNotificationsEnabled,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'email': email,
      'display_name': displayName,
      'uid': uid,
      'created_time': createdTime,
      'phone_number': phoneNumber,
      'first_name': firstName,
      'last_name': lastName,
      'photo_url': photoUrl,
      'biographie': biographie,
      'Dropdown': dropdown,
      'zipcode': zipcode,
      'state': state,
      'IsAccuountSuspended': isAccuountSuspended,
      'IsAccountBanned': isAccountBanned,
      'IsAccountVerified': isAccountVerified,
      'isVideo': isVideo,
      'shortDescription': shortDescription,
      'last_active_time': lastActiveTime,
      'role': role,
      'title': title,
      'city': city,
      'Cityname': cityname,
      'city_insee': cityInsee,
      'city_postcode': cityPostcode,
      'game_city_name': gameCityName,
      'city_notifications_enabled': cityNotificationsEnabled,
      'points': points,
      'rank': rank,
      'redeemable_points': redeemablePoints,
      'locale': locale,
      'news_notifications_enabled': newsNotificationsEnabled,
    }.withoutNulls,
  );

  return firestoreData;
}

class UsersRecordDocumentEquality implements Equality<UsersRecord> {
  const UsersRecordDocumentEquality();

  @override
  bool equals(UsersRecord? e1, UsersRecord? e2) {
    const listEquality = ListEquality();
    return e1?.email == e2?.email &&
        e1?.displayName == e2?.displayName &&
        e1?.uid == e2?.uid &&
        e1?.createdTime == e2?.createdTime &&
        e1?.phoneNumber == e2?.phoneNumber &&
        e1?.firstName == e2?.firstName &&
        e1?.lastName == e2?.lastName &&
        e1?.photoUrl == e2?.photoUrl &&
        e1?.biographie == e2?.biographie &&
        e1?.dropdown == e2?.dropdown &&
        e1?.zipcode == e2?.zipcode &&
        e1?.state == e2?.state &&
        listEquality.equals(e1?.usersbeingfollowed, e2?.usersbeingfollowed) &&
        listEquality.equals(e1?.userfollowingme, e2?.userfollowingme) &&
        e1?.isAccuountSuspended == e2?.isAccuountSuspended &&
        e1?.isAccountBanned == e2?.isAccountBanned &&
        e1?.isAccountVerified == e2?.isAccountVerified &&
        e1?.isVideo == e2?.isVideo &&
        e1?.shortDescription == e2?.shortDescription &&
        e1?.lastActiveTime == e2?.lastActiveTime &&
        e1?.role == e2?.role &&
        e1?.title == e2?.title &&
        e1?.city == e2?.city &&
        e1?.cityname == e2?.cityname &&
        e1?.cityInsee == e2?.cityInsee &&
        e1?.cityPostcode == e2?.cityPostcode &&
        e1?.gameCityName == e2?.gameCityName &&
        e1?.cityNotificationsEnabled == e2?.cityNotificationsEnabled &&
        e1?.points == e2?.points &&
        e1?.rank == e2?.rank &&
        e1?.redeemablePoints == e2?.redeemablePoints &&
        e1?.locale == e2?.locale &&
        e1?.newsNotificationsEnabled == e2?.newsNotificationsEnabled;
  }

  @override
  int hash(UsersRecord? e) => const ListEquality().hash([
        e?.email,
        e?.displayName,
        e?.uid,
        e?.createdTime,
        e?.phoneNumber,
        e?.firstName,
        e?.lastName,
        e?.photoUrl,
        e?.biographie,
        e?.dropdown,
        e?.zipcode,
        e?.state,
        e?.usersbeingfollowed,
        e?.userfollowingme,
        e?.isAccuountSuspended,
        e?.isAccountBanned,
        e?.isAccountVerified,
        e?.isVideo,
        e?.shortDescription,
        e?.lastActiveTime,
        e?.role,
        e?.title,
        e?.city,
        e?.cityname,
        e?.cityInsee,
        e?.cityPostcode,
        e?.gameCityName,
        e?.cityNotificationsEnabled,
        e?.points,
        e?.rank,
        e?.redeemablePoints,
        e?.locale,
        e?.newsNotificationsEnabled,
      ]);

  @override
  bool isValidKey(Object? o) => o is UsersRecord;
}
