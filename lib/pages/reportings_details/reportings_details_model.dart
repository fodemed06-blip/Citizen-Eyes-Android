import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'reportings_details_widget.dart' show ReportingsDetailsWidget;
import 'package:flutter/material.dart';

class ReportingsDetailsModel extends FlutterFlowModel<ReportingsDetailsWidget> {
  ///  Local state fields for this page.

  bool showComment = false;

  ///  State fields for stateful widgets in this page.

  // State field(s) for PageView widget.
  PageController? pageViewController;

  int get pageViewCurrentIndex => pageViewController != null &&
          pageViewController!.hasClients &&
          pageViewController!.page != null
      ? pageViewController!.page!.round()
      : 0;
  // State field(s) for TextFieldComment widget.
  FocusNode? textFieldCommentFocusNode;
  TextEditingController? textFieldCommentTextController;
  String? Function(BuildContext, String?)?
      textFieldCommentTextControllerValidator;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    textFieldCommentFocusNode?.dispose();
    textFieldCommentTextController?.dispose();
  }
}
