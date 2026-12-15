import 'package:flutter/material.dart';

import '/flutter_flow/internationalization.dart';
import '/backend/cloud_functions/translate_text.dart' as translate_api;

/// Langues pour lesquelles le contenu utilisateur est traduit automatiquement.
const _kAutoTranslateLangs = {'fr'};

/// Cache partagé des traductions (clé : "lang|texte") et des requêtes en cours,
/// pour éviter de rappeler l'API à chaque reconstruction ou défilement.
final Map<String, String?> _translationCache = {};
final Map<String, Future<String?>> _pendingTranslations = {};

/// File d'attente : les requêtes partent une par une, pour ne pas dépasser
/// la limite de débit de l'API de traduction.
Future<void> _queueTail = Future.value();

Future<String?> _cachedTranslate(String text, String lang) {
  final key = '$lang|$text';
  if (_translationCache.containsKey(key)) {
    return Future.value(_translationCache[key]);
  }
  return _pendingTranslations.putIfAbsent(key, () {
    final run = _queueTail.then((_) async {
      try {
        final result = await translate_api.translateText(text, lang);
        // Seuls les succès sont mis en cache : un échec sera retenté plus tard.
        if (result != null) _translationCache[key] = result;
        return result;
      } catch (_) {
        return null;
      } finally {
        _pendingTranslations.remove(key);
      }
    });
    _queueTail = run.then((_) {}, onError: (_) {});
    return run;
  });
}

class TranslatableText extends StatefulWidget {
  const TranslatableText({
    super.key,
    required this.text,
    required this.style,
    this.maxLines,
    this.overflow,
    this.linkStyle,
    this.showToggle = true,
  });

  final String text;
  final TextStyle style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextStyle? linkStyle;

  /// Affiche le lien « Traduire / Voir l'original » sous le texte.
  final bool showToggle;

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  String? _translated;
  bool _loading = false;
  bool _showTranslated = false;
  String? _lang;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = FFLocalizations.of(context).languageCode;
    if (lang != _lang) {
      _lang = lang;
      _reset();
    }
  }

  @override
  void didUpdateWidget(covariant TranslatableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _reset();
  }

  void _reset() {
    _translated = null;
    _showTranslated = false;
    _loading = false;
    if (_kAutoTranslateLangs.contains(_lang)) _translate();
  }

  Future<void> _translate() async {
    final text = widget.text;
    final lang = _lang!;
    if (text.trim().isEmpty) return;
    final key = '$lang|$text';
    if (_translationCache.containsKey(key)) {
      _translated = _translationCache[key];
      _showTranslated = _translated != null;
      return;
    }
    // Pas de setState ici : peut être appelé pendant didChangeDependencies,
    // juste avant un build qui prendra déjà en compte _loading.
    _loading = true;
    final result = await _cachedTranslate(text, lang);
    if (!mounted || text != widget.text || lang != _lang) return;
    setState(() {
      _loading = false;
      if (result != null) {
        _translated = result;
        _showTranslated = true;
      }
    });
  }

  Future<void> _onTap() async {
    if (_showTranslated) {
      setState(() => _showTranslated = false);
      return;
    }
    if (_translated != null) {
      setState(() => _showTranslated = true);
      return;
    }
    final pending = _translate();
    setState(() {});
    await pending;
  }

  @override
  Widget build(BuildContext context) {
    final displayText =
        _showTranslated && _translated != null ? _translated! : widget.text;
    final linkLabel = _showTranslated
        ? FFLocalizations.of(context).getText('translate_show_original')
        : FFLocalizations.of(context).getText('translate_action');
    // Inutile de proposer l'original si la traduction est identique.
    final sameAsOriginal =
        _translated != null && _translated!.trim() == widget.text.trim();

    final textWidget = Text(
      displayText,
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
    );
    if (!widget.showToggle) return textWidget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        textWidget,
        if (_loading)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5),
            ),
          )
        else if (!sameAsOriginal)
          GestureDetector(
            onTap: _onTap,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                linkLabel,
                style: widget.linkStyle ??
                    widget.style.copyWith(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}
