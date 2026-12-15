import '/flutter_flow/flutter_flow_util.dart';
import 'reporting_moderation_widget.dart' show ReportingModerationWidget;
import 'package:flutter/material.dart';

class ReportingModerationModel
    extends FlutterFlowModel<ReportingModerationWidget> {
  // State field(s) for TabBar widget.
  TabController? tabBarController;
  int get tabBarCurrentIndex =>
      tabBarController != null ? tabBarController!.index : 0;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    tabBarController?.dispose();
  }
}
