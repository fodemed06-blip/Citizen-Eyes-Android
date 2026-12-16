import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'reporting_moderation_model.dart';
export 'reporting_moderation_model.dart';

class ReportingModerationWidget extends StatefulWidget {
  const ReportingModerationWidget({super.key});

  static String routeName = 'ReportingModeration';
  static String routePath = '/reportingModeration';

  @override
  State<ReportingModerationWidget> createState() =>
      _ReportingModerationWidgetState();
}

class _ReportingModerationWidgetState extends State<ReportingModerationWidget>
    with TickerProviderStateMixin {
  late ReportingModerationModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _red = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ReportingModerationModel());
    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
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
              style: GoogleFonts.readexPro(
                  fontSize: 15, color: const Color(0xFF6B7280)),
            ),
          ),
        ),
      );
    }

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
                    'Modération',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _model.tabBarController,
                indicatorColor: _primaryGreen,
                indicatorWeight: 2.5,
                labelColor: _primaryGreen,
                unselectedLabelColor: const Color(0xFF9CA3AF),
                labelStyle: GoogleFonts.outfit(
                    fontSize: 14, fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.outfit(
                    fontSize: 14, fontWeight: FontWeight.w400),
                tabs: const [
                  Tab(text: 'Signalements'),
                  Tab(text: 'Récompenses'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _model.tabBarController,
                children: [
                  _buildPendingReportingsTab(),
                  _buildPendingRedemptionsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingReportingsTab() {
    return StreamBuilder<List<ReportingsRecord>>(
      stream: queryReportingsRecord(
        queryBuilder: (q) => q
            .where('validation_status', isEqualTo: 'pending')
            .orderBy('created_time'),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
            ),
          );
        }
        final reportings = snapshot.data!;
        if (reportings.isEmpty) {
          return Center(
            child: Text(
              'Aucun signalement en attente.',
              style: GoogleFonts.readexPro(
                  fontSize: 13, color: const Color(0xFF6B7280)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: reportings.length,
          itemBuilder: (context, i) => _reportingRow(reportings[i]),
        );
      },
    );
  }

  Widget _reportingRow(ReportingsRecord reporting) {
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
              if (reporting.photosPath.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    reporting.photosPath.first,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 44,
                      height: 44,
                      color: _lightGreen,
                      child: const Icon(Icons.broken_image_outlined,
                          color: _primaryGreen),
                    ),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _lightGreen,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.flag_outlined,
                      size: 18, color: _primaryGreen),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TranslatableText(
                      text: reporting.title.isNotEmpty
                          ? reporting.title
                          : 'Sans titre',
                      showToggle: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1A1A1A)),
                    ),
                    if (reporting.authorRef != null)
                      FutureBuilder<UsersRecord>(
                        future: UsersRecord.getDocumentOnce(
                            reporting.authorRef!),
                        builder: (context, snap) => Text(
                          snap.data?.displayName ?? '…',
                          style: GoogleFonts.readexPro(
                              fontSize: 12, color: const Color(0xFF6B7280)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (reporting.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            TranslatableText(
              text: reporting.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.readexPro(
                  fontSize: 13, color: const Color(0xFF374151)),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => reporting.reference
                      .update({'validation_status': 'rejected'}),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Rejeter'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => reporting.reference
                      .update({'validation_status': 'approved'}),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Approuver'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRedemptionsTab() {
    return StreamBuilder<List<RedemptionsRecord>>(
      stream: queryRedemptionsRecord(
        queryBuilder: (q) => q
            .where('status', isEqualTo: 'pending')
            .orderBy('requested_at'),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
            ),
          );
        }
        final redemptions = snapshot.data!;
        if (redemptions.isEmpty) {
          return Center(
            child: Text(
              'Aucune demande de rachat en attente.',
              style: GoogleFonts.readexPro(
                  fontSize: 13, color: const Color(0xFF6B7280)),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: redemptions.length,
          itemBuilder: (context, i) => _RedemptionRow(
            redemption: redemptions[i],
            primaryGreen: _primaryGreen,
          ),
        );
      },
    );
  }
}

class _RedemptionRow extends StatefulWidget {
  const _RedemptionRow({required this.redemption, required this.primaryGreen});

  final RedemptionsRecord redemption;
  final Color primaryGreen;

  @override
  State<_RedemptionRow> createState() => _RedemptionRowState();
}

class _RedemptionRowState extends State<_RedemptionRow> {
  late final TextEditingController _noteController =
      TextEditingController(text: widget.redemption.adminNote);
  bool _isSubmitting = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _markFulfilled() async {
    setState(() => _isSubmitting = true);
    try {
      await widget.redemption.reference.update({
        'status': 'fulfilled',
        'fulfilled_at': getCurrentTimestamp,
        'admin_note': _noteController.text.trim(),
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final redemption = widget.redemption;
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
          Text(
            redemption.rewardNameSnapshot,
            style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1A1A1A)),
          ),
          const SizedBox(height: 4),
          if (redemption.userRef != null)
            FutureBuilder<UsersRecord>(
              future: UsersRecord.getDocumentOnce(redemption.userRef!),
              builder: (context, snap) => Text(
                '${snap.data?.displayName ?? '…'} · ${redemption.pointsSpent} pts',
                style: GoogleFonts.readexPro(
                    fontSize: 12, color: const Color(0xFF6B7280)),
              ),
            ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              labelText: 'Code / note pour l\'utilisateur',
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            style: GoogleFonts.readexPro(fontSize: 13),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _markFulfilled,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Marquer comme honorée'),
            ),
          ),
        ],
      ),
    );
  }
}
