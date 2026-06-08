// ignore_for_file: unnecessary_getters_setters
import '/backend/algolia/serialization_util.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '/backend/schema/util/firestore_util.dart';

import '/flutter_flow/flutter_flow_util.dart';

class TranslatedDataStruct extends FFFirebaseStruct {
  TranslatedDataStruct({
    String? en,
    String? fr,
    String? es,
    String? de,
    FirestoreUtilData firestoreUtilData = const FirestoreUtilData(),
  })  : _en = en,
        _fr = fr,
        _es = es,
        _de = de,
        super(firestoreUtilData);

  // "en" field.
  String? _en;
  String get en => _en ?? '';
  set en(String? val) => _en = val;

  bool hasEn() => _en != null;

  // "fr" field.
  String? _fr;
  String get fr => _fr ?? '';
  set fr(String? val) => _fr = val;

  bool hasFr() => _fr != null;

  // "es" field.
  String? _es;
  String get es => _es ?? '';
  set es(String? val) => _es = val;

  bool hasEs() => _es != null;

  // "de" field.
  String? _de;
  String get de => _de ?? '';
  set de(String? val) => _de = val;

  bool hasDe() => _de != null;

  static TranslatedDataStruct fromMap(Map<String, dynamic> data) =>
      TranslatedDataStruct(
        en: data['en'] as String?,
        fr: data['fr'] as String?,
        es: data['es'] as String?,
        de: data['de'] as String?,
      );

  static TranslatedDataStruct? maybeFromMap(dynamic data) => data is Map
      ? TranslatedDataStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'en': _en,
        'fr': _fr,
        'es': _es,
        'de': _de,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'en': serializeParam(
          _en,
          ParamType.String,
        ),
        'fr': serializeParam(
          _fr,
          ParamType.String,
        ),
        'es': serializeParam(
          _es,
          ParamType.String,
        ),
        'de': serializeParam(
          _de,
          ParamType.String,
        ),
      }.withoutNulls;

  static TranslatedDataStruct fromSerializableMap(Map<String, dynamic> data) =>
      TranslatedDataStruct(
        en: deserializeParam(
          data['en'],
          ParamType.String,
          false,
        ),
        fr: deserializeParam(
          data['fr'],
          ParamType.String,
          false,
        ),
        es: deserializeParam(
          data['es'],
          ParamType.String,
          false,
        ),
        de: deserializeParam(
          data['de'],
          ParamType.String,
          false,
        ),
      );

  static TranslatedDataStruct fromAlgoliaData(Map<String, dynamic> data) =>
      TranslatedDataStruct(
        en: convertAlgoliaParam(
          data['en'],
          ParamType.String,
          false,
        ),
        fr: convertAlgoliaParam(
          data['fr'],
          ParamType.String,
          false,
        ),
        es: convertAlgoliaParam(
          data['es'],
          ParamType.String,
          false,
        ),
        de: convertAlgoliaParam(
          data['de'],
          ParamType.String,
          false,
        ),
        firestoreUtilData: FirestoreUtilData(
          clearUnsetFields: false,
          create: true,
        ),
      );

  @override
  String toString() => 'TranslatedDataStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is TranslatedDataStruct &&
        en == other.en &&
        fr == other.fr &&
        es == other.es &&
        de == other.de;
  }

  @override
  int get hashCode => const ListEquality().hash([en, fr, es, de]);
}

TranslatedDataStruct createTranslatedDataStruct({
  String? en,
  String? fr,
  String? es,
  String? de,
  Map<String, dynamic> fieldValues = const {},
  bool clearUnsetFields = true,
  bool create = false,
  bool delete = false,
}) =>
    TranslatedDataStruct(
      en: en,
      fr: fr,
      es: es,
      de: de,
      firestoreUtilData: FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
        delete: delete,
        fieldValues: fieldValues,
      ),
    );

TranslatedDataStruct? updateTranslatedDataStruct(
  TranslatedDataStruct? translatedData, {
  bool clearUnsetFields = true,
  bool create = false,
}) =>
    translatedData
      ?..firestoreUtilData = FirestoreUtilData(
        clearUnsetFields: clearUnsetFields,
        create: create,
      );

void addTranslatedDataStructData(
  Map<String, dynamic> firestoreData,
  TranslatedDataStruct? translatedData,
  String fieldName, [
  bool forFieldValue = false,
]) {
  firestoreData.remove(fieldName);
  if (translatedData == null) {
    return;
  }
  if (translatedData.firestoreUtilData.delete) {
    firestoreData[fieldName] = FieldValue.delete();
    return;
  }
  final clearFields =
      !forFieldValue && translatedData.firestoreUtilData.clearUnsetFields;
  if (clearFields) {
    firestoreData[fieldName] = <String, dynamic>{};
  }
  final translatedDataData =
      getTranslatedDataFirestoreData(translatedData, forFieldValue);
  final nestedData =
      translatedDataData.map((k, v) => MapEntry('$fieldName.$k', v));

  final mergeFields = translatedData.firestoreUtilData.create || clearFields;
  firestoreData
      .addAll(mergeFields ? mergeNestedFields(nestedData) : nestedData);
}

Map<String, dynamic> getTranslatedDataFirestoreData(
  TranslatedDataStruct? translatedData, [
  bool forFieldValue = false,
]) {
  if (translatedData == null) {
    return {};
  }
  final firestoreData = mapToFirestore(translatedData.toMap());

  // Add any Firestore field values
  mapToFirestore(translatedData.firestoreUtilData.fieldValues)
      .forEach((k, v) => firestoreData[k] = v);

  return forFieldValue ? mergeNestedFields(firestoreData) : firestoreData;
}

List<Map<String, dynamic>> getTranslatedDataListFirestoreData(
  List<TranslatedDataStruct>? translatedDatas,
) =>
    translatedDatas
        ?.map((e) => getTranslatedDataFirestoreData(e, true))
        .toList() ??
    [];
