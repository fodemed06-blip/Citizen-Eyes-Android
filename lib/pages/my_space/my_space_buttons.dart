import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/backend/backend.dart';
import '/pages/home_page/widgets/city_common.dart';
import 'my_agenda.dart';

/// Boutons d'une fiche événement : « Garder dans Mon espace » et
/// « Ajouter à mon agenda ».
class MySpaceEventButtons extends StatelessWidget {
  const MySpaceEventButtons({super.key, required this.event});
  final CityEventsRecord event;

  @override
  Widget build(BuildContext context) {
    final e = event;
    return StreamBuilder<bool>(
      stream: isEventSavedStream(e.reference.id),
      builder: (context, snap) {
        final saved = snap.data ?? false;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _button(
              context,
              saved ? Icons.bookmark : Icons.bookmark_add_outlined,
              tr(context, saved ? 'myspace_saved' : 'myspace_save_event'),
              filled: saved,
              onTap: () async {
                try {
                  await setEventSaved(e, !saved);
                  if (context.mounted && !saved) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(tr(context, 'myspace_saved_snack'))));
                  }
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(tr(context, 'myspace_save_error'))));
                  }
                }
              },
            ),
            _button(
              context,
              Icons.calendar_month_outlined,
              tr(context, 'myspace_add_calendar'),
              onTap: () => addToDeviceCalendar(
                title: e.title,
                start: e.startAt ?? DateTime.now(),
                end: e.endAt,
                allDay: !hasTime(e.startAt),
                location: e.locationName,
                notes: e.summary,
              ).catchError((_) {}),
            ),
          ],
        );
      },
    );
  }

  Widget _button(BuildContext context, IconData icon, String label,
          {bool filled = false, required VoidCallback onTap}) =>
      OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: filled ? Colors.white : kCityGreen,
          backgroundColor: filled ? kCityGreen : Colors.white,
          side: BorderSide(color: kCityGreen.withOpacity(0.35)),
          textStyle:
              GoogleFonts.readexPro(fontSize: 13, fontWeight: FontWeight.w500),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
}

/// Ajoute un rendez-vous sport à l'agenda du téléphone.
Future<void> addMeetupToCalendar(SportMeetupsRecord m) => addToDeviceCalendar(
      title: m.title.isNotEmpty ? m.title : m.sport,
      start: m.startsAt ?? DateTime.now(),
      location: m.placeName,
      notes: [m.sport, if (m.notes.isNotEmpty) m.notes].join(' · '),
    ).catchError((_) {});
