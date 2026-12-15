import 'dart:convert';

import 'package:flutter/foundation.dart';

import '/flutter_flow/flutter_flow_util.dart';
import 'api_manager.dart';

export 'api_manager.dart' show ApiCallResponse;

const _kPrivateApiFunctionName = 'ffPrivateApiCall';

class APIArticlesCall {
  static Future<ApiCallResponse> call({
    String? selectedQuery = 'Politique',
    String? initialValue = 'France',
    String? hl = 'fr',
    String? gl = 'FR',
    String? ceid = 'FR:fr',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'API Articles',
      apiUrl: 'https://api.rss2json.com/v1/api.json',
      callType: ApiCallType.GET,
      headers: {},
      params: {
        'rss_url':
            'https://news.google.com/rss/search?q=$selectedQuery&hl=$hl&gl=$gl&ceid=$ceid',
        'count': '10',
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static int? nbArticles(dynamic response) => castToType<int>(getJsonField(
        response,
        r'''$.feed.totalItems''',
      ));
}

class APIYoutubeVideosCall {
  static Future<ApiCallResponse> call({
    String? query = 'urbanisme',
    String? relevanceLanguage = 'fr',
    String? regionCode = 'FR',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'API Youtube Videos',
      apiUrl: 'https://www.googleapis.com/youtube/v3/search',
      callType: ApiCallType.GET,
      headers: {},
      params: {
        'part': 'snippet',
        'type': 'video',
        'order': 'date',
        'maxResults': '10',
        'q': query,
        'relevanceLanguage': relevanceLanguage,
        'regionCode': regionCode,
        'key': 'AIzaSyDW2B8w8uHdkO4RjAqpQZfAxN75QOx_j-I',
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: true,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }
}

class APIAirQualityCall {
  static Future<ApiCallResponse> call({
    String? cityName = 'Maurepas',
    String? lang = 'fr',
  }) async {
    return ApiManager.instance.makeApiCall(
      callName: 'API AirQuality',
      apiUrl: 'https://api.weatherapi.com/v1/current.json',
      callType: ApiCallType.GET,
      headers: {},
      params: {
        'q': cityName,
        'key': "3e2155a702974e288f0172756252009",
        'lang': lang,
      },
      returnBody: true,
      encodeBodyUtf8: false,
      decodeUtf8: false,
      cache: false,
      isStreamingApi: false,
      alwaysAllowBody: false,
    );
  }

  static String? nomdelaVille(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.location.name''',
      ));
  static String? descrptionmeteo(dynamic response) =>
      castToType<String>(getJsonField(
        response,
        r'''$.current.condition.text''',
      ));
  static double? temperature(dynamic response) =>
      castToType<double>(getJsonField(
        response,
        r'''$.current.temp_c''',
      ));
  static double? vitesseVent(dynamic response) =>
      castToType<double>(getJsonField(
        response,
        r'''$.current.wind_kph''',
      ));
  static int? humidite(dynamic response) => castToType<int>(getJsonField(
        response,
        r'''$.current.humidity''',
      ));
}

class ApiPagingParams {
  int nextPageNumber = 0;
  int numItems = 0;
  dynamic lastResponse;

  ApiPagingParams({
    required this.nextPageNumber,
    required this.numItems,
    required this.lastResponse,
  });

  @override
  String toString() =>
      'PagingParams(nextPageNumber: $nextPageNumber, numItems: $numItems, lastResponse: $lastResponse,)';
}

String _toEncodable(dynamic item) {
  if (item is DocumentReference) {
    return item.path;
  }
  return item;
}

String _serializeList(List? list) {
  list ??= <String>[];
  try {
    return json.encode(list, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("List serialization failed. Returning empty list.");
    }
    return '[]';
  }
}

String _serializeJson(dynamic jsonVar, [bool isList = false]) {
  jsonVar ??= (isList ? [] : {});
  try {
    return json.encode(jsonVar, toEncodable: _toEncodable);
  } catch (_) {
    if (kDebugMode) {
      print("Json serialization failed. Returning empty json.");
    }
    return isList ? '[]' : '{}';
  }
}
