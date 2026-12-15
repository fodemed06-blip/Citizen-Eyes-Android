import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// « Mes documents » : fiches des papiers de l'utilisateur.
///
/// Tout reste sur l'appareil : les fiches dans SharedPreferences, les fichiers
/// (photos, PDF importés) dans le dossier privé de l'appli. Rien n'est envoyé
/// sur le serveur. L'export passe par le menu de partage du téléphone
/// (Fichiers, Drive, e-mail…), à l'initiative de l'utilisateur.
/// Sur le web, seules les fiches sont gardées (pas de fichier).

/// Type de papier : clé de traduction, icône, lien officiel de renouvellement.
class DocType {
  const DocType(this.id, this.labelKey, this.icon, this.renewUrl);
  final String id;
  final String labelKey;
  final IconData icon;
  final String renewUrl;
}

/// Liens vérifiés le 2026-12-15 (service-public.fr, ANTS, ameli).
const kDocTypes = <DocType>[
  DocType('cni', 'myspace_doc_cni', Icons.badge_outlined,
      'https://www.service-public.fr/particuliers/vosdroits/N358'),
  DocType('passeport', 'myspace_doc_passeport', Icons.travel_explore,
      'https://www.service-public.fr/particuliers/vosdroits/N360'),
  DocType('permis', 'myspace_doc_permis', Icons.directions_car_outlined,
      'https://www.service-public.fr/particuliers/vosdroits/N530'),
  DocType('carte_grise', 'myspace_doc_carte_grise', Icons.description_outlined,
      'https://www.service-public.fr/particuliers/vosdroits/N367'),
  DocType('vitale', 'myspace_doc_vitale', Icons.health_and_safety_outlined,
      'https://www.ameli.fr/assure/remboursements/etre-bien-rembourse/carte-vitale'),
  DocType('sejour', 'myspace_doc_sejour', Icons.flag_outlined,
      'https://www.service-public.fr/particuliers/vosdroits/N110'),
  DocType('assurance', 'myspace_doc_assurance', Icons.shield_outlined, ''),
  DocType('autre', 'myspace_doc_autre', Icons.folder_outlined,
      'https://www.service-public.fr/particuliers/vosdroits/N19810'),
];

DocType docTypeById(String id) =>
    kDocTypes.firstWhere((t) => t.id == id, orElse: () => kDocTypes.last);

enum DocStatus { none, valid, soon, expired }

class MyDocument {
  MyDocument({
    required this.id,
    required this.type,
    this.label = '',
    this.number = '',
    this.expiry,
    List<String>? files,
  }) : files = files ?? [];

  final String id;
  String type;
  String label;
  String number;
  DateTime? expiry;

  /// Chemins locaux des fichiers joints (photos, PDF…).
  List<String> files;

  DocStatus get status {
    final e = expiry;
    if (e == null) return DocStatus.none;
    final today = DateUtils.dateOnly(DateTime.now());
    if (e.isBefore(today)) return DocStatus.expired;
    if (e.isBefore(DateTime(today.year, today.month + 6, today.day))) {
      return DocStatus.soon;
    }
    return DocStatus.valid;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'label': label,
        'number': number,
        'expiry': expiry?.toIso8601String(),
        'files': files,
      };

  factory MyDocument.fromJson(Map<String, dynamic> j) => MyDocument(
        id: j['id'] as String,
        type: j['type'] as String? ?? 'autre',
        label: j['label'] as String? ?? '',
        number: j['number'] as String? ?? '',
        expiry: DateTime.tryParse(j['expiry'] as String? ?? ''),
        files: [
          ...((j['files'] as List?)?.cast<String>() ?? const []),
          // Ancien format : une seule photo.
          if ((j['photo'] as String? ?? '').isNotEmpty) j['photo'] as String,
        ],
      );
}

class MyDocumentsStore extends ChangeNotifier {
  MyDocumentsStore._();
  static final instance = MyDocumentsStore._();

  static const _key = 'my_documents_v1';
  static bool get filesSupported => !kIsWeb;

  final List<MyDocument> _docs = [];
  bool _loaded = false;

  List<MyDocument> get documents {
    final list = [..._docs];
    // Les papiers expirés ou bientôt expirés d'abord, puis par date.
    int rank(MyDocument d) => switch (d.status) {
          DocStatus.expired => 0,
          DocStatus.soon => 1,
          DocStatus.valid => 2,
          DocStatus.none => 3,
        };
    list.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      return (a.expiry ?? DateTime(9999)).compareTo(b.expiry ?? DateTime(9999));
    });
    return list;
  }

  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        _docs
          ..clear()
          ..addAll((jsonDecode(raw) as List)
              .map((e) => MyDocument.fromJson(Map<String, dynamic>.from(e))));
      } catch (_) {}
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_docs.map((d) => d.toJson()).toList()));
    notifyListeners();
  }

  Future<void> upsert(MyDocument doc) async {
    final i = _docs.indexWhere((d) => d.id == doc.id);
    if (i >= 0) {
      _docs[i] = doc;
    } else {
      _docs.add(doc);
    }
    await _persist();
  }

  Future<void> remove(MyDocument doc) async {
    _docs.removeWhere((d) => d.id == doc.id);
    for (final f in doc.files) {
      await deleteFile(f);
    }
    await _persist();
  }

  /// Copie un fichier (photo prise, image ou PDF importé) dans le dossier
  /// privé de l'appli et renvoie son nouveau chemin (vide sur le web).
  static Future<String> importFile(String sourcePath, String docId,
      {String? name}) async {
    if (!filesSupported) return '';
    final dir = Directory(
        '${(await getApplicationDocumentsDirectory()).path}/my_documents');
    if (!await dir.exists()) await dir.create(recursive: true);
    final base = (name ?? sourcePath.split(RegExp(r'[/\\]')).last)
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path =
        '${dir.path}/${docId}_${DateTime.now().millisecondsSinceEpoch}_$base';
    await File(sourcePath).copy(path);
    return path;
  }

  static Future<void> deleteFile(String path) async {
    if (!filesSupported || path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  static bool isImage(String path) =>
      RegExp(r'\.(jpe?g|png|heic|heif|webp|gif)$', caseSensitive: false)
          .hasMatch(path);

  /// Nom lisible d'un fichier joint (sans le préfixe ajouté à l'import).
  static String displayName(String path) {
    final name = path.split(RegExp(r'[/\\]')).last;
    final m = RegExp(r'^[^_]+_\d+_(.+)$').firstMatch(name);
    return m?.group(1) ?? name;
  }

  /// Ouvre un fichier avec l'application adaptée du téléphone.
  static Future<bool> open(String path) async {
    if (!filesSupported) return false;
    final r = await OpenFilex.open(path);
    return r.type == ResultType.done;
  }

  /// Exporte des fichiers via le menu de partage du téléphone (enregistrer
  /// dans Fichiers, Drive, envoyer par e-mail…).
  static Future<void> share(List<String> paths, {String text = ''}) async {
    final existing = <String>[];
    for (final p in paths) {
      if (filesSupported && await File(p).exists()) existing.add(p);
    }
    if (existing.isEmpty && text.isEmpty) return;
    await SharePlus.instance.share(ShareParams(
      files: existing.isEmpty ? null : existing.map(XFile.new).toList(),
      text: text.isEmpty ? null : text,
    ));
  }
}
