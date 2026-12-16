import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/backend/city_profile.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'city_common.dart';

/// Carte « Ma mairie » de l'accueil : horaires du jour et accès rapides.
/// Données de l'annuaire de l'administration (service-public.fr), pour
/// toutes les communes. Masquée tant que la commune n'est pas connue.
class CityMairieCard extends StatefulWidget {
  const CityMairieCard({super.key});

  @override
  State<CityMairieCard> createState() => _CityMairieCardState();
}

class _CityMairieCardState extends State<CityMairieCard> {
  String _insee = '';
  Future<CityProfile?>? _future;

  @override
  Widget build(BuildContext context) {
    final insee = currentCityInsee();
    if (insee != _insee) {
      _insee = insee;
      _future = cityProfile(insee);
    }
    if (insee.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<CityProfile?>(
      future: _future,
      builder: (context, snap) {
        final mairie = snap.data?.mairie;
        if (mairie == null) return const SizedBox.shrink();
        return _MairieCard(mairie: mairie);
      },
    );
  }
}

/// Texte d'état : « Ouvert jusqu'à 17h00 », « Ouvre à 14h00 »…
String mairieStatusText(BuildContext context, MairieStatus s) {
  switch (s.state) {
    case MairieState.open:
      return tr(context, 'mairie_open_until').replaceAll('{time}', s.time);
    case MairieState.opensLater:
      return tr(context, 'mairie_opens_at').replaceAll('{time}', s.time);
    case MairieState.closed:
      return tr(context, 'mairie_closed_today');
    case MairieState.unknown:
      return '';
  }
}

class _MairieCard extends StatelessWidget {
  const _MairieCard({required this.mairie});
  final CityMairie mairie;

  @override
  Widget build(BuildContext context) {
    final status = mairie.statusAt(DateTime.now());
    final statusText = mairieStatusText(context, status);
    final open = status.state == MairieState.open;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showMairieSheet(context, mairie),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: kCityGreen.withOpacity(0.12),
                      child: const Icon(Icons.account_balance_outlined,
                          color: kCityGreen, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr(context, 'mairie_title'),
                              style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: kCityText)),
                          if (statusText.isNotEmpty)
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: open
                                        ? const Color(0xFF2E9E5B)
                                        : const Color(0xFFC0503A),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(statusText,
                                      style: GoogleFonts.readexPro(
                                          fontSize: 13, color: kCityMuted)),
                                ),
                              ],
                            )
                          else if (mairie.fullAddress.isNotEmpty)
                            Text(mairie.fullAddress,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.readexPro(
                                    fontSize: 13, color: kCityMuted)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: kCityMuted),
                  ],
                ),
                const SizedBox(height: 12),
                _MairieActions(mairie: mairie),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MairieActions extends StatelessWidget {
  const _MairieActions({required this.mairie});
  final CityMairie mairie;

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, String)>[
      if (mairie.phone.isNotEmpty)
        (Icons.call_outlined, 'mairie_call',
            'tel:${mairie.phone.replaceAll(' ', '')}'),
      if (mairie.lat != null && mairie.lng != null)
        (Icons.directions_outlined, 'mairie_route',
            'https://www.google.com/maps/dir/?api=1&destination=${mairie.lat},${mairie.lng}'),
      if (mairie.website.isNotEmpty)
        (Icons.language, 'mairie_site', mairie.website),
    ];
    if (actions.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        for (final (icon, key, url) in actions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: OutlinedButton.icon(
                onPressed: () => launchURL(url),
                icon: Icon(icon, size: 18),
                label: Text(tr(context, key),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kCityGreen,
                  side: BorderSide(color: kCityGreen.withOpacity(0.3)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: GoogleFonts.readexPro(
                      fontSize: 13, fontWeight: FontWeight.w500),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Fiche complète : adresse, contacts et horaires de la semaine.
Future<void> showMairieSheet(BuildContext context, CityMairie mairie) {
  final today = DateTime.now().weekday;
  final lang = FFLocalizations.of(context).languageCode;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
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
          Text(mairie.name,
              style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.bold, color: kCityText)),
          if (mairie.fullAddress.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(mairie.fullAddress,
                style: GoogleFonts.readexPro(fontSize: 14, color: kCityMuted)),
          ],
          const SizedBox(height: 16),
          _MairieActions(mairie: mairie),
          if (mairie.email.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.mail_outline, color: kCityGreen),
              title: Text(mairie.email,
                  style: GoogleFonts.readexPro(fontSize: 14, color: kCityText)),
              onTap: () => launchURL('mailto:${mairie.email}'),
            ),
          if (mairie.hasHours) ...[
            const SizedBox(height: 12),
            Text(tr(context, 'mairie_hours'),
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.bold, color: kCityText)),
            const SizedBox(height: 8),
            for (var i = 0; i < mairie.hours.length && i < 7; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 110,
                      child: Text(
                        toBeginningOfSentenceCase(dateTimeFormat(
                                'EEEE', DateTime(2024, 1, 1 + i),
                                locale: lang)) ??
                            '',
                        style: GoogleFonts.readexPro(
                            fontSize: 14,
                            color: kCityText,
                            fontWeight: i + 1 == today
                                ? FontWeight.bold
                                : FontWeight.normal),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mairie.hours[i].slots.isEmpty
                                ? tr(context, 'mairie_closed')
                                : mairie.hours[i].label,
                            style: GoogleFonts.readexPro(
                                fontSize: 14,
                                color: mairie.hours[i].slots.isEmpty
                                    ? kCityMuted
                                    : kCityText,
                                fontWeight: i + 1 == today
                                    ? FontWeight.bold
                                    : FontWeight.normal),
                          ),
                          if (mairie.hours[i].comment.isNotEmpty)
                            Text(mairie.hours[i].comment,
                                style: GoogleFonts.readexPro(
                                    fontSize: 12, color: kCityMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text(tr(context, 'mairie_source'),
              style: GoogleFonts.readexPro(fontSize: 11, color: kCityMuted)),
        ],
      ),
    ),
  );
}
