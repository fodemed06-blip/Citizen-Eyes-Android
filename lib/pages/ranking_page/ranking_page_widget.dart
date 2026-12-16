import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/actions/index.dart' as actions;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'ranking_page_model.dart';
export 'ranking_page_model.dart';

class RankingPageWidget extends StatefulWidget {
  const RankingPageWidget({
    super.key,
    this.rank,
  });

  final int? rank;

  static String routeName = 'RankingPage';
  static String routePath = '/PageClassement';

  @override
  State<RankingPageWidget> createState() => _RankingPageWidgetState();
}

class _RankingPageWidgetState extends State<RankingPageWidget> {
  late RankingPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _lightBg = Color(0xFFF0F5F2);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RankingPageModel());

    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await actions.recalculateUserRanking();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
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

  static String _translateTitle(BuildContext context, String frTitle) {
    final l = FFLocalizations.of(context);
    switch (frTitle) {
      case 'Légende Citoyenne': return l.getText('rank_legend');
      case 'Ambassadeur':       return l.getText('rank_ambassador');
      case 'Expert Local':      return l.getText('rank_expert');
      case 'Gardien Civique':   return l.getText('rank_guardian');
      case 'Sentinelle':        return l.getText('rank_sentinel');
      case 'Observateur':       return l.getText('rank_observer');
      default:                  return l.getText('rank_citizen');
    }
  }

  static IconData _iconForTitle(String title) {
    switch (title) {
      case 'Légende Citoyenne': return Icons.auto_awesome;
      case 'Ambassadeur':       return Icons.workspace_premium;
      case 'Expert Local':      return Icons.shield;
      case 'Gardien Civique':   return Icons.security;
      case 'Sentinelle':        return Icons.visibility;
      case 'Observateur':       return Icons.remove_red_eye_outlined;
      default:                  return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        key: scaffoldKey,
        backgroundColor: _lightBg,
        body: SafeArea(
          top: true,
          child: StreamBuilder<List<UsersRecord>>(
            stream: queryUsersRecord(
              queryBuilder: (q) => q.orderBy('points', descending: true),
              limit: 50,
            ),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                  ),
                );
              }
              final users = snapshot.data!;
              final top3 = users.take(3).toList();
              final rest = users.length > 3 ? users.sublist(3) : <UsersRecord>[];

              return CustomScrollView(
                slivers: [
                  // ── AppBar ──
                  SliverAppBar(
                    backgroundColor: _lightBg,
                    elevation: 0,
                    pinned: true,
                    automaticallyImplyLeading: false,
                    titleSpacing: 0,
                    title: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                            FFLocalizations.of(context).getText('ranking_title'),
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1A1A1A),
                            ),
                          ),
                          const Spacer(),
                          // Ton rang
                          AuthUserStreamWidget(
                            builder: (context) {
                              final myPts = valueOrDefault<int>(
                                  currentUserDocument?.points, 0);
                              final myRank = users.indexWhere((u) =>
                                      u.reference == currentUserReference) +
                                  1;
                              if (myRank == 0) return const SizedBox.shrink();
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _primaryGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${FFLocalizations.of(context).getText('ranking_you')} · $myRank',
                                  style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Top 3 podium ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                        decoration: BoxDecoration(
                          color: _primaryGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.emoji_events,
                                    color: Colors.white70, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  FFLocalizations.of(context).getText('ranking_top3'),
                                  style: GoogleFonts.outfit(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (top3.length > 1)
                                  _podiumCard(top3[1], 2, 80)
                                else
                                  const SizedBox(width: 90),
                                if (top3.isNotEmpty)
                                  _podiumCard(top3[0], 1, 100)
                                else
                                  const SizedBox(width: 90),
                                if (top3.length > 2)
                                  _podiumCard(top3[2], 3, 68)
                                else
                                  const SizedBox(width: 90),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Section header ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(
                        FFLocalizations.of(context).getText('ranking_general'),
                        style: GoogleFonts.outfit(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),

                  // ── Rest of list ──
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _rankRow(rest[i], i + 4),
                        childCount: rest.length,
                      ),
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

  Widget _podiumCard(UsersRecord user, int rank, double avatarSize) {
    final medal = rank == 1 ? '🥇' : rank == 2 ? '🥈' : '🥉';
    final podiumColor = rank == 1
        ? Colors.white
        : rank == 2
            ? Colors.white60
            : Colors.white38;
    final isMe = user.reference == currentUserReference;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isMe ? Colors.yellow : Colors.white,
                  width: rank == 1 ? 3 : 2,
                ),
                image: user.photoUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(user.photoUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: _lightGreen,
              ),
              child: user.photoUrl.isEmpty
                  ? Icon(Icons.person_outline,
                      color: _primaryGreen,
                      size: avatarSize * 0.45)
                  : null,
            ),
            Positioned(
              bottom: -6,
              right: -6,
              child: Text(medal, style: TextStyle(fontSize: avatarSize * 0.28)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Name
        SizedBox(
          width: 90,
          child: Text(
            user.displayName.isNotEmpty ? user.displayName : '-',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: podiumColor,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${user.points} ${FFLocalizations.of(context).getText('ranking_pts')}',
          style: GoogleFonts.readexPro(
            fontSize: 11,
            color: podiumColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _rankRow(UsersRecord user, int rank) {
    final isMe = user.reference == currentUserReference;
    final title = _titleForPoints(user.points);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isMe ? _lightGreen : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isMe
            ? Border.all(color: _primaryGreen.withOpacity(0.35), width: 1.5)
            : null,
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
          // Rank badge
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isMe ? _primaryGreen : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isMe ? Colors.white : const Color(0xFF6B7280),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Avatar
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _lightGreen,
              image: user.photoUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(user.photoUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: user.photoUrl.isEmpty
                ? const Icon(Icons.person_outline,
                    size: 20, color: _primaryGreen)
                : null,
          ),
          const SizedBox(width: 12),
          // Name + title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName.isNotEmpty ? user.displayName : FFLocalizations.of(context).getText('profile_user'),
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Icon(_iconForTitle(title),
                        size: 11, color: _primaryGreen),
                    const SizedBox(width: 3),
                    Text(
                      _translateTitle(context, title),
                      style: GoogleFonts.readexPro(
                        fontSize: 11,
                        color: _primaryGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Points
          Text(
            '${user.points} ${FFLocalizations.of(context).getText('ranking_pts')}',
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}
