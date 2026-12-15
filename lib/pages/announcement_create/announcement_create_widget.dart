import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'announcement_create_model.dart';
export 'announcement_create_model.dart';

class AnnouncementCreateWidget extends StatefulWidget {
  const AnnouncementCreateWidget({super.key});

  static String routeName = 'AnnouncementCreate';
  static String routePath = '/announcementCreate';

  @override
  State<AnnouncementCreateWidget> createState() =>
      _AnnouncementCreateWidgetState();
}

class _AnnouncementCreateWidgetState extends State<AnnouncementCreateWidget> {
  late AnnouncementCreateModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _lightBg = Color(0xFFF0F5F2);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AnnouncementCreateModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_model.isSubmitting &&
      (_model.titleController?.text.trim().isNotEmpty ?? false) &&
      (_model.messageController?.text.trim().isNotEmpty ?? false);

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() => _model.isSubmitting = true);
    try {
      await AnnouncementsRecord.collection.add(createAnnouncementsRecordData(
        title: _model.titleController!.text.trim(),
        message: _model.messageController!.text.trim(),
        createdBy: currentUserReference,
        createdAt: getCurrentTimestamp,
      ));
      _model.titleController?.clear();
      _model.messageController?.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Annonce publiée avec succès.',
              style: GoogleFonts.readexPro(color: Colors.white),
            ),
            backgroundColor: _primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Une erreur est survenue. Réessayez.',
              style: GoogleFonts.readexPro(color: Colors.white),
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _model.isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isAdminUser) {
      return Scaffold(
        backgroundColor: _lightBg,
        body: SafeArea(
          child: Center(
            child: Text(
              'Accès réservé.',
              style: GoogleFonts.readexPro(fontSize: 15, color: const Color(0xFF6B7280)),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _lightBg,
        body: SafeArea(
          child: Column(
            children: [
              // ── AppBar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 6,
                              color: Colors.black.withOpacity(0.08),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            size: 16, color: Color(0xFF374151)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Créer une annonce',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    TextFormField(
                      controller: _model.titleController,
                      focusNode: _model.titleFocusNode,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Titre',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      style: GoogleFonts.readexPro(fontSize: 14, color: const Color(0xFF1A1A1A)),
                      cursorColor: _primaryGreen,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _model.messageController,
                      focusNode: _model.messageFocusNode,
                      onChanged: (_) => setState(() {}),
                      maxLines: 6,
                      minLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Message',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.all(16),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      style: GoogleFonts.readexPro(fontSize: 14, color: const Color(0xFF1A1A1A)),
                      cursorColor: _primaryGreen,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _canSubmit ? _submit : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          disabledBackgroundColor: const Color(0xFFD1D5DB),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _model.isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Publier',
                                style: GoogleFonts.readexPro(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Mes annonces',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 10),
                    StreamBuilder<List<AnnouncementsRecord>>(
                      stream: queryAnnouncementsRecord(
                        queryBuilder: (q) =>
                            q.orderBy('created_at', descending: true),
                      ),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(_primaryGreen),
                              ),
                            ),
                          );
                        }
                        final announcements = snapshot.data!;
                        if (announcements.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Aucune annonce publiée pour le moment.',
                              style: GoogleFonts.readexPro(
                                  fontSize: 13, color: const Color(0xFF6B7280)),
                            ),
                          );
                        }
                        return Column(
                          children: announcements
                              .map((a) => _announcementRow(a))
                              .toList(),
                        );
                      },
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

  Widget _announcementRow(AnnouncementsRecord announcement) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        AnnouncementResultsWidget.routeName,
        queryParameters: {
          'announcementRef': serializeParam(
            announcement.reference,
            ParamType.DocumentReference,
          ),
        }.withoutNulls,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              color: Colors.black.withOpacity(0.04),
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _lightGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.campaign_outlined,
                  size: 18, color: _primaryGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    announcement.title.isNotEmpty
                        ? announcement.title
                        : 'Sans titre',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    announcement.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.readexPro(
                        fontSize: 12, color: const Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}
