import 'dart:async';
import 'dart:math' as math;

import '/auth/firebase_auth/auth_util.dart';
import '/backend/backend.dart';
import '/components/creat_reportings/creat_reportings_widget.dart';
import '/components/translatable_text.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/game/city_api.dart' as city_api;
import '/game/city_api.dart' show CityState, BuildingDef, CityBuilding;
import '/game/iso_city.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webviewx_plus/webviewx_plus.dart';
import 'city_page_model.dart';
export 'city_page_model.dart';

/// Onglet « Ma ville » : défi du jour + ville qui pousse.
/// Tout l'état vient des fonctions Cloud (firebase/functions/city_game.js).
class CityPageWidget extends StatefulWidget {
  const CityPageWidget({super.key});

  static String routeName = 'CityPage';
  static String routePath = '/cityPage';

  @override
  State<CityPageWidget> createState() => _CityPageWidgetState();
}

class _CityPageWidgetState extends State<CityPageWidget> {
  late CityPageModel _model;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  static const _primaryGreen = Color(0xFF2D6A4F);
  static const _lightBg = Color(0xFFF0F5F2);
  static const _lightGreen = Color(0xFFD1FAE5);
  static const _gold = Color(0xFFF4A261);

  @override
  void initState() {
    super.initState();
    _model = createModel(context, () => CityPageModel());
    _load();
    // Comptes à rebours des chantiers, et rechargement dès qu'une étape est
    // franchie (le serveur fait foi pour l'étape et les effets).
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Timer? _ticker;
  bool _refreshing = false;

  @override
  void dispose() {
    _ticker?.cancel();
    _model.dispose();
    super.dispose();
  }

  FFLocalizations get _l => FFLocalizations.of(context);

  void _tick() {
    final s = _model.cityState;
    if (s == null || !mounted) return;
    final now = s.serverTimeNow;
    final due = s.buildings.any((b) => b.nextStageAt != null && b.nextStageAt! <= now);
    if (due && !_refreshing && !_model.busy) {
      _refreshing = true;
      _load(silent: true).whenComplete(() => _refreshing = false);
    } else if (s.buildings.any((b) => b.nextStageAt != null)) {
      safeSetState(() {});
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      safeSetState(() {
        _model.loading = true;
        _model.error = null;
      });
    }
    try {
      final s = await city_api.getCityState();
      safeSetState(() => _model.cityState = s);
      if (s.levelBonus > 0 && mounted) {
        _toast('${_l.getText('city_level_bonus')} +${s.levelBonus} ${_l.getText('city_coins')} '
            '(${s.newLevels.map(_levelName).join(', ')})');
      }
      _toastCompleted(s);
      if (!silent) _maybeShowReport(s);
      // Uniquement si le profil est chargé, pour ne pas redemander à tort.
      if (!silent && !_askedName && currentUserDocument != null &&
          _cityName.isEmpty && mounted) {
        _askedName = true;
        _renameCity();
      }
    } catch (e) {
      if (!silent) safeSetState(() => _model.error = e.toString());
    } finally {
      if (!silent) safeSetState(() => _model.loading = false);
    }
  }

  String get _cityName => valueOrDefault(currentUserDocument?.gameCityName, '').trim();

  bool _askedName = false;

  /// Nommer (ou renommer) sa ville. Proposé automatiquement à la première
  /// visite si l'utilisateur n'a pas encore de nom (anciens comptes).
  Future<void> _renameCity() async {
    final controller = TextEditingController(text: _cityName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(_l.getText('city_name_label'),
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_l.getText('city_name_helper'),
              style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF6B7280))),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: _l.getText('city_name_hint'),
              prefixIcon: const Icon(Icons.location_city, color: _primaryGreen),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_l.getText('city_later'),
                style: GoogleFonts.readexPro(color: const Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen, foregroundColor: Colors.white),
            child: Text(_l.getText('city_name_save')),
          ),
        ],
      ),
    );
    controller.dispose();
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || currentUserReference == null) return;
    await currentUserReference!.update(createUsersRecordData(gameCityName: trimmed));
    safeSetState(() {});
  }

  void _toastCompleted(CityState s) {
    if (s.completed.isEmpty || !mounted) return;
    final parts = s.completed.map((t) {
      final d = s.defFor(t);
      final impact = d == null ? '' : _impactText(d.stats);
      return impact.isEmpty ? (d?.name ?? t) : '${d?.name ?? t} ($impact)';
    });
    _toast('${_l.getText('city_completed')} ${parts.join(', ')} 🎉');
  }

  // ── Caractéristiques de la ville ───────────────────────────────────────

  /// Terrains affichés : ceux débloqués + le prochain lot à acheter.
  int _shownSlots(CityState s) => s.expansionCost == null
      ? s.slots
      : math.min(s.maxSlots, s.slots + s.expansionSize);

  /// Ce qui circule dans la ville, d'après les caractéristiques.
  IsoTraffic _traffic(CityState s) {
    final t = s.stats;
    return IsoTraffic(
      cars: (t.voitures / 12).round().clamp(3, 40),
      trafic: t.trafic,
      buses: ((t.transports['bus'] ?? 0) / 60).ceil().clamp(0, 3),
      trams: ((t.transports['tram'] ?? 0) / 150).ceil().clamp(0, 2),
      bikes: ((t.transports['velo'] ?? 0) / 10).ceil().clamp(0, 8),
      walkers: (t.habitants / 60 + (t.transports['marche'] ?? 0) / 10).round().clamp(2, 16),
    );
  }

  String _traficLabel(int trafic) => trafic >= 90
      ? _l.getText('city_traffic_jam')
      : trafic >= 50
          ? _l.getText('city_traffic_busy')
          : _l.getText('city_traffic_fluid');

  Color _traficColor(int trafic) => trafic >= 90
      ? const Color(0xFFD62828)
      : trafic >= 50
          ? const Color(0xFFF77F00)
          : const Color(0xFF2D6A4F);

  /// Conséquences des aménagements, en langage simple.
  List<String> _alerts(CityState s) {
    final t = s.stats;
    return [
      if (t.trafic >= 90) _l.getText('city_alert_traffic'),
      if (t.pollution >= 60) _l.getText('city_alert_pollution'),
      if (t.habitants >= 100 && t.emplois < t.habitants * 0.3) _l.getText('city_alert_jobs'),
      if (t.emplois >= 100 && t.habitants < t.emplois * 0.5) _l.getText('city_alert_residents'),
    ];
  }

  /// Ce qu'apporte un bâtiment terminé, ex. « 👥 +150 · 🚗 +45 ».
  String _impactText(Map<String, int> st) {
    String n(int v) => v > 0 ? '+$v' : '$v';
    final transit = (st['bus'] ?? 0) + (st['tram'] ?? 0) + (st['velo'] ?? 0) + (st['marche'] ?? 0);
    return [
      if ((st['habitants'] ?? 0) != 0) '👥 ${n(st['habitants']!)}',
      if ((st['emplois'] ?? 0) != 0) '💼 ${n(st['emplois']!)}',
      if ((st['voitures'] ?? 0) != 0) '🚗 ${n(st['voitures']!)}',
      if ((st['route'] ?? 0) != 0) '🛣️ ${n(st['route']!)}',
      if (transit != 0) '🚌 ${n(transit)}',
      if ((st['pollution'] ?? 0) != 0) '🏭 ${n(st['pollution']!)}',
    ].join(' · ');
  }

  String _fmtNum(int v) => v >= 1000 ? '${(v / 1000).toStringAsFixed(v >= 10000 ? 0 : 1)}k' : '$v';

  Widget _statPill(String emoji, String value, {Color? color}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: (color ?? const Color(0xFF374151)).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(value,
              style: GoogleFonts.readexPro(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: color ?? const Color(0xFF1A1A1A))),
        ]),
      );

  Widget _buildStatsRow(CityState s) {
    final t = s.stats;
    final alerts = _alerts(s);
    return GestureDetector(
      onTap: () => _openStatsSheet(s),
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: _glass,
        child: Row(children: [
          Expanded(
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              _statPill('👥', _fmtNum(t.habitants)),
              _statPill('💼', _fmtNum(t.emplois)),
              _statPill('🚗', '${t.trafic}%', color: _traficColor(t.trafic)),
              _statPill('🏭', '${t.pollution}',
                  color: t.pollution >= 60 ? const Color(0xFFD62828) : null),
            ]),
          ),
          if (alerts.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(color: Color(0xFFFFE8E8), shape: BoxShape.circle),
              child: Text('⚠️ ${alerts.length}', style: const TextStyle(fontSize: 11)),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fade(begin: 1, end: 0.45, duration: 800.ms)
          else
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
        ]),
      ),
    );
  }

  /// Panneau de la ville : chiffres, déplacements et alertes.
  Future<void> _openStatsSheet(CityState s) async {
    final t = s.stats;
    final alerts = _alerts(s);
    const modeInfo = [
      ('voiture', '🚗', Color(0xFFE63946)),
      ('bus', '🚌', Color(0xFFFFB703)),
      ('tram', '🚋', Color(0xFF2A9D8F)),
      ('velo', '🚲', Color(0xFF52B788)),
      ('marche', '🚶', Color(0xFF457B9D)),
    ];
    Widget row(String emoji, String label, String value, {Color? color, String? hint}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label,
                    style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF374151))),
                if (hint != null)
                  Text(hint,
                      style: GoogleFonts.readexPro(fontSize: 11, color: const Color(0xFF9CA3AF))),
              ]),
            ),
            Text(value,
                style: GoogleFonts.outfit(
                    fontSize: 17, fontWeight: FontWeight.bold, color: color ?? const Color(0xFF1A1A1A))),
          ]),
        );
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(_cityName.isNotEmpty ? _cityName : _l.getText('city_my_city'),
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                _closeButton(() => Navigator.pop(ctx)),
              ]),
              const SizedBox(height: 14),
              row('👥', _l.getText('city_stat_residents'), _fmtNum(t.habitants)),
              row('🏠', _l.getText('city_stat_housing'), '${t.occupation}%',
                  hint: '${_fmtNum(t.habitants)} / ${_fmtNum(t.logements)} ${_l.getText('city_stat_places')}'),
              row('💼', _l.getText('city_stat_jobs'), _fmtNum(t.emplois)),
              row('💰', _l.getText('city_stat_taxes'), '+${t.impots}',
                  color: const Color(0xFF9C4A1A), hint: _l.getText('city_stat_taxes_hint')),
              row('🚗', _l.getText('city_stat_traffic'), '${t.trafic}%',
                  color: _traficColor(t.trafic),
                  hint: '${_traficLabel(t.trafic)} · ${t.voitures} / ${t.capacite}'),
              row('🏭', _l.getText('city_stat_pollution'), '${t.pollution}/100',
                  color: t.pollution >= 60 ? const Color(0xFFD62828) : null),
              const SizedBox(height: 6),
              Text(_l.getText('city_stat_modes'),
                  style: GoogleFonts.readexPro(fontSize: 12, fontWeight: FontWeight.w700,
                      color: const Color(0xFF6B7280))),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 14,
                  child: Row(children: [
                    for (final (k, _, color) in modeInfo)
                      if ((t.modes[k] ?? 0) > 0)
                        Expanded(flex: t.modes[k]!, child: Container(color: color)),
                    if (t.modes.values.every((v) => v == 0))
                      Expanded(child: Container(color: const Color(0xFFE5E7EB))),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 10, runSpacing: 6, children: [
                for (final (k, emoji, color) in modeInfo)
                  Text('$emoji ${t.modes[k] ?? 0}%',
                      style: GoogleFonts.readexPro(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
              ]),
              const SizedBox(height: 16),
              if (alerts.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: _lightGreen, borderRadius: BorderRadius.circular(12)),
                  child: Text(_l.getText('city_alert_none'),
                      style: GoogleFonts.readexPro(fontSize: 13, color: _primaryGreen,
                          fontWeight: FontWeight.w600)),
                )
              else
                for (final a in alerts)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFF1F1), borderRadius: BorderRadius.circular(12)),
                    child: Text(a,
                        style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF9B1C1C))),
                  ),
            ]),
          ),
        ),
      ),
    );
  }

  // ── Agrandir la ville ──────────────────────────────────────────────────

  Future<void> _confirmExpansion(CityState s) async {
    final cost = s.expansionCost;
    if (cost == null) {
      _toast(_l.getText('city_expand_max'));
      return;
    }
    final affordable = s.coins >= cost;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${_l.getText('city_expand')} (+${s.expansionSize})',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_l.getText('city_expand_desc'),
              style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF6B7280))),
          const SizedBox(height: 14),
          Row(children: [
            const Icon(Icons.monetization_on, color: _gold),
            const SizedBox(width: 6),
            Text('$cost', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('${s.slots} → ${math.min(s.maxSlots, s.slots + s.expansionSize)}',
                style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF6B7280))),
          ]),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_l.getText('city_later'),
                style: GoogleFonts.readexPro(color: const Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: affordable ? () => Navigator.pop(ctx, true) : null,
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen, foregroundColor: Colors.white),
            child: Text(affordable ? _l.getText('city_expand_buy') : _l.getText('city_not_enough')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final res = await _run(() => city_api.buyCityExpansion());
    if (res != null) _toast(_l.getText('city_expand_done'));
  }

  /// Temps restant avant l'étape suivante d'un chantier, ex. « 2h14 ».
  String? _remaining(CityState s, CityBuilding b) {
    if (b.nextStageAt == null) return null;
    final ms = b.nextStageAt! - s.serverTimeNow;
    if (ms <= 0) return '…';
    final d = Duration(milliseconds: ms);
    if (d.inHours > 0) return '${d.inHours}h${(d.inMinutes % 60).toString().padLeft(2, '0')}';
    if (d.inMinutes > 0) return '${d.inMinutes} min ${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return '${d.inSeconds} s';
  }

  /// Exécute une action serveur et remplace l'état local par la réponse.
  Future<CityState?> _run(Future<CityState> Function() action) async {
    if (_model.busy) return null;
    safeSetState(() => _model.busy = true);
    try {
      final s = await action();
      safeSetState(() => _model.cityState = s);
      return s;
    } catch (e) {
      _toast(e.toString());
      return null;
    } finally {
      safeSetState(() => _model.busy = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.readexPro()),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(
          16, 0, 16, MediaQuery.paddingOf(context).bottom + 12),
    ));
  }

  String _levelName(String frTitle) {
    switch (frTitle) {
      case 'Légende Citoyenne': return _l.getText('rank_legend');
      case 'Ambassadeur':       return _l.getText('rank_ambassador');
      case 'Expert Local':      return _l.getText('rank_expert');
      case 'Gardien Civique':   return _l.getText('rank_guardian');
      case 'Sentinelle':        return _l.getText('rank_sentinel');
      case 'Observateur':       return _l.getText('rank_observer');
      default:                  return _l.getText('rank_citizen');
    }
  }

  static IconData _levelIcon(String title) {
    switch (title) {
      case 'Légende Citoyenne': return Icons.auto_awesome;
      case 'Ambassadeur':       return Icons.workspace_premium;
      case 'Expert Local':      return Icons.shield;
      case 'Gardien Civique':   return Icons.security;
      case 'Sentinelle':        return Icons.visibility;
      case 'Observateur':       return Icons.remove_red_eye_outlined;
      default:                  return Icons.person_outline;
    }
  }

  String _indicatorLabel(String key) {
    switch (key) {
      case 'finances':     return _l.getText('city_finances');
      case 'bien_etre':    return _l.getText('city_wellbeing');
      default:             return _l.getText('city_mobility');
    }
  }

  static const _indicatorOrder = ['finances', 'bien_etre', 'deplacements'];
  static const _indicatorIcons = {
    'finances': Icons.account_balance_wallet_outlined,
    'bien_etre': Icons.favorite_outline,
    'deplacements': Icons.directions_bus_outlined,
  };
  static const _indicatorColors = {
    'finances': Color(0xFFF4A261),
    'bien_etre': Color(0xFFE76F51),
    'deplacements': Color(0xFF457B9D),
  };

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final s = _model.cityState;
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: _lightBg,
      // Remonté au-dessus de la barre de navigation flottante.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton(
          onPressed: _openReportSheet,
          backgroundColor: _primaryGreen,
          elevation: 8.0,
          child: const Icon(Icons.add, color: Colors.white, size: 28.0),
        ),
      ),
      body: _model.loading && s == null
          ? const Center(child: CircularProgressIndicator(color: _primaryGreen))
          : s == null
              ? SafeArea(child: _buildError())
              : Stack(children: [
                  Positioned.fill(
                    child: IsoCityMap(
                      count: _shownSlots(s),
                      traffic: _traffic(s),
                      atmosphere: IsoAtmosphere(pollution: s.stats.pollution),
                      hazards: {
                        for (final c in s.crises)
                          if (c.slot != null) c.slot!: c.visual,
                      },
                      cityHazards: {
                        for (final c in s.crises)
                          if (c.slot == null) c.visual,
                      },
                      unlocked: s.slots,
                      finalStage: s.finalStage,
                      buildings: {
                        for (final b in s.buildings)
                          b.slot: (type: b.type, stage: b.stage),
                      },
                      onTapSlot: (slot) => _onTapSlot(s, slot),
                      labels: {
                        for (final b in s.buildings)
                          if (_remaining(s, b) != null) b.slot: _remaining(s, b)!,
                      },
                      topInset: MediaQuery.paddingOf(context).top + 150,
                      bottomInset: MediaQuery.paddingOf(context).bottom + 70,
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    top: MediaQuery.paddingOf(context).top + 10,
                    child: _buildHud(s),
                  ),
                  Positioned(
                    left: 16,
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                    child: _buildDailyButton(s),
                  ),
                  // Historique des défis et mode vacances.
                  Positioned(
                    left: 16,
                    bottom: MediaQuery.paddingOf(context).bottom + 82,
                    child: Column(children: [
                      _roundButton(
                        icon: Icons.calendar_month,
                        tooltip: _l.getText('city_history'),
                        onTap: () => _openHistorySheet(s),
                      ),
                      const SizedBox(height: 10),
                      _roundButton(
                        icon: Icons.beach_access,
                        tooltip: _l.getText('city_vacation'),
                        active: s.vacation.active,
                        onTap: () => _openVacationSheet(s),
                      ),
                    ]),
                  ),
                  // Indicateur pendant un échange avec le serveur.
                  if (_model.busy)
                    Positioned(
                      left: 0,
                      right: 0,
                      top: MediaQuery.paddingOf(context).top + 160,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: _glass,
                          child: const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: _primaryGreen),
                          ),
                        ).animate().fadeIn(duration: 150.ms),
                      ),
                    ),
                ]),
    );
  }

  Widget _buildError() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 48, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 12),
            Text(_model.error ?? '', textAlign: TextAlign.center,
                style: GoogleFonts.readexPro(color: const Color(0xFF6B7280))),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _load,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen, foregroundColor: Colors.white),
              child: Text(_l.getText('city_retry')),
            ),
          ]),
        ),
      );

  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
        padding: padding ?? const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: child,
      );

  BoxDecoration get _glass => BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      );

  Widget _buildHud(CityState s) {
    return Column(children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          decoration: _glass,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: _lightGreen, shape: BoxShape.circle),
              child: Icon(_levelIcon(s.level), color: _primaryGreen, size: 18),
            ),
            const SizedBox(width: 8),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _renameCity,
                    child: AuthUserStreamWidget(
                      builder: (context) => Row(mainAxisSize: MainAxisSize.min, children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: Text(
                              _cityName.isNotEmpty ? _cityName : _l.getText('city_my_city'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A1A))),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 13, color: Color(0xFF9CA3AF)),
                      ]),
                    ),
                  ),
                  Text(_levelName(s.level),
                      style: GoogleFonts.readexPro(
                          fontSize: 11, color: const Color(0xFF6B7280))),
                ]),
          ]),
        ),
        const Spacer(),
        if (s.expansionCost != null) ...[
          GestureDetector(
            onTap: _model.busy ? null : () => _confirmExpansion(s),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: _glass,
              child: const Icon(Icons.open_in_full, size: 20, color: _primaryGreen),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: _glass,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.monetization_on, color: _gold, size: 22),
            const SizedBox(width: 6),
            Text('${s.coins}',
                    style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF9C4A1A)))
                .animate(key: ValueKey(s.coins))
                .scale(
                    begin: const Offset(1.3, 1.3),
                    duration: 400.ms,
                    curve: Curves.easeOutBack),
          ]),
        ),
      ]),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
        decoration: _glass,
        child: Column(children: [
          for (final k in _indicatorOrder) _indicatorBar(k, s.indicators[k] ?? 50),
        ]),
      ),
      const SizedBox(height: 8),
      _buildStatsRow(s),
      for (final c in s.crises) ...[
        const SizedBox(height: 8),
        _crisisBanner(c, () => _openCrisisSheet(c)),
      ],
    ]);
  }

  Widget _buildDailyButton(CityState s) {
    final pendingEvent = s.event != null && !s.event!.answered;
    final done = s.answeredToday && !pendingEvent;
    final button = GestureDetector(
      onTap: _model.busy ? null : () => _openDaily(s),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
          decoration: BoxDecoration(
            color: done ? Colors.white : _gold,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(done ? Icons.check_circle : Icons.lightbulb,
                color: done ? _primaryGreen : Colors.white, size: 24),
            const SizedBox(width: 8),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_l.getText('city_daily'),
                      style: GoogleFonts.outfit(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: done ? const Color(0xFF1A1A1A) : Colors.white)),
                  Text(
                      s.vacation.active && !s.answeredToday
                          ? '🏖️ ${_l.getText('city_vacation_on')}'
                          : done
                          ? '${_l.getText('city_next_in')} ${_formatDelay(s.msUntilNext)}'
                          : '${s.answeredCount}/${s.challenges.length} ${_l.getText('city_questions')}',
                      style: GoogleFonts.readexPro(
                          fontSize: 10,
                          color: done ? const Color(0xFF6B7280) : Colors.white)),
                ]),
          ]),
        ),
        if (!done)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration:
                  const BoxDecoration(color: Color(0xFFE63946), shape: BoxShape.circle),
              child: Text('${s.challenges.length - s.answeredCount + (pendingEvent ? 1 : 0)}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
      ]),
    );
    if (done) return button;
    // Pulsation tant que le défi n'est pas relevé.
    return button
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(end: 1.05, duration: 900.ms, curve: Curves.easeInOut);
  }

  /// Feuille du défi du jour : situation, puis résultat une fois répondu.
  Future<void> _openDaily(CityState s) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                12, 0, 12, MediaQuery.paddingOf(ctx).bottom + 12),
            child: _buildChallengeCard(s),
          ),
        ),
      ),
    );
  }

  Widget _indicatorBar(String key, int value) {
    final color = _indicatorColors[key]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(_indicatorIcons[key], size: 16, color: color),
        const SizedBox(width: 6),
        SizedBox(
          width: 96,
          child: Text(_indicatorLabel(key),
              style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF374151))),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: value / 100),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOut,
              builder: (_, v, __) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: color.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text('$value', textAlign: TextAlign.right,
              style: GoogleFonts.readexPro(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  // ── Défi du jour ───────────────────────────────────────────────────────

  Widget _buildChallengeCard(CityState s) {
    final next = s.nextQuestion;
    return _card(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.today, size: 18, color: _primaryGreen),
          const SizedBox(width: 6),
          Text(_l.getText('city_daily').toUpperCase(),
              style: GoogleFonts.readexPro(
                  fontSize: 11, fontWeight: FontWeight.w700,
                  letterSpacing: 0.8, color: _primaryGreen)),
          const Spacer(),
          // Pastilles de progression.
          for (var i = 0; i < s.challenges.length; i++)
            Container(
              width: 22,
              height: 6,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                color: s.results[i] != null ? _primaryGreen : const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          const SizedBox(width: 4),
          _closeButton(() => Navigator.pop(context)),
        ]),
        const SizedBox(height: 12),
        if (s.event != null) _eventTile(s),
        for (var i = 0; i < s.challenges.length; i++) _questionTile(s, i, isNext: i == next),
        if (s.answeredToday) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Text('🎉', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(_l.getText('city_day_complete'),
                    style: GoogleFonts.readexPro(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: const Color(0xFF9C4A1A))),
              ),
            ]),
          ).animate().fadeIn(duration: 400.ms).scaleXY(begin: 0.95, end: 1),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.schedule, size: 14, color: Color(0xFF6B7280)),
            const SizedBox(width: 4),
            Text('${_l.getText('city_next_in')} ${_formatDelay(s.msUntilNext)}',
                style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
          ]),
        ] else ...[
          if (!s.vacation.active)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Text('⚠️', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_l.getText('city_daily_warning'),
                      style: GoogleFonts.readexPro(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: const Color(0xFFB42318))),
                ),
              ]),
            ),
          Text(_l.getText('city_day_hint'),
              style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
        ],
      ]),
    );
  }

  /// Une question du défi : résultat si répondue, bouton si c'est la
  /// prochaine, simple titre sinon.
  Widget _questionTile(CityState s, int i, {required bool isNext}) {
    final c = s.challenges[i];
    final r = s.results[i];
    final answered = r != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
            color: isNext ? _primaryGreen : const Color(0xFFE5E7EB),
            width: isNext ? 1.5 : 1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: answered ? _primaryGreen : (isNext ? _gold : const Color(0xFFE5E7EB)),
            child: answered
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : Text('${i + 1}',
                    style: GoogleFonts.outfit(
                        fontSize: 12, fontWeight: FontWeight.bold,
                        color: isNext ? Colors.white : const Color(0xFF6B7280))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (c.themeName.isNotEmpty) _themeChip(c),
              TranslatableText(
                text: c.title,
                showToggle: false,
                style: GoogleFonts.outfit(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: answered || isNext ? const Color(0xFF1A1A1A) : const Color(0xFF9CA3AF))),
            ]),
          ),
        ]),
        if (isNext) ...[
          const SizedBox(height: 6),
          TranslatableText(
              text: c.situation,
              style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF374151))),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _model.busy
                  ? null
                  : () {
                      Navigator.pop(context);
                      _openQuestionFlow(s, i);
                    },
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(_l.getText('city_answer'),
                  style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
        if (answered) ...[
          const SizedBox(height: 8),
          _resultBox(r),
        ],
        if ((isNext || answered) && c.sourceLabel.isNotEmpty) ...[
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => launchURL(c.sourceUrl),
            child: Text('${_l.getText('city_source')} ${c.sourceLabel}',
                style: GoogleFonts.readexPro(
                    fontSize: 11, color: const Color(0xFF9CA3AF),
                    decoration: TextDecoration.underline)),
          ),
        ],
      ]),
    );
  }

  Widget _themeChip(city_api.CityChallenge c) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TranslatableText(
              text: '${c.themeEmoji} ${c.themeName}'.trim(),
              showToggle: false,
              style: GoogleFonts.readexPro(
                  fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF4B5563))),
        ),
      );

  Widget _resultBox(city_api.ChallengeResult r) {
    final small = GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF374151));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _lightGreen.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(_l.getText('city_your_choice'),
            style: GoogleFonts.readexPro(
                fontSize: 11, fontWeight: FontWeight.w700, color: _primaryGreen)),
        const SizedBox(height: 2),
        TranslatableText(
            text: r.label,
            showToggle: false,
            style: GoogleFonts.readexPro(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TranslatableText(text: r.result, style: small),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _effectChip(Icons.monetization_on, '+${r.coins}', _gold),
          for (final k in _indicatorOrder)
            if ((r.effects[k] ?? 0) != 0)
              _effectChip(_indicatorIcons[k]!,
                  '${r.effects[k]! > 0 ? '+' : ''}${r.effects[k]}',
                  _indicatorColors[k]!),
        ]),
      ]),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _effectChip(IconData icon, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 3),
          Text(text, style: GoogleFonts.readexPro(
              fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ]),
      );

  String _formatDelay(int ms) {
    final d = Duration(milliseconds: ms);
    final h = d.inHours, m = d.inMinutes % 60;
    return h > 0 ? '${h}h${m.toString().padLeft(2, '0')}' : '$m min';
  }

  // ── Bilan du jour ──────────────────────────────────────────────────────

  static const _kReportSeenKey = 'city_report_seen_day';

  Future<void> _maybeShowReport(CityState s) async {
    final r = s.report;
    if (r == null || !mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getInt(_kReportSeenKey) == r.day) return;
      await prefs.setInt(_kReportSeenKey, r.day);
    } catch (_) {}
    if (!mounted) return;
    await _openReport(s);
  }

  /// Phrases d'explication du bilan.
  List<(String, String)> _reportLines(city_api.CityReport r, CityState s) {
    final out = <(String, String)>[];
    String n(int v) => v > 0 ? '+$v' : '$v';
    // Défis ratés, crises et vacances d'abord : c'est ce qui compte le plus.
    if (r.missedDays > 0) {
      out.add(('❌', _l.getText('city_report_missed').replaceAll('{n}', '${r.missedDays}')));
    }
    for (final c in s.crises.where((c) => r.newCrises.contains(c.key))) {
      out.add((c.emoji, _l.getText('city_report_crisis_new').replaceAll('{t}', c.title)));
    }
    final damage = [
      for (final k in _indicatorOrder)
        if ((r.crisisDamage[k] ?? 0) != 0) '${_indicatorLabel(k)} ${n(r.crisisDamage[k]!)}',
    ];
    if (damage.isNotEmpty) {
      out.add(('🚨', '${_l.getText('city_report_crisis_damage')} (${damage.join(' · ')})'));
    }
    if (r.vacationDays > 0) {
      out.add(('🏖️', _l.getText('city_report_vacation').replaceAll('{n}', '${r.vacationDays}')));
    }
    if (r.reasons.contains('vacation_over')) {
      out.add(('👋', _l.getText('city_report_vacation_over')));
    }
    if (r.taxes > 0) out.add(('💰', _l.getText('city_report_taxes').replaceAll('{n}', '${r.taxes}')));
    if (r.habitantsDelta > 0) {
      out.add(('👥', _l.getText('city_report_pop_up').replaceAll('{n}', '${r.habitantsDelta}')));
    } else if (r.habitantsDelta < 0) {
      out.add(('👥', _l.getText('city_report_pop_down').replaceAll('{n}', '${-r.habitantsDelta}')));
    }
    for (final reason in r.reasons) {
      final key = 'city_reason_$reason';
      final txt = _l.getText(key);
      if (txt.isNotEmpty) out.add(('•', txt));
    }
    final ib = r.indicatorsBefore, ia = r.indicatorsAfter;
    final gauges = [
      for (final k in _indicatorOrder)
        if ((ia[k] ?? 0) != (ib[k] ?? 0)) '${_indicatorLabel(k)} ${n((ia[k] ?? 0) - (ib[k] ?? 0))}',
    ];
    if (gauges.isNotEmpty) out.add(('📊', gauges.join(' · ')));
    return out;
  }

  Future<void> _openReport(CityState s) async {
    final r = s.report!;
    final pendingEvent = s.event != null && !s.event!.answered;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: Container(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
          padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(
                      r.days > 1
                          ? _l.getText('city_report_title_days').replaceAll('{n}', '${r.days}')
                          : _l.getText('city_report_title'),
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                _closeButton(() => Navigator.pop(ctx)),
              ]),
              Text(_cityName.isNotEmpty ? _cityName : _l.getText('city_my_city'),
                  style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
              const SizedBox(height: 14),
              for (final (i, (emoji, text)) in _reportLines(r, s).indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 26, child: Text(emoji, style: const TextStyle(fontSize: 18))),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(text,
                          style: GoogleFonts.readexPro(fontSize: 14, color: const Color(0xFF374151))),
                    ),
                  ]),
                ).animate().fadeIn(delay: (80 * i).ms).slideX(begin: 0.05, end: 0),
              for (final c in s.crises.where((c) => r.newCrises.contains(c.key))) ...[
                const SizedBox(height: 8),
                _crisisBanner(c, () {
                  Navigator.pop(ctx);
                  _openCrisisSheet(c);
                }),
              ],
              if (pendingEvent) ...[
                const SizedBox(height: 8),
                _eventBanner(s.event!, () {
                  Navigator.pop(ctx);
                  _openEventSheet(s);
                }),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  // ── Événement du jour ──────────────────────────────────────────────────

  Widget _eventBanner(city_api.CityEvent e, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF4E6),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF4A261)),
          ),
          child: Row(children: [
            Text(e.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_l.getText('city_event').toUpperCase(),
                    style: GoogleFonts.readexPro(
                        fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFFB45309),
                        letterSpacing: 0.6)),
                TranslatableText(
                    text: e.title,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
              ]),
            ),
            if (!e.answered)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(10)),
                child: Text(_l.getText('city_event_decide'),
                    style: GoogleFonts.readexPro(
                        fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
              )
            else
              const Icon(Icons.check_circle, color: _primaryGreen),
          ]),
        ),
      ).animate(onPlay: (c) => e.answered ? null : c.repeat(reverse: true))
          .shimmer(duration: 1800.ms, color: Colors.white.withValues(alpha: 0.5));

  Widget _eventTile(CityState s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _eventBanner(s.event!, () {
          Navigator.pop(context);
          _openEventSheet(s);
        }),
      );

  /// Fenêtre de l'événement : 2 choix, puis le résultat sur place.
  Future<void> _openEventSheet(CityState start) async {
    var st = start;
    int? loadingChoice;
    String? error;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          final e = st.event;
          if (e == null) return const SizedBox.shrink();
          Future<void> choose(int i) async {
            setSheet(() {
              loadingChoice = i;
              error = null;
            });
            try {
              final res = await city_api.answerCityEvent(i);
              st = res;
              safeSetState(() => _model.cityState = res);
              setSheet(() => loadingChoice = null);
            } catch (err) {
              setSheet(() {
                loadingChoice = null;
                error = err.toString();
              });
            }
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${e.emoji} ${_l.getText('city_event')}',
                        style: GoogleFonts.readexPro(
                            fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFB45309))),
                  ),
                  _closeButton(() => Navigator.pop(ctx)),
                ]),
                const SizedBox(height: 4),
                TranslatableText(
                    text: e.title,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TranslatableText(
                    text: e.situation,
                    style: GoogleFonts.readexPro(fontSize: 14, color: const Color(0xFF374151))),
                const SizedBox(height: 16),
                if (!e.answered) ...[
                  for (var i = 0; i < e.choices.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: loadingChoice != null ? null : () => choose(i),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: loadingChoice == i ? _lightGreen : Colors.white,
                            border: Border.all(
                                color: loadingChoice == i ? _primaryGreen : const Color(0xFFD1D5DB)),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(children: [
                            CircleAvatar(
                              radius: 13,
                              backgroundColor: _lightGreen,
                              child: loadingChoice == i
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: _primaryGreen))
                                  : Text(String.fromCharCode(65 + i),
                                      style: GoogleFonts.outfit(
                                          fontWeight: FontWeight.bold, color: _primaryGreen)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TranslatableText(
                                  text: e.choices[i],
                                  showToggle: false,
                                  style: GoogleFonts.readexPro(fontSize: 14)),
                            ),
                            if (e.choiceCoins[i] != 0) ...[
                              const SizedBox(width: 8),
                              _effectChip(Icons.monetization_on,
                                  '${e.choiceCoins[i] > 0 ? '+' : ''}${e.choiceCoins[i]}',
                                  e.choiceCoins[i] > 0 ? _gold : const Color(0xFFB91C1C)),
                            ],
                          ]),
                        ),
                      ),
                    ),
                  if (error != null)
                    Text(error!,
                        style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFB91C1C))),
                ] else if (e.result != null) ...[
                  _resultBox(e.result!),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(_l.getText('city_finish'),
                          style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          );
        }),
      ),
    );
  }

  Widget _closeButton(VoidCallback onTap) => InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
          child: const Icon(Icons.close, size: 18, color: Color(0xFF4B5563)),
        ),
      );

  /// Fenêtre d'une question : on choisit, un indicateur tourne sur le choix
  /// pendant l'envoi, puis le résultat s'affiche à la place, avec
  /// « Question suivante » ou « Terminer ». Tout se passe dans la même
  /// fenêtre (pas de fermeture / réouverture), et la croix permet d'arrêter
  /// à tout moment.
  Future<void> _openQuestionFlow(CityState start, int firstQuestion) async {
    var st = start;
    var qi = firstQuestion;
    int? loadingChoice;
    city_api.ChallengeResult? result;
    String? error;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          final q = st.challenges[qi];
          final next = st.nextQuestion;

          Future<void> answer(int choice) async {
            setSheet(() {
              loadingChoice = choice;
              error = null;
            });
            try {
              final res = await city_api.answerCityChallenge(qi, choice);
              st = res;
              safeSetState(() => _model.cityState = res);
              if (res.completed.isNotEmpty) {
                _toast('${_l.getText('city_completed')} '
                    '${res.completed.map((t) => res.defFor(t)?.name ?? t).join(', ')} 🎉');
              }
              setSheet(() {
                loadingChoice = null;
                result = res.results[qi];
              });
            } catch (e) {
              setSheet(() {
                loadingChoice = null;
                error = e.toString();
              });
            }
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                          '${_l.getText('city_question')} ${qi + 1}/${st.challenges.length}'
                          '${q.themeName.isNotEmpty ? ' · ${q.themeEmoji} ${q.themeName}' : ''}',
                          style: GoogleFonts.readexPro(
                              fontSize: 12, fontWeight: FontWeight.w700, color: _gold)),
                    ),
                    _closeButton(() => Navigator.pop(ctx)),
                  ]),
                  const SizedBox(height: 4),
                  TranslatableText(
                      key: ValueKey('t-${q.id}'),
                      text: q.title,
                      showToggle: false,
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TranslatableText(
                      key: ValueKey('s-${q.id}'),
                      text: q.situation,
                      style: GoogleFonts.readexPro(fontSize: 14, color: const Color(0xFF374151))),
                  const SizedBox(height: 16),
                  if (result == null) ...[
                    for (var i = 0; i < q.choices.length; i++)
                      Padding(
                        key: ValueKey('c-${q.id}-$i'),
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: loadingChoice != null ? null : () => answer(i),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: loadingChoice == null || loadingChoice == i ? 1 : 0.4,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: loadingChoice == i ? _lightGreen : Colors.white,
                                border: Border.all(
                                    color: loadingChoice == i ? _primaryGreen : const Color(0xFFD1D5DB)),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: _lightGreen,
                                  child: loadingChoice == i
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2, color: _primaryGreen))
                                      : Text(String.fromCharCode(65 + i),
                                          style: GoogleFonts.outfit(
                                              fontWeight: FontWeight.bold, color: _primaryGreen)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TranslatableText(
                                      text: q.choices[i],
                                      showToggle: false,
                                      style: GoogleFonts.readexPro(fontSize: 14)),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ).animate().fadeIn(delay: (60 * i).ms).slideX(begin: 0.05, end: 0),
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(error!,
                            style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFB91C1C))),
                      ),
                  ] else ...[
                    _resultBox(result!),
                    if (st.answeredToday) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(children: [
                          const Text('🎉', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(_l.getText('city_day_complete'),
                                style: GoogleFonts.readexPro(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: const Color(0xFF9C4A1A))),
                          ),
                        ]),
                      ).animate().fadeIn(duration: 400.ms).scaleXY(begin: 0.95, end: 1),
                    ],
                    if (q.sourceLabel.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => launchURL(q.sourceUrl),
                        child: Text('${_l.getText('city_source')} ${q.sourceLabel}',
                            style: GoogleFonts.readexPro(
                                fontSize: 11, color: const Color(0xFF9CA3AF),
                                decoration: TextDecoration.underline)),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (next != null) {
                            setSheet(() {
                              qi = next;
                              result = null;
                            });
                          } else {
                            Navigator.pop(ctx);
                          }
                        },
                        icon: Icon(next != null ? Icons.arrow_forward_rounded : Icons.check_rounded),
                        label: Text(
                            next != null ? _l.getText('city_next_question') : _l.getText('city_finish'),
                            style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── La ville ───────────────────────────────────────────────────────────

  void _onTapSlot(CityState s, int slot) {
    if (_model.busy) return;
    if (slot >= s.slots) {
      _confirmExpansion(s);
      return;
    }
    final b = s.buildingAt(slot);
    if (b == null) {
      _openCatalog(s, slot);
    } else {
      _showBuildingInfo(s, b);
    }
  }

  /// Vignette isométrique d'un seul bâtiment (catalogue, fiche).
  Widget _thumb(String type, int stage, int finalStage, double width) =>
      IsoBuildingThumb(type: type, stage: stage, finalStage: finalStage, width: width);

  static const _categoryIcons = {
    'home': Icons.home_work_outlined,
    'car': Icons.directions_car_outlined,
    'store': Icons.storefront_outlined,
    'hospital': Icons.local_hospital_outlined,
    'park': Icons.park_outlined,
    'bolt': Icons.bolt_outlined,
  };
  static const _categoryColors = {
    'habitat': Color(0xFFE76F51),
    'mobilite': Color(0xFF457B9D),
    'economie': Color(0xFFF4A261),
    'services': Color(0xFFD62828),
    'nature': Color(0xFF2D6A4F),
    'energie': Color(0xFF2A9D8F),
  };

  /// Menu de construction : d'abord les catégories, puis leurs éléments.
  Future<void> _openCatalog(CityState s, int slot) async {
    String? category;
    final type = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          final cat = s.categories.where((c) => c.id == category).firstOrNull;
          final items = s.catalog.where((d) => d.category == category).toList();
          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.85),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 20, 8),
                child: Row(children: [
                  if (cat != null)
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => setSheet(() => category = null),
                    )
                  else
                    const SizedBox(width: 8),
                  Expanded(
                    child: cat == null
                        ? Text(_l.getText('city_choose'),
                            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold))
                        : TranslatableText(
                            text: cat.name,
                            showToggle: false,
                            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  const Icon(Icons.monetization_on, color: _gold, size: 18),
                  const SizedBox(width: 4),
                  Text('${s.coins}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                ]),
              ),
              Flexible(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: cat == null
                      ? GridView.count(
                          key: const ValueKey('cats'),
                          shrinkWrap: true,
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.25,
                          padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(ctx).bottom + 16),
                          children: [
                            for (final (i, c) in s.categories.indexed)
                              _categoryTile(s, c, () => setSheet(() => category = c.id))
                                  .animate()
                                  .fadeIn(delay: (50 * i).ms)
                                  .scaleXY(begin: 0.9, end: 1, curve: Curves.easeOutBack),
                          ],
                        )
                      : ListView(
                          key: ValueKey(cat.id),
                          shrinkWrap: true,
                          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(ctx).bottom + 16),
                          children: [for (final d in items) _catalogItem(ctx, s, d)],
                        ),
                ),
              ),
            ]),
          );
        }),
      ),
    );
    if (type == null) return;
    await _run(() => city_api.buildCityBuilding(type, slot));
  }

  Widget _categoryTile(CityState s, city_api.CityCategory c, VoidCallback onTap) {
    final color = _categoryColors[c.id] ?? _primaryGreen;
    final items = s.catalog.where((d) => d.category == c.id).toList();
    final preview = items.isEmpty ? null : items.first;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Stack(children: [
          if (preview != null)
            Positioned(
              right: -6,
              bottom: -4,
              child: Opacity(
                opacity: 0.9,
                child: _thumb(preview.type, s.finalStage, s.finalStage, 62),
              ),
            ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Icon(_categoryIcons[c.icon] ?? Icons.category, color: Colors.white, size: 18),
            ),
            const Spacer(),
            TranslatableText(
                text: c.name,
                showToggle: false,
                maxLines: 2,
                style: GoogleFonts.outfit(
                    fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A))),
            Text('${items.length} ${_l.getText('city_items')}',
                style: GoogleFonts.readexPro(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          ]),
        ]),
      ),
    );
  }

  Widget _catalogItem(BuildContext ctx, CityState s, BuildingDef d) {
    final affordable = s.coins >= d.cost;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _thumb(d.type, s.finalStage, s.finalStage, 72),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: TranslatableText(
                    text: d.name,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const Icon(Icons.monetization_on, color: _gold, size: 16),
              const SizedBox(width: 2),
              Text('${d.cost}', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 4),
            _proCon(Icons.thumb_up_alt_outlined, const Color(0xFF2D6A4F), d.pros),
            _proCon(Icons.thumb_down_alt_outlined, const Color(0xFFB91C1C), d.cons),
            if (_impactText(d.stats).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(_impactText(d.stats),
                    style: GoogleFonts.readexPro(fontSize: 11, fontWeight: FontWeight.w600,
                        color: const Color(0xFF4B5563))),
              ),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              for (final k in _indicatorOrder)
                if ((d.effects[k] ?? 0) != 0)
                  _effectChip(_indicatorIcons[k]!,
                      '${d.effects[k]! > 0 ? '+' : ''}${d.effects[k]}',
                      _indicatorColors[k]!),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: affordable ? () => Navigator.pop(ctx, d.type) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(affordable
                    ? _l.getText('city_build')
                    : _l.getText('city_not_enough')),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _proCon(IconData icon, Color color, String text) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Expanded(
            child: TranslatableText(
                text: text,
                showToggle: false,
                style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF374151))),
          ),
        ]),
      );

  void _showBuildingInfo(CityState s, CityBuilding b) {
    final d = s.defFor(b.type);
    if (d == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: Container(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.paddingOf(ctx).bottom + 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _thumb(b.type, b.stage, s.finalStage, 96),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, children: [
                TranslatableText(
                    text: d.name,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${_l.getText('city_stage_${b.stage.clamp(0, 3)}')} · ${b.stage}/${s.finalStage}',
                    style: GoogleFonts.readexPro(fontSize: 12, color: _primaryGreen,
                        fontWeight: FontWeight.w600)),
                if (b.stage < s.finalStage)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                        '${_l.getText('city_next_stage_in')} ${_remaining(s, b) ?? ''}\n'
                        '${_l.getText('city_grow_hint')}',
                        style: GoogleFonts.readexPro(fontSize: 11, color: const Color(0xFF6B7280))),
                  ),
                const SizedBox(height: 6),
                _proCon(Icons.thumb_up_alt_outlined, const Color(0xFF2D6A4F), d.pros),
                _proCon(Icons.thumb_down_alt_outlined, const Color(0xFFB91C1C), d.cons),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _openReportSheet() async {
    await showModalBottomSheet(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: false,
      context: context,
      builder: (context) => WebViewAware(
        child: Padding(
          padding: MediaQuery.viewInsetsOf(context),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.92,
            child: const CreatReportingsWidget(),
          ),
        ),
      ),
    );
  }

  // ── Crises (défi du jour raté) ─────────────────────────────────────────

  Widget _roundButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool active = false,
  }) =>
      Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: _model.busy ? null : onTap,
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: _glass.copyWith(
              color: active ? const Color(0xFF48CAE4) : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, size: 22, color: active ? Colors.white : _primaryGreen),
          ),
        ),
      );

  String _effectsText(Map<String, int> e) => [
        for (final k in _indicatorOrder)
          if ((e[k] ?? 0) != 0) '${_indicatorLabel(k)} ${e[k]! > 0 ? '+' : ''}${e[k]}',
      ].join(' · ');

  String _dayLabel(int day, {String format = 'd MMMM'}) => dateTimeFormat(
      format, city_api.dateOfDay(day), locale: Localizations.localeOf(context).languageCode);

  Widget _crisisBanner(city_api.CityCrisis c, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECEC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE63946)),
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 3)),
            ],
          ),
          child: Row(children: [
            Text(c.emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_l.getText('city_crisis').toUpperCase(),
                    style: GoogleFonts.readexPro(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        color: const Color(0xFFB42318), letterSpacing: 0.6)),
                TranslatableText(
                    text: c.title,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
                if (_effectsText(c.dailyEffects).isNotEmpty)
                  Text('${_effectsText(c.dailyEffects)} / ${_l.getText('city_crisis_per_day')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.readexPro(fontSize: 11, color: const Color(0xFFB42318))),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: const Color(0xFFE63946), borderRadius: BorderRadius.circular(10)),
              child: Text(_l.getText('city_crisis_tap'),
                  style: GoogleFonts.readexPro(
                      fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ]),
        ),
      ).animate(onPlay: (ctl) => ctl.repeat(reverse: true))
          .shimmer(duration: 2000.ms, color: Colors.white.withValues(alpha: 0.4));

  /// Fenêtre d'une crise : ce qui se passe, et comment la régler.
  Future<void> _openCrisisSheet(city_api.CityCrisis c) async {
    String? loading; // 'pay' | 'building'
    String? error;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          final coins = _model.cityState?.coins ?? 0;
          Future<void> resolve(bool byBuilding) async {
            setSheet(() {
              loading = byBuilding ? 'building' : 'pay';
              error = null;
            });
            try {
              final res = await city_api.resolveCityCrisis(c.key, byBuilding: byBuilding);
              safeSetState(() => _model.cityState = res);
              if (ctx.mounted) Navigator.pop(ctx);
              final done = res.resolved;
              _toast('${done?.emoji ?? c.emoji} ${_l.getText('city_crisis_resolved')} '
                  '${done?.text ?? c.fixText}');
            } catch (err) {
              setSheet(() {
                loading = null;
                error = err.toString();
              });
            }
          }

          final small = GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF374151));
          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${c.emoji} ${_l.getText('city_crisis')}',
                        style: GoogleFonts.readexPro(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: const Color(0xFFB42318))),
                  ),
                  _closeButton(() => Navigator.pop(ctx)),
                ]),
                const SizedBox(height: 4),
                TranslatableText(
                    text: c.title,
                    showToggle: false,
                    style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(_l.getText('city_crisis_cause').replaceAll('{d}', _dayLabel(c.day)),
                    style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
                const SizedBox(height: 10),
                TranslatableText(text: c.situation, style: small),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                        c.buildingName != null
                            ? _l.getText('city_crisis_hits').replaceAll('{b}', c.buildingName!)
                            : _l.getText('city_crisis_citywide'),
                        style: GoogleFonts.readexPro(
                            fontSize: 13, fontWeight: FontWeight.w600,
                            color: const Color(0xFFB42318))),
                    if (_effectsText(c.dailyEffects).isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('${_effectsText(c.dailyEffects)} ${_l.getText('city_crisis_per_day')}',
                          style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFB42318))),
                    ],
                  ]),
                ),
                const SizedBox(height: 16),
                if (c.fixer != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: loading != null ? null : () => resolve(true),
                      icon: loading == 'building'
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.local_fire_department),
                      label: Text(_l.getText('city_crisis_send').replaceAll('{b}', c.fixer!),
                          style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: loading != null || coins < c.fixCost ? null : () => resolve(false),
                    icon: loading == 'pay'
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: _gold))
                        : const Icon(Icons.monetization_on, color: _gold),
                    label: Text(_l.getText('city_crisis_pay').replaceAll('{n}', '${c.fixCost}'),
                        style: GoogleFonts.readexPro(
                            fontWeight: FontWeight.w600, color: const Color(0xFF9C4A1A))),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(color: _gold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                if (coins < c.fixCost) ...[
                  const SizedBox(height: 4),
                  Text('${_l.getText('city_coins')} : $coins / ${c.fixCost}',
                      style: GoogleFonts.readexPro(fontSize: 11, color: const Color(0xFF6B7280))),
                ],
                if (c.fixer == null && c.fixBuildings.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('💡', style: TextStyle(fontSize: 15)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                          _l.getText('city_crisis_hint')
                              .replaceAll('{b}', c.fixBuildings.join(' / ')),
                          style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF374151))),
                    ),
                  ]),
                ],
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!,
                      style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFD62828))),
                ],
              ]),
            ),
          );
        }),
      ),
    );
  }

  // ── Mode vacances ──────────────────────────────────────────────────────

  Future<void> _openVacationSheet(CityState start) async {
    final v = start.vacation;
    // null = sans date de retour.
    final options = <int?>[
      null,
      for (final n in [3, 7, 14, v.maxLength])
        if (n <= v.left) n,
    ].toSet().toList();
    int? selected = options.length > 1 ? options[1] : null;
    var loading = false;
    String? error;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          final vac = _model.cityState?.vacation ?? v;
          Future<void> apply(bool on) async {
            setSheet(() {
              loading = true;
              error = null;
            });
            try {
              final res = await city_api.setCityVacation(on: on, days: on ? selected : null);
              safeSetState(() => _model.cityState = res);
              if (ctx.mounted) Navigator.pop(ctx);
              _toast(on ? _l.getText('city_vacation_started') : _l.getText('city_report_vacation_over'));
            } catch (err) {
              setSheet(() {
                loading = false;
                error = err.toString();
              });
            }
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('🏖️ ${_l.getText('city_vacation')}',
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  _closeButton(() => Navigator.pop(ctx)),
                ]),
                const SizedBox(height: 8),
                Text(_l.getText('city_vacation_desc'),
                    style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF374151))),
                const SizedBox(height: 6),
                Text(_l.getText('city_vacation_rule'),
                    style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F7FA),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_l.getText('city_vacation_left').replaceAll('{n}', '${vac.left}'),
                      style: GoogleFonts.readexPro(
                          fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF0E7490))),
                ),
                const SizedBox(height: 16),
                if (vac.active) ...[
                  Text(
                      '🏖️ ${_l.getText('city_vacation_on')}'
                      '${vac.endDay != null ? ' — ${_l.getText('city_vacation_until').replaceAll('{d}', _dayLabel(vac.endDay!))}' : ''}',
                      style: GoogleFonts.readexPro(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : () => apply(false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(_l.getText('city_vacation_stop'),
                          style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ] else if (vac.left <= 0)
                  Text(_l.getText('city_vacation_none_left'),
                      style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFFB42318)))
                else ...[
                  Text(_l.getText('city_vacation_duration'),
                      style: GoogleFonts.readexPro(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final o in options)
                      ChoiceChip(
                        label: Text(o == null
                            ? _l.getText('city_vacation_open')
                            : _l.getText('city_vacation_days').replaceAll('{n}', '$o')),
                        selected: selected == o,
                        selectedColor: const Color(0xFFB2EBF2),
                        onSelected: loading ? null : (_) => setSheet(() => selected = o),
                      ),
                  ]),
                  if (selected != null) ...[
                    const SizedBox(height: 8),
                    Text(
                        _l.getText('city_vacation_until')
                            .replaceAll('{d}', _dayLabel(start.today + selected! - 1)),
                        style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF6B7280))),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: loading ? null : () => apply(true),
                      icon: loading
                          ? const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.beach_access),
                      label: Text(_l.getText('city_vacation_start'),
                          style: GoogleFonts.readexPro(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0E7490),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!,
                      style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFD62828))),
                ],
              ]),
            ),
          );
        }),
      ),
    );
  }

  // ── Historique des défis ───────────────────────────────────────────────

  static const _statusColors = {
    'done': Color(0xFF52B788),
    'partial': Color(0xFFF4A261),
    'missed': Color(0xFFE63946),
    'vacation': Color(0xFF48CAE4),
  };

  String _statusLabel(String status) => _l.getText('city_history_$status');

  /// Jours réussis d'affilée (les jours de vacances ne cassent pas la série).
  int _streak(Map<int, city_api.CityHistoryDay> byDay, int today) {
    var d = byDay[today]?.status == 'done' ? today : today - 1;
    var n = 0;
    while (true) {
      final st = byDay[d]?.status;
      if (st == 'done') {
        n++;
      } else if (st != 'vacation') {
        break;
      }
      d--;
    }
    return n;
  }

  Future<void> _openHistorySheet(CityState s) async {
    final days = <int, city_api.CityHistoryDay>{};
    var loading = true;
    var hasMore = false;
    var started = false;
    String? error;
    final today = s.today;
    final loc = Localizations.localeOf(context).languageCode;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => WebViewAware(
        child: StatefulBuilder(builder: (ctx, setSheet) {
          Future<void> loadMore() async {
            setSheet(() {
              loading = true;
              error = null;
            });
            try {
              final oldest = days.isEmpty ? null : days.keys.reduce(math.min);
              final page = await city_api.getCityHistory(beforeDay: oldest);
              setSheet(() {
                for (final d in page.days) {
                  days[d.day] = d;
                }
                hasMore = page.hasMore;
                loading = false;
              });
            } catch (err) {
              setSheet(() {
                loading = false;
                error = err.toString();
              });
            }
          }

          if (!started) {
            started = true;
            Future.microtask(loadMore);
          }

          // Mois affichés : du mois courant au plus ancien chargé.
          final todayDate = city_api.dateOfDay(today);
          final oldestDay = days.isEmpty ? today : days.keys.reduce(math.min);
          final oldestDate = city_api.dateOfDay(oldestDay);
          final months = <DateTime>[];
          for (var m = DateTime.utc(todayDate.year, todayDate.month);
              !m.isBefore(DateTime.utc(oldestDate.year, oldestDate.month));
              m = DateTime.utc(m.year, m.month - 1)) {
            months.add(m);
          }
          final streak = _streak(days, today);
          // Initiales des jours de la semaine (lundi → dimanche).
          final weekdays = [
            for (var i = 0; i < 7; i++)
              DateFormat.E(loc).format(DateTime.utc(2024, 1, 1 + i)).substring(0, 1).toUpperCase()
          ];

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.9),
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(ctx).bottom + 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('📅 ${_l.getText('city_history_title')}',
                        style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  _closeButton(() => Navigator.pop(ctx)),
                ]),
                const SizedBox(height: 8),
                if (streak > 0)
                  Text(_l.getText('city_history_streak').replaceAll('{n}', '$streak'),
                      style: GoogleFonts.readexPro(
                          fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF9C4A1A))),
                const SizedBox(height: 8),
                // Légende.
                Wrap(spacing: 12, runSpacing: 6, children: [
                  for (final e in _statusColors.entries)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                          width: 10, height: 10,
                          decoration: BoxDecoration(color: e.value, shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      Text(_statusLabel(e.key),
                          style: GoogleFonts.readexPro(fontSize: 11, color: const Color(0xFF4B5563))),
                    ]),
                ]),
                const SizedBox(height: 12),
                if (!loading && days.isEmpty && error == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_l.getText('city_history_none'),
                        style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF6B7280))),
                  ),
                for (final m in months) ...[
                  Text(
                      toBeginningOfSentenceCase(DateFormat.yMMMM(loc).format(m)) ?? '',
                      style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _monthGrid(m, days, today, weekdays, s),
                  const SizedBox(height: 14),
                ],
                if (loading)
                  const Center(
                      child: Padding(
                    padding: EdgeInsets.all(12),
                    child: CircularProgressIndicator(color: _primaryGreen),
                  ))
                else if (hasMore)
                  Center(
                    child: TextButton(
                      onPressed: loadMore,
                      child: Text(_l.getText('city_history_more'),
                          style: GoogleFonts.readexPro(color: _primaryGreen, fontWeight: FontWeight.w600)),
                    ),
                  ),
                if (error != null)
                  Text(error!,
                      style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFFD62828))),
              ]),
            ),
          );
        }),
      ),
    );
  }

  Widget _monthGrid(DateTime month, Map<int, city_api.CityHistoryDay> days, int today,
      List<String> weekdays, CityState s) {
    final first = month.difference(DateTime.utc(1970)).inDays;
    final daysInMonth = DateTime.utc(month.year, month.month + 1).difference(month).inDays;
    final offset = month.weekday - 1; // lundi = 0
    final cells = <Widget>[
      for (final w in weekdays)
        Center(
            child: Text(w,
                style: GoogleFonts.readexPro(
                    fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF9CA3AF)))),
      for (var i = 0; i < offset; i++) const SizedBox.shrink(),
      for (var i = 0; i < daysInMonth; i++) _dayCell(first + i, i + 1, days, today, s),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: cells,
    );
  }

  Widget _dayCell(int day, int number, Map<int, city_api.CityHistoryDay> days, int today, CityState s) {
    final h = days[day];
    final isToday = day == today;
    final future = day > today;
    // Aujourd'hui : l'état du serveur est plus récent que l'historique.
    final status = isToday && s.answeredToday ? 'done' : (isToday ? null : h?.status);
    final color = status == null ? null : _statusColors[status];
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: future || (h == null && !isToday) ? null : () => _openHistoryDay(day, h, s),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color ?? (future ? Colors.transparent : const Color(0xFFF3F4F6)),
          shape: BoxShape.circle,
          border: isToday ? Border.all(color: _primaryGreen, width: 2) : null,
        ),
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Text('$number',
              style: GoogleFonts.readexPro(
                  fontSize: 12,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                  color: color != null
                      ? Colors.white
                      : (future ? const Color(0xFFD1D5DB) : const Color(0xFF4B5563)))),
          if (h?.crisisEmoji != null)
            Positioned(
              right: -6,
              top: -8,
              child: Text(h!.crisisEmoji!, style: const TextStyle(fontSize: 11)),
            ),
        ]),
      ),
    );
  }

  /// Détail d'un jour : statut, crise éventuelle, réponses données.
  Future<void> _openHistoryDay(int day, city_api.CityHistoryDay? h, CityState s) async {
    final isToday = day == s.today;
    final status = isToday && s.answeredToday ? 'done' : h?.status;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
            isToday
                ? _l.getText('city_history_today')
                : toBeginningOfSentenceCase(_dayLabel(day, format: 'EEEE d MMMM yyyy')) ?? '',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (status != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_statusColors[status] ?? Colors.grey).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_statusLabel(status),
                    style: GoogleFonts.readexPro(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: _statusColors[status] ?? Colors.grey)),
              ),
            if (h?.crisisTitle != null) ...[
              const SizedBox(height: 10),
              Text(
                  '${h!.crisisEmoji ?? ''} ${h.crisisTitle} — '
                  '${h.crisisResolved ? _l.getText('city_history_crisis_resolved') : _l.getText('city_history_crisis_active')}',
                  style: GoogleFonts.readexPro(fontSize: 13, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 10),
            if (h == null || h.answers.isEmpty)
              Text(_l.getText('city_history_empty'),
                  style: GoogleFonts.readexPro(fontSize: 13, color: const Color(0xFF6B7280)))
            else
              for (final a in h.answers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TranslatableText(
                        text: '${a.themeEmoji} ${a.title}'.trim(),
                        showToggle: false,
                        style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600)),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: TranslatableText(
                            text: '→ ${a.label}',
                            showToggle: false,
                            style: GoogleFonts.readexPro(fontSize: 12, color: const Color(0xFF374151))),
                      ),
                      Text(' +${a.coins} 🪙',
                          style: GoogleFonts.readexPro(
                              fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF9C4A1A))),
                    ]),
                  ]),
                ),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('OK', style: GoogleFonts.readexPro(color: _primaryGreen)),
          ),
        ],
      ),
    );
  }
}
