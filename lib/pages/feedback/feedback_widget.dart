import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'feedback_model.dart';
export 'feedback_model.dart';

class FeedbackWidget extends StatefulWidget {
  const FeedbackWidget({super.key});

  @override
  State<FeedbackWidget> createState() => _FeedbackWidgetState();
}

class _FeedbackWidgetState extends State<FeedbackWidget> {
  late FeedbackModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _starColor = Color(0xFFF59E0B);

  static const _labels = ['', 'Très décevant', 'Décevant', 'Moyen', 'Bien', 'Excellent'];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => FeedbackModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_model.rating == 0) return;
    setState(() => _model.isSubmitting = true);
    try {
      await FirebaseFirestore.instance.collection('feedback').add({
        'user_ref': currentUserReference,
        'rating': _model.rating,
        'comment': _model.commentController!.text.trim(),
        'created_at': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Merci pour votre avis !',
                  style: GoogleFonts.readexPro(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            backgroundColor: _primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _model.isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Une erreur est survenue. Réessayez.',
              style: GoogleFonts.readexPro(color: Colors.white),
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Titre
            Text(
              'Votre avis',
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Aidez-nous à améliorer Citizen Eyes',
              style: GoogleFonts.readexPro(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 32),

            // Étoiles
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final star = i + 1;
                return GestureDetector(
                  onTap: () => setState(() => _model.rating = star),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      star <= _model.rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: star <= _model.rating ? _starColor : const Color(0xFFD1D5DB),
                      size: 44,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),

            // Label dynamique
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                _model.rating > 0 ? _labels[_model.rating] : 'Sélectionnez une note',
                key: ValueKey(_model.rating),
                style: GoogleFonts.readexPro(
                  fontSize: 14,
                  fontWeight: _model.rating > 0 ? FontWeight.w600 : FontWeight.w400,
                  color: _model.rating > 0 ? _starColor : const Color(0xFF9CA3AF),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Champ commentaire
            TextFormField(
              controller: _model.commentController,
              focusNode: _model.commentFocusNode,
              maxLines: 5,
              minLines: 3,
              decoration: InputDecoration(
                hintText: 'Partagez votre expérience (facultatif)...',
                hintStyle: GoogleFonts.readexPro(
                  fontSize: 14,
                  color: const Color(0xFF9CA3AF),
                ),
                filled: true,
                fillColor: _lightBg,
                contentPadding: const EdgeInsets.all(16),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: GoogleFonts.readexPro(
                fontSize: 14,
                color: const Color(0xFF1A1A1A),
              ),
              cursorColor: _primaryGreen,
            ),
            const SizedBox(height: 24),

            // Bouton Envoyer
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_model.rating == 0 || _model.isSubmitting) ? null : _submit,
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
    );
  }
}
