import 'dart:async';

import 'serialization_util.dart';
import '/backend/backend.dart';
import '../../flutter_flow/flutter_flow_util.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';


final _handledMessageIds = <String?>{};

class PushNotificationsHandler extends StatefulWidget {
  const PushNotificationsHandler({Key? key, required this.child})
      : super(key: key);

  final Widget child;

  @override
  _PushNotificationsHandlerState createState() =>
      _PushNotificationsHandlerState();
}

class _PushNotificationsHandlerState extends State<PushNotificationsHandler> {
  bool _loading = false;

  Future handleOpenedPushNotification() async {
    if (isWeb) {
      return;
    }

    final notification = await FirebaseMessaging.instance.getInitialMessage();
    if (notification != null) {
      await _handlePushNotification(notification);
    }
    FirebaseMessaging.onMessageOpenedApp.listen(_handlePushNotification);
  }

  Future _handlePushNotification(RemoteMessage message) async {
    if (_handledMessageIds.contains(message.messageId)) {
      return;
    }
    _handledMessageIds.add(message.messageId);

    safeSetState(() => _loading = true);
    try {
      final initialPageName = message.data['initialPageName'] as String;
      final initialParameterData = getInitialParameterData(message.data);
      final parametersBuilder = parametersBuilderMap[initialPageName];
      if (parametersBuilder != null) {
        final parameterData = await parametersBuilder(initialParameterData);
        if (mounted) {
          context.pushNamed(
            initialPageName,
            pathParameters: parameterData.pathParameters,
            extra: parameterData.extra,
          );
        } else {
          appNavigatorKey.currentContext?.pushNamed(
            initialPageName,
            pathParameters: parameterData.pathParameters,
            extra: parameterData.extra,
          );
        }
      }
    } catch (e) {
      print('Error: $e');
    } finally {
      safeSetState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      handleOpenedPushNotification();
    });
  }

  @override
  Widget build(BuildContext context) => _loading
      ? isWeb
          ? Container()
          : Container(
              color: Colors.white,
              child: Center(
                child: Image.asset(
                  'assets/images/logo-png.png',
                  width: 230.0,
                  fit: BoxFit.contain,
                ),
              ),
            )
      : widget.child;
}

class ParameterData {
  const ParameterData(
      {this.requiredParams = const {}, this.allParams = const {}});
  final Map<String, String?> requiredParams;
  final Map<String, dynamic> allParams;

  Map<String, String> get pathParameters => Map.fromEntries(
        requiredParams.entries
            .where((e) => e.value != null)
            .map((e) => MapEntry(e.key, e.value!)),
      );
  Map<String, dynamic> get extra => Map.fromEntries(
        allParams.entries.where((e) => e.value != null),
      );

  static Future<ParameterData> Function(Map<String, dynamic>) none() =>
      (data) async => ParameterData();
}

final parametersBuilderMap =
    <String, Future<ParameterData> Function(Map<String, dynamic>)>{
  'Authentification': ParameterData.none(),
  'Onboarding': ParameterData.none(),
  'Information_profil': ParameterData.none(),
  'EditProfile': ParameterData.none(),
  'MapPagemodel': ParameterData.none(),
  'NewsPage': ParameterData.none(),
  'CityPage': ParameterData.none(),
  'ProfilePage': ParameterData.none(),
  'UpdateReportings': (data) async => ParameterData(
        allParams: {
          'reportingsRef': await getDocumentParameter<ReportingsRecord>(
              data, 'reportingsRef', ReportingsRecord.fromSnapshot),
          'myreportingsRef':
              getParameter<DocumentReference>(data, 'myreportingsRef'),
        },
      ),
  'ArticlePage': (data) async => ParameterData(
        allParams: <String, dynamic>{},
      ),
  'WebPage': (data) async => ParameterData(
        allParams: {
          'webAdress': getParameter<String>(data, 'webAdress'),
        },
      ),
  'ReportingsDetails': (data) async => ParameterData(
        allParams: {
          'refReportings':
              getParameter<DocumentReference>(data, 'refReportings'),
        },
      ),
  'HomePage': ParameterData.none(),
  'Reportpage': (data) async => ParameterData(
        allParams: {
          'refreport': await getDocumentParameter<ReportingsRecord>(
              data, 'refreport', ReportingsRecord.fromSnapshot),
        },
      ),
  'MapPage': ParameterData.none(),
  'changepassword': ParameterData.none(),
  'RankingPage': (data) async => ParameterData(
        allParams: {
          'rank': getParameter<int>(data, 'rank'),
        },
      ),
  'AnnouncementResponse': (data) async => ParameterData(
        allParams: {
          'announcementRef':
              getParameter<DocumentReference>(data, 'announcementRef'),
        },
      ),
};

Map<String, dynamic> getInitialParameterData(Map<String, dynamic> data) {
  try {
    final parameterDataStr = data['parameterData'];
    if (parameterDataStr == null ||
        parameterDataStr is! String ||
        parameterDataStr.isEmpty) {
      return {};
    }
    return jsonDecode(parameterDataStr) as Map<String, dynamic>;
  } catch (e) {
    print('Error parsing parameter data: $e');
    return {};
  }
}
