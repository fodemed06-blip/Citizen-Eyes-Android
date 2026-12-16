import '/backend/backend.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'component_reportings_model.dart';
export 'component_reportings_model.dart';

class ComponentReportingsWidget extends StatefulWidget {
  const ComponentReportingsWidget({
    super.key,
    required this.refreportings,
  });

  final ReportingsRecord? refreportings;

  @override
  State<ComponentReportingsWidget> createState() =>
      _ComponentReportingsWidgetState();
}

class _ComponentReportingsWidgetState extends State<ComponentReportingsWidget> {
  late ComponentReportingsModel _model;

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => ComponentReportingsModel());
    WidgetsBinding.instance.addPostFrameCallback((_) => safeSetState(() {}));
  }

  @override
  void dispose() {
    _model.maybeDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.refreportings;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: _lightBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Handle bar ──
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFB0BEC5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // ── Main card ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Photo
                  if (r?.photosPath.isNotEmpty == true)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                      child: Image.network(
                        r!.photosPath.first,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 160,
                          color: _lightGreen,
                          child: const Icon(Icons.image_outlined,
                              size: 48, color: _primaryGreen),
                        ),
                      ),
                    )
                  else
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                      child: Container(
                        height: 100,
                        color: _lightGreen,
                        child: const Icon(Icons.image_outlined,
                            size: 40, color: _primaryGreen),
                      ),
                    ),

                  // ── Content ──
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category badge + date row
                        Row(
                          children: [
                            if (r?.dropdownReport != null &&
                                r!.dropdownReport.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _lightGreen,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  r.dropdownReport,
                                  style: GoogleFonts.readexPro(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _primaryGreen,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            Text(
                              dateTimeFormat(
                                "relative",
                                r?.createdTime,
                                locale: FFLocalizations.of(context)
                                    .languageCode,
                              ),
                              style: GoogleFonts.readexPro(
                                fontSize: 11,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Title
                        TranslatableText(
                          text: r?.title ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Description
                        TranslatableText(
                          text: r?.description ?? '-',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.readexPro(
                            fontSize: 13,
                            height: 1.5,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── "Voir le détail" button ──
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + bottomPad),
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  context.pushNamed(
                    ReportingsDetailsWidget.routeName,
                    queryParameters: {
                      'refReportings': serializeParam(
                        r?.reference,
                        ParamType.DocumentReference,
                      ),
                    }.withoutNulls,
                  );
                },
                icon: const Icon(Icons.open_in_new_rounded,
                    size: 18, color: Colors.white),
                label: Text(
                  'Voir le détail',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
