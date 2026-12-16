import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_expanded_image_view.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart'
    as smooth_page_indicator;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'update_reportings_model.dart';
export 'update_reportings_model.dart';

class UpdateReportingsWidget extends StatefulWidget {
  const UpdateReportingsWidget({
    super.key,
    this.reportingsRef,
    required this.myreportingsRef,
  });

  final ReportingsRecord? reportingsRef;
  final DocumentReference? myreportingsRef;

  static String routeName = 'UpdateReportings';
  static String routePath = '/UpdateReportings';

  @override
  State<UpdateReportingsWidget> createState() => _UpdateReportingsWidgetState();
}

class _UpdateReportingsWidgetState extends State<UpdateReportingsWidget> {
  late UpdateReportingsModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => UpdateReportingsModel());

    _model.textController1 ??= TextEditingController(
        text: valueOrDefault<String>(widget.reportingsRef?.title, ''));
    _model.textFieldFocusNode1 ??= FocusNode();

    _model.textController2 ??= TextEditingController(
        text: valueOrDefault<String>(widget.reportingsRef?.description, ''));
    _model.textFieldFocusNode2 ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _deleteReporting(ReportingsRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(FFLocalizations.of(context).getText('update_del_title'),
            style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold, color: const Color(0xFF1A1A1A))),
        content: Text(FFLocalizations.of(context).getText('update_del_msg'),
            style: GoogleFonts.readexPro(color: const Color(0xFF6B7280))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(FFLocalizations.of(context).getText('update_cancel'),
                style: GoogleFonts.readexPro(color: const Color(0xFF6B7280))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(FFLocalizations.of(context).getText('update_delete_btn'),
                style: GoogleFonts.readexPro(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    for (final photo in record.photosPath) {
      try {
        await FirebaseStorage.instance.refFromURL(photo).delete();
      } catch (_) {}
    }
    await widget.reportingsRef!.reference.delete();
    await widget.myreportingsRef!.delete();
    if (mounted) context.goNamed(ProfilePageWidget.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ReportingsRecord>(
      stream: ReportingsRecord.getDocument(widget.reportingsRef!.reference),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: _lightBg,
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
              ),
            ),
          );
        }

        final record = snapshot.data!;

        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            key: scaffoldKey,
            backgroundColor: _lightBg,
            appBar: AppBar(
              backgroundColor: _primaryGreen,
              elevation: 0,
              automaticallyImplyLeading: false,
              leading: GestureDetector(
                onTap: () => context.pop(),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 20),
              ),
              title: Text(
                FFLocalizations.of(context).getText('update_page_title'),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              centerTitle: true,
              actions: [
                GestureDetector(
                  onTap: () => _deleteReporting(record),
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
            body: SafeArea(
              top: false,
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Image carousel ──
                    _buildCarousel(record),
                    const SizedBox(height: 16),

                    // ── Info + edit card ──
                    _buildEditCard(record),
                    const SizedBox(height: 16),

                    // ── Save button ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () async {
                            await record.reference.update({
                              ...createReportingsRecordData(
                                title: _model.textController1.text,
                                description: _model.textController2.text,
                              ),
                              ...mapToFirestore(
                                  {'photos_path': record.photosPath}),
                            });
                            if (mounted) {
                              context.pushNamed(ProfilePageWidget.routeName);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(
                            FFLocalizations.of(context).getText('update_save'),
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCarousel(ReportingsRecord record) {
    final images = record.photosPath.toList();
    if (images.isEmpty) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        height: 220,
        decoration: BoxDecoration(
          color: _lightGreen,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.image_outlined, size: 48, color: _primaryGreen),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      height: 220,
      decoration: BoxDecoration(
        color: _lightBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            color: Colors.black.withOpacity(0.08),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            PageView.builder(
              controller: _model.pageViewController ??=
                  PageController(initialPage: 0),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final url = images[index];
                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      PageTransition(
                        type: PageTransitionType.fade,
                        child: FlutterFlowExpandedImageView(
                          image: Image.network(url, fit: BoxFit.contain),
                          allowRotation: false,
                          tag: url,
                          useHeroAnimation: true,
                        ),
                      ),
                    );
                  },
                  child: Hero(
                    tag: url,
                    transitionOnUserGestures: true,
                    child: Image.network(url,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover),
                  ),
                );
              },
            ),
            if (images.length > 1)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: smooth_page_indicator.SmoothPageIndicator(
                    controller:
                        _model.pageViewController ?? PageController(),
                    count: images.length,
                    effect: smooth_page_indicator.SlideEffect(
                      spacing: 8,
                      radius: 8,
                      dotWidth: 8,
                      dotHeight: 8,
                      dotColor: Colors.white.withOpacity(0.5),
                      activeDotColor: _primaryGreen,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditCard(ReportingsRecord record) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.06),
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category badge
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _lightGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              record.dropdownReport,
              style: GoogleFonts.readexPro(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Title field
          Text(FFLocalizations.of(context).getText('update_field_title'),
              style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B7280))),
          const SizedBox(height: 6),
          TextFormField(
            controller: _model.textController1,
            focusNode: _model.textFieldFocusNode1,
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1A1A1A)),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: _lightBg,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: _primaryGreen, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: _model.textController1Validator.asValidator(context),
          ),
          const SizedBox(height: 16),

          // Description field
          Text(FFLocalizations.of(context).getText('update_field_desc'),
              style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B7280))),
          const SizedBox(height: 6),
          TextFormField(
            controller: _model.textController2,
            focusNode: _model.textFieldFocusNode2,
            maxLines: null,
            minLines: 4,
            style: GoogleFonts.readexPro(
                fontSize: 14,
                color: const Color(0xFF374151),
                height: 1.6),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: _lightBg,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide:
                    const BorderSide(color: _primaryGreen, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            validator: _model.textController2Validator.asValidator(context),
          ),
          const SizedBox(height: 16),

          // Meta row: date + likes
          Row(
            children: [
              const Icon(Icons.access_time_outlined,
                  size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 4),
              Text(
                dateTimeFormat(
                  'relative',
                  record.createdTime!,
                  locale: FFLocalizations.of(context).languageCode,
                ),
                style: GoogleFonts.readexPro(
                    fontSize: 12, color: const Color(0xFF9CA3AF)),
              ),
              const Spacer(),
              const Icon(Icons.favorite, size: 14, color: Color(0xFFEF4444)),
              const SizedBox(width: 4),
              Text(
                '${record.numLikes} ${FFLocalizations.of(context).getText('update_likes')}',
                style: GoogleFonts.readexPro(
                    fontSize: 12, color: const Color(0xFF9CA3AF)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
