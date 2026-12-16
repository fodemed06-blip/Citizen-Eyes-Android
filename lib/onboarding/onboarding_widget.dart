import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/pages/home_page/home_page_widget.dart';
import 'onboarding_model.dart';
export 'onboarding_model.dart';

class OnboardingWidget extends StatefulWidget {
  const OnboardingWidget({super.key});

  static String routeName = 'Onboarding';
  static String routePath = '/onboarding';

  @override
  State<OnboardingWidget> createState() => _OnboardingWidgetState();
}

class _OnboardingWidgetState extends State<OnboardingWidget>
    with SingleTickerProviderStateMixin {
  late OnboardingModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentPage = 0;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  static const _slides = [
    _OnboardingSlide(
      icon: Icons.location_city_rounded,
      iconColor: Color(0xFF2D6A4F),
      bgColor: Color(0xFFD1FAE5),
      title: 'Bienvenue sur\nCitizen Eyes !',
      description:
          'Participez activement à l\'amélioration de votre ville. Signalez des problèmes, restez informé et gagnez des points en contribuant.',
    ),
    _OnboardingSlide(
      icon: Icons.home_rounded,
      iconColor: Color(0xFF1B7A9E),
      bgColor: Color(0xFFDBEAF5),
      title: 'Votre tableau de bord',
      description:
          'Consultez la météo, la qualité de l\'air et les derniers signalements de votre quartier en un coup d\'œil depuis l\'accueil.',
    ),
    _OnboardingSlide(
      icon: Icons.add_location_alt_rounded,
      iconColor: Color(0xFFD35400),
      bgColor: Color(0xFFFDE8D8),
      title: 'Signalez un problème',
      description:
          'Photographiez un problème — route abîmée, éclairage défaillant, déchets, sécurité — et géolocalisez-le en quelques secondes.',
    ),
    _OnboardingSlide(
      icon: Icons.map_rounded,
      iconColor: Color(0xFF6C3483),
      bgColor: Color(0xFFF0E6FA),
      title: 'Carte interactive',
      description:
          'Visualisez tous les signalements de votre ville en temps réel sur la carte, filtrés par catégorie et par zone.',
    ),
    _OnboardingSlide(
      icon: Icons.newspaper_rounded,
      iconColor: Color(0xFF1A5276),
      bgColor: Color(0xFFD6EAF8),
      title: 'Restez informé',
      description:
          'Accédez aux actualités locales : politique, environnement, urbanisme, événements et bien plus — tout en un seul endroit.',
    ),
    _OnboardingSlide(
      icon: Icons.emoji_events_rounded,
      iconColor: Color(0xFFB7770D),
      bgColor: Color(0xFFFEF0C7),
      title: 'Gagnez des points !',
      description:
          'Plus vous contribuez, plus vous montez dans le classement. Devenez un citoyen actif de référence dans votre ville.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => OnboardingModel());
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (currentUserReference != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserReference!.id)
          .update({'has_seen_onboarding': true});
    }
    if (mounted) {
      context.goNamed(CityPageWidget.routeName);
    }
  }

  void _nextPage() {
    _model.pageViewController?.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: _lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: logo + skip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    'assets/images/logo-png.png',
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: Text(
                      'Passer',
                      style: GoogleFonts.readexPro(
                        color: Colors.grey[500],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView
            Expanded(
              child: PageView.builder(
                controller: _model.pageViewController ??=
                    PageController(initialPage: 0),
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            key: ValueKey(index),
                            width: 148,
                            height: 148,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: slide.bgColor,
                            ),
                            child: Center(
                              child: Container(
                                width: 104,
                                height: 104,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: slide.iconColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: slide.iconColor.withOpacity(0.3),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  slide.icon,
                                  color: Colors.white,
                                  size: 52,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 44),

                        // Title
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF111827),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Description
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.readexPro(
                            fontSize: 15,
                            color: const Color(0xFF6B7280),
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Dots indicator
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final isActive = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive ? _primaryGreen : const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Navigation button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: isLast ? _finishOnboarding : _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isLast ? '🚀  Commencer !' : 'Suivant  →',
                    style: GoogleFonts.readexPro(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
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

class _OnboardingSlide {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String description;

  const _OnboardingSlide({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.description,
  });
}
