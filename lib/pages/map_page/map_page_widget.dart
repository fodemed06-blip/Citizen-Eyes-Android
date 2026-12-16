import 'dart:math' as math;

import '/backend/backend.dart';
import '/components/component_reportings/component_reportings_widget.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_web_view.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:webviewx_plus/webviewx_plus.dart';
import 'map_clustering.dart';
import 'map_page_model.dart';
export 'map_page_model.dart';

class MapPageWidget extends StatefulWidget {
  const MapPageWidget({super.key});

  static String routeName = 'MapPage';
  static String routePath = '/mapPage';

  @override
  State<MapPageWidget> createState() => _MapPageWidgetState();
}

class _MapPageWidgetState extends State<MapPageWidget> {
  late MapPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  LatLng? currentUserLocationValue;

  static const _primaryGreen = Color(0xFF2D6A4F);

  static const _filters = [
    'Toutes zones',
    'Bâtiments publics',
    'Réseaux & inondations',
    'Voirie & mobilité',
    'Éclairage public',
    'Déchets & propreté',
    'Espaces verts',
    'Transports',
    'Sécurité publique',
    'Chantiers',
  ];

  static const _filterValues = <String, String?>{
    'Toutes zones': null,
    'Bâtiments publics': 'Bâtiments et équipements publics',
    'Réseaux & inondations': 'Réseaux et inondations',
    'Voirie & mobilité': 'Voirie et mobilité',
    'Éclairage public': 'Éclairage public',
    'Déchets & propreté': 'Déchets et propreté',
    'Espaces verts': 'Espaces verts et nature',
    'Transports': 'Transports et stationnement',
    'Sécurité publique': 'Sécurité et tranquillité publique',
    'Chantiers': 'Problèmes liés aux chantiers',
  };

  static const _mapsApiKey = 'AIzaSyCOH4ctmX8SnE3MiqHdoonw0VQtLynwIx0';

  String _selectedFilter = 'Toutes zones';
  bool _isLocating = false;
  gm.CameraPosition? _lastCameraPosition;

  double _currentZoom = 14.0;
  final Map<int, gm.BitmapDescriptor> _clusterBitmapCache = {};
  final Set<int> _pendingClusterBitmaps = {};

  String _translateFilter(BuildContext context, String f) {
    final l = FFLocalizations.of(context);
    switch (f) {
      case 'Toutes zones':          return l.getText('map_filter_all');
      case 'Bâtiments publics':     return l.getText('map_filter_buildings');
      case 'Réseaux & inondations': return l.getText('map_filter_networks');
      case 'Voirie & mobilité':     return l.getText('map_filter_roads');
      case 'Éclairage public':      return l.getText('map_filter_lighting');
      case 'Déchets & propreté':    return l.getText('map_filter_waste');
      case 'Espaces verts':         return l.getText('map_filter_parks');
      case 'Transports':            return l.getText('map_filter_transport');
      case 'Sécurité publique':     return l.getText('map_filter_security');
      case 'Chantiers':             return l.getText('map_filter_works');
      default:                      return f;
    }
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => MapPageModel());

