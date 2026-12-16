import '/auth/firebase_auth/auth_util.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Éléments partagés par l'accueil façon Neocity View et ses écrans
/// (actualités, agenda, thématiques, détail).

const kCityGreen = Color(0xFF2D6A4F);
const kCityBg = Color(0xFFF0F5F2);
const kCityText = Color(0xFF1A1A1A);
const kCityMuted = Color(0xFF6B7280);

/// Ville de l'utilisateur, utilisée pour filtrer le contenu municipal.
String currentCityName() =>
    valueOrDefault(currentUserDocument?.cityname, '').split(',').first.trim();

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
  'î': 'i', 'ï': 'i', 'í': 'i', 'ì': 'i',
  'ô': 'o', 'ö': 'o', 'ó': 'o', 'ò': 'o', 'õ': 'o',
  'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
  'ç': 'c', 'ñ': 'n', 'ÿ': 'y', 'ý': 'y', 'œ': 'oe', 'æ': 'ae',
  'å': 'a', 'ā': 'a', 'ø': 'o', 'ō': 'o', 'ū': 'u', 'ē': 'e', 'ę': 'e',
  'ł': 'l', 'ś': 's', 'š': 's', 'ž': 'z', 'ř': 'r', 'č': 'c', 'ń': 'n',
};

/// Code INSEE de la commune de l'utilisateur ('' si pas encore choisie
/// dans la liste officielle).
String currentCityInsee() => valueOrDefault(currentUserDocument?.cityInsee, '');

/// Commune de Maurepas : seule ville dont le contenu détaillé (sport,
/// culture, mobilité…) a été relevé à la main pour l'instant.
const kMaurepasInsee = '78383';

/// Texte en minuscules, sans accents.
String stripAccents(String s) =>
    s.toLowerCase().split('').map((c) => _accents[c] ?? c).join();

/// Clé de ville normalisée (minuscules, sans accents, avant la 1re virgule).
/// Doit rester identique à `cityKey` dans firebase/functions/city_feeds.js.
String cityKey(String name) => stripAccents(name.split(',').first.trim());

/// Clé de la ville de l'utilisateur, utilisée dans les requêtes Firestore.
String currentCityKey() => cityKey(currentCityName());

/// Vrai si la date porte une heure (le flux de la ville ne donne souvent
/// que le jour, à minuit).
bool hasTime(DateTime? d) => d != null && (d.hour != 0 || d.minute != 0);

/// Une thématique de la grille « Thématiques ».
class CityTheme {
  const CityTheme(this.id, this.labelKey, this.icon, this.color);
  final String id;
  final String labelKey;
  final IconData icon;
  final Color color;
}

const kCityThemes = <CityTheme>[
  CityTheme('demarches', 'theme_demarches', Icons.description_outlined, Color(0xFF2D6A4F)),
  // Découvrir et Culture sont réunis dans un seul écran (CityCulturePage).
  CityTheme('culture', 'theme_culture_discover', Icons.theater_comedy_outlined, Color(0xFFB87365)),
  CityTheme('deplacer', 'theme_deplacer', Icons.directions_bus_outlined, Color(0xFF6E9C86)),
  CityTheme('jeunesse', 'theme_jeunesse', Icons.child_care_outlined, Color(0xFFA88C78)),
  CityTheme('sport', 'theme_sport', Icons.sports_soccer_outlined, Color(0xFF032C52)),
];

CityTheme cityThemeById(String id) =>
    kCityThemes.firstWhere((t) => t.id == id, orElse: () => kCityThemes.first);

String tr(BuildContext context, String key) =>
    FFLocalizations.of(context).getText(key);

String fmtDate(BuildContext context, DateTime? d, String pattern) =>
    dateTimeFormat(pattern, d,
        locale: FFLocalizations.of(context).languageCode);

/// Titre de section avec lien « Voir tout » optionnel.
class CitySectionHeader extends StatelessWidget {
  const CitySectionHeader({super.key, required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: GoogleFonts.outfit(
                  fontSize: 18, fontWeight: FontWeight.bold, color: kCityText),
            ),
          ),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: Text(
                tr(context, 'home_see_all'),
                style: GoogleFonts.readexPro(
                    fontSize: 14,
                    color: kCityGreen,
                    fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }
}

/// Message affiché quand il n'y a pas (encore) de contenu.
class CityEmptyState extends StatelessWidget {
  const CityEmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: kCityGreen.withOpacity(0.5), size: 32),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.readexPro(fontSize: 13, color: kCityMuted),
          ),
        ],
      ),
    );
  }
}

/// Message vide adapté : pas de ville renseignée, ou rien de publié.
String cityEmptyMessage(BuildContext context, String emptyKey) {
  final city = currentCityName();
  if (city.isEmpty) return tr(context, 'home_no_city');
  return tr(context, emptyKey).replaceAll('{city}', city);
}

class CityLoader extends StatelessWidget {
  const CityLoader({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(kCityGreen),
          ),
        ),
      );
}

/// Image réseau avec un fond de couleur si l'URL est vide ou invalide.
class CityImage extends StatelessWidget {
  const CityImage(
      {super.key,
      required this.url,
      this.height,
      this.width,
      this.icon = Icons.location_city});
  final String url;
  final double? height;
  final double? width;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: height,
      width: width,
      color: kCityGreen.withOpacity(0.12),
      child: Icon(icon, color: kCityGreen.withOpacity(0.5), size: 36),
    );
    if (url.isEmpty) return placeholder;
    // Sur le web, les images des sites des villes n'ont pas d'en-tête CORS :
    // on laisse Flutter les afficher via un élément <img> HTML.
    if (kIsWeb) {
      return Image.network(
        url,
        height: height,
        width: width,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : placeholder,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}

/// Pastille de date (jour + mois) pour l'agenda.
class CityDateBadge extends StatelessWidget {
  const CityDateBadge({super.key, required this.date});
  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: kCityGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            fmtDate(context, date, 'd'),
            style: GoogleFonts.outfit(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(
            fmtDate(context, date, 'MMM').toUpperCase(),
            style: GoogleFonts.readexPro(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.85)),
          ),
        ],
      ),
    );
  }
}

/// Ligne de liste générique (actu, événement ou fiche).
class CityListTile extends StatelessWidget {
  const CityListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
    this.imageUrl = '',
  });
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? leading;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                leading ??
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CityImage(url: imageUrl, width: 64, height: 64),
                    ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.outfit(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: kCityText),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.readexPro(
                              fontSize: 12, color: kCityMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: kCityMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// AppBar commune aux écrans de contenu municipal.
PreferredSizeWidget cityAppBar(BuildContext context, String title) => AppBar(
      backgroundColor: kCityBg,
      elevation: 0,
      foregroundColor: kCityText,
      title: Text(
        title,
        style: GoogleFonts.outfit(
            fontSize: 20, fontWeight: FontWeight.bold, color: kCityText),
      ),
    );
