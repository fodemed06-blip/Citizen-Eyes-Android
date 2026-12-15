import '/flutter_flow/flutter_flow_util.dart';
import 'announcement_respond_widget.dart' show AnnouncementResponseWidget;
import 'package:flutter/material.dart';

class AnnouncementResponseModel
    extends FlutterFlowModel<AnnouncementResponseWidget> {
  TextEditingController? commentController;
  FocusNode? commentFocusNode;
  String? selectedResponse;
  bool isSubmitting = false;
  bool isLoadingExisting = true;
  DateTime? existingCreatedAt;

  @override
  void initState(BuildContext context) {
    commentController = TextEditingController();
    commentFocusNode = FocusNode();
  }

  @override
  void dispose() {
    commentController?.dispose();
    commentFocusNode?.dispose();
  }
}
