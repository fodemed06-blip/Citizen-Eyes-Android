import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/auth/firebase_auth/auth_util.dart';
import '/backend/city_profile.dart';
import '/backend/cloud_functions/cloud_functions.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/pages/home_page/widgets/city_common.dart';
import '/pages/home_page/widgets/city_picker.dart';

/// Écran réservé à l'équipe : contenu municipal d'une commune quelconque.
///  - publier une actualité ou un événement (`city_news` / `city_events`,
///    `source: 'admin'`) ;
///  - renseigner les flux RSS officiels de la commune (`city_sources`) et
///    lancer une synchronisation.
/// Les écritures sont limitées à l'e-mail admin par les règles Firestore.
class CityAdminPageWidget extends StatefulWidget {
  const CityAdminPageWidget({super.key});

  static String routeName = 'CityAdminPage';
  static String routePath = '/cityAdmin';

  @override
  State<CityAdminPageWidget> createState() => _CityAdminPageState();
}

class _CityAdminPageState extends State<CityAdminPageWidget> {
  CommuneHit? _commune;

  @override
  Widget build(BuildContext context) {
    if (!isAdminUser) {
      return Scaffold(
        appBar: cityAppBar(context, tr(context, 'cityadmin_title')),
        body: const Center(child: Text('Réservé à l\'administrateur.')),
      );
    }
    final c = _commune;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: kCityBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: kCityText,
          elevation: 0,
          title: Text(tr(context, 'cityadmin_title'),
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
          bottom: c == null
              ? null
              : const TabBar(
                  labelColor: kCityGreen,
                  indicatorColor: kCityGreen,
                  tabs: [
                    Tab(text: 'Actu'),
                    Tab(text: 'Événement'),
                    Tab(text: 'Flux RSS'),
                  ],
                ),
        ),
        body: Column(
          children: [
            Material(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.location_city, color: kCityGreen),
                title: Text(c == null ? 'Choisir une commune' : c.label,
                    style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                subtitle: c == null ? null : Text('INSEE ${c.insee}'),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () async {
                  final picked = await showCityPicker(context);
                  if (picked != null) setState(() => _commune = picked);
                },
              ),
            ),
            if (c != null)
              Expanded(
                child: TabBarView(
                  children: [
                    _NewsForm(key: ValueKey('n${c.insee}'), commune: c),
                    _EventForm(key: ValueKey('e${c.insee}'), commune: c),
                    _SourceForm(key: ValueKey('s${c.insee}'), commune: c),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Map<String, dynamic> _cityFields(CommuneHit c) => {
      'city': c.name,
      'city_key': cityKey(c.name),
      'city_insee': c.insee,
      'source': 'admin',
    };

InputDecoration _deco(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );

String? _required(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Obligatoire' : null;

String? _optionalUrl(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return null;
  final u = Uri.tryParse(t);
  return (u != null && (u.scheme == 'https' || u.scheme == 'http'))
      ? null
      : 'Adresse web invalide';
}

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Contenus déjà publiés par l'équipe pour cette commune, avec suppression.
class _PublishedList extends StatelessWidget {
  const _PublishedList({
    required this.collection,
    required this.commune,
    required this.dateField,
  });
  final String collection;
  final CommuneHit commune;
  final String dateField;

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection(collection)
        .where('city_insee', isEqualTo: commune.insee)
        .where('source', isEqualTo: 'admin');
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snap) {
        final docs = [...?snap.data?.docs];
        docs.sort((a, b) {
          final da = (a.data()[dateField] as Timestamp?)?.toDate() ?? DateTime(0);
          final db = (b.data()[dateField] as Timestamp?)?.toDate() ?? DateTime(0);
          return db.compareTo(da);
        });
        if (docs.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text('Déjà publié',
                style: GoogleFonts.outfit(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            for (final d in docs)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${d.data()['title'] ?? ''}'),
                subtitle: Text(dateTimeFormat('d MMM y HH:mm',
                    (d.data()[dateField] as Timestamp?)?.toDate())),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Supprimer ?'),
                        content: Text('« ${d.data()['title']} » sera retiré de l\'appli.'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Annuler')),
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Supprimer')),
                        ],
                      ),
                    );
                    if (ok == true) await d.reference.delete();
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

// ── Actualité ───────────────────────────────────────────────────────────────

class _NewsForm extends StatefulWidget {
  const _NewsForm({super.key, required this.commune});
  final CommuneHit commune;

  @override
  State<_NewsForm> createState() => _NewsFormState();
}

class _NewsFormState extends State<_NewsForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _summary = TextEditingController();
  final _body = TextEditingController();
  final _image = TextEditingController();
  final _link = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _summary, _body, _image, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _publish() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final body = _body.text.trim();
      final summary = _summary.text.trim().isNotEmpty
          ? _summary.text.trim()
          : (body.length > 200 ? '${body.substring(0, 200)}…' : body);
      await FirebaseFirestore.instance.collection('city_news').add({
        'title': _title.text.trim(),
        'summary': summary,
        'body': body,
        'image_url': _image.text.trim(),
        'link_url': _link.text.trim(),
        'published_at': FieldValue.serverTimestamp(),
        ..._cityFields(widget.commune),
      });
      for (final c in [_title, _summary, _body, _image, _link]) {
        c.clear();
      }
      if (mounted) _snack(context, 'Actualité publiée pour ${widget.commune.name}.');
    } catch (e) {
      if (mounted) _snack(context, 'Échec de la publication : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(controller: _title, decoration: _deco('Titre'),
              maxLength: 140, validator: _required),
          const SizedBox(height: 8),
          TextFormField(controller: _summary, decoration: _deco('Résumé (facultatif)'),
              maxLines: 2, maxLength: 240),
          const SizedBox(height: 8),
          TextFormField(controller: _body, decoration: _deco('Texte'),
              minLines: 5, maxLines: 12, validator: _required),
          const SizedBox(height: 12),
          TextFormField(controller: _image,
              decoration: _deco('Image (adresse web, facultatif)', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 12),
          TextFormField(controller: _link,
              decoration: _deco('Lien vers la source (facultatif)', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: kCityGreen,
                padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: _saving ? null : _publish,
            icon: const Icon(Icons.send),
            label: Text(_saving ? 'Publication…' : 'Publier l\'actualité'),
          ),
          _PublishedList(collection: 'city_news', commune: widget.commune,
              dateField: 'published_at'),
        ],
      ),
    );
  }
}

// ── Événement ───────────────────────────────────────────────────────────────

class _EventForm extends StatefulWidget {
  const _EventForm({super.key, required this.commune});
  final CommuneHit commune;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _image = TextEditingController();
  final _link = TextEditingController();
  final _ticket = TextEditingController();
  DateTime? _startDay;
  TimeOfDay? _startTime;
  DateTime? _endDay;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _description, _location, _image, _link, _ticket]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _pickDay(DateTime? initial) => showDatePicker(
        context: context,
        initialDate: initial ?? DateTime.now(),
        firstDate: DateTime.now().subtract(const Duration(days: 1)),
        lastDate: DateTime.now().add(const Duration(days: 730)),
      );

  Future<void> _publish() async {
    if (!_form.currentState!.validate()) return;
    if (_startDay == null) {
      _snack(context, 'Choisissez la date de l\'événement.');
      return;
    }
    final start = DateTime(_startDay!.year, _startDay!.month, _startDay!.day,
        _startTime?.hour ?? 0, _startTime?.minute ?? 0);
    final end = _endDay == null
        ? null
        : DateTime(_endDay!.year, _endDay!.month, _endDay!.day);
    if (end != null && end.isBefore(DateTime(start.year, start.month, start.day))) {
      _snack(context, 'La date de fin est avant la date de début.');
      return;
    }
    setState(() => _saving = true);
    try {
      final description = _description.text.trim();
      await FirebaseFirestore.instance.collection('city_events').add({
        'title': _title.text.trim(),
        'description': description,
        'summary': description.length > 200
            ? '${description.substring(0, 200)}…'
            : description,
        'image_url': _image.text.trim(),
        'link_url': _link.text.trim(),
        'ticket_url': _ticket.text.trim(),
        'location_name': _location.text.trim(),
        'start_at': Timestamp.fromDate(start),
        'end_at': end == null ? null : Timestamp.fromDate(end),
        'time_label': _startTime == null
            ? ''
            : 'À ${_startTime!.hour}h${_startTime!.minute.toString().padLeft(2, '0')}',
        'published_at': FieldValue.serverTimestamp(),
        ..._cityFields(widget.commune),
      });
      for (final c in [_title, _description, _location, _image, _link, _ticket]) {
        c.clear();
      }
      setState(() {
        _startDay = null;
        _startTime = null;
        _endDay = null;
      });
      if (mounted) _snack(context, 'Événement publié pour ${widget.commune.name}.');
    } catch (e) {
      if (mounted) _snack(context, 'Échec de la publication : $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String day(DateTime? d) => d == null ? '—' : dateTimeFormat('EEE d MMM y', d);
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(controller: _title, decoration: _deco('Titre'),
              maxLength: 140, validator: _required),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text('Début : ${day(_startDay)}'),
                onPressed: () async {
                  final d = await _pickDay(_startDay);
                  if (d != null) setState(() => _startDay = d);
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.schedule),
                label: Text(_startTime == null
                    ? 'Heure (facultatif)'
                    : _startTime!.format(context)),
                onPressed: () async {
                  final t = await showTimePicker(
                      context: context,
                      initialTime: _startTime ?? const TimeOfDay(hour: 18, minute: 0));
                  if (t != null) setState(() => _startTime = t);
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_available),
                label: Text('Fin (facultatif) : ${day(_endDay)}'),
                onPressed: () async {
                  final d = await _pickDay(_endDay ?? _startDay);
                  if (d != null) setState(() => _endDay = d);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(controller: _location, decoration: _deco('Lieu'),
              validator: _required),
          const SizedBox(height: 12),
          TextFormField(controller: _description, decoration: _deco('Description'),
              minLines: 4, maxLines: 12, validator: _required),
          const SizedBox(height: 12),
          TextFormField(controller: _image,
              decoration: _deco('Image (adresse web, facultatif)', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 12),
          TextFormField(controller: _link,
              decoration: _deco('Lien (facultatif)', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 12),
          TextFormField(controller: _ticket,
              decoration: _deco('Billetterie (facultatif)', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: kCityGreen,
                padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: _saving ? null : _publish,
            icon: const Icon(Icons.send),
            label: Text(_saving ? 'Publication…' : 'Publier l\'événement'),
          ),
          _PublishedList(collection: 'city_events', commune: widget.commune,
              dateField: 'start_at'),
        ],
      ),
    );
  }
}

// ── Flux RSS ────────────────────────────────────────────────────────────────

class _SourceForm extends StatefulWidget {
  const _SourceForm({super.key, required this.commune});
  final CommuneHit commune;

  @override
  State<_SourceForm> createState() => _SourceFormState();
}

class _SourceFormState extends State<_SourceForm> {
  final _form = GlobalKey<FormState>();
  final _news = TextEditingController();
  final _events = TextEditingController();
  final _source = TextEditingController();
  bool _enabled = true;
  bool _loaded = false;
  bool _busy = false;
  Map<String, dynamic>? _last;

  DocumentReference<Map<String, dynamic>> get _ref => FirebaseFirestore
      .instance
      .collection('city_sources')
      .doc(widget.commune.insee);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _news.dispose();
    _events.dispose();
    _source.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final snap = await _ref.get();
      final d = snap.data() ?? {};
      _news.text = '${d['news_rss'] ?? ''}';
      _events.text = '${d['events_rss'] ?? ''}';
      _source.text = '${d['source'] ?? ''}';
      _enabled = d['enabled'] != false;
      _last = d['last_result'] is Map
          ? Map<String, dynamic>.from(d['last_result'])
          : null;
    } catch (_) {}
    if (mounted) setState(() => _loaded = true);
  }

  Future<void> _save({bool thenSync = false}) async {
    if (!_form.currentState!.validate()) return;
    if (_news.text.trim().isEmpty && _events.text.trim().isEmpty) {
      _snack(context, 'Renseignez au moins un flux.');
      return;
    }
    setState(() => _busy = true);
    try {
      await _ref.set({
        'name': widget.commune.name,
        'news_rss': _news.text.trim(),
        'events_rss': _events.text.trim(),
        'source': _source.text.trim().isEmpty
            ? (Uri.tryParse(_news.text.trim())?.host ??
                Uri.tryParse(_events.text.trim())?.host ??
                'rss')
            : _source.text.trim(),
        'enabled': _enabled,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (!thenSync) {
        if (mounted) _snack(context, 'Source enregistrée.');
        return;
      }
      final res = await makeCloudCall('syncCityNow',
          {'insee': widget.commune.insee},
          timeout: const Duration(seconds: 300));
      if (!mounted) return;
      if (res.isEmpty) {
        _snack(context, 'La synchronisation a échoué (voir les journaux des fonctions).');
      } else {
        setState(() => _last = res);
        _snack(context,
            '${res['news'] ?? 0} actus et ${res['events'] ?? 0} événements importés.');
      }
    } catch (e) {
      if (mounted) _snack(context, 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const CityLoader();
    final errors = (_last?['errors'] as List?)?.map((e) => '$e').toList() ?? [];
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Adresse des flux RSS publiés par le site officiel de '
            '${widget.commune.name}. Ils sont relus toutes les 6 heures. '
            'Les événements sans date dans le flux sont ignorés.',
            style: GoogleFonts.readexPro(fontSize: 13, color: kCityMuted),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _news,
              decoration: _deco('Flux des actualités', hint: 'https://…/feed/'),
              validator: _optionalUrl),
          const SizedBox(height: 12),
          TextFormField(controller: _events,
              decoration: _deco('Flux de l\'agenda', hint: 'https://…'),
              validator: _optionalUrl),
          const SizedBox(height: 12),
          TextFormField(controller: _source,
              decoration: _deco('Nom de la source (facultatif)',
                  hint: 'ex. ville-exemple.fr')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Synchronisation automatique'),
            value: _enabled,
            activeThumbColor: kCityGreen,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          if (_last != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Dernière synchro : ${_last!['news'] ?? 0} actus, '
                '${_last!['events'] ?? 0} événements'
                '${errors.isEmpty ? '' : '\nErreurs : ${errors.join(' ; ')}'}',
                style: GoogleFonts.readexPro(
                    fontSize: 13,
                    color: errors.isEmpty ? kCityMuted : Colors.redAccent),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => _save(),
                  child: const Text('Enregistrer'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: kCityGreen),
                  onPressed: _busy ? null : () => _save(thenSync: true),
                  icon: _busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.sync),
                  label: const Text('Synchroniser'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
