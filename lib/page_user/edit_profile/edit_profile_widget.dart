import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/backend/firebase_storage/storage.dart';
import '/backend/city_profile.dart';
import '/pages/home_page/widgets/city_picker.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/upload_data.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'edit_profile_model.dart';
export 'edit_profile_model.dart';

class EditProfileWidget extends StatefulWidget {
  const EditProfileWidget({super.key});

  static String routeName = 'EditProfile';
  static String routePath = '/editProfile';

  @override
  State<EditProfileWidget> createState() => _EditProfileWidgetState();
}

class _EditProfileWidgetState extends State<EditProfileWidget> {
  late EditProfileModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => EditProfileModel());

    _model.textController1 ??= TextEditingController(text: currentPhoneNumber);
    _model.textFieldFocusNode1 ??= FocusNode();

    _model.textController2 ??= TextEditingController(text: currentUserDisplayName);
    _model.textFieldFocusNode2 ??= FocusNode();

    _model.textController3 ??= TextEditingController(text: currentUserEmail);
    _model.textFieldFocusNode3 ??= FocusNode();

    _model.textController4 ??= TextEditingController(
        text: valueOrDefault(currentUserDocument?.cityname, ''));
    _model.textFieldFocusNode4 ??= FocusNode();

    _model.gameCityTextController ??= TextEditingController(
        text: valueOrDefault(currentUserDocument?.gameCityName, ''));
    _model.gameCityFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.readexPro(
        fontSize: 13,
        color: const Color(0xFF6B7280),
      ),
      filled: true,
      fillColor: _lightBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  TextStyle get _inputTextStyle => GoogleFonts.readexPro(
        fontSize: 14,
        color: const Color(0xFF1A1A1A),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: _lightBg,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
          onPressed: () => context.safePop(),
        ),
        title: Text(
          'Modification du profil',
          style: GoogleFonts.outfit(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        top: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Avatar ────────────────────────────────────────────────
              Container(
                color: _primaryGreen,
                padding: const EdgeInsets.only(bottom: 28),
                child: Center(
                  child: Stack(
                    children: [
                      AuthUserStreamWidget(
                        builder: (context) => GestureDetector(
                          onTap: _pickPhoto,
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: ClipOval(
                              child: currentUserPhoto.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: currentUserPhoto,
                                      fit: BoxFit.cover,
                                      width: 96,
                                      height: 96,
                                      placeholder: (_, __) => Container(
                                        color: _lightGreen,
                                        child: const Icon(Icons.person,
                                            color: _primaryGreen, size: 40),
                                      ),
                                      errorWidget: (_, __, ___) =>
                                          _defaultAvatar(),
                                    )
                                  : _defaultAvatar(),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickPhoto,
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt_rounded,
                                size: 16, color: _primaryGreen),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Contenu ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('Informations personnelles'),
                    const SizedBox(height: 12),

                    // Nom
                    AuthUserStreamWidget(
                      builder: (context) => TextFormField(
                        controller: _model.textController2,
                        focusNode: _model.textFieldFocusNode2,
                        decoration: _inputDecoration('Votre nom'),
                        style: _inputTextStyle,
                        cursorColor: _primaryGreen,
                        validator:
                            _model.textController2Validator.asValidator(context),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Email
                    TextFormField(
                      controller: _model.textController3,
                      focusNode: _model.textFieldFocusNode3,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('Email'),
                      style: _inputTextStyle,
                      cursorColor: _primaryGreen,
                      validator:
                          _model.textController3Validator.asValidator(context),
                    ),
                    const SizedBox(height: 12),

                    // Téléphone
                    AuthUserStreamWidget(
                      builder: (context) => TextFormField(
                        controller: _model.textController1,
                        focusNode: _model.textFieldFocusNode1,
                        keyboardType: TextInputType.phone,
                        decoration: _inputDecoration('Numéro de téléphone'),
                        style: _inputTextStyle,
                        cursorColor: _primaryGreen,
                        validator:
                            _model.textController1Validator.asValidator(context),
                      ),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle('Localisation'),
                    const SizedBox(height: 12),

                    // Ville
                    AuthUserStreamWidget(
                      builder: (context) => TextFormField(
                        controller: _model.textController4,
                        focusNode: _model.textFieldFocusNode4,
                        // Commune choisie dans la liste officielle.
                        readOnly: true,
                        onTap: () async {
                          final c = await showCityPicker(context);
                          if (c == null) return;
                          safeSetState(() {
                            _commune = c;
                            _model.textController4.text = c.name;
                          });
                        },
                        decoration: _inputDecoration('Votre ville').copyWith(
                            suffixIcon: const Icon(Icons.search)),
                        style: _inputTextStyle,
                        cursorColor: _primaryGreen,
                        validator:
                            _model.textController4Validator.asValidator(context),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Nom de la ville du jeu « Ma ville »
                    AuthUserStreamWidget(
                      builder: (context) => TextFormField(
                        controller: _model.gameCityTextController,
                        focusNode: _model.gameCityFocusNode,
                        maxLength: 30,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                                FFLocalizations.of(context).getText('city_name_label'))
                            .copyWith(
                          counterText: '',
                          prefixIcon: const Icon(Icons.location_city, color: _primaryGreen),
                          helperText:
                              FFLocalizations.of(context).getText('city_name_helper'),
                        ),
                        style: _inputTextStyle,
                        cursorColor: _primaryGreen,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Bouton sauvegarder
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Enregistrer les modifications',
                          style: GoogleFonts.readexPro(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoSourceTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _lightBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: _lightGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _primaryGreen, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.readexPro(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: const Color(0xFF111827),
                      )),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: GoogleFonts.readexPro(
                        fontSize: 12, color: const Color(0xFF6B7280),
                      )),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1A1A1A),
      ),
    );
  }

  Widget _defaultAvatar() {
    final name = currentUserDisplayName.isNotEmpty ? currentUserDisplayName : 'U';
    final initials = name
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .take(2)
        .join();
    return Container(
      width: 96,
      height: 96,
      color: _lightGreen,
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.outfit(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: _primaryGreen,
          ),
        ),
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<MediaSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Photo de profil',
              style: GoogleFonts.outfit(
                fontSize: 18, fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 20),
            _photoSourceTile(
              icon: Icons.camera_alt_rounded,
              label: 'Prendre une photo',
              subtitle: 'Ouvrir la caméra',
              onTap: () => Navigator.pop(_, MediaSource.camera),
            ),
            const SizedBox(height: 12),
            _photoSourceTile(
              icon: Icons.photo_library_rounded,
              label: 'Choisir depuis la galerie',
              subtitle: 'Sélectionner une photo existante',
              onTap: () => Navigator.pop(_, MediaSource.photoGallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final selectedMedia = await selectMedia(
      imageQuality: 80,
      mediaSource: source,
      isVideo: false,
    );
    if (selectedMedia == null) return;
    if (!selectedMedia.every((m) => validateFileFormat(m.storagePath, context))) {
      return;
    }
    safeSetState(() => _model.isDataUploading_uploadData1mc4 = true);
    var selectedUploadedFiles = <FFUploadedFile>[];
    var downloadUrls = <String>[];
    try {
      showUploadMessage(context, 'Chargement...', showLoading: true);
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
      downloadUrls = (await Future.wait(
        selectedMedia.map((m) async => await uploadData(m.storagePath, m.bytes)),
      ))
          .where((u) => u != null)
          .map((u) => u!)
          .toList();
    } finally {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      _model.isDataUploading_uploadData1mc4 = false;
    }
    if (selectedUploadedFiles.length == selectedMedia.length &&
        downloadUrls.length == selectedMedia.length) {
      safeSetState(() {
        _model.uploadedLocalFile_uploadData1mc4 = selectedUploadedFiles.first;
        _model.uploadedFileUrl_uploadData1mc4 = downloadUrls.first;
      });
    } else {
      safeSetState(() {});
      showUploadMessage(context, 'Échec du chargement');
    }
  }

  CommuneHit? _commune;

  Future<void> _save() async {
    await currentUserReference!.update(createUsersRecordData(
      email: _model.textController3.text,
      displayName: _model.textController2.text,
      phoneNumber: _model.textController1.text,
      photoUrl: _model.uploadedFileUrl_uploadData1mc4,
      // Ville : seulement si une commune a été choisie dans la liste.
      city: _commune?.lat != null ? LatLng(_commune!.lat!, _commune!.lng!) : null,
      cityname: _commune?.name,
      cityInsee: _commune?.insee,
      cityPostcode: _commune?.postcode,
      // Vide = on garde le nom actuel.
      gameCityName: _model.gameCityTextController.text.trim().isEmpty
          ? null
          : _model.gameCityTextController.text.trim(),
    ));
    await PhotosRecord.createDoc(currentUserReference!).set({
      ...createPhotosRecordData(
        photoUrl: _model.uploadedFileUrl_uploadData1mc4,
      ),
      ...mapToFirestore({'created_time': FieldValue.serverTimestamp()}),
    });
    context.safePop();
  }
}
