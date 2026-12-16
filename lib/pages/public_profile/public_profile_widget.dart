import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PublicProfileWidget extends StatelessWidget {
  const PublicProfileWidget({super.key, required this.userRef});

  final DocumentReference? userRef;

  static String routeName = 'PublicProfile';
  static String routePath = '/publicProfile';

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _tagBg = Color(0xFFE8F5EF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lightBg,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
        ),
        title: StreamBuilder<UsersRecord>(
          stream: UsersRecord.getDocument(userRef!),
          builder: (context, snapshot) {
            return Text(
              snapshot.hasData
                  ? valueOrDefault<String>(snapshot.data!.displayName, '-')
                  : '',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          },
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            // ── Header ──
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
              child: StreamBuilder<UsersRecord>(
                stream: UsersRecord.getDocument(userRef!),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_primaryGreen),
                        ),
                      ),
                    );
                  }
                  final author = snapshot.data!;
                  return Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(color: _primaryGreen, width: 2.5),
                          ),
                        ),
                        child: ClipOval(
                          child: author.photoUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: author.photoUrl,
                                  width: 88,
                                  height: 88,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) =>
                                      _initialsAvatar(author.displayName),
                                  placeholder: (_, __) => SizedBox(
                                    width: 88,
                                    height: 88,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                _primaryGreen),
                                      ),
                                    ),
                                  ),
                                )
                              : _initialsAvatar(author.displayName),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        valueOrDefault<String>(author.displayName, '-'),
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      if (author.biographie.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          author.biographie,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.readexPro(
                            fontSize: 14,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FutureBuilder<int>(
                            future: queryReportingsRecordCount(
                              queryBuilder: (q) =>
                                  q.where('author_ref', isEqualTo: userRef),
                            ),
                            builder: (context, countSnapshot) => _statPill(
                              icon: Icons.campaign_outlined,
                              label: FFLocalizations.of(context)
                                  .getText('tab_posts'),
                              value: countSnapshot.data?.toString() ?? '–',
                            ),
                          ),
                          const SizedBox(width: 10),
                          _statPill(
                            icon: Icons.star_rounded,
                            label: FFLocalizations.of(context)
                                .getText('ranking_pts'),
                            value: valueOrDefault<int>(author.points, 0)
                                .toString(),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),

            // ── Posts section label ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(
                    FFLocalizations.of(context).getText('tab_posts'),
                    style: GoogleFonts.outfit(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),

            // ── Posts grid ──
            Expanded(
              child: FutureBuilder<List<ReportingsRecord>>(
                future: queryReportingsRecordOnce(
                  queryBuilder: (q) => q
                      .where('author_ref', isEqualTo: userRef)
                      .orderBy('created_time', descending: true),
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
                  final records = snapshot.data!;
                  if (records.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_outlined,
                              size: 48, color: Color(0xFFD1D5DB)),
                          const SizedBox(height: 12),
                          Text(
                            FFLocalizations.of(context)
                                .getText('profile_no_posts'),
                            style: GoogleFonts.readexPro(
                              fontSize: 14,
                              color: const Color(0xFF9CA3AF),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: records.length,
                    itemBuilder: (context, idx) {
                      final rec = records[idx];
                      return GestureDetector(
                        onTap: () => context.pushNamed(
                          ReportingsDetailsWidget.routeName,
                          queryParameters: {
                            'refReportings': serializeParam(
                              rec.reference,
                              ParamType.DocumentReference,
                            ),
                          }.withoutNulls,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 6,
                                  color: Colors.black.withOpacity(0.06),
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: CachedNetworkImage(
                              imageUrl: valueOrDefault<String>(
                                rec.photosPath.firstOrNull,
                                '',
                              ),
                              fit: BoxFit.cover,
                              placeholder: (_, __) =>
                                  Container(color: _tagBg),
                              errorWidget: (_, __, ___) => Container(
                                color: _tagBg,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  color: _primaryGreen,
                                ),
                              ),
                            ),
                          ),
                        ),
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

  Widget _initialsAvatar(String displayName) {
    final name = displayName.isNotEmpty ? displayName : 'U';
    final initials = name
        .trim()
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .take(2)
        .join();
    return Container(
      width: 88,
      height: 88,
      color: _lightGreen,
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: _primaryGreen,
          ),
        ),
      ),
    );
  }

  Widget _statPill({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _lightGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _primaryGreen, size: 16),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: GoogleFonts.readexPro(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}
