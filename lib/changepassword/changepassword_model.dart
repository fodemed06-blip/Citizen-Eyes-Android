import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'changepassword_widget.dart' show ChangepasswordWidget;
import 'package:flutter/material.dart';

class ChangepasswordModel extends FlutterFlowModel<ChangepasswordWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for passWord widget.
  FocusNode? passWordFocusNode;
  TextEditingController? passWordTextController;
  late bool passWordVisibility;
  String? Function(BuildContext, String?)? passWordTextControllerValidator;
  // State field(s) for Newpassword widget.
  FocusNode? newpasswordFocusNode;
  TextEditingController? newpasswordTextController;
  late bool newpasswordVisibility;
  String? Function(BuildContext, String?)? newpasswordTextControllerValidator;
  // State field(s) for ConfirmepassWord widget.
  FocusNode? confirmepassWordFocusNode;
  TextEditingController? confirmepassWordTextController;
  late bool confirmepassWordVisibility;
  String? Function(BuildContext, String?)?
      confirmepassWordTextControllerValidator;

  @override
  void initState(BuildContext context) {
    passWordVisibility = false;
    newpasswordVisibility = false;
    confirmepassWordVisibility = false;
  }

  @override
  void dispose() {
    passWordFocusNode?.dispose();
    passWordTextController?.dispose();

    newpasswordFocusNode?.dispose();
    newpasswordTextController?.dispose();

    confirmepassWordFocusNode?.dispose();
    confirmepassWordTextController?.dispose();
  }
}
