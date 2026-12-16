import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'authentification_model.dart';
export 'authentification_model.dart';

class AuthentificationWidget extends StatefulWidget {
  const AuthentificationWidget({super.key});

  static String routeName = 'Authentification';
  static String routePath = '/authentification';

  @override
  State<AuthentificationWidget> createState() => _AuthentificationWidgetState();
}

class _AuthentificationWidgetState extends State<AuthentificationWidget>
    with TickerProviderStateMixin {
  late AuthentificationModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AuthentificationModel());

    _model.tabBarController = TabController(
      vsync: this,
      length: 2,
      initialIndex: 0,
    )..addListener(() => safeSetState(() {}));

    _model.emailAddressTextController ??= TextEditingController();
    _model.emailAddressFocusNode ??= FocusNode();

    _model.passwordTextController ??= TextEditingController();
    _model.passwordFocusNode ??= FocusNode();

    _model.emailAddressCreateTextController ??= TextEditingController();
    _model.emailAddressCreateFocusNode ??= FocusNode();

    _model.passwordCreateTextController ??= TextEditingController();
    _model.passwordCreateFocusNode ??= FocusNode();

    _model.passwordConfirmTextController ??= TextEditingController();
    _model.passwordConfirmFocusNode ??= FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(String label, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.readexPro(
        fontSize: 14,
        color: const Color(0xFF6B7280),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      suffixIcon: suffix,
    );
  }

  TextStyle get _fieldTextStyle => GoogleFonts.readexPro(
        fontSize: 15,
        color: const Color(0xFF1A1A1A),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UsersRecord>>(
      stream: queryUsersRecord(singleRecord: true),
      builder: (context, snapshot) {
        final usersRecord =
            (snapshot.data ?? []).isNotEmpty ? snapshot.data!.first : null;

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
              child: Center(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // ── Logo + branding ──
                        Image.asset(
                          'assets/images/logo-transparent-png.png',
                          width: 110,
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Citizen Eyes',
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: _primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          FFLocalizations.of(context).getText('auth_subtitle'),
                          style: GoogleFonts.readexPro(
                            fontSize: 14,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── Tab toggle Connexion / Inscription ──
                        Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFE5E7EB), width: 1),
                          ),
                          child: TabBar(
                            controller: _model.tabBarController,
                            indicator: BoxDecoration(
                              color: _primaryGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: Colors.white,
                            unselectedLabelColor: const Color(0xFF6B7280),
                            labelStyle: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            unselectedLabelStyle: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            dividerColor: Colors.transparent,
                            tabs: [
                              Tab(text: FFLocalizations.of(context).getText('auth_tab_login')),
                              Tab(text: FFLocalizations.of(context).getText('auth_tab_register')),
                            ],
                            onTap: (i) async {},
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Tab content ──
                        SizedBox(
                          height: 520,
                          child: TabBarView(
                            controller: _model.tabBarController,
                            children: [
                              // ── Connexion tab ──
                              _LoginTab(
                                model: _model,
                                usersRecord: usersRecord,
                                fieldDecoration: _fieldDecoration,
                                fieldTextStyle: _fieldTextStyle,
                                primaryGreen: _primaryGreen,
                                lightGreen: _lightGreen,
                              ),
                              // ── Inscription tab ──
                              _RegisterTab(
                                model: _model,
                                fieldDecoration: _fieldDecoration,
                                fieldTextStyle: _fieldTextStyle,
                                primaryGreen: _primaryGreen,
                                lightGreen: _lightGreen,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────── Login Tab ───────────────────────
class _LoginTab extends StatelessWidget {
  const _LoginTab({
    required this.model,
    required this.usersRecord,
    required this.fieldDecoration,
    required this.fieldTextStyle,
    required this.primaryGreen,
    required this.lightGreen,
  });

  final AuthentificationModel model;
  final UsersRecord? usersRecord;
  final InputDecoration Function(String, {Widget? suffix}) fieldDecoration;
  final TextStyle fieldTextStyle;
  final Color primaryGreen;
  final Color lightGreen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Email
        TextFormField(
          controller: model.emailAddressTextController,
          focusNode: model.emailAddressFocusNode,
          autofillHints: const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          decoration: fieldDecoration(FFLocalizations.of(context).getText('auth_email')),
          style: fieldTextStyle,
          cursorColor: primaryGreen,
          validator:
              model.emailAddressTextControllerValidator.asValidator(context),
        ),
        const SizedBox(height: 14),
        // Password
        TextFormField(
          controller: model.passwordTextController,
          focusNode: model.passwordFocusNode,
          autofillHints: const [AutofillHints.password],
          obscureText: !model.passwordVisibility,
          decoration: fieldDecoration(
            FFLocalizations.of(context).getText('auth_password'),
            suffix: GestureDetector(
              onTap: () => (context
                      .findAncestorStateOfType<
                          _AuthentificationWidgetState>()!)
                  .safeSetState(
                      () => model.passwordVisibility = !model.passwordVisibility),
              child: Icon(
                model.passwordVisibility
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF9CA3AF),
                size: 22,
              ),
            ),
          ),
          style: fieldTextStyle,
          cursorColor: primaryGreen,
          validator:
              model.passwordTextControllerValidator.asValidator(context),
        ),
        const SizedBox(height: 8),
        // Forgot password
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
            ),
            child: Text(
              FFLocalizations.of(context).getText('auth_forgot_password'),
              style: GoogleFonts.readexPro(
                fontSize: 13,
                color: primaryGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        // Connexion button
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () async {
              GoRouter.of(context).prepareAuthEvent();
              final user = await authManager.signInWithEmail(
                context,
                model.emailAddressTextController.text,
                model.passwordTextController.text,
              );
              if (user == null) return;

              if (usersRecord != null) {
                context.pushNamedAuth(
                    CityPageWidget.routeName, context.mounted);
              } else {
                context.pushNamedAuth(
                    InformationProfilWidget.routeName, context.mounted);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              FFLocalizations.of(context).getText('auth_login_btn'),
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Divider
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                FFLocalizations.of(context).getText('auth_or_with'),
                style: GoogleFonts.readexPro(
                  fontSize: 13,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
          ],
        ),
        const SizedBox(height: 16),
        // Google button
        _SocialButton(
          icon: FontAwesomeIcons.google,
          label: FFLocalizations.of(context).getText('auth_google'),
          onTap: () async {
            GoRouter.of(context).prepareAuthEvent();
            final user = await authManager.signInWithGoogle(context);
            if (user == null) return;
            context.pushNamedAuth(
                InformationProfilWidget.routeName, context.mounted);
          },
        ),
        if (!isAndroid) ...[
          const SizedBox(height: 10),
          _SocialButton(
            icon: FontAwesomeIcons.apple,
            label: FFLocalizations.of(context).getText('auth_apple'),
            onTap: () async {
              GoRouter.of(context).prepareAuthEvent();
              final user = await authManager.signInWithApple(context);
              if (user == null) return;
              context.pushNamedAuth(
                  CityPageWidget.routeName, context.mounted);
            },
          ),
        ],
      ],
    );
  }
}

// ─────────────────────── Register Tab ───────────────────────
class _RegisterTab extends StatelessWidget {
  const _RegisterTab({
    required this.model,
    required this.fieldDecoration,
    required this.fieldTextStyle,
    required this.primaryGreen,
    required this.lightGreen,
  });

  final AuthentificationModel model;
  final InputDecoration Function(String, {Widget? suffix}) fieldDecoration;
  final TextStyle fieldTextStyle;
  final Color primaryGreen;
  final Color lightGreen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Email
        TextFormField(
          controller: model.emailAddressCreateTextController,
          focusNode: model.emailAddressCreateFocusNode,
          autofillHints: const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          decoration: fieldDecoration(FFLocalizations.of(context).getText('auth_email')),
          style: fieldTextStyle,
          cursorColor: primaryGreen,
          validator:
              model.emailAddressCreateTextControllerValidator.asValidator(context),
        ),
        const SizedBox(height: 14),
        // Password
        TextFormField(
          controller: model.passwordCreateTextController,
          focusNode: model.passwordCreateFocusNode,
          autofillHints: const [AutofillHints.password],
          obscureText: !model.passwordCreateVisibility,
          decoration: fieldDecoration(
            FFLocalizations.of(context).getText('auth_password'),
            suffix: GestureDetector(
              onTap: () => (context
                      .findAncestorStateOfType<
                          _AuthentificationWidgetState>()!)
                  .safeSetState(() =>
                      model.passwordCreateVisibility =
                          !model.passwordCreateVisibility),
              child: Icon(
                model.passwordCreateVisibility
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF9CA3AF),
                size: 22,
              ),
            ),
          ),
          style: fieldTextStyle,
          cursorColor: primaryGreen,
          validator:
              model.passwordCreateTextControllerValidator.asValidator(context),
        ),
        const SizedBox(height: 14),
        // Confirm password
        TextFormField(
          controller: model.passwordConfirmTextController,
          focusNode: model.passwordConfirmFocusNode,
          autofillHints: const [AutofillHints.password],
          obscureText: !model.passwordConfirmVisibility,
          minLines: 1,
          maxLines: 1,
          decoration: fieldDecoration(
            FFLocalizations.of(context).getText('auth_confirm_password'),
            suffix: GestureDetector(
              onTap: () => (context
                      .findAncestorStateOfType<
                          _AuthentificationWidgetState>()!)
                  .safeSetState(() =>
                      model.passwordConfirmVisibility =
                          !model.passwordConfirmVisibility),
              child: Icon(
                model.passwordConfirmVisibility
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF9CA3AF),
                size: 22,
              ),
            ),
          ),
          style: fieldTextStyle,
          cursorColor: primaryGreen,
          validator:
              model.passwordConfirmTextControllerValidator.asValidator(context),
        ),
        const SizedBox(height: 20),
        // Créer compte button
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: () async {
              GoRouter.of(context).prepareAuthEvent();
              if (model.passwordCreateTextController.text !=
                  model.passwordConfirmTextController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(FFLocalizations.of(context).getText('auth_passwords_mismatch'))),
                );
                return;
              }
              final user = await authManager.createAccountWithEmail(
                context,
                model.emailAddressCreateTextController.text,
                model.passwordCreateTextController.text,
              );
              if (user == null) return;
              await UsersRecord.collection.doc(user.uid).update(
                    createUsersRecordData(
                      email: model.emailAddressCreateTextController.text,
                    ),
                  );
              context.pushNamedAuth(
                InformationProfilWidget.routeName,
                context.mounted,
                extra: <String, dynamic>{
                  '__transition_info__': TransitionInfo(
                    hasTransition: true,
                    transitionType: PageTransitionType.bottomToTop,
                  ),
                },
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              FFLocalizations.of(context).getText('auth_register_btn'),
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                FFLocalizations.of(context).getText('auth_or_register'),
                style: GoogleFonts.readexPro(
                  fontSize: 13,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
          ],
        ),
        const SizedBox(height: 16),
        _SocialButton(
          icon: FontAwesomeIcons.google,
          label: FFLocalizations.of(context).getText('auth_google'),
          onTap: () async {
            GoRouter.of(context).prepareAuthEvent();
            final user = await authManager.signInWithGoogle(context);
            if (user == null) return;
            context.goNamedAuth(CityPageWidget.routeName, context.mounted);
          },
        ),
        if (!isAndroid) ...[
          const SizedBox(height: 10),
          _SocialButton(
            icon: FontAwesomeIcons.apple,
            label: FFLocalizations.of(context).getText('auth_apple'),
            onTap: () async {
              GoRouter.of(context).prepareAuthEvent();
              final user = await authManager.signInWithApple(context);
              if (user == null) return;
              context.pushNamedAuth(
                  CityPageWidget.routeName, context.mounted);
            },
          ),
        ],
      ],
    );
  }
}

// ─────────────────────── Social Button ───────────────────────
class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final FaIconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: FaIcon(icon, size: 18, color: const Color(0xFF374151)),
        label: Text(
          label,
          style: GoogleFonts.readexPro(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
