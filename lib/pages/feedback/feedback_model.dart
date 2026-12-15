import '/flutter_flow/flutter_flow_util.dart';
import 'feedback_widget.dart' show FeedbackWidget;
import 'package:flutter/material.dart';

class FeedbackModel extends FlutterFlowModel<FeedbackWidget> {
  TextEditingController? commentController;
  FocusNode? commentFocusNode;
  int rating = 0;
  bool isSubmitting = false;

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