    getCurrentUserLocation(defaultLocation: LatLng(0.0, 0.0), cached: true)
        .then((loc) => safeSetState(() => currentUserLocationValue = loc));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      safeSetState(() {});
      // Pre-generate badge bitmaps for common cluster sizes so most
      // clusters render their real count on first paint.
      for (var count = 2; count <= 30; count++) {
        _warmClusterBitmap(count);
      }
    });
  }

  @override
  void dispose() {
    EasyDebounce.cancel('map_page_cluster_recompute');
    _model.dispose();
    super.dispose();
  }

  void _warmClusterBitmap(int count) {
    if (_clusterBitmapCache.containsKey(count) ||
        _pendingClusterBitmaps.contains(count)) {
      return;
    }
    _pendingClusterBitmaps.add(count);
    buildClusterBadgeBitmap(count, MediaQuery.of(context).devicePixelRatio)
        .then((bitmap) {
      _pendingClusterBitmaps.remove(count);
      if (mounted) safeSetState(() => _clusterBitmapCache[count] = bitmap);
    });
  }

  Set<gm.Marker> _buildMapMarkers(
    BuildContext context,
    List<ReportingsRecord> reportings,
  ) {
    final markers = <gm.Marker>{};
    for (final cluster in clusterReportings(reportings, _currentZoom)) {
      if (cluster.isSingle) {
        final marker = cluster.members.first;
        markers.add(
          gm.Marker(
            markerId: gm.MarkerId(marker.reference.path),
            position: marker.location!.toGoogleMaps(),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              googleMarkerColorMap[GoogleMarkerColor.green]!,
            ),
            onTap: () async {
              final controller = await _model.googleMapsController.future;
              await controller.animateCamera(
                gm.CameraUpdate.newLatLng(marker.location!.toGoogleMaps()),
              );
              await showModalBottomSheet(
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                barrierColor: Colors.transparent,
                enableDrag: false,
                context: context,
                builder: (context) {
                  return SafeArea(
                    top: false,
                    child: WebViewAware(
                      child: GestureDetector(
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          FocusManager.instance.primaryFocus?.unfocus();
                        },
                        child: ComponentReportingsWidget(
                          refreportings: marker,
                        ),
                      ),
                    ),
                  );
                },
              ).then((value) => safeSetState(() {}));
            },
          ),
        );
      } else {
        final count = cluster.members.length;
        final cacheKey = count.clamp(1, 99);
        final cachedIcon = _clusterBitmapCache[cacheKey];
        if (cachedIcon == null) _warmClusterBitmap(cacheKey);
        markers.add(
          gm.Marker(
            markerId: gm.MarkerId(cluster.id),
            position: cluster.centroid,
            icon: cachedIcon ??
                gm.BitmapDescriptor.defaultMarkerWithHue(
                  clusterTierForCount(count).fallbackHue,
                ),
            onTap: () async {
              final controller = await _model.googleMapsController.future;
              try {
                await controller.animateCamera(
                  gm.CameraUpdate.newLatLngBounds(cluster.bounds, 80),
                );
              } catch (_) {
                await controller.animateCamera(
                  gm.CameraUpdate.newLatLngZoom(
                    cluster.centroid,
                    math.min(_currentZoom + 2, 20),
                  ),
                );
              }
            },
          ),
        );
      }
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserLocationValue == null) {
      return Container(
        color: const Color(0xFFF0F5F2),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(_primaryGreen),
          ),
        ),
      );
    }

    final filterValue = _filterValues[_selectedFilter];

    return StreamBuilder<List<ReportingsRecord>>(
      stream: queryReportingsRecord(
        queryBuilder: filterValue == null
            ? null
            : (reportingsRecord) => reportingsRecord.where(
                  'dropdownReport',
                  isEqualTo: filterValue,
                ),
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            backgroundColor: Color(0xFFF0F5F2),
            body: Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(_primaryGreen),
              ),
            ),
          );
        }
        final reportings = snapshot.data!;

        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            key: scaffoldKey,
            resizeToAvoidBottomInset: false,
            backgroundColor: const Color(0xFFF0F5F2),
            // Remonté au-dessus de la barre de navigation flottante.
            floatingActionButton: Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom),
              child: FloatingActionButton(
              onPressed: () async {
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
                            height:
                                MediaQuery.sizeOf(context).height * 0.92,
                            child: const CreatReportingsWidget(),
                          ),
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
            // La carte s'étend sous la barre de navigation en verre.
            body: SafeArea(
              top: true,
              bottom: false,
              child: Stack(
                children: [
                  // Map fills all available space
                  Positioned.fill(
                    child: GestureDetector(
                      onVerticalDragStart: (_) {},
                      behavior: HitTestBehavior.opaque,
                      child: gm.GoogleMap(
                        onMapCreated: (controller) async {
                          _model.googleMapsController.complete(controller);
                          await controller.setMapStyle(
                            googleMapStyleStrings[GoogleMapStyle.standard],
                          );
                        },
                        onCameraMove: (position) {
                          _lastCameraPosition = position;
                          EasyDebounce.debounce(
                            'map_page_cluster_recompute',
                            const Duration(milliseconds: 150),
                            () => safeSetState(
                                () => _currentZoom = position.zoom),
                          );
                        },
                        onCameraIdle: () {
                          EasyDebounce.cancel('map_page_cluster_recompute');
                          final pos = _lastCameraPosition;
                          if (pos == null) return;
                          safeSetState(() {
                            _currentZoom = pos.zoom;
                            _model.googleMapsCenter = pos.target.toLatLng();
                          });
                        },
                        initialCameraPosition: gm.CameraPosition(
                          target: (_model.googleMapsCenter ??=
                                  currentUserLocationValue!)
                              .toGoogleMaps(),
                          zoom: 14.0,
                        ),
                        mapType: gm.MapType.normal,
                        zoomGesturesEnabled: true,
                        zoomControlsEnabled: false,
                        myLocationEnabled: true,
                        compassEnabled: false,
                        mapToolbarEnabled: false,
                        trafficEnabled: false,
                        markers: _buildMapMarkers(context, reportings),
                        gestureRecognizers: {
                          const Factory<OneSequenceGestureRecognizer>(
                            EagerGestureRecognizer.new,
                          ),
                        },
                        webGestureHandling: gm.WebGestureHandling.cooperative,
                      ),
                    ),
                  ),

                  // Filter chips floating at the top
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: SizedBox(
                      height: 44,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        itemBuilder: (context, i) {
                          final f = _filters[i];
                          final selected = f == _selectedFilter;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () =>
                                  safeSetState(() => _selectedFilter = f),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color:
                                      selected ? _primaryGreen : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      blurRadius: 8,
                                      color: Colors.black.withOpacity(0.12),
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _translateFilter(context, f),
                                  style: GoogleFonts.readexPro(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xFF374151),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // Map control buttons on the right
                  Positioned(
                    right: 12,
                    top: MediaQuery.sizeOf(context).height * 0.28,
                    child: Column(
                      children: [
                        _mapButton(Icons.add, () {
                          _model.googleMapsController.future.then(
                              (c) => c.animateCamera(gm.CameraUpdate.zoomIn()));
                        }),
                        const SizedBox(height: 4),
                        _mapButton(Icons.remove, () {
                          _model.googleMapsController.future.then(
                              (c) => c.animateCamera(gm.CameraUpdate.zoomOut()));
                        }),
                        const SizedBox(height: 12),
                        _locationButton(),
                        const SizedBox(height: 4),
                        _mapButton(Icons.layers_outlined, () {}),
                        const SizedBox(height: 4),
                        _mapButton(
                          Icons.streetview,
                          () => _showStreetView(reportings),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _goToMyLocation() async {
    if (_isLocating) return;
    safeSetState(() => _isLocating = true);
    try {
      final loc = await getCurrentUserLocation(
        defaultLocation: currentUserLocationValue ?? const LatLng(48.8566, 2.3522),
        cached: false,
      );
      safeSetState(() => currentUserLocationValue = loc);
      final c = await _model.googleMapsController.future;
      await c.animateCamera(
        gm.CameraUpdate.newLatLngZoom(
          gm.LatLng(loc.latitude, loc.longitude),
          16.0,
        ),
      );
    } finally {
      safeSetState(() => _isLocating = false);
    }
  }

  Future<void> _showStreetView(List<ReportingsRecord> reportings) async {
    final initialTarget = _lastCameraPosition?.target ??
        gm.LatLng(
          currentUserLocationValue!.latitude,
          currentUserLocationValue!.longitude,
        );

    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      context: context,
      builder: (context) {
        return _StreetViewSheet(
          sheetHeight: MediaQuery.sizeOf(context).height * 0.85,
          initialTarget: initialTarget,
          reportings: reportings,
          mapsApiKey: _mapsApiKey,
        );
      },
    );
  }

  Widget _locationButton() {
    return GestureDetector(
      onTap: _goToMyLocation,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _isLocating ? _primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(0.12),
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: _isLocating
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.my_location,
                size: 20, color: Color(0xFF374151)),
      ),
    );
  }

  Widget _mapButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              blurRadius: 6,
              color: Colors.black.withOpacity(0.12),
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 20, color: const Color(0xFF374151)),
      ),
    );
  }
}

class _StreetViewSheet extends StatefulWidget {
  const _StreetViewSheet({
    required this.sheetHeight,
    required this.initialTarget,
    required this.reportings,
    required this.mapsApiKey,
  });

  final double sheetHeight;
  final gm.LatLng initialTarget;
  final List<ReportingsRecord> reportings;
  final String mapsApiKey;

  static const _nearbyRadiusMeters = 300.0;
  static const _headerHeight = 40.0;
  static const _listHeight = 72.0;

  static String _formatDistance(double meters) => meters >= 1000
      ? '${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km'
      : '${meters.round()} m';

  @override
  State<_StreetViewSheet> createState() => _StreetViewSheetState();
}

class _StreetViewSheetState extends State<_StreetViewSheet> {
  late gm.LatLng _target = widget.initialTarget;

  String get _url => 'https://www.google.com/maps/embed/v1/streetview'
      '?key=${widget.mapsApiKey}&location=${_target.latitude},${_target.longitude}'
      '&heading=0&pitch=0&fov=90';

  // The Google Maps Embed API refuses to render unless it's inside an
  // <iframe>, which doesn't exist when a WebView navigates directly to the
  // URL. Wrap it in a minimal local page so the iframe requirement is met.
  String get _html => '<html><body style="margin:0;padding:0;">'
      '<iframe src="$_url" width="100%" height="100%" style="border:0;" allowfullscreen></iframe>'
      '</body></html>';

  List<MapEntry<ReportingsRecord, double>> get _nearby => widget.reportings
      .where((r) => r.location != null)
      .map((r) => MapEntry(
            r,
            Geolocator.distanceBetween(
              _target.latitude,
              _target.longitude,
              r.location!.latitude,
              r.location!.longitude,
            ),
          ))
      .where((e) => e.value <= _StreetViewSheet._nearbyRadiusMeters)
      .toList()
    ..sort((a, b) => a.value.compareTo(b.value));

  @override
  Widget build(BuildContext context) {
    final nearby = _nearby;
    final webViewHeight = widget.sheetHeight -
        _StreetViewSheet._headerHeight -
        (nearby.isEmpty ? 0 : _StreetViewSheet._listHeight);

    return WebViewAware(
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Container(
          height: widget.sheetHeight,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(
                height: _StreetViewSheet._headerHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Vue de la rue',
                        style: GoogleFonts.readexPro(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Icon(Icons.close,
                            size: 22, color: Color(0xFF374151)),
                      ),
                    ],
                  ),
                ),
              ),
              FlutterFlowWebView(
                key: ValueKey(_url),
                content: _html,
                html: true,
                width: MediaQuery.sizeOf(context).width,
                height: webViewHeight,
                verticalScroll: true,
                horizontalScroll: true,
              ),
              if (nearby.isNotEmpty)
                SizedBox(
                  height: _StreetViewSheet._listHeight,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: nearby.length,
                    itemBuilder: (context, i) {
                      final entry = nearby[i];
                      final r = entry.key;
                      final label = r.title.isNotEmpty
                          ? r.title
                          : r.dropdownReport;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8, top: 6),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _target = gm.LatLng(
                              r.location!.latitude,
                              r.location!.longitude,
                            );
                          }),
                          child: Container(
                            width: 150,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F5F2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                TranslatableText(
                                  text: label,
                                  showToggle: false,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.readexPro(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF374151),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _StreetViewSheet._formatDistance(
                                      entry.value),
                                  style: GoogleFonts.readexPro(
                                    fontSize: 11,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
