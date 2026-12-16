import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import 'creat_reportings_widget.dart' show CreatReportingsWidget;
import 'package:flutter/material.dart';

class CreatReportingsModel extends FlutterFlowModel<CreatReportingsWidget> {
  ///  Local state fields for this component.

  int? photoNumber;

  LatLng? reportingLocation;

  ///  State fields for stateful widgets in this component.

  bool isDataUploading_uploadDataMc = false;
  List<FFUploadedFile> uploadedLocalFiles_uploadDataMc = [];
  List<FFUploadedFile> uploadedLocalVideoFiles = [];

  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();
  // State field(s) for Title_field widget.
  FocusNode? titleFieldFocusNode;
  TextEditingController? titleFieldTextController;
  String? Function(BuildContext, String?)? titleFieldTextControllerValidator;
  // State field(s) for Description_field widget.
  FocusNode? descriptionFieldFocusNode;
  TextEditingController? descriptionFieldTextController;
  String? Function(BuildContext, String?)?
      descriptionFieldTextControllerValidator;
  // State field(s) for DropDown_report widget.
  String? dropDownReportValue;
  FormFieldController<String>? dropDownReportValueController;
  bool isDataUploading_uploadData19w = false;
  List<FFUploadedFile> uploadedLocalFiles_uploadData19w = [];
  List<String> uploadedFileUrls_uploadData19w = [];

  // Stores action output result for [Backend Call - Create Document] action in Button widget.
  ReportingsRecord? newReporting;

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {
    titleFieldFocusNode?.dispose();
    titleFieldTextController?.dispose();

    descriptionFieldFocusNode?.dispose();
    descriptionFieldTextController?.dispose();
  }
}
