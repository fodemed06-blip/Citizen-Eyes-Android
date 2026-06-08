import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'air_quality_page_model.dart';
export 'air_quality_page_model.dart';

class AirQualityPageWidget extends StatefulWidget {
  const AirQualityPageWidget({
    super.key,
    required this.measurementsValue,
    required this.city,
    required this.measurementsLastupdated,
    required this.measurementsUnit,
    required this.measurementsParameter,
  });

  final double? measurementsValue;
  final String? city;
  final String? measurementsLastupdated;
  final String? measurementsUnit;
  final String? measurementsParameter;

  @override
  State<AirQualityPageWidget> createState() => _AirQualityPageWidgetState();
}

class _AirQualityPageWidgetState extends State<AirQualityPageWidget> {
  late AirQualityPageModel _model;

  @override
  void setState(VoidCallback callback) {
    super.setState(callback);
    _model.onUpdate();
  }

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => AirQualityPageModel());

    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(10.0, 0.0, 10.0, 10.0),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional(0.0, 0.0),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 10.0, 0.0),
              child: Container(
                width: 60.0,
                height: 60.0,
                decoration: BoxDecoration(
                  color: valueOrDefault<Color>(
                    () {
                      if (widget.measurementsValue! < 20.0) {
                        return Color(0xFF40D83F);
                      } else if (widget.measurementsValue! <= 35.0) {
                        return Color(0xFFD4AC0D);
                      } else if (widget.measurementsValue! < 45.0) {
                        return Colors.orange;
                      } else if (widget.measurementsValue! >= 50.0) {
                        return Color(0xFFFF0000);
                      } else {
                        return Colors.white;
                      }
                    }(),
                    Colors.white,
                  ),
                  borderRadius: BorderRadius.circular(30.0),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      valueOrDefault<String>(
                        widget.measurementsValue?.toString(),
                        '-',
                      ),
                      style: FlutterFlowTheme.of(context).titleMedium.override(
                            font: GoogleFonts.readexPro(
                              fontWeight: FontWeight.bold,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleMedium
                                  .fontStyle,
                            ),
                            color:
                                FlutterFlowTheme.of(context).primaryBackground,
                            fontSize: 18.0,
                            letterSpacing: 0.0,
                            fontWeight: FontWeight.bold,
                            fontStyle: FlutterFlowTheme.of(context)
                                .titleMedium
                                .fontStyle,
                          ),
                    ),
                    Text(
                      'AQI',
                      style: FlutterFlowTheme.of(context).labelSmall.override(
                            font: GoogleFonts.readexPro(
                              fontWeight: FlutterFlowTheme.of(context)
                                  .labelSmall
                                  .fontWeight,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .labelSmall
                                  .fontStyle,
                            ),
                            color: FlutterFlowTheme.of(context)
                                .secondaryBackground,
                            fontSize: 12.0,
                            letterSpacing: 0.0,
                            fontWeight: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .labelSmall
                                .fontStyle,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AutoSizeText(
                      valueOrDefault<String>(
                        () {
                          if (widget.city == 'PARIS 18E ARRONDISSEMENT') {
                            return 'PARIS';
                          } else if (widget.city ==
                              'MARSEILLE 4E ARRONDISSEMENT') {
                            return 'MARSEILLE';
                          } else if (widget.city == 'LYON 3E ARRONDISSEMENT') {
                            return 'LYON';
                          } else {
                            return widget.city;
                          }
                        }(),
                        '-',
                      ).maybeHandleOverflow(
                        maxChars: 10,
                        replacement: '…',
                      ),
                      style: FlutterFlowTheme.of(context).titleLarge.override(
                            font: GoogleFonts.outfit(
                              fontWeight: FontWeight.w600,
                              fontStyle: FlutterFlowTheme.of(context)
                                  .titleLarge
                                  .fontStyle,
                            ),
                            fontSize: 25.0,
                            letterSpacing: 0.0,
                            fontWeight: FontWeight.w600,
                            fontStyle: FlutterFlowTheme.of(context)
                                .titleLarge
                                .fontStyle,
                          ),
                    ),
                    Align(
                      alignment: AlignmentDirectional(-1.0, -1.0),
                      child: Padding(
                        padding:
                            EdgeInsetsDirectional.fromSTEB(8.0, 4.0, 8.0, 4.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: valueOrDefault<Color>(
                              () {
                                if (widget.measurementsValue! < 20.0) {
                                  return Color(0xFF40D83F);
                                } else if (widget.measurementsValue! <= 35.0) {
                                  return Color(0xFFD4AC0D);
                                } else if (widget.measurementsValue! < 45.0) {
                                  return Colors.orange;
                                } else if (widget.measurementsValue! >= 50.0) {
                                  return Color(0xFFFF0000);
                                } else {
                                  return Colors.white;
                                }
                              }(),
                              Colors.white,
                            ),
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          child: Align(
                            alignment: AlignmentDirectional(0.0, 0.0),
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                () {
                                  if (widget.measurementsValue! <= 10.0) {
                                    return 'Très bonne';
                                  } else if (widget.measurementsValue! <=
                                      20.0) {
                                    return 'Bonne';
                                  } else if (widget.measurementsValue! <=
                                      35.0) {
                                    return 'Moyen';
                                  } else if (widget.measurementsValue! <=
                                      45.0) {
                                    return 'Médiocre';
                                  } else if (widget.measurementsValue! >=
                                      50.0) {
                                    return 'Mauvaise';
                                  } else {
                                    return 'Bon';
                                  }
                                }(),
                                style: FlutterFlowTheme.of(context)
                                    .labelSmall
                                    .override(
                                      font: GoogleFonts.readexPro(
                                        fontWeight: FontWeight.w600,
                                        fontStyle: FlutterFlowTheme.of(context)
                                            .labelSmall
                                            .fontStyle,
                                      ),
                                      color: FlutterFlowTheme.of(context)
                                          .primaryBackground,
                                      fontSize: 12.0,
                                      letterSpacing: 0.0,
                                      fontWeight: FontWeight.w600,
                                      fontStyle: FlutterFlowTheme.of(context)
                                          .labelSmall
                                          .fontStyle,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional(-1.0, -1.0),
                  child: AutoSizeText(
                    '${widget.measurementsParameter}: ${widget.measurementsValue?.toString()} ${widget.measurementsUnit}',
                    style: FlutterFlowTheme.of(context).bodyMedium.override(
                          font: GoogleFonts.readexPro(
                            fontWeight: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .fontWeight,
                            fontStyle: FlutterFlowTheme.of(context)
                                .bodyMedium
                                .fontStyle,
                          ),
                          color: FlutterFlowTheme.of(context).secondaryText,
                          fontSize: 14.0,
                          letterSpacing: 0.0,
                          fontWeight: FlutterFlowTheme.of(context)
                              .bodyMedium
                              .fontWeight,
                          fontStyle:
                              FlutterFlowTheme.of(context).bodyMedium.fontStyle,
                        ),
                  ),
                ),
                AutoSizeText(
                  'Dernière mise à jour : ${widget.measurementsLastupdated}'
                      .maybeHandleOverflow(
                    maxChars: 33,
                  ),
                  style: FlutterFlowTheme.of(context).bodySmall.override(
                        font: GoogleFonts.readexPro(
                          fontWeight:
                              FlutterFlowTheme.of(context).bodySmall.fontWeight,
                          fontStyle:
                              FlutterFlowTheme.of(context).bodySmall.fontStyle,
                        ),
                        color: FlutterFlowTheme.of(context).secondaryText,
                        fontSize: 12.0,
                        letterSpacing: 0.0,
                        fontWeight:
                            FlutterFlowTheme.of(context).bodySmall.fontWeight,
                        fontStyle:
                            FlutterFlowTheme.of(context).bodySmall.fontStyle,
                      ),
                ),
              ].divide(SizedBox(height: 2.0)),
            ),
          ),
        ],
      ),
    );
  }
}
