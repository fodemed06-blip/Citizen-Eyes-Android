import 'dart:async';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_place_picker.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/form_field_controller.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/upload_data.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_webservice/places.dart' as gplaces;
import 'package:google_api_headers/google_api_headers.dart';
import 'package:geolocator/geolocator.dart';
import 'creat_reportings_model.dart';
export 'creat_reportings_model.dart';

class _DuplicateMatch {
  _DuplicateMatch({required this.record, required this.distanceMeters});

  final ReportingsRecord record;
  final double distanceMeters;
}

class CreatReportingsWidget extends StatefulWidget {
  const CreatReportingsWidget({super.key});

  @override
  State<CreatReportingsWidget> createState() => _CreatReportingsWidgetState();
}

class _CreatReportingsWidgetState extends State<CreatReportingsWidget> {
  late CreatReportingsModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _webApiKey = 'AIzaSyCOH4ctmX8SnE3MiqHdoonw0VQtLynwIx0';

  bool _isLocatingGPS = false;
  bool _loadingSuggestions = false;
  bool _showSuggestions = false;
  List<gplaces.Prediction> _suggestions = [];
  late TextEditingController _locationController;
  late gplaces.GoogleMapsPlaces _places;

  bool _checkingDuplicates = false;
  List<_DuplicateMatch> _duplicates = [];
  int _duplicateCheckToken = 0;
  final Set<String> _confirmingRefs = {};
  static const double _duplicateRadiusMeters = 250;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CreatReportingsModel());

    _model.titleFieldTextController ??= TextEditingController();
    _model.titleFieldFocusNode ??= FocusNode();

    _model.descriptionFieldTextController ??= TextEditingController();
    _model.descriptionFieldFocusNode ??= FocusNode();

    _locationController = TextEditingController();
    _places = gplaces.GoogleMapsPlaces(apiKey: _webApiKey);

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _locationController.dispose();
    _model.maybeDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle bar
          Padding(
            padding: EdgeInsets.only(top: 12, bottom: 4),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back_ios, size: 20, color: Color(0xFF4B5563)),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(),
                ),
                Expanded(
                  child: Text(
                    FFLocalizations.of(context).getText('creat_title'),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _primaryGreen,
                    ),
                  ),
                ),
                SizedBox(width: 40),
              ],
            ),
          ),

          Divider(height: 20, color: Color(0xFFF3F4F6)),

          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: StreamBuilder<List<ReportingsRecord>>(
                stream: queryReportingsRecord(singleRecord: true),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                        ),
                      ),
                    );
                  }
                  final columnReportingsRecord =
                      snapshot.data!.isNotEmpty ? snapshot.data!.first : null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Media section
                      _sectionLabel(FFLocalizations.of(context).getText('creat_section_media'), optional: true),
                      SizedBox(height: 10),

                      // Upload area
                      GestureDetector(
                        onTap: () async {
                          final source =
                              await showModalBottomSheet<MediaSource>(
                            context: context,
                            backgroundColor: Colors.transparent,
                            builder: (_) => Container(
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(24)),
                              ),
                              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE5E7EB),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Ajouter des photos ou une vidéo',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  ListTile(
                                    leading: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.camera_alt_rounded,
                                          color: Color(0xFF2D6A4F)),
                                    ),
                                    title: const Text('Prendre une photo',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle:
                                        const Text('Ouvrir la caméra'),
                                    onTap: () =>
                                        Navigator.pop(_, MediaSource.camera),
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    leading: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                          Icons.photo_library_rounded,
                                          color: Color(0xFF2D6A4F)),
                                    ),
                                    title: const Text(
                                        'Choisir depuis la galerie',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle: const Text(
                                        'Sélectionner une ou plusieurs photos'),
                                    onTap: () => Navigator.pop(
                                        _, MediaSource.photoGallery),
                                  ),
                                  const SizedBox(height: 8),
                                  ListTile(
                                    leading: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                          Icons.videocam_rounded,
                                          color: Color(0xFF2D6A4F)),
                                    ),
                                    title: const Text(
                                        'Choisir une vidéo',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle: const Text(
                                        'Sélectionner une vidéo depuis la galerie'),
                                    onTap: () => Navigator.pop(
                                        _, MediaSource.videoGallery),
                                  ),
                                ],
                              ),
                            ),
                          );
                          if (source == null) return;
                          final isVideoPick =
                              source == MediaSource.videoGallery;
                          final selectedMedia = await selectMedia(
                            imageQuality: 80,
                            mediaSource: source,
                            isVideo: isVideoPick,
                            multiImage: source == MediaSource.photoGallery,
                          );
                          if (selectedMedia != null &&
                              selectedMedia.every((m) =>
                                  validateFileFormat(m.storagePath, context))) {
                            safeSetState(() =>
                                _model.isDataUploading_uploadDataMc = true);
                            var selectedUploadedFiles = <FFUploadedFile>[];
                            try {
                              showUploadMessage(context, 'Uploading file...',
                                  showLoading: true);
                              selectedUploadedFiles = selectedMedia
                                  .map((m) => FFUploadedFile(
                                        name: m.storagePath.split('/').last,
                                        bytes: m.bytes,
                                        height: m.dimensions?.height,
                                        width: m.dimensions?.width,
                                        blurHash: m.blurHash,
                                        originalFilename: m.originalFilename,
                                      ))
                                  .toList();
                            } finally {
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              _model.isDataUploading_uploadDataMc = false;
                            }
                            if (selectedUploadedFiles.length ==
                                selectedMedia.length) {
                              safeSetState(() {
                                if (isVideoPick) {
                                  _model.uploadedLocalVideoFiles =
                                      selectedUploadedFiles;
                                } else {
                                  _model.uploadedLocalFiles_uploadDataMc =
                                      selectedUploadedFiles;
                                }
                              });
                              showUploadMessage(context, 'Success!');
                            } else {
                              safeSetState(() {});
                              showUploadMessage(
                                  context, 'Failed to upload data');
                            }
                          }
                        },
                        child: _model.uploadedLocalFiles_uploadDataMc.isEmpty &&
                                _model.uploadedLocalVideoFiles.isEmpty
                            ? Container(
                                width: double.infinity,
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Color(0xFFD1D5DB),
                                    width: 1.5,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: Color(0xFFE8F4EE),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.add_a_photo_outlined,
                                        color: _primaryGreen,
                                        size: 24,
                                      ),
                                    ),
                                    SizedBox(height: 12),
                                    Text(
                                      FFLocalizations.of(context).getText('creat_upload_instruction'),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.readexPro(
                                        fontSize: 13,
                                        color: Color(0xFF4B5563),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      FFLocalizations.of(context).getText('creat_upload_sub'),
                                      style: GoogleFonts.readexPro(
                                        fontSize: 12,
                                        color: Color(0xFF9CA3AF),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : SizedBox(
                                height: 100,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _model
                                          .uploadedLocalFiles_uploadDataMc
                                          .length +
                                      _model.uploadedLocalVideoFiles.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(width: 8),
                                  itemBuilder: (context, i) {
                                    final photoCount = _model
                                        .uploadedLocalFiles_uploadDataMc
                                        .length;
                                    if (i < photoCount) {
                                      final img = _model
                                          .uploadedLocalFiles_uploadDataMc[i];
                                      return ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        child: Image.memory(
                                          img.bytes ?? Uint8List.fromList([]),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      );
                                    }
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        color: const Color(0xFF1F2937),
                                        child: const Icon(
                                          Icons.play_circle_fill,
                                          color: Colors.white,
                                          size: 32,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),

                      SizedBox(height: 20),

                      // Localisation section
                      _sectionLabel(FFLocalizations.of(context).getText('creat_section_location')),
                      SizedBox(height: 10),

                      // Search field + GPS button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _locationController,
                              onChanged: _onLocationTextChanged,
                              decoration: InputDecoration(
                                hintText: FFLocalizations.of(context).getText('creat_location_hint'),
                                hintStyle: GoogleFonts.readexPro(
                                  fontSize: 14,
                                  color: Color(0xFF9CA3AF),
                                ),
                                prefixIcon: Icon(Icons.search,
                                    color: Color(0xFF9CA3AF), size: 20),
                                suffixIcon: _loadingSuggestions
                                    ? Padding(
                                        padding: EdgeInsets.all(14),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  _primaryGreen),
                                        ),
                                      )
                                    : (_locationController.text.isNotEmpty
                                        ? IconButton(
                                            icon: Icon(Icons.close,
                                                size: 18,
                                                color: Color(0xFF9CA3AF)),
                                            onPressed: () {
                                              _locationController.clear();
                                              safeSetState(() {
                                                _suggestions = [];
                                                _showSuggestions = false;
                                                _model.placePickerValue =
                                                    FFPlace();
                                                _duplicates = [];
                                              });
                                            },
                                          )
                                        : null),
                                filled: true,
                                fillColor: Color(0xFFF9FAFB),
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      BorderSide(color: Color(0xFFD1D5DB)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide:
                                      BorderSide(color: Color(0xFFD1D5DB)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: _primaryGreen, width: 1.5),
                                ),
                              ),
                              style: GoogleFonts.readexPro(
                                fontSize: 14,
                                color: Color(0xFF1A1A1A),
                              ),
                              cursorColor: _primaryGreen,
                            ),
                          ),
                          SizedBox(width: 8),
                          // GPS button
                          GestureDetector(
                            onTap: _useCurrentLocation,
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _isLocatingGPS
                                    ? _primaryGreen
                                    : Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _isLocatingGPS
                                      ? _primaryGreen
                                      : Color(0xFFD1D5DB),
                                ),
                              ),
                              child: _isLocatingGPS
                                  ? Padding(
                                      padding: EdgeInsets.all(14),
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                      ),
                                    )
                                  : Icon(Icons.gps_fixed,
                                      color: _primaryGreen, size: 22),
                            ),
                          ),
                        ],
                      ),

                      // Suggestions dropdown
                      if (_showSuggestions && _suggestions.isNotEmpty)
                        Container(
                          margin: EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 8,
                                color: Colors.black.withOpacity(0.08),
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: () {
                              final items = _suggestions.take(5).toList();
                              final widgets = <Widget>[];
                              for (var i = 0; i < items.length; i++) {
                                final p = items[i];
                                final isLast = i == items.length - 1;
                                widgets.add(InkWell(
                                  onTap: () => _selectPrediction(p),
                                  borderRadius: BorderRadius.vertical(
                                    top: i == 0
                                        ? Radius.circular(10)
                                        : Radius.zero,
                                    bottom: isLast
                                        ? Radius.circular(10)
                                        : Radius.zero,
                                  ),
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 12),
                                        child: Row(
                                          children: [
                                            Icon(Icons.location_on_outlined,
                                                color: _primaryGreen, size: 18),
                                            SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                p.description ?? '',
                                                style: GoogleFonts.readexPro(
                                                  fontSize: 13,
                                                  color: Color(0xFF1F2937),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isLast)
                                        Divider(
                                            height: 1,
                                            color: Color(0xFFF3F4F6),
                                            indent: 42),
                                    ],
                                  ),
                                ));
                              }
                              return widgets;
                            }(),
                          ),
                        ),

                      // Location preview / static map
                      SizedBox(height: 10),
                      _buildLocationPreview(),

                      SizedBox(height: 20),

                      // Title field
                      _sectionLabel(FFLocalizations.of(context).getText('creat_section_title_lbl')),
                      SizedBox(height: 10),
                      TextFormField(
                        controller: _model.titleFieldTextController,
                        focusNode: _model.titleFieldFocusNode,
                        decoration: _inputDecoration(FFLocalizations.of(context).getText('creat_title_hint')),
                        style: GoogleFonts.readexPro(
                          fontSize: 14,
                          color: Color(0xFF1A1A1A),
                        ),
                        cursorColor: _primaryGreen,
                        validator: _model.titleFieldTextControllerValidator
                            .asValidator(context),
                      ),

                      SizedBox(height: 16),

                      // Description field
                      _sectionLabel(FFLocalizations.of(context).getText('creat_section_desc')),
                      SizedBox(height: 10),
                      TextFormField(
                        controller: _model.descriptionFieldTextController,
                        focusNode: _model.descriptionFieldFocusNode,
                        maxLines: 3,
                        decoration: _inputDecoration(FFLocalizations.of(context).getText('creat_desc_hint')),
                        style: GoogleFonts.readexPro(
                          fontSize: 14,
                          color: Color(0xFF1A1A1A),
                        ),
                        cursorColor: _primaryGreen,
                        validator: _model.descriptionFieldTextControllerValidator
                            .asValidator(context),
                      ),

                      SizedBox(height: 16),

                      // Category dropdown
                      _sectionLabel(FFLocalizations.of(context).getText('creat_section_category')),
                      SizedBox(height: 10),
                      StreamBuilder<List<CategoriesRecord>>(
                        stream: queryCategoriesRecord(),
                        builder: (context, snapshot) {
                          return FlutterFlowDropDown<String>(
                            controller:
                                _model.dropDownReportValueController ??=
                                    FormFieldController<String>(null),
                            options: [
                              'Voirie et mobilité',
                              'Éclairage public',
                              'Déchets et propreté',
                              'Espaces verts et nature',
                              'Bâtiments et équipements publics',
                              'Sécurité et tranquillité publique',
                              'Réseaux et inondations',
                              'Transports et stationnement',
                              'Problèmes liés aux chantiers',
                              'Violence urbaine et troubles à l\'ordre public'
                            ],
                            onChanged: (val) {
                              safeSetState(
                                  () => _model.dropDownReportValue = val);
                              unawaited(_checkDuplicates());
                            },
                            height: 52,
                            textStyle: GoogleFonts.readexPro(
                              fontSize: 14,
                              color: Color(0xFF4B5563),
                            ),
                            hintText: FFLocalizations.of(context).getText('creat_category_hint'),
                            icon: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF9CA3AF),
                              size: 24,
                            ),
                            fillColor: Color(0xFFF9FAFB),
                            elevation: 0,
                            borderColor: Color(0xFFD1D5DB),
                            borderWidth: 1,
                            borderRadius: 10,
                            margin: EdgeInsetsDirectional.fromSTEB(
                                12, 0, 12, 0),
                            hidesUnderline: true,
                            isOverButton: false,
                            isSearchable: false,
                            isMultiSelect: false,
                          );
                        },
                      ),

                      if (_checkingDuplicates || _duplicates.isNotEmpty) ...[
                        SizedBox(height: 20),
                        _buildDuplicatesSection(),
                      ],

                      SizedBox(height: 32),

                      // Publish button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final _title = _model.titleFieldTextController.text.trim();
                            final _desc = _model.descriptionFieldTextController.text.trim();
                            final _category = _model.dropDownReportValue;
                            final _hasImages = _model.uploadedLocalFiles_uploadDataMc.isNotEmpty;
                            final _hasVideos = _model.uploadedLocalVideoFiles.isNotEmpty;
                            final _loc = _model.placePickerValue.latLng;
                            final _hasLocation = _loc != null && (_loc.latitude != 0.0 || _loc.longitude != 0.0);

                            String? _fieldError;
                            if (_title.isEmpty) _fieldError = 'Le titre est obligatoire';
                            else if (_desc.isEmpty) _fieldError = 'La description est obligatoire';
                            else if (_category == null || _category.isEmpty) _fieldError = 'La catégorie est obligatoire';
                            else if (!_hasLocation) _fieldError = 'La localisation est obligatoire';
                            else if (!_hasImages && !_hasVideos) _fieldError = 'Au moins une photo ou une vidéo est obligatoire';

                            if (_fieldError != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(_fieldError),
                                  backgroundColor: const Color(0xFFDC2626),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }

                            safeSetState(() =>
                                _model.isDataUploading_uploadData19w = true);
                            var selectedUploadedFiles = <FFUploadedFile>[];
                            var selectedMedia = <SelectedFile>[];
                            var downloadUrls = <String>[];
                            try {
                              selectedUploadedFiles =
                                  _model.uploadedLocalFiles_uploadDataMc;
                              selectedMedia =
                                  selectedFilesFromUploadedFiles(
                                selectedUploadedFiles,
                                isMultiData: true,
                              );
                              downloadUrls = (await Future.wait(
                                selectedMedia.map(
                                  (m) async => await uploadData(
                                      m.storagePath, m.bytes),
                                ),
                              ))
                                  .where((u) => u != null)
                                  .map((u) => u!)
                                  .toList();
                            } finally {
                              _model.isDataUploading_uploadData19w = false;
                            }
                            if (selectedUploadedFiles.length ==
                                    selectedMedia.length &&
                                downloadUrls.length == selectedMedia.length) {
                              safeSetState(() {
                                _model.uploadedLocalFiles_uploadData19w =
                                    selectedUploadedFiles;
                                _model.uploadedFileUrls_uploadData19w =
                                    downloadUrls;
                              });
                            } else {
                              safeSetState(() {});
                              return;
                            }

                            var videoDownloadUrls = <String>[];
                            if (_model.uploadedLocalVideoFiles.isNotEmpty) {
                              final selectedVideoMedia =
                                  selectedFilesFromUploadedFiles(
                                _model.uploadedLocalVideoFiles,
                                isMultiData: true,
                              );
                              videoDownloadUrls = (await Future.wait(
                                selectedVideoMedia.map(
                                  (m) async => await uploadData(
                                      m.storagePath, m.bytes),
                                ),
                              ))
                                  .where((u) => u != null)
                                  .map((u) => u!)
                                  .toList();
                              if (videoDownloadUrls.length !=
                                  selectedVideoMedia.length) {
                                safeSetState(() {});
                                return;
                              }
                            }

                            var reportingsRecordReference =
                                ReportingsRecord.collection.doc();
                            await reportingsRecordReference.set({
                              ...createReportingsRecordData(
                                title: _model
                                    .titleFieldTextController.text,
                                description: _model
                                    .descriptionFieldTextController.text,
                                authorRef: currentUserReference,
                                location:
                                    _model.placePickerValue.latLng,
                                numLikes: 0,
                                createdTime: getCurrentTimestamp,
                                dropdownReport:
                                    _model.dropDownReportValue,
                                validationStatus: 'pending',
                                pointsAwarded: false,
                              ),
                              ...mapToFirestore({
                                'photos_path': _model
                                    .uploadedFileUrls_uploadData19w,
                                'videos_path': videoDownloadUrls,
                              }),
                            });
                            _model.newReporting =
                                ReportingsRecord.getDocumentFromData({
                              ...createReportingsRecordData(
                                title: _model
                                    .titleFieldTextController.text,
                                description: _model
                                    .descriptionFieldTextController.text,
                                authorRef: currentUserReference,
                                location:
                                    _model.placePickerValue.latLng,
                                numLikes: 0,
                                createdTime: getCurrentTimestamp,
                                dropdownReport:
                                    _model.dropDownReportValue,
                                validationStatus: 'pending',
                                pointsAwarded: false,
                              ),
                              ...mapToFirestore({
                                'photos_path': _model
                                    .uploadedFileUrls_uploadData19w,
                                'videos_path': videoDownloadUrls,
                              }),
                            }, reportingsRecordReference);

                            await MyReportingsRecord.createDoc(
                                    currentUserReference!)
                                .set(createMyReportingsRecordData(
                              reportingRef:
                                  columnReportingsRecord?.reference,
                            ));

                            final userSnap =
                                await currentUserReference!.get();
                            final curPts = ((userSnap.data()
                                        as Map<String, dynamic>)['points']
                                    as int?) ??
                                0;
                            final newPts = curPts + 10;
                            await currentUserReference!.update({
                              ...mapToFirestore({
                                'points': FieldValue.increment(10),
                                'title': _titleForPoints(newPts),
                              }),
                            });
                            await showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (dialogContext) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24)),
                                contentPadding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 72, height: 72,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFECFDF5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.emoji_events_rounded,
                                          color: Color(0xFF2D6A4F), size: 40),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text('Félicitations ! 🎉',
                                        style: TextStyle(fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF111827))),
                                    const SizedBox(height: 8),
                                    const Text('Votre signalement a bien été publié.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 14,
                                            color: Color(0xFF6B7280))),
                                    const SizedBox(height: 20),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFECFDF5),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star_rounded,
                                              color: Color(0xFF2D6A4F), size: 18),
                                          const SizedBox(width: 6),
                                          Text('+10 points — $newPts pts au total',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF2D6A4F),
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text('Rang : ${_titleForPoints(newPts)}',
                                        style: const TextStyle(fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF111827))),
                                    if (_titleForPoints(newPts) != 'Légende Citoyenne') ...[
                                      const SizedBox(height: 4),
                                      Text('Prochain palier : ${_nextTitle(newPts)}',
                                          style: const TextStyle(fontSize: 12,
                                              color: Color(0xFF9CA3AF))),
                                    ],
                                    const SizedBox(height: 24),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF2D6A4F),
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12)),
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                        ),
                                        onPressed: () {
                                          Navigator.pop(dialogContext);
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Continuer',
                                            style: TextStyle(color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                            safeSetState(() {});
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          icon: Text(
                            FFLocalizations.of(context).getText('creat_publish'),
                            style: GoogleFonts.readexPro(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          label: Icon(Icons.send, color: Colors.white, size: 18),
                        ),
                      ),

                      SizedBox(height: 12),

                      // Terms text
                      Text(
                        FFLocalizations.of(context).getText('creat_terms'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.readexPro(
                          fontSize: 12,
                          color: Color(0xFF9CA3AF),
                          height: 1.4,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _titleForPoints(int pts) {
    if (pts >= 3000) return 'Légende Citoyenne';
    if (pts >= 1500) return 'Ambassadeur';
    if (pts >= 800) return 'Expert Local';
    if (pts >= 400) return 'Gardien Civique';
    if (pts >= 150) return 'Sentinelle';
    if (pts >= 50) return 'Observateur';
    return 'Citoyen';
  }

  static String _nextTitle(int pts) {
    if (pts < 50) return 'Observateur (50 pts)';
    if (pts < 150) return 'Sentinelle (150 pts)';
    if (pts < 400) return 'Gardien Civique (400 pts)';
    if (pts < 800) return 'Expert Local (800 pts)';
    if (pts < 1500) return 'Ambassadeur (1500 pts)';
    if (pts < 3000) return 'Légende Citoyenne (3000 pts)';
    return '';
  }

  String _addrPart(List<gplaces.AddressComponent> components, String type) {
    try {
      return components.firstWhere((e) => e.types.contains(type)).shortName;
    } catch (_) {
      return '';
    }
  }

  Future<void> _onLocationTextChanged(String value) async {
    if (value.length < 3) {
      safeSetState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }
    safeSetState(() => _loadingSuggestions = true);
    try {
      final response = await _places.autocomplete(
        value,
        language: 'fr',
        components: [gplaces.Component(gplaces.Component.country, 'fr')],
      );
      if (mounted) {
        safeSetState(() {
          _suggestions = response.predictions;
          _showSuggestions = _suggestions.isNotEmpty;
        });
      }
    } catch (_) {}
    finally {
      if (mounted) safeSetState(() => _loadingSuggestions = false);
    }
  }

  Future<void> _selectPrediction(gplaces.Prediction p) async {
    if (p.placeId == null) return;
    safeSetState(() {
      _showSuggestions = false;
      _loadingSuggestions = true;
    });
    try {
      final detail =
          await _places.getDetailsByPlaceId(p.placeId!, language: 'fr');
      final lat = detail.result.geometry?.location.lat ?? 0.0;
      final lng = detail.result.geometry?.location.lng ?? 0.0;
      final address = detail.result.formattedAddress ?? detail.result.name;
      safeSetState(() {
        _locationController.text = address;
        _model.placePickerValue = FFPlace(
          latLng: LatLng(lat, lng),
          name: detail.result.name,
          address: address,
          city: _addrPart(detail.result.addressComponents, 'locality'),
          state: _addrPart(detail.result.addressComponents,
              'administrative_area_level_1'),
          country: _addrPart(detail.result.addressComponents, 'country'),
          zipCode: _addrPart(detail.result.addressComponents, 'postal_code'),
        );
      });
      unawaited(_checkDuplicates());
    } catch (_) {}
    finally {
      if (mounted) safeSetState(() => _loadingSuggestions = false);
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocatingGPS) return;
    safeSetState(() => _isLocatingGPS = true);
    try {
      final loc = await getCurrentUserLocation(
        defaultLocation: const LatLng(48.8566, 2.3522),
        cached: false,
      );
      safeSetState(() {
        final address =
            'GPS (${loc.latitude.toStringAsFixed(5)}, ${loc.longitude.toStringAsFixed(5)})';
        _locationController.text = address;
        _model.placePickerValue = FFPlace(
          latLng: loc,
          name: FFLocalizations.of(context).getText('creat_current_pos'),
          address: address,
        );
      });
      unawaited(_checkDuplicates());
    } finally {
      if (mounted) safeSetState(() => _isLocatingGPS = false);
    }
  }

  Future<void> _checkDuplicates() async {
    final category = _model.dropDownReportValue;
    final loc = _model.placePickerValue.latLng;
    final hasLocation = loc.latitude != 0.0 || loc.longitude != 0.0;
    final token = ++_duplicateCheckToken;

    if (category == null || category.isEmpty || !hasLocation) {
      if (_duplicates.isNotEmpty && mounted) {
        safeSetState(() => _duplicates = []);
      }
      return;
    }

    safeSetState(() => _checkingDuplicates = true);
    try {
      final cutoff = DateTime.now().subtract(const Duration(days: 30));
      final results = await queryReportingsRecordOnce(
        queryBuilder: (q) => q
            .where('dropdownReport', isEqualTo: category)
            .where('created_time', isGreaterThan: cutoff),
        limit: 30,
      );
      if (token != _duplicateCheckToken || !mounted) return;

      final matches = results
          .where((r) => r.validationStatus != 'rejected')
          .where((r) => r.location != null)
          .map((r) => _DuplicateMatch(
                record: r,
                distanceMeters: Geolocator.distanceBetween(
                  loc.latitude,
                  loc.longitude,
                  r.location!.latitude,
                  r.location!.longitude,
                ),
              ))
          .where((m) => m.distanceMeters <= _duplicateRadiusMeters)
          .toList()
        ..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

      safeSetState(() => _duplicates = matches.take(3).toList());
    } catch (_) {
      // Best-effort: never block reporting creation on this check.
    } finally {
      if (token == _duplicateCheckToken && mounted) {
        safeSetState(() => _checkingDuplicates = false);
      }
    }
  }

  Future<void> _confirmDuplicate(_DuplicateMatch match) async {
    final ref = match.record.reference;
    if (_confirmingRefs.contains(ref.path)) return;
    if (match.record.confirmations.contains(currentUserReference)) return;

    safeSetState(() => _confirmingRefs.add(ref.path));
    try {
      await ref.update({
        ...mapToFirestore({
          'confirmations': FieldValue.arrayUnion([currentUserReference]),
          'num_confirmations': FieldValue.increment(1),
        }),
      });

      final userSnap = await currentUserReference!.get();
      final curPts =
          ((userSnap.data() as Map<String, dynamic>)['points'] as int?) ?? 0;
      final newPts = curPts + 3;
      await currentUserReference!.update({
        ...mapToFirestore({
          'points': FieldValue.increment(3),
          'title': _titleForPoints(newPts),
        }),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Signalement confirmé, merci d\'avoir évité un doublon ! +3 points'),
          backgroundColor: _primaryGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } finally {
      if (mounted) safeSetState(() => _confirmingRefs.remove(ref.path));
    }
  }

  String _staticMapUrl(double lat, double lng) {
    final marker = Uri.encodeComponent('color:0x2D6A4F|$lat,$lng');
    return 'https://maps.googleapis.com/maps/api/staticmap'
        '?center=$lat,$lng&zoom=15&size=600x200'
        '&markers=$marker&key=$_webApiKey';
  }

  Widget _buildLocationPreview() {
    final lat = _model.placePickerValue.latLng.latitude;
    final lng = _model.placePickerValue.latLng.longitude;
    final hasLocation = lat != 0.0 || lng != 0.0;

    if (!hasLocation) {
      return Container(
        width: double.infinity,
        height: 70,
        decoration: BoxDecoration(
          color: Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_off_outlined,
                  color: Color(0xFFD1D5DB), size: 20),
              SizedBox(width: 8),
              Text(
                FFLocalizations.of(context).getText('creat_no_location'),
                style: GoogleFonts.readexPro(
                    fontSize: 12, color: Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Address chip
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Color(0xFFF0F9F4),
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            border: Border(
              left: BorderSide(color: Color(0xFFBBE0CC)),
              right: BorderSide(color: Color(0xFFBBE0CC)),
              top: BorderSide(color: Color(0xFFBBE0CC)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.location_on, color: _primaryGreen, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  _model.placePickerValue.address.isNotEmpty
                      ? _model.placePickerValue.address
                      : _model.placePickerValue.name,
                  style: GoogleFonts.readexPro(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 6),
              GestureDetector(
                onTap: () => safeSetState(() {
                  _locationController.clear();
                  _model.placePickerValue = FFPlace();
                  _duplicates = [];
                }),
                child: Icon(Icons.close, size: 16, color: Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ),
        // Static map
        ClipRRect(
          borderRadius:
              BorderRadius.vertical(bottom: Radius.circular(12)),
          child: Image.network(
            _staticMapUrl(lat, lng),
            width: double.infinity,
            height: 160,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 80,
              decoration: BoxDecoration(
                color: Color(0xFFE8F4EE),
                border: Border.all(color: Color(0xFFBBE0CC)),
              ),
              child: Center(
                child: Icon(Icons.map_outlined,
                    color: _primaryGreen.withOpacity(0.4), size: 32),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDuplicatesSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: Color(0xFFB45309), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  _checkingDuplicates && _duplicates.isEmpty
                      ? 'Recherche de signalements similaires…'
                      : 'Signalement(s) similaire(s) à proximité',
                  style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF92400E),
                  ),
                ),
              ),
              if (_checkingDuplicates)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB45309)),
                  ),
                ),
            ],
          ),
          if (_duplicates.isNotEmpty) ...[
            SizedBox(height: 4),
            Text(
              'Confirmez plutôt un signalement existant que de le dupliquer.',
              style: GoogleFonts.readexPro(fontSize: 12, color: Color(0xFF92400E)),
            ),
            SizedBox(height: 10),
            ...[
              for (final match in _duplicates) _buildDuplicateCard(match),
            ].divide(SizedBox(height: 8)),
          ],
        ],
      ),
    );
  }

  Widget _buildDuplicateCard(_DuplicateMatch match) {
    final record = match.record;
    final alreadyConfirmed = record.confirmations.contains(currentUserReference);
    final busy = _confirmingRefs.contains(record.reference.path);
    final thumbUrl = record.photosPath.isNotEmpty ? record.photosPath.first : null;

    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFFF3E8C7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: thumbUrl != null
                ? Image.network(
                    thumbUrl,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _duplicateThumbFallback(),
                  )
                : _duplicateThumbFallback(),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title.isNotEmpty ? record.title : record.dropdownReport,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.readexPro(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '${_formatDistance(match.distanceMeters)} · ${record.numConfirmations} confirmation${record.numConfirmations > 1 ? 's' : ''}',
                  style: GoogleFonts.readexPro(fontSize: 11, color: Color(0xFF9CA3AF)),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          SizedBox(
            height: 32,
            child: ElevatedButton(
              onPressed: (alreadyConfirmed || busy)
                  ? null
                  : () => _confirmDuplicate(match),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    alreadyConfirmed ? Color(0xFFE5E7EB) : _primaryGreen,
                disabledBackgroundColor: Color(0xFFE5E7EB),
                padding: EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: busy
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      alreadyConfirmed ? 'Confirmé ✓' : 'Confirmer',
                      style: GoogleFonts.readexPro(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: alreadyConfirmed ? Color(0xFF6B7280) : Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _duplicateThumbFallback() {
    return Container(
      width: 48,
      height: 48,
      color: Color(0xFFF3F4F6),
      child: Icon(Icons.image_not_supported_outlined,
          color: Color(0xFFD1D5DB), size: 20),
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  Widget _sectionLabel(String label, {bool optional = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
          ),
        ),
        if (optional)
          Text(
            'Optionnel',
            style: GoogleFonts.readexPro(
              fontSize: 12,
              color: Color(0xFF9CA3AF),
            ),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.readexPro(
        fontSize: 14,
        color: Color(0xFF9CA3AF),
      ),
      filled: true,
      fillColor: Color(0xFFF9FAFB),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFFD1D5DB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFFD1D5DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _primaryGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.red.shade300, width: 1.5),
      ),
    );
  }
}
