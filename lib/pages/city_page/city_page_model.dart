import '/flutter_flow/flutter_flow_util.dart';
import '/game/city_api.dart';
import 'city_page_widget.dart' show CityPageWidget;
import 'package:flutter/material.dart';

class CityPageModel extends FlutterFlowModel<CityPageWidget> {
  ///  Local state fields for this page.

  CityState? cityState;
  String? error;
  bool loading = true;
  bool busy = false;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
