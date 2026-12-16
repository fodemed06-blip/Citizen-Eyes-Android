import '/flutter_flow/flutter_flow_util.dart';
import 'announcement_create_widget.dart' show AnnouncementCreateWidget;
import 'package:flutter/material.dart';

class AnnouncementCreateModel extends FlutterFlowModel<AnnouncementCreateWidget> {
  TextEditingController? titleController;
  FocusNode? titleFocusNode;
  TextEditingController? messageController;
  FocusNode? messageFocusNode;
  bool isSubmitting = false;

  @override
  void initState(BuildContext context) {
    titleController = TextEditingController();
    titleFocusNode = FocusNode();
    messageController = TextEditingController();
    messageFocusNode = FocusNode();
  }

  @override
  void dispose() {
    titleController?.dispose();
    titleFocusNode?.dispose();
    messageController?.dispose();
    messageFocusNode?.dispose();
  }
}
