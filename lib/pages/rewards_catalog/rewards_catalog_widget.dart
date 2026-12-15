import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'rewards_catalog_model.dart';
export 'rewards_catalog_model.dart';

class RewardsCatalogWidget extends StatefulWidget {
  const RewardsCatalogWidget({super.key});

  static String routeName = 'RewardsCatalog';
  static String routePath = '/rewardsCatalog';

  @override
  State<RewardsCatalogWidget> createState() => _RewardsCatalogWidgetState();
}

class _RewardsCatalogWidgetState extends State<RewardsCatalogWidget> {
  late RewardsCatalogModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _lightBg = Color(0xFFF0F5F2);

  final Set<String> _pendingRewardIds = {};

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => RewardsCatalogModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.readexPro(color: Colors.white)),
        backgroundColor: isError ? const Color(0xFFEF4444) : _primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _requestRedemption(RewardsRecord reward) async {
    setState(() => _pendingRewardIds.add(reward.reference.id));
    try {
      await FirebaseFunctions.instance
          .httpsCallable('requestRedemption')
          .call({'reward_id': reward.reference.id});
      _showSnack('Demande envoyée ! Vous serez notifié une fois traitée.');
    } on FirebaseFunctionsException catch (e) {
      final message = switch (e.code) {
        'failed-precondition' => 'Solde de points insuffisant.',
        'resource-exhausted' => 'Cette récompense est en rupture de stock.',
        'not-found' => 'Cette récompense n\'est plus disponible.',
        'unauthenticated' => 'Vous devez être connecté.',
        _ => 'Une erreur est survenue. Réessayez.',
      };
      _showSnack(message, isError: true);
    } catch (_) {
      _showSnack('Une erreur est survenue. Réessayez.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _pendingRewardIds.remove(reward.reference.id));
      }
    }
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
                    'Récompenses',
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
                  _buildBalanceHeader(),
                  const SizedBox(height: 20),
                  Text(
                    'Catalogue',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildCatalog(),
                  const SizedBox(height: 24),
                  Text(
                    'Mes demandes',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildHistory(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceHeader() {
    return StreamBuilder<UsersRecord>(
      stream: UsersRecord.getDocument(currentUserReference!),
      builder: (context, snapshot) {
        final balance = snapshot.data?.redeemablePoints ?? 0;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _primaryGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Solde échangeable',
                style: GoogleFonts.readexPro(
                    fontSize: 13, color: Colors.white.withOpacity(0.85)),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.savings_outlined,
                      color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    '$balance pts',
                    style: GoogleFonts.outfit(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCatalog() {
    return StreamBuilder<List<RewardsRecord>>(
      stream: queryRewardsRecord(
        queryBuilder: (q) => q.where('is_active', isEqualTo: true),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
              ),
            ),
          );
        }
        final rewards = snapshot.data!;
        if (rewards.isEmpty) {
          return Text(
            'Aucune récompense disponible pour le moment.',
            style: GoogleFonts.readexPro(
                fontSize: 13, color: const Color(0xFF6B7280)),
          );
        }
        return StreamBuilder<UsersRecord>(
          stream: UsersRecord.getDocument(currentUserReference!),
          builder: (context, userSnapshot) {
            final balance = userSnapshot.data?.redeemablePoints ?? 0;
            return Column(
              children:
                  rewards.map((r) => _rewardCard(r, balance)).toList(),
            );
          },
        );
      },
    );
  }

  Widget _rewardCard(RewardsRecord reward, int balance) {
    final outOfStock = reward.hasStock() && (reward.stock ?? 0) < 1;
    final canAfford = balance >= reward.costPoints;
    final isPending = _pendingRewardIds.contains(reward.reference.id);
    final canRequest = !outOfStock && canAfford && !isPending;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _lightGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.card_giftcard_outlined,
                size: 18, color: _primaryGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reward.name,
                  style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A)),
                ),
                if (reward.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    reward.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.readexPro(
                        fontSize: 12, color: const Color(0xFF6B7280)),
                  ),
                ],
                if (reward.partnerName.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    reward.partnerName,
                    style: GoogleFonts.readexPro(
                        fontSize: 11, color: const Color(0xFF9CA3AF)),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${reward.costPoints} pts',
                        style: GoogleFonts.readexPro(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _primaryGreen),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed:
                          canRequest ? () => _requestRedemption(reward) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        disabledBackgroundColor: const Color(0xFFD1D5DB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: isPending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(outOfStock
                              ? 'Épuisé'
                              : (canAfford ? 'Demander' : 'Solde insuffisant')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    return StreamBuilder<List<RedemptionsRecord>>(
      stream: queryRedemptionsRecord(
        queryBuilder: (q) => q
            .where('user_ref', isEqualTo: currentUserReference)
            .orderBy('requested_at', descending: true),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
              ),
            ),
          );
        }
        final redemptions = snapshot.data!;
        if (redemptions.isEmpty) {
          return Text(
            'Aucune demande pour le moment.',
            style: GoogleFonts.readexPro(
                fontSize: 13, color: const Color(0xFF6B7280)),
          );
        }
        return Column(
          children: redemptions.map(_historyRow).toList(),
        );
      },
    );
  }

  Widget _historyRow(RedemptionsRecord redemption) {
    final statusLabel = switch (redemption.status) {
      'fulfilled' => 'Honorée',
      'cancelled' => 'Annulée',
      _ => 'En attente',
    };
    final statusColor = switch (redemption.status) {
      'fulfilled' => _primaryGreen,
      'cancelled' => const Color(0xFF9CA3AF),
      _ => const Color(0xFFF59E0B),
    };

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
                child: Text(
                  redemption.rewardNameSnapshot,
                  style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A)),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.readexPro(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${redemption.pointsSpent} pts dépensés',
            style: GoogleFonts.readexPro(
                fontSize: 12, color: const Color(0xFF6B7280)),
          ),
          if (redemption.status == 'fulfilled' &&
              redemption.adminNote.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _lightGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                redemption.adminNote,
                style: GoogleFonts.readexPro(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryGreen),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
