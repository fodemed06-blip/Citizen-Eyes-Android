import '/auth/firebase_auth/auth_util.dart';
import '/pages/feedback/feedback_widget.dart';
import '/backend/backend.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/backend/firebase_storage/storage.dart';
import '/flutter_flow/upload_data.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import '/pages/city_culture/culture_data.dart';
import '/backend/city_profile.dart';
import '/pages/home_page/widgets/city_common.dart'
    show currentCityName, currentCityKey, currentCityInsee;
import '/pages/home_page/widgets/city_mairie_card.dart' show showMairieSheet;
import '/pages/my_space/my_agenda.dart' show loadRemindersEnabled, saveRemindersEnabled;
import '/pages/my_space/reminder_service.dart';
import 'profile_page_model.dart';
export 'profile_page_model.dart';

class ProfilePageWidget extends StatefulWidget {
  const ProfilePageWidget({super.key});

  static String routeName = 'ProfilePage';
  static String routePath = '/profilePage';

  @override
  State<ProfilePageWidget> createState() => _ProfilePageWidgetState();
}

class _ProfilePageWidgetState extends State<ProfilePageWidget>
    with TickerProviderStateMixin {
  late ProfilePageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ProfilePageModel());

    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: _lightBg,
      // Remonté au-dessus de la barre de navigation flottante.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton(
        onPressed: () async {
          await showModalBottomSheet(
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            enableDrag: false,
            context: context,
            builder: (context) {
              return WebViewAware(
                child: Padding(
                  padding: MediaQuery.viewInsetsOf(context),
                  child: Container(
                    height: MediaQuery.sizeOf(context).height * 0.92,
                    child: const CreatReportingsWidget(),
                  ),
                ),
              );
            },
          ).then((value) => safeSetState(() {}));
        },
        backgroundColor: _primaryGreen,
        elevation: 8.0,
        child: const Icon(Icons.add, color: Colors.white, size: 28.0),
        ),
      ),
      body: SafeArea(
        top: true,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 110),
          children: [
            // ── Profile header card ──
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
              child: Column(
                children: [
                  // Avatar with edit badge
                  AuthUserStreamWidget(
                    builder: (context) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: () async {
                              final selectedMedia =
                                  await selectMediaWithSourceBottomSheet(
                                context: context,
                                allowPhoto: true,
                              );
                              if (selectedMedia != null &&
                                  selectedMedia.every((m) =>
                                      validateFileFormat(
                                          m.storagePath, context))) {
                                safeSetState(() =>
                                    _model.isDataUploading_uploadData97n =
                                        true);
                                var selectedUploadedFiles = <FFUploadedFile>[];
                                var downloadUrls = <String>[];
                                try {
                                  showUploadMessage(
                                    context,
                                    'Uploading file...',
                                    showLoading: true,
                                  );
                                  selectedUploadedFiles = selectedMedia
                                      .map((m) => FFUploadedFile(
                                            name: m.storagePath
                                                .split('/')
                                                .last,
                                            bytes: m.bytes,
                                            height: m.dimensions?.height,
                                            width: m.dimensions?.width,
                                            blurHash: m.blurHash,
                                            originalFilename:
                                                m.originalFilename,
                                          ))
                                      .toList();
                                  downloadUrls = (await Future.wait(
                                    selectedMedia.map(
                                      (m) async => await uploadData(
                                          m.storagePath, m.bytes),
                                    ),
                                  ))
                                      .where((u) => u != null)
                                      .map((u) => u!)
                                      .cast<String>()
                                      .toList();
                                } finally {
                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();
                                  _model.isDataUploading_uploadData97n = false;
                                }
                                if (selectedUploadedFiles.length ==
                                        selectedMedia.length &&
                                    downloadUrls.length ==
                                        selectedMedia.length) {
                                  safeSetState(() {
                                    _model.uploadedLocalFile_uploadData97n =
                                        selectedUploadedFiles.first;
                                    _model.uploadedFileUrl_uploadData97n =
                                        downloadUrls.first;
                                  });
                                  await currentUserReference!.update(
                                    createUsersRecordData(
                                        photoUrl: downloadUrls.first),
                                  );
                                } else {
                                  safeSetState(() {});
                                  showUploadMessage(
                                      context, 'Failed to upload photo');
                                  return;
                                }
                              }
                            },
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: _lightGreen,
                              child: ClipOval(
                                child: (_model.uploadedLocalFile_uploadData97n.bytes?.isNotEmpty ?? false)
                                    ? Image.memory(
                                        _model.uploadedLocalFile_uploadData97n.bytes!,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : currentUserPhoto.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: currentUserPhoto,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, __, ___) => _defaultAvatar(),
                                            placeholder: (_, __) => SizedBox(
                                              width: 100,
                                              height: 100,
                                              child: Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                                                ),
                                              ),
                                            ),
                                          )
                                        : _defaultAvatar(),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: _primaryGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  // Name
                  AuthUserStreamWidget(
                    builder: (context) => Text(
                      currentUserDisplayName.isNotEmpty
                          ? currentUserDisplayName
                          : FFLocalizations.of(context).getText('profile_user'),
                      style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Ma ville (tout l'accueil en dépend) + lien pour la changer.
                  AuthUserStreamWidget(
                    builder: (context) => InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          context.pushNamed(EditProfileWidget.routeName),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 16, color: _primaryGreen),
                            const SizedBox(width: 4),
                            Text(
                              currentCityName().isNotEmpty
                                  ? currentCityName()
                                  : FFLocalizations.of(context)
                                      .getText('profile_no_city'),
                              style: GoogleFonts.readexPro(
                                  fontSize: 14,
                                  color: const Color(0xFF374151)),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              FFLocalizations.of(context)
                                  .getText('profile_change_city'),
                              style: GoogleFonts.readexPro(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryGreen),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Points des signalements : badge discret + classement.
                  AuthUserStreamWidget(
                    builder: (context) {
                      final pts = valueOrDefault<int>(
                          currentUserDocument?.points, 0);
                      final title = _titleForPoints(pts);
                      return InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => context.pushNamed(
                          RankingPageWidget.routeName,
                          queryParameters: {
                            'rank': serializeParam(0, ParamType.int),
                          }.withoutNulls,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _lightGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_iconForTitle(title),
                                  color: _primaryGreen, size: 15),
                              const SizedBox(width: 6),
                              Text(
                                '${_translateTitle(context, title)} · $pts ${FFLocalizations.of(context).getText('ranking_pts')}',
                                style: GoogleFonts.readexPro(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _primaryGreen,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right,
                                  color: _primaryGreen, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ── Raccourci vers Mon espace (remplace l'onglet Publications) ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Material(
                color: _primaryGreen,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.goNamed(MySpacePageWidget.routeName),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.folder_shared, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                FFLocalizations.of(context).getText('nav_myspace'),
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                FFLocalizations.of(context)
                                    .getText('profile_myspace_text'),
                                style: GoogleFonts.readexPro(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Notifications ──
            _groupTitle('profile_group_notifications'),
            FutureBuilder<bool>(
              future: loadRemindersEnabled(),
              builder: (context, snap) {
                final on = snap.data ?? true;
                Future<void> toggle(bool v) async {
                  await saveRemindersEnabled(v);
                  // Désactivé : on annule tout de suite les rappels prévus.
                  // Réactivé : ils sont reprogrammés à l'ouverture de Mon espace.
                  if (!v) await ReminderService.sync(const []);
                  safeSetState(() {});
                }

                return _settingRow(
                  icon: Icons.alarm_outlined,
                  label: FFLocalizations.of(context)
                      .getText('profile_reminders'),
                  onTap: () => toggle(!on),
                  trailing: Switch(
                    value: on,
                    activeThumbColor: _primaryGreen,
                    onChanged: toggle,
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 2, 32, 0),
              child: Text(
                FFLocalizations.of(context).getText(ReminderService.supported
                    ? 'profile_reminders_hint'
                    : 'myspace_reminders_web'),
                style: GoogleFonts.readexPro(
                    fontSize: 12, color: const Color(0xFF6B7280)),
              ),
            ),

            // ── Préférences ──
            _groupTitle('profile_group_preferences'),
            _settingRow(
              icon: Icons.language,
              label: FFLocalizations.of(context).getText('setting_language'),
              onTap: () => _showLanguageSelector(context),
            ),
            _settingRow(
              icon: Icons.brightness_6_outlined,
              label: FFLocalizations.of(context).getText('profile_dark_mode'),
              onTap: () => setDarkModeSetting(
                  context,
                  Theme.of(context).brightness == Brightness.dark
                      ? ThemeMode.light
                      : ThemeMode.dark),
              trailing: Switch(
                value: Theme.of(context).brightness == Brightness.dark,
                activeThumbColor: _primaryGreen,
                onChanged: (v) => setDarkModeSetting(
                    context, v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),

            // ── Mon compte ──
            _groupTitle('profile_group_account'),
            _settingRow(
              icon: Icons.person_outline,
              label: FFLocalizations.of(context).getText('setting_edit_profile'),
              onTap: () => context.pushNamed(EditProfileWidget.routeName),
            ),
            _settingRow(
              icon: Icons.lock_outline,
              label: FFLocalizations.of(context).getText('setting_password'),
              onTap: () => context.pushNamed(ChangepasswordWidget.routeName),
            ),
            _settingRow(
              icon: Icons.campaign_outlined,
              label: FFLocalizations.of(context).getText('profile_announcements'),
              onTap: () => context.pushNamed(AnnouncementsListWidget.routeName),
            ),
            _settingRow(
              icon: Icons.card_giftcard_outlined,
              label: FFLocalizations.of(context).getText('profile_rewards'),
              onTap: () => context.pushNamed(RewardsCatalogWidget.routeName),
            ),
            if (isAdminUser) ...[
              _settingRow(
                icon: Icons.add_alert_outlined,
                label: 'Créer une annonce',
                onTap: () =>
                    context.pushNamed(AnnouncementCreateWidget.routeName),
              ),
              _settingRow(
                icon: Icons.fact_check_outlined,
                label: 'Modération des signalements',
                onTap: () =>
                    context.pushNamed(ReportingModerationWidget.routeName),
              ),
              _settingRow(
                icon: Icons.location_city_outlined,
                label: FFLocalizations.of(context).getText('cityadmin_title'),
                onTap: () => context.pushNamed(CityAdminPageWidget.routeName),
              ),
            ],

            // ── Confidentialité & aide ──
            _groupTitle('profile_group_help'),
            _settingRow(
              icon: Icons.privacy_tip_outlined,
              label: FFLocalizations.of(context).getText('profile_my_data'),
              onTap: () => _showMyData(context),
            ),
            _settingRow(
              icon: Icons.child_care_outlined,
              label: FFLocalizations.of(context).getText('setting_child_safety'),
              onTap: () => launchURL(
                  'https://furbanit-bjohhe.web.app/child-safety.html'),
            ),
            if (_mairie() != null || currentCityInsee().isNotEmpty)
              _settingRow(
                icon: Icons.account_balance_outlined,
                label: FFLocalizations.of(context)
                    .getText('profile_contact_mairie'),
                onTap: () => _showMairie(context),
              ),
            _settingRow(
              icon: Icons.mail_outline,
              label: FFLocalizations.of(context).getText('profile_contact_team'),
              onTap: () => launchURL('mailto:contact.citizeneyes@gmail.com'),
            ),
            _settingRow(
              icon: Icons.star_rate_rounded,
              label: FFLocalizations.of(context).getText('profile_feedback'),
              onTap: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const FeedbackWidget(),
              ),
            ),

            // ── Déconnexion / suppression ──
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    GoRouter.of(context).prepareAuthEvent();
                    await authManager.signOut();
                    GoRouter.of(context).clearRedirectLocation();
                    context.goNamedAuth(
                      AuthentificationWidget.routeName,
                      context.mounted,
                    );
                  },
                  icon: const Icon(Icons.logout, size: 18, color: _primaryGreen),
                  label: Text(
                    FFLocalizations.of(context).getText('logout'),
                    style: GoogleFonts.readexPro(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _primaryGreen,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _lightGreen,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _settingRow(
              icon: Icons.delete_outline,
              label: FFLocalizations.of(context).getText('setting_delete_account'),
              iconColor: const Color(0xFFEF4444),
              labelColor: const Color(0xFFEF4444),
              onTap: () async {
                await authManager.deleteUser(context);
                context.goNamedAuth(
                  HomePageWidget.routeName,
                  context.mounted,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupTitle(String key) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
        child: Text(
          FFLocalizations.of(context).getText(key).toUpperCase(),
          style: GoogleFonts.readexPro(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: const Color(0xFF6B7280),
          ),
        ),
      );

  /// Fiche « Hôtel de ville » de la ville de l'utilisateur, si on la connaît.
  CulturePlace? _mairie() => kCityCulture[currentCityKey()]
      ?.places
      .where((p) => p.id == 'mairie')
      .firstOrNull;

  Future<void> _showMairie(BuildContext context) async {
    // Annuaire de l'administration (toutes les communes) en priorité.
    final profile = await currentCityProfile();
    if (!context.mounted) return;
    if (profile?.mairie != null) {
      await showMairieSheet(context, profile!.mairie!);
      return;
    }
    final m = _mairie();
    if (m == null) return;
    final l = FFLocalizations.of(context);
    _infoSheet(context, Icons.account_balance_outlined, m.name, [
      if (m.address.isNotEmpty) m.address,
      ...m.hours,
    ], [
      if (m.phone.isNotEmpty)
        (Icons.call_outlined, '${l.getText('event_call')} ${m.phone}',
            'tel:${m.phone.replaceAll(' ', '')}'),
      if (m.email.isNotEmpty) (Icons.mail_outline, m.email, 'mailto:${m.email}'),
    ]);
  }

  void _showMyData(BuildContext context) {
    final l = FFLocalizations.of(context);
    _infoSheet(context, Icons.privacy_tip_outlined, l.getText('profile_my_data'), [
      l.getText('profile_data_server'),
      l.getText('profile_data_device'),
      l.getText('profile_data_export'),
      l.getText('profile_data_delete'),
    ], [
      (Icons.mail_outline, l.getText('profile_contact_team'),
          'mailto:contact.citizeneyes@gmail.com'),
    ]);
  }

  void _infoSheet(BuildContext context, IconData icon, String title,
      List<String> lines, List<(IconData, String, String)> actions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: _lightGreen,
                    child: Icon(icon, color: _primaryGreen),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title,
                        style: GoogleFonts.outfit(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(line,
                      style: GoogleFonts.readexPro(
                          fontSize: 14, color: const Color(0xFF374151))),
                ),
              for (final (i, label, url) in actions)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: () => launchURL(url),
                    icon: Icon(i, size: 18),
                    label: Text(label),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Ranking helpers ───────────────────────────────────────────────────
  Widget _defaultAvatar() {
    final name = currentUserDisplayName.isNotEmpty ? currentUserDisplayName : 'U';
    final initials = name.trim().split(' ').map((w) => w.isNotEmpty ? w[0].toUpperCase() : '').take(2).join();
    return Container(
      width: 100,
      height: 100,
      color: _lightGreen,
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.outfit(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: _primaryGreen,
          ),
        ),
      ),
    );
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

  static int _nextThreshold(int pts) {
    if (pts < 50)   return 50;
    if (pts < 150)  return 150;
    if (pts < 400)  return 400;
    if (pts < 800)  return 800;
    if (pts < 1500) return 1500;
    if (pts < 3000) return 3000;
    return 3000;
  }

  static int _prevThreshold(int pts) {
    if (pts < 50)   return 0;
    if (pts < 150)  return 50;
    if (pts < 400)  return 150;
    if (pts < 800)  return 400;
    if (pts < 1500) return 800;
    if (pts < 3000) return 1500;
    return 3000;
  }

  void _showLanguageSelector(BuildContext outerContext) {
    final l = FFLocalizations.of(outerContext);
    showModalBottomSheet(
      context: outerContext,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final langs = [
          ('🇫🇷', l.getText('lang_fr'), 'fr'),
          ('🇬🇧', l.getText('lang_en'), 'en'),
          ('🇪🇸', l.getText('lang_es'), 'es'),
          ('🇧🇷', l.getText('lang_pt'), 'pt'),
          ('🇸🇦', l.getText('lang_ar'), 'ar'),
        ];
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l.getText('lang_choose'),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              ...langs.map((entry) {
                final flag = entry.$1;
                final name = entry.$2;
                final code = entry.$3;
                final isCurrent = l.languageCode == code;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(flag, style: const TextStyle(fontSize: 26)),
                  title: Text(
                    name,
                    style: GoogleFonts.readexPro(
                      fontSize: 15,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                      color: isCurrent ? _primaryGreen : const Color(0xFF1A1A1A),
                    ),
                  ),
                  trailing: isCurrent
                      ? const Icon(Icons.check_circle, color: _primaryGreen, size: 22)
                      : null,
                  onTap: () {
                    setAppLanguage(outerContext, code);
                    Navigator.pop(sheetCtx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _badge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFD1FAE5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.readexPro(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _primaryGreen,
        ),
      ),
    );
  }

  Widget _settingRow({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color iconColor = const Color(0xFF374151),
    Color labelColor = const Color(0xFF1A1A1A),
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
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
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor == const Color(0xFF374151)
                    ? const Color(0xFFF3F4F6)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.readexPro(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: labelColor,
                ),
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right,
                    size: 20, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }
}
