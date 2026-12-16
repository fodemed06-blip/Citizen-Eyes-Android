import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'announcement_respond_model.dart';
export 'announcement_respond_model.dart';

class AnnouncementResponseWidget extends StatefulWidget {
  const AnnouncementResponseWidget({
    super.key,
    required this.announcementRef,
  });

  final DocumentReference? announcementRef;

  static String routeName = 'AnnouncementResponse';
  static String routePath = '/announcementResponse';

  @override
  State<AnnouncementResponseWidget> createState() =>
      _AnnouncementResponseWidgetState();
}

class _AnnouncementResponseWidgetState
    extends State<AnnouncementResponseWidget> {
  late AnnouncementResponseModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  static const _choices = ['Oui', 'Non', 'Autre'];
  static const _choiceColors = {
    'Oui': Color(0xFF16A34A),
    'Non': Color(0xFFEF4444),
    'Autre': Color(0xFF9CA3AF),
  };

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AnnouncementResponseModel());
    _loadExistingResponse();
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _loadExistingResponse() async {
    if (widget.announcementRef == null || currentUserUid.isEmpty) {
      setState(() => _model.isLoadingExisting = false);
      return;
    }
    try {
      final doc = await AnnouncementResponsesRecord.getDocumentOnce(
        AnnouncementResponsesRecord.createDoc(
          widget.announcementRef!,
          id: currentUserUid,
        ),
      );
      _model.selectedResponse = doc.hasResponse() ? doc.response : null;
      _model.commentController?.text = doc.comment;
      _model.existingCreatedAt = doc.createdAt;
    } catch (_) {
      // Aucune réponse existante.
    }
    if (mounted) setState(() => _model.isLoadingExisting = false);
  }

  Future<void> _submit() async {
    if (_model.selectedResponse == null || widget.announcementRef == null) {
      return;
    }
    setState(() => _model.isSubmitting = true);
    try {
      await AnnouncementResponsesRecord.createDoc(
        widget.announcementRef!,
        id: currentUserUid,
      ).set(
        createAnnouncementResponsesRecordData(
          userRef: currentUserReference,
          response: _model.selectedResponse,
          comment: _model.commentController?.text.trim() ?? '',
          createdAt: _model.existingCreatedAt ?? getCurrentTimestamp,
          updatedAt: getCurrentTimestamp,
        ),
        SetOptions(merge: true),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Réponse envoyée. Merci !',
              style: GoogleFonts.readexPro(color: Colors.white),
            ),
            backgroundColor: _primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
        context.pop();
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
    if (widget.announcementRef == null) {
      return Scaffold(
        backgroundColor: _lightBg,
        body: const SafeArea(child: Center(child: Text('Annonce introuvable.'))),
      );
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: _lightBg,
        body: SafeArea(
          child: FutureBuilder<AnnouncementsRecord>(
            future:
                AnnouncementsRecord.getDocumentOnce(widget.announcementRef!),
            builder: (context, snapshot) {
              if (!snapshot.hasData || _model.isLoadingExisting) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                  ),
                );
              }
              final announcement = snapshot.data!;

              return Column(
                children: [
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
                          'Annonce',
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
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                announcement.title.isNotEmpty
                                    ? announcement.title
                                    : 'Sans titre',
                                style: GoogleFonts.outfit(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                announcement.message,
                                style: GoogleFonts.readexPro(
                                    fontSize: 14, color: const Color(0xFF4B5563)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Votre réponse',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: _choices.map((choice) {
                            final selected = _model.selectedResponse == choice;
                            final color = _choiceColors[choice]!;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _model.selectedResponse = choice),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: selected ? color : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected ? color : const Color(0xFFE5E7EB),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Text(
                                    choice,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.readexPro(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: selected ? Colors.white : const Color(0xFF374151),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Commentaire (facultatif)',
                          style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _model.commentController,
                          focusNode: _model.commentFocusNode,
                          maxLines: 5,
                          minLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Partagez votre avis...',
                            hintStyle: GoogleFonts.readexPro(
                                fontSize: 14, color: const Color(0xFF9CA3AF)),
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
                          style: GoogleFonts.readexPro(
                              fontSize: 14, color: const Color(0xFF1A1A1A)),
                          cursorColor: _primaryGreen,
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: (_model.selectedResponse == null ||
                                    _model.isSubmitting)
                                ? null
                                : _submit,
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
                                    'Envoyer',
                                    style: GoogleFonts.readexPro(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
