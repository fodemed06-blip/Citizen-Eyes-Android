import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'announcement_results_model.dart';
export 'announcement_results_model.dart';

class AnnouncementResultsWidget extends StatefulWidget {
  const AnnouncementResultsWidget({
    super.key,
    required this.announcementRef,
  });

  final DocumentReference? announcementRef;

  static String routeName = 'AnnouncementResults';
  static String routePath = '/announcementResults';

  @override
  State<AnnouncementResultsWidget> createState() =>
      _AnnouncementResultsWidgetState();
}

class _AnnouncementResultsWidgetState
    extends State<AnnouncementResultsWidget> {
  late AnnouncementResultsModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  static const _responseColors = {
    'Oui': Color(0xFF16A34A),
    'Non': Color(0xFFEF4444),
    'Autre': Color(0xFF9CA3AF),
  };

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AnnouncementResultsModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isAdminUser || widget.announcementRef == null) {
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

    return Scaffold(
      backgroundColor: _lightBg,
      body: SafeArea(
        child: FutureBuilder<AnnouncementsRecord>(
          future: AnnouncementsRecord.getDocumentOnce(widget.announcementRef!),
          builder: (context, announcementSnapshot) {
            if (!announcementSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                ),
              );
            }
            final announcement = announcementSnapshot.data!;

            return Column(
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
                      Expanded(
                        child: Text(
                          announcement.title.isNotEmpty
                              ? announcement.title
                              : 'Annonce',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    announcement.message,
                    style: GoogleFonts.readexPro(
                        fontSize: 13, color: const Color(0xFF6B7280)),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: StreamBuilder<List<AnnouncementResponsesRecord>>(
                    stream: queryAnnouncementResponsesRecord(
                      parent: widget.announcementRef,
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
                      final responses = snapshot.data!;
                      if (responses.isEmpty) {
                        return Center(
                          child: Text(
                            'Aucune réponse pour le moment.',
                            style: GoogleFonts.readexPro(
                                fontSize: 13, color: const Color(0xFF6B7280)),
                          ),
                        );
                      }

                      final counts = {'Oui': 0, 'Non': 0, 'Autre': 0};
                      for (final r in responses) {
                        if (counts.containsKey(r.response)) {
                          counts[r.response] = counts[r.response]! + 1;
                        }
                      }

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        children: [
                          Row(
                            children: counts.entries
                                .map((e) => Expanded(
                                      child: Container(
                                        margin:
                                            const EdgeInsets.symmetric(horizontal: 4),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              '${e.value}',
                                              style: GoogleFonts.outfit(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: _responseColors[e.key],
                                              ),
                                            ),
                                            Text(
                                              e.key,
                                              style: GoogleFonts.readexPro(
                                                fontSize: 12,
                                                color: const Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 16),
                          ...responses.map((r) => _responseRow(r)),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _responseRow(AnnouncementResponsesRecord response) {
    final color = _responseColors[response.response] ?? const Color(0xFF9CA3AF);
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: response.userRef == null
                    ? Text(
                        'Utilisateur',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A),
                        ),
                      )
                    : FutureBuilder<UsersRecord>(
                        future: UsersRecord.getDocumentOnce(response.userRef!),
                        builder: (context, userSnapshot) {
                          final name = userSnapshot.data?.displayName;
                          return Text(
                            (name != null && name.isNotEmpty)
                                ? name
                                : 'Utilisateur',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF1A1A1A),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  response.response,
                  style: GoogleFonts.readexPro(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (response.comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              response.comment,
              style: GoogleFonts.readexPro(
                  fontSize: 13, color: const Color(0xFF4B5563)),
            ),
          ],
        ],
      ),
    );
  }
}
