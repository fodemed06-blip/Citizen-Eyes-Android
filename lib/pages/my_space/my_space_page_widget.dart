import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import '/pages/home_page/widgets/city_home_sections.dart';
import 'my_agenda.dart';
import 'my_documents_store.dart';
import 'reminder_service.dart';

/// Onglet « Mon espace » : mes rendez-vous (avec rappels et ajout à l'agenda
/// du téléphone), mes documents (gardés sur l'appareil) et le suivi de mes
/// signalements.
class MySpacePageWidget extends StatefulWidget {
  const MySpacePageWidget({super.key});

  static String routeName = 'MySpacePage';
  static String routePath = '/mySpace';

  @override
  State<MySpacePageWidget> createState() => _MySpacePageState();
}

const _kindStyle = <String, (Color, IconData, String)>{
  'sport': (Color(0xFF2D6A4F), Icons.sports_soccer_outlined, 'myspace_kind_sport'),
  'event': (Color(0xFFB87365), Icons.event_outlined, 'myspace_kind_event'),
  'perso': (Color(0xFF1F3E5B), Icons.person_pin_circle_outlined, 'myspace_kind_perso'),
};

const _statusStyle = <String, (Color, IconData, String)>{
  'pending': (Color(0xFFE0A100), Icons.hourglass_top, 'myspace_report_pending'),
  'approved': (Color(0xFF2D6A4F), Icons.check_circle_outline, 'myspace_report_approved'),
  'rejected': (Color(0xFFC0392B), Icons.cancel_outlined, 'myspace_report_rejected'),
};

const _docStatusColor = <DocStatus, Color>{
  DocStatus.valid: Color(0xFF2D6A4F),
  DocStatus.soon: Color(0xFFE08A00),
  DocStatus.expired: Color(0xFFC0392B),
  DocStatus.none: kCityMuted,
};

class _MySpacePageState extends State<MySpacePageWidget> {
  final _agendaKey = GlobalKey();
  final _docsKey = GlobalKey();
  final _reportsKey = GlobalKey();

  final _store = MyDocumentsStore.instance;
  final _subs = <StreamSubscription>[];

  List<AgendaItem> _saved = [];
  List<AgendaItem> _meetups = [];
  List<ReportingsRecord> _reports = [];
  Set<String> _off = {};
  bool _agendaLoaded = false;
  bool _reportsLoaded = false;
  bool _askedPermission = false;

