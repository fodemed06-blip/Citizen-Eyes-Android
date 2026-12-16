import '/auth/firebase_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/backend/backend.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import 'home_page_model.dart';
import '/backend/city_profile.dart';
import 'widgets/city_common.dart';
import 'widgets/city_home_sections.dart';
import 'widgets/city_mairie_card.dart';
export 'home_page_model.dart';

class HomePageWidget extends StatefulWidget {
  const HomePageWidget({super.key});

  static String routeName = 'HomePage';
  static String routePath = '/homePage';

  @override
  State<HomePageWidget> createState() => _HomePageWidgetState();
}

class _HomePageWidgetState extends State<HomePageWidget> {
  late HomePageModel _model;
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final _agendaKey = GlobalKey();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);

  Future<ApiCallResponse>? _weatherFuture;
  String? _weatherLang;

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => HomePageModel());
    _model.textController ??= TextEditingController();
    _model.textFieldFocusNode ??= FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
    // Anciens comptes : retrouve le code INSEE à partir du nom de la ville.
    ensureUserCityInsee();
  }

  /// Météo au centre de la commune (lat,lng) quand elle a été choisie dans
  /// la liste officielle : pas d'ambiguïté entre homonymes. Sinon, le nom.
  String _weatherQuery() {
    final user = currentUserDocument;
    final c = user?.city;
    if (user != null &&
        user.cityInsee.isNotEmpty &&
        c != null &&
        (c.latitude != 0 || c.longitude != 0)) {
      return '${c.latitude},${c.longitude}';
    }
    return valueOrDefault(user?.cityname, '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = FFLocalizations.of(context).languageCode;
    if (_weatherLang != lang) {
      _weatherLang = lang;
      _weatherFuture = APIAirQualityCall.call(
        cityName: _weatherQuery(),
        lang: lang,
      );
    }
  }

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _openReportSheet(BuildContext context) async {
    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      context: context,
      builder: (context) {
        return WebViewAware(
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
              FocusManager.instance.primaryFocus?.unfocus();
            },
            child: Padding(
              padding: MediaQuery.viewInsetsOf(context),
              child: Container(
                height: MediaQuery.sizeOf(context).height * 0.92,
                child: CreatReportingsWidget(),
              ),
            ),
          ),
        );
      },
    ).then((value) => safeSetState(() {}));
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
        // Remonté au-dessus de la barre de navigation flottante.
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
          child: FloatingActionButton(
            onPressed: () => _openReportSheet(context),
            backgroundColor: _primaryGreen,
            elevation: 8.0,
            child: Icon(Icons.add, color: Colors.white, size: 28.0),
          ),
        ),
        // Le contenu défile sous la barre de navigation en verre.
        body: SafeArea(
          top: true,
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                _buildWeatherCard(context),
                // Accueil façon Neocity View (voir widgets/city_home_sections.dart).
                AuthUserStreamWidget(
                  builder: (context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CityQuickAccess(
                        onReport: () => _openReportSheet(context),
                        onAgenda: () {
                          final ctx = _agendaKey.currentContext;
                          if (ctx != null) {
                            Scrollable.ensureVisible(ctx,
                                duration: Duration(milliseconds: 400),
                                curve: Curves.easeInOut);
                          } else {
                            // Agenda masqué (aucun événement) : liste complète.
                            context.pushNamed(CityEventsListWidget.routeName);
                          }
                        },
                      ),
                      CityMairieCard(),
                      CityNewsCarousel(),
                      CityThemesGrid(),
                      CityAgendaPreview(key: _agendaKey),
                    ],
                  ),
                ),
                _buildNearbyActivity(context),
                SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.search, color: _primaryGreen, size: 26),
          Column(
            children: [
              Text(
                'Citizen Eyes',
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _primaryGreen,
                ),
              ),
              AuthUserStreamWidget(
                builder: (context) => currentCityName().isEmpty
                    ? SizedBox.shrink()
                    : Text(
                        currentCityName(),
                        style: GoogleFonts.readexPro(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
              ),
            ],
          ),
          InkWell(
            onTap: () => context.pushNamed(ProfilePageWidget.routeName),
            borderRadius: BorderRadius.circular(20),
            child: AuthUserStreamWidget(
              builder: (context) => CircleAvatar(
                radius: 20,
                backgroundImage: CachedNetworkImageProvider(
                  valueOrDefault<String>(
                    currentUserPhoto,
                    'https://ui-avatars.com/api/?name=User&background=2D6A4F&color=fff',
                  ),
                ),
                backgroundColor: _primaryGreen.withOpacity(0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context) {
    return AuthUserStreamWidget(
      builder: (context) => FutureBuilder<ApiCallResponse>(
        future: _weatherFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                    strokeWidth: 2,
                  ),
                ),
              ),
            );
          }
          final resp = snapshot.data!;
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 10,
                    color: Colors.black.withOpacity(0.06),
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on, color: _primaryGreen, size: 14),
                      SizedBox(width: 4),
                      Text(
                        '${currentCityName().isNotEmpty ? currentCityName() : valueOrDefault<String>(APIAirQualityCall.nomdelaVille(resp.jsonBody), 'Paris')}, ${valueOrDefault<String>(getJsonField(resp.jsonBody, r'''$.location.country''')?.toString(), 'France')}',
                        style: GoogleFonts.readexPro(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getJsonField(resp.jsonBody, r'''$.current.condition.text''')?.toString() ?? '',
                              style: GoogleFonts.outfit(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              FFLocalizations.of(context).getText('home_weather_sub'),
                              style: GoogleFonts.readexPro(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${valueOrDefault<String>(getJsonField(resp.jsonBody, r'''$.current.temp_c''')?.toString(), '0')}°',
                                  style: GoogleFonts.outfit(
                                    fontSize: 40,
                                    fontWeight: FontWeight.bold,
                                    color: _primaryGreen,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 8),
                                  child: Text(
                                    'CELSIUS',
                                    style: GoogleFonts.readexPro(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF9CA3AF),
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Image.network(
                        getJsonField(resp.jsonBody, r'''$.current.condition.icon''')?.toString() ?? '',
                        width: 64,
                        height: 64,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.wb_sunny_outlined,
                          color: _primaryGreen,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNearbyActivity(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                FFLocalizations.of(context).getText('home_nearby'),
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Row(
                children: [
                  _arrowButton(Icons.chevron_left),
                  SizedBox(width: 8),
                  _arrowButton(Icons.chevron_right),
                ],
              ),
            ],
          ),
        ),
        AuthUserStreamWidget(
          builder: (context) => FutureBuilder<List<ReportingsRecord>>(
            future: ReportingsRecord.search(
              location: currentUserDocument?.city,
              maxResults: 12,
              searchRadiusMeters: 1000.0,
            ),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
                      strokeWidth: 2,
                    ),
                  ),
                );
              }
              final reports = snapshot.data!
                  .where((r) =>
                      r.title.isNotEmpty &&
                      r.description.isNotEmpty &&
                      r.photosPath.isNotEmpty)
                  .take(6)
                  .toList();
              if (reports.isEmpty) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Text(
                    FFLocalizations.of(context).getText('home_no_nearby'),
                    style: GoogleFonts.readexPro(color: Color(0xFF6B7280)),
                  ),
                );
              }
              return SizedBox(
                height: 145,
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 0),
                  scrollDirection: Axis.horizontal,
                  itemCount: reports.length,
                  itemBuilder: (context, i) {
                    final r = reports[i];
                    return Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: InkWell(
                        onTap: () => context.pushNamed(
                          ReportingsDetailsWidget.routeName,
                          queryParameters: {
                            'refReportings': serializeParam(
                              r.reference,
                              ParamType.DocumentReference,
                            ),
                          }.withoutNulls,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 190,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 6,
                                color: Colors.black.withOpacity(0.05),
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFE8F4EE),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(Icons.location_on,
                                        color: _primaryGreen, size: 18),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      r.dropdownReport ?? 'Signalement',
                                      style: GoogleFonts.readexPro(
                                        fontSize: 10,
                                        color: Color(0xFF6B7280),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              TranslatableText(
                                text: r.title,
                                style: GoogleFonts.outfit(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A1A),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4),
                              TranslatableText(
                                text: r.description,
                                style: GoogleFonts.readexPro(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _arrowButton(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            color: Colors.black.withOpacity(0.08),
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Icon(icon, size: 18, color: Color(0xFF4B5563)),
    );
  }
}
