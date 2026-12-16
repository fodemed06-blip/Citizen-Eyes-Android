import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'information_profil_widget.dart' show InformationProfilWidget;
import 'package:flutter/material.dart';

class InformationProfilModel extends FlutterFlowModel<InformationProfilWidget> {
  ///  Local state fields for this page.

  String? oldPhotoUrl;

  ///  State fields for stateful widgets in this page.

  final formKey = GlobalKey<FormState>();
  bool isDataUploading_uploadData1mc = false;
  FFUploadedFile uploadedLocalFile_uploadData1mc =
      FFUploadedFile(bytes: Uint8List.fromList([]), originalFilename: '');
  String uploadedFileUrl_uploadData1mc = '';

  // State field(s) for Namefield widget.
  FocusNode? namefieldFocusNode;
  TextEditingController? namefieldTextController;
  String? Function(BuildContext, String?)? namefieldTextControllerValidator;
  String? _namefieldTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Veuillez remplir le champ \"nom\"';
    }

    return null;
  }

  // State field(s) for pseudofield widget.
  FocusNode? pseudofieldFocusNode;
  TextEditingController? pseudofieldTextController;
  String? Function(BuildContext, String?)? pseudofieldTextControllerValidator;
  String? _pseudofieldTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Veuillez remplir le champ \"pseudo\"';
    }

    return null;
  }

  // State field(s) for cityfield widget.
  FocusNode? cityfieldFocusNode;
  TextEditingController? cityfieldTextController;
  String? Function(BuildContext, String?)? cityfieldTextControllerValidator;
  String? _cityfieldTextControllerValidator(BuildContext context, String? val) {
    if (val == null || val.isEmpty) {
      return 'Veuillez remplir le champ \"ville\"';
    }

    return null;
  }

  // State field(s) for gameCityfield widget (nom de la ville du jeu).
  FocusNode? gameCityfieldFocusNode;
  TextEditingController? gameCityfieldTextController;
  String? Function(BuildContext, String?)? gameCityfieldTextControllerValidator;
  String? _gameCityfieldTextControllerValidator(
      BuildContext context, String? val) {
    if (val == null || val.trim().isEmpty) {
      return FFLocalizations.of(context).getText('city_name_required');
    }
    return null;
  }

  // State field(s) for PlacePicker widget.
  FFPlace placePickerValue = FFPlace();
  // State field(s) for myBio widget.
  FocusNode? myBioFocusNode;
  TextEditingController? myBioTextController;
  String? Function(BuildContext, String?)? myBioTextControllerValidator;
  String? _myBioTextControllerValidator(BuildContext context, String? val) {
    return null;
  }

  @override
  void initState(BuildContext context) {
    namefieldTextControllerValidator = _namefieldTextControllerValidator;
    pseudofieldTextControllerValidator = _pseudofieldTextControllerValidator;
    cityfieldTextControllerValidator = _cityfieldTextControllerValidator;
    gameCityfieldTextControllerValidator = _gameCityfieldTextControllerValidator;
    myBioTextControllerValidator = _myBioTextControllerValidator;
  }

  @override
  void dispose() {
    namefieldFocusNode?.dispose();
    namefieldTextController?.dispose();

    pseudofieldFocusNode?.dispose();
    pseudofieldTextController?.dispose();

    cityfieldFocusNode?.dispose();
    cityfieldTextController?.dispose();

    gameCityfieldFocusNode?.dispose();
    gameCityfieldTextController?.dispose();

    myBioFocusNode?.dispose();
    myBioTextController?.dispose();
  }
}
