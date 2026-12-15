import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'announcements_list_model.dart';
export 'announcements_list_model.dart';

class AnnouncementsListWidget extends StatefulWidget {
  const AnnouncementsListWidget({super.key});

  static String routeName = 'AnnouncementsList';
  static String routePath = '/announcementsList';

  @override
  State<AnnouncementsListWidget> createState() =>
      _AnnouncementsListWidgetState();
}

class _AnnouncementsListWidgetState extends State<AnnouncementsListWidget> {
  late AnnouncementsListModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _lightBg = Color(0xFFF0F5F2);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AnnouncementsListModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    'Annonces',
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
              child: StreamBuilder<List<AnnouncementResponsesRecord>>(
                stream: queryAnnouncementResponsesRecord(
                  parent: null,
                  queryBuilder: (q) =>
                      q.where('user_ref', isEqualTo: currentUserReference),
                ),
                builder: (context, myResponsesSnapshot) {
                  final answeredIds = (myResponsesSnapshot.data ?? [])
                      .map((r) => r.parentReference.id)
                      .toSet();

                  return StreamBuilder<List<AnnouncementsRecord>>(
                    stream: queryAnnouncementsRecord(
                      queryBuilder: (q) =>
                          q.orderBy('created_at', descending: true),
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(_primaryGreen),
                          ),
                        );
                      }
                      final announcements = snapshot.data!;
                      if (announcements.isEmpty) {
                        return Center(
                          child: Text(
                            'Aucune annonce pour le moment.',
                            style: GoogleFonts.readexPro(
                                fontSize: 14, color: const Color(0xFF6B7280)),
                          ),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: announcements.length,
                        itemBuilder: (context, i) {
                          final a = announcements[i];
                          final answered = answeredIds.contains(a.reference.id);
                          return _announcementCard(a, answered);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _announcementCard(AnnouncementsRecord announcement, bool answered) {
    return GestureDetector(
      onTap: () => context.pushNamed(
        AnnouncementResponseWidget.routeName,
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: answered
                    ? _lightGreen
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                answered ? 'Répondu' : 'En attente',
                style: GoogleFonts.readexPro(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: answered
                      ? _primaryGreen
                      : const Color(0xFFB45309),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