  String _reportFilter = 'all';

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChange);
    _store.load();
    loadRemindersOff().then((v) {
      _off = v;
      _onChange();
    });
    _subs.add(myAgendaItemsStream().listen((v) {
      _saved = v;
      _agendaLoaded = true;
      _onChange();
    }, onError: (_) {
      _agendaLoaded = true;
      _onChange();
    }));
    _subs.add(myMeetupsStream().listen((v) {
      _meetups = v;
      _onChange();
    }, onError: (_) {}));
    _subs.add(queryReportingsRecord(
      queryBuilder: (q) => q
          .where('author_ref', isEqualTo: currentUserReference)
          .orderBy('created_time', descending: true),
      limit: 50,
    ).listen((v) {
      _reports = v;
      _reportsLoaded = true;
      _onChange();
    }, onError: (_) {
      _reportsLoaded = true;
      _onChange();
    }));
  }

  @override
  void dispose() {
    _store.removeListener(_onChange);
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncReminders());
  }

  /// Rendez-vous à venir, triés par date.
  List<AgendaItem> get _appointments {
    final all = [..._meetups, ..._saved]
        .where((i) => !i.isPast)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return all;
  }

  // ── Rappels ───────────────────────────────────────────────────────────────
  Future<void> _syncReminders() async {
    if (!mounted || !ReminderService.supported) return;
    // Rappels coupés dans le Profil : on annule tout.
    if (!await loadRemindersEnabled()) {
      await ReminderService.sync(const []);
      return;
    }
    if (!mounted) return;
    final specs = <ReminderSpec>[];
    for (final i in _appointments) {
      if (_off.contains(i.id)) continue;
      final eve = DateTime(i.start.year, i.start.month, i.start.day - 1, 18);
      final when = i.hasTime
          ? fmtDate(context, i.start, 'HH:mm')
          : tr(context, 'myspace_all_day');
      final body = [when, if (i.location.isNotEmpty) i.location].join(' · ');
      specs.add(ReminderSpec(
          eve, '${tr(context, 'myspace_rem_tomorrow')} ${i.title}', body));
      specs.add(i.hasTime
          ? ReminderSpec(i.start.subtract(const Duration(hours: 1)),
              '${tr(context, 'myspace_rem_in_1h')} ${i.title}', body)
          : ReminderSpec(
              DateTime(i.start.year, i.start.month, i.start.day, 9),
              '${tr(context, 'myspace_rem_today')} ${i.title}',
              body));
    }
    for (final d in _store.documents) {
      final e = d.expiry;
      if (e == null || _off.contains('doc_${d.id}')) continue;
      final name = _docName(d);
      final body = tr(context, 'myspace_rem_doc_body');
      for (final (date, key) in [
        (DateTime(e.year, e.month - 3, e.day, 10), 'myspace_rem_doc_3m'),
        (DateTime(e.year, e.month - 1, e.day, 10), 'myspace_rem_doc_1m'),
        (DateTime(e.year, e.month, e.day, 10), 'myspace_rem_doc_today'),
      ]) {
        specs.add(ReminderSpec(
            date, tr(context, key).replaceAll('{doc}', name), body));
      }
    }
    if (specs.isNotEmpty && !_askedPermission) {
      _askedPermission = true;
      await ReminderService.requestPermission();
    }
    await ReminderService.sync(specs);
  }

  Future<void> _setReminder(String id, bool on) async {
    setState(() => on ? _off.remove(id) : _off.add(id));
    await saveRemindersOff(_off);
    _onChange();
  }

  // ── Écran ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final appointments = _appointments;
    final docs = _store.documents;
    final pendingReports =
        _reports.where((r) => r.validationStatus == 'pending').length;
    final docsToRenew = docs
        .where((d) => d.status == DocStatus.soon || d.status == DocStatus.expired)
        .length;
    return Scaffold(
      backgroundColor: kCityBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(tr(context, 'nav_myspace'),
                    style: GoogleFonts.outfit(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: kCityText)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(tr(context, 'myspace_subtitle'),
                    style: GoogleFonts.readexPro(
                        fontSize: 13, color: kCityMuted)),
              ),
              _counters(appointments.length, docsToRenew, pendingReports),
              _section(_agendaKey, 'myspace_agenda', _agendaSection(appointments),
                  action: (Icons.add, _editAppointment)),
              _section(_docsKey, 'myspace_docs', _docsSection(docs),
                  action: (Icons.add, () => _editDocument())),
              _section(_reportsKey, 'myspace_reports', _reportsSection()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _section(GlobalKey key, String titleKey, Widget child,
          {(IconData, VoidCallback)? action}) =>
      Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(tr(context, titleKey),
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: kCityText)),
                ),
                if (action != null)
                  IconButton.filledTonal(
                    onPressed: action.$2,
                    icon: Icon(action.$1, color: kCityGreen),
                    style: IconButton.styleFrom(
                        backgroundColor: kCityGreen.withOpacity(0.12)),
                  ),
              ],
            ),
          ),
          child,
        ],
      );

  Widget _counters(int appointments, int docs, int reports) {
    Widget tile(GlobalKey key, IconData icon, int n, String labelKey,
            Color color) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => cityScrollTo(key),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  child: Column(
                    children: [
                      Icon(icon, color: color),
                      const SizedBox(height: 6),
                      Text('$n',
                          style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: kCityText)),
                      Text(tr(context, labelKey),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: GoogleFonts.readexPro(
                              fontSize: 11, color: kCityMuted)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tile(_agendaKey, Icons.event_available, appointments,
              'myspace_count_agenda', kCityGreen),
          tile(_docsKey, Icons.badge_outlined, docs, 'myspace_count_docs',
              _docStatusColor[DocStatus.soon]!),
          tile(_reportsKey, Icons.campaign_outlined, reports,
              'myspace_count_reports', _statusStyle['pending']!.$1),
        ],
      ),
    );
  }

  // ── Mes rendez-vous ───────────────────────────────────────────────────────
  Widget _agendaSection(List<AgendaItem> items) {
    if (!_agendaLoaded) return const CityLoader();
    if (items.isEmpty) {
      return CityEmptyState(
          icon: Icons.event_available_outlined,
          message: tr(context, 'myspace_agenda_empty'));
    }
    return Column(
      children: [
        for (final i in items)
          CityListTile(
            title: i.title,
            subtitle: [
              _whenLabel(i),
              if (i.location.isNotEmpty) i.location,
            ].join(' · '),
            leading: _DateBadge(
                date: i.start, color: _kindStyle[i.kind]!.$1),
            onTap: () => _showAppointment(i),
          ),
      ],
    );
  }

  String _whenLabel(AgendaItem i) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = DateUtils.dateOnly(i.start);
    final diff = day.difference(today).inDays;
    final dayLabel = switch (diff) {
      0 => tr(context, 'myspace_today'),
      1 => tr(context, 'myspace_tomorrow'),
      _ => fmtDate(context, i.start, 'EEE d MMM'),
    };
    return i.hasTime
        ? '$dayLabel · ${fmtDate(context, i.start, 'HH:mm')}'
        : dayLabel;
  }

  void _showAppointment(AgendaItem i) {
    final (color, icon, kindKey) = _kindStyle[i.kind]!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => _Sheet(
          leading: CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color)),
          title: i.title,
          subtitle: tr(context, kindKey),
          children: [
            _infoLine(Icons.schedule, _whenLabel(i)),
            if (i.location.isNotEmpty) _infoLine(Icons.place_outlined, i.location),
            if (i.notes.isNotEmpty) _infoLine(Icons.notes, i.notes),
            const SizedBox(height: 8),
            _reminderSwitch(i.id, setSheet),
            const SizedBox(height: 8),
            _sheetButton(Icons.calendar_month_outlined,
                tr(context, 'myspace_add_calendar'), primary: true, () {
              Navigator.pop(ctx);
              _addToCalendar(i);
            }),
            if (i.kind == 'event' && i.eventId.isNotEmpty)
              _sheetButton(Icons.open_in_new, tr(context, 'myspace_see_event'),
                  () {
                Navigator.pop(ctx);
                openCityContent(context, 'event', i.eventId);
              }),
            if (i.kind == 'sport')
              _sheetButton(Icons.sports_soccer_outlined,
                  tr(context, 'myspace_see_sport'), () {
                Navigator.pop(ctx);
                context.pushNamed(CitySportPageWidget.routeName);
              }),
            if (i.kind == 'perso')
              _sheetButton(Icons.edit_outlined, tr(context, 'myspace_edit'), () {
                Navigator.pop(ctx);
                _editAppointment(i);
              }),
            if (i.ref != null)
              _sheetButton(
                  Icons.delete_outline,
                  tr(context,
                      i.kind == 'event' ? 'myspace_unsave' : 'myspace_delete'),
                  danger: true, () async {
                Navigator.pop(ctx);
                await i.ref!.delete();
              }),
          ],
        ),
      ),
    );
  }

  Widget _reminderSwitch(String id, StateSetter setSheet) {
    final on = !_off.contains(id);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeColor: kCityGreen,
      value: on,
      title: Text(tr(context, 'myspace_reminders'),
          style: GoogleFonts.readexPro(fontSize: 14, color: kCityText)),
      subtitle: Text(
          tr(context,
              ReminderService.supported
                  ? (id.startsWith('doc_')
                      ? 'myspace_reminders_doc_hint'
                      : 'myspace_reminders_hint')
                  : 'myspace_reminders_web'),
          style: GoogleFonts.readexPro(fontSize: 12, color: kCityMuted)),
      onChanged: (v) async {
        await _setReminder(id, v);
        setSheet(() {});
      },
    );
  }

  Future<void> _addToCalendar(AgendaItem i) async {
    try {
      await addItemToDeviceCalendar(i);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'myspace_calendar_error'))));
      }
    }
  }

  Future<void> _editAppointment([AgendaItem? existing]) async {
    final title = TextEditingController(text: existing?.title ?? '');
    final place = TextEditingController(text: existing?.location ?? '');
    final notes = TextEditingController(text: existing?.notes ?? '');
    final now = DateTime.now();
    var date = existing?.start ??
        DateTime(now.year, now.month, now.day + 1, 9);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: MediaQuery.viewInsetsOf(ctx),
          child: _Sheet(
            leading: CircleAvatar(
                radius: 22,
                backgroundColor: kCityGreen.withOpacity(0.12),
                child: const Icon(Icons.event_note, color: kCityGreen)),
            title: tr(context,
                existing == null ? 'myspace_new_appt' : 'myspace_edit_appt'),
            subtitle: tr(context, 'myspace_appt_hint'),
            children: [
              _field(title, tr(context, 'myspace_field_title'), maxLength: 120),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(fmtDate(context, date, 'EEE d MMM y')),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 5),
                        );
                        if (d != null) {
                          setSheet(() => date = DateTime(
                              d.year, d.month, d.day, date.hour, date.minute));
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule, size: 18),
                      label: Text(fmtDate(context, date, 'HH:mm')),
                      onPressed: () async {
                        final t = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay.fromDateTime(date));
                        if (t != null) {
                          setSheet(() => date = DateTime(date.year,
                              date.month, date.day, t.hour, t.minute));
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(place, tr(context, 'myspace_field_place'), maxLength: 200),
              _field(notes, tr(context, 'myspace_field_notes'),
                  maxLength: 500, lines: 3),
              _sheetButton(Icons.check, tr(context, 'myspace_save'),
                  primary: true, () {
                if (title.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              }),
            ],
          ),
        ),
      ),
    );
    if (saved != true) return;
    try {
      await savePersonalAppointment(
        ref: existing?.ref,
        title: title.text.trim(),
        start: date,
        location: place.text.trim(),
        notes: notes.text.trim(),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'myspace_save_error'))));
      }
    }
  }

  // ── Mes documents ─────────────────────────────────────────────────────────
  String _docName(MyDocument d) =>
      d.label.isNotEmpty ? d.label : tr(context, docTypeById(d.type).labelKey);

  String _docStatusLabel(MyDocument d) => switch (d.status) {
        DocStatus.none => tr(context, 'myspace_doc_no_expiry'),
        DocStatus.expired =>
          '${tr(context, 'myspace_doc_expired')} ${fmtDate(context, d.expiry, 'd MMM y')}',
        _ =>
          '${tr(context, 'myspace_doc_expires')} ${fmtDate(context, d.expiry, 'd MMM y')}',
      };

  Widget _docsSection(List<MyDocument> docs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kCityGreen.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: kCityGreen, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                      tr(context,
                          kIsWeb ? 'myspace_docs_privacy_web' : 'myspace_docs_privacy'),
                      style: GoogleFonts.readexPro(
                          fontSize: 12, color: kCityText)),
                ),
              ],
            ),
          ),
        ),
        if (!_store.loaded)
          const CityLoader()
        else if (docs.isEmpty)
          CityEmptyState(
              icon: Icons.badge_outlined,
              message: tr(context, 'myspace_docs_empty'))
        else
          for (final d in docs)
            CityListTile(
              title: _docName(d),
              subtitle: [
                _docStatusLabel(d),
                if (d.files.isNotEmpty && MyDocumentsStore.filesSupported)
                  tr(context, 'myspace_files_count')
                      .replaceAll('{n}', '${d.files.length}'),
              ].join(' · '),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: _docStatusColor[d.status]!.withOpacity(0.12),
                child: Icon(docTypeById(d.type).icon,
                    color: _docStatusColor[d.status]),
              ),
              onTap: () => _showDocument(d),
            ),
        if (MyDocumentsStore.filesSupported &&
            docs.any((d) => d.files.isNotEmpty))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.ios_share),
              label: Text(tr(context, 'myspace_export_all')),
              style: OutlinedButton.styleFrom(
                foregroundColor: kCityGreen,
                backgroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _exportDocs(docs),
            ),
          ),
      ],
    );
  }

  void _showDocument(MyDocument d) {
    final type = docTypeById(d.type);
    final color = _docStatusColor[d.status]!;
    final files = MyDocumentsStore.filesSupported ? d.files : const <String>[];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => _Sheet(
          leading: CircleAvatar(
              radius: 22,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(type.icon, color: color)),
          title: _docName(d),
          subtitle: tr(context, type.labelKey),
          children: [
            // Aperçu des fichiers joints : image en miniature, sinon icône.
            if (files.isNotEmpty) ...[
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: files.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => _FileThumb(
                    path: files[i],
                    onTap: () async {
                      final ok = await MyDocumentsStore.open(files[i]);
                      if (!ok && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(tr(context, 'myspace_open_error'))));
                      }
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 12),
                child: Text(tr(context, 'myspace_files_tap_hint'),
                    style: GoogleFonts.readexPro(
                        fontSize: 12, color: kCityMuted)),
              ),
            ],
            _infoLine(Icons.event_busy_outlined, _docStatusLabel(d),
                color: color),
            if (d.number.isNotEmpty) _infoLine(Icons.tag, d.number),
            if (d.expiry != null) _reminderSwitch('doc_${d.id}', setSheet),
            const SizedBox(height: 8),
            if (type.renewUrl.isNotEmpty)
              _sheetButton(Icons.autorenew, tr(context, 'myspace_doc_renew'),
                  primary: d.status != DocStatus.valid,
                  () => launchURL(type.renewUrl)),
            if (files.isNotEmpty)
              _sheetButton(Icons.ios_share, tr(context, 'myspace_export'),
                  () => _exportDocs([d])),
            if (d.expiry != null)
              _sheetButton(Icons.calendar_month_outlined,
                  tr(context, 'myspace_add_calendar'), () {
                Navigator.pop(ctx);
                addToDeviceCalendar(
                  title: tr(context, 'myspace_rem_doc_today')
                      .replaceAll('{doc}', _docName(d)),
                  start: d.expiry!,
                  allDay: true,
                ).catchError((_) {});
              }),
            _sheetButton(Icons.edit_outlined, tr(context, 'myspace_edit'), () {
              Navigator.pop(ctx);
              _editDocument(d);
            }),
            _sheetButton(Icons.delete_outline, tr(context, 'myspace_delete'),
                danger: true, () async {
              Navigator.pop(ctx);
              await _store.remove(d);
            }),
          ],
        ),
      ),
    );
  }

  /// Texte résumé joint à l'export (type, nom, numéro, expiration).
  String _docSummary(MyDocument d) => [
        _docName(d),
        if (d.number.isNotEmpty) '${tr(context, 'myspace_field_number_short')} ${d.number}',
        _docStatusLabel(d),
      ].join(' · ');

  /// Exporte les fichiers de [docs] via le menu de partage du téléphone.
  Future<void> _exportDocs(List<MyDocument> docs) async {
    final files = [for (final d in docs) ...d.files];
    try {
      await MyDocumentsStore.share(files,
          text: docs.map(_docSummary).join('\n'));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'myspace_export_error'))));
      }
    }
  }

  Future<void> _editDocument([MyDocument? existing]) async {
    final doc = existing == null
        ? MyDocument(
            id: DateTime.now().millisecondsSinceEpoch.toString(), type: 'cni')
        : MyDocument.fromJson(existing.toJson());
    final label = TextEditingController(text: doc.label);
    final number = TextEditingController(text: doc.number);
    // Fichiers gardés (déjà importés) et nouveaux fichiers à importer.
    final kept = [...doc.files];
    final added = <(String path, String name)>[];

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        Future<void> takePhoto(ImageSource source) async {
          final x = await ImagePicker()
              .pickImage(source: source, maxWidth: 2400, imageQuality: 85);
          if (x != null) setSheet(() => added.add((x.path, x.name)));
        }

        Future<void> importFiles() async {
          final r = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: const [
              'pdf', 'jpg', 'jpeg', 'png', 'heic', 'webp',
            ],
            allowMultiple: true,
          );
          if (r == null) return;
          setSheet(() {
            for (final f in r.files) {
              if (f.path != null) added.add((f.path!, f.name));
            }
          });
        }

        return Padding(
          padding: MediaQuery.viewInsetsOf(ctx),
          child: _Sheet(
            leading: CircleAvatar(
                radius: 22,
                backgroundColor: kCityGreen.withOpacity(0.12),
                child: Icon(docTypeById(doc.type).icon, color: kCityGreen)),
            title: tr(context,
                existing == null ? 'myspace_new_doc' : 'myspace_edit_doc'),
            subtitle: tr(context, 'myspace_doc_form_hint'),
            children: [
              DropdownButtonFormField<String>(
                initialValue: doc.type,
                decoration: _decoration(tr(context, 'myspace_field_type')),
                items: [
                  for (final t in kDocTypes)
                    DropdownMenuItem(
                        value: t.id, child: Text(tr(context, t.labelKey))),
                ],
                onChanged: (v) => setSheet(() => doc.type = v ?? doc.type),
              ),
              const SizedBox(height: 12),
              _field(label, tr(context, 'myspace_field_doc_label'),
                  maxLength: 60),
              _field(number, tr(context, 'myspace_field_number'),
                  maxLength: 40),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_busy_outlined, size: 18),
                label: Text(doc.expiry == null
                    ? tr(context, 'myspace_field_expiry')
                    : '${tr(context, 'myspace_doc_expires')} ${fmtDate(context, doc.expiry, 'd MMM y')}'),
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: doc.expiry ??
                        DateTime(now.year + 1, now.month, now.day),
                    firstDate: DateTime(now.year - 20),
                    lastDate: DateTime(now.year + 30),
                  );
                  if (d != null) setSheet(() => doc.expiry = d);
                },
              ),
              const SizedBox(height: 16),
              if (MyDocumentsStore.filesSupported) ...[
                Text(tr(context, 'myspace_files'),
                    style: GoogleFonts.outfit(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: kCityText)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.upload_file, size: 18),
                      label: Text(tr(context, 'myspace_import_file')),
                      onPressed: importFiles,
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(tr(context, 'myspace_photo_camera')),
                      onPressed: () => takePhoto(ImageSource.camera),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(tr(context, 'myspace_photo_gallery')),
                      onPressed: () => takePhoto(ImageSource.gallery),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final f in kept)
                  _fileRow(MyDocumentsStore.displayName(f),
                      () => setSheet(() => kept.remove(f))),
                for (final a in added)
                  _fileRow(a.$2, () => setSheet(() => added.remove(a))),
              ] else
                Text(tr(context, 'myspace_photo_web'),
                    style: GoogleFonts.readexPro(
                        fontSize: 12, color: kCityMuted)),
              const SizedBox(height: 12),
              _sheetButton(Icons.check, tr(context, 'myspace_save'),
                  primary: true, () => Navigator.pop(ctx, true)),
            ],
          ),
        );
      }),
    );
    if (ok != true) return;

    doc.label = label.text.trim();
    doc.number = number.text.trim();
    try {
      // Fichiers retirés : supprimés du téléphone.
      for (final f in doc.files.where((f) => !kept.contains(f))) {
        await MyDocumentsStore.deleteFile(f);
      }
      final files = [...kept];
      for (final (path, name) in added) {
        final p = await MyDocumentsStore.importFile(path, doc.id, name: name);
        if (p.isNotEmpty) files.add(p);
      }
      doc.files = files;
      await _store.upsert(doc);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr(context, 'myspace_save_error'))));
      }
    }
  }

  Widget _fileRow(String name, VoidCallback onRemove) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Icon(
                MyDocumentsStore.isImage(name)
                    ? Icons.image_outlined
                    : Icons.picture_as_pdf_outlined,
                size: 20,
                color: kCityGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.readexPro(fontSize: 13)),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: kCityMuted),
              tooltip: tr(context, 'myspace_photo_remove'),
              onPressed: onRemove,
            ),
          ],
        ),
      );

  // ── Mes signalements ──────────────────────────────────────────────────────
  Widget _reportsSection() {
    if (!_reportsLoaded) return const CityLoader();
    final list = _reports
        .where((r) => _reportFilter == 'all' || r.validationStatus == _reportFilter)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_reports.isNotEmpty) ...[
          CityChipsRow(
            chips: [
              CityChip('all', tr(context, 'sport_fam_all'), null, kCityGreen),
              for (final e in _statusStyle.entries)
                CityChip(e.key, tr(context, e.value.$3), e.value.$2, e.value.$1),
            ],
            isSelected: (id) => _reportFilter == id,
            onSelected: (id, _) => setState(() => _reportFilter = id),
          ),
          const SizedBox(height: 10),
        ],
        if (_reports.isEmpty)
          CityEmptyState(
              icon: Icons.campaign_outlined,
              message: tr(context, 'myspace_reports_empty'))
        else if (list.isEmpty)
          CityEmptyState(
              icon: Icons.filter_alt_off_outlined,
              message: tr(context, 'myspace_reports_none_filter'))
        else
          for (final r in list) _reportTile(r),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(tr(context, 'myspace_new_report')),
            style: OutlinedButton.styleFrom(
              foregroundColor: kCityGreen,
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _openReportSheet,
          ),
        ),
      ],
    );
  }

  Widget _reportTile(ReportingsRecord r) {
    final (color, icon, labelKey) =
        _statusStyle[r.validationStatus] ?? _statusStyle['pending']!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.pushNamed(
            ReportingsDetailsWidget.routeName,
            queryParameters: {
              'refReportings':
                  serializeParam(r.reference, ParamType.DocumentReference),
            }.withoutNulls,
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                CityImage(
                    url: r.photosPath.firstOrNull ?? '',
                    width: 64,
                    height: 64,
                    icon: Icons.campaign_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.title.isNotEmpty ? r.title : r.dropdownReport,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: kCityText)),
                      const SizedBox(height: 2),
                      Text(fmtDate(context, r.createdTime, 'd MMM y'),
                          style: GoogleFonts.readexPro(
                              fontSize: 12, color: kCityMuted)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 13, color: color),
                                const SizedBox(width: 4),
                                Text(tr(context, labelKey),
                                    style: GoogleFonts.readexPro(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: color)),
                              ],
                            ),
                          ),
                          const Spacer(),
                          _stat(Icons.favorite_border, r.numLikes),
                          _stat(Icons.chat_bubble_outline, r.numComment),
                          _stat(Icons.verified_outlined, r.numConfirmations),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, int n) => Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: kCityMuted),
            const SizedBox(width: 2),
            Text('$n',
                style: GoogleFonts.readexPro(fontSize: 12, color: kCityMuted)),
          ],
        ),
      );

  Future<void> _openReportSheet() async {
    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      context: context,
      builder: (ctx) => GestureDetector(
        onTap: () => FocusScope.of(ctx).unfocus(),
        child: Padding(
          padding: MediaQuery.viewInsetsOf(ctx),
          child: SizedBox(
            height: MediaQuery.sizeOf(ctx).height * 0.92,
            child: CreatReportingsWidget(),
          ),
        ),
      ),
    );
  }

  // ── Petits widgets ────────────────────────────────────────────────────────
  Widget _infoLine(IconData icon, String text, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color ?? kCityGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: GoogleFonts.readexPro(
                      fontSize: 14, color: color ?? kCityText)),
            ),
          ],
        ),
      );

  Widget _sheetButton(IconData icon, String label, VoidCallback onTap,
      {bool primary = false, bool danger = false}) {
    final fg = danger ? const Color(0xFFC0392B) : kCityGreen;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: primary
          ? ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 20),
              label: Text(label),
              style: ElevatedButton.styleFrom(
                backgroundColor: kCityGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 20),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: BorderSide(color: fg.withOpacity(0.35)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: kCityBg,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      );

  Widget _field(TextEditingController c, String label,
          {int maxLength = 120, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: TextField(
          controller: c,
          maxLength: maxLength,
          minLines: lines,
          maxLines: lines,
          decoration: _decoration(label),
        ),
      );
}

/// Fiche en bas d'écran : en-tête, puis contenu libre.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.leading,
    required this.title,
    this.subtitle = '',
    required this.children,
  });
  final Widget leading;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                fontSize: 13, color: kCityMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Pastille de date (jour + mois) colorée selon le type de rendez-vous.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.color});
  final DateTime date;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(fmtDate(context, date, 'd'),
              style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(fmtDate(context, date, 'MMM'),
              style: GoogleFonts.readexPro(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}

/// Miniature d'un fichier joint : l'image elle-même, ou une icône PDF.
class _FileThumb extends StatelessWidget {
  const _FileThumb({required this.path, required this.onTap});
  final String path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isImage = MyDocumentsStore.isImage(path);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: kCityBg,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: isImage
            ? Image.file(File(path),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image_outlined, color: kCityMuted))
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined,
                        size: 40, color: Color(0xFFC0392B)),
                    const SizedBox(height: 6),
                    Text(MyDocumentsStore.displayName(path),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.readexPro(
                            fontSize: 11, color: kCityText)),
                  ],
                ),
              ),
      ),
    );
  }
}
