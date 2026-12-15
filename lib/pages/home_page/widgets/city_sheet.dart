import '/flutter_flow/flutter_flow_util.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'city_common.dart';

/// Widgets partagés par les écrans thématiques (Se déplacer, Sport…) :
/// fiche en bas d'écran, rangée d'accès rapides et puces de filtre.

/// Bouton d'une fiche : icône, libellé, et lien à ouvrir ou action.
class CitySheetAction {
  const CitySheetAction(this.icon, this.label, {this.url = '', this.onTap});
  final IconData icon;
  final String label;
  final String url;
  final VoidCallback? onTap;
}

/// Fiche d'information en bas d'écran (lieu, club, fiche pratique…).
void showCityInfoSheet(
  BuildContext context, {
  required Widget leading,
  required String title,
  String subtitle = '',
  List<String> lines = const [],
  String body = '',
  List<CitySheetAction> actions = const [],
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: GoogleFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kCityText)),
                      if (subtitle.isNotEmpty)
                        Text(subtitle,
                            style: GoogleFonts.readexPro(
                                fontSize: 12, color: kCityMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_outline,
                          size: 16, color: kCityGreen),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l,
                          style: GoogleFonts.readexPro(
                              fontSize: 14, color: kCityText)),
                    ),
                  ],
                ),
              ),
            if (body.isNotEmpty)
              Text(body,
                  style: GoogleFonts.readexPro(
                      fontSize: 14, height: 1.5, color: kCityText)),
            const SizedBox(height: 16),
            for (final a in actions)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kCityGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(a.icon),
                    label: Text(a.label, style: GoogleFonts.readexPro()),
                    onPressed: () {
                      if (a.onTap != null) {
                        Navigator.of(ctx).pop();
                        a.onTap!();
                      } else {
                        launchURL(a.url);
                      }
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Rangée de 4 pastilles d'accès rapide (icône + libellé).
class CityQuickRow extends StatelessWidget {
  const CityQuickRow({super.key, required this.items});
  final List<(IconData, String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          for (final (icon, label, onTap) in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: kCityGreen.withOpacity(0.12),
                            child: Icon(icon, color: kCityGreen, size: 22),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.readexPro(
                                fontSize: 12, color: kCityText),
                          ),
                        ],
                      ),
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

/// Une puce de filtre : icône, libellé, couleur quand elle est active.
class CityChip {
  const CityChip(this.id, this.label, this.icon, this.color);
  final String id;
  final String label;
  final IconData? icon;
  final Color color;
}

/// Ligne horizontale de puces de filtre.
class CityChipsRow extends StatelessWidget {
  const CityChipsRow({
    super.key,
    required this.chips,
    required this.isSelected,
    required this.onSelected,
  });
  final List<CityChip> chips;
  final bool Function(String id) isSelected;
  final void Function(String id, bool on) onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final c in chips)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: c.icon == null
                    ? null
                    : Icon(c.icon,
                        size: 16,
                        color: isSelected(c.id) ? Colors.white : c.color),
                label: Text(c.label),
                labelStyle: GoogleFonts.readexPro(
                    fontSize: 12,
                    color: isSelected(c.id) ? Colors.white : kCityText),
                selected: isSelected(c.id),
                showCheckmark: false,
                selectedColor: c.color,
                backgroundColor: Colors.white,
                side: BorderSide.none,
                onSelected: (on) => onSelected(c.id, on),
              ),
            ),
        ],
      ),
    );
  }
}

/// Défile jusqu'à la section repérée par [key].
void cityScrollTo(GlobalKey key) {
  final ctx = key.currentContext;
  if (ctx != null) {
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
  }
}

/// Filtre les actus de la ville sur des mots-clés (sans accents).
bool cityNewsMatches(String title, String summary, List<String> keywords) {
  final text = stripAccents('$title $summary');
  return keywords.any(text.contains);
}
