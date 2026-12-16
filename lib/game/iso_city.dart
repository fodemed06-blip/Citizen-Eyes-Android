import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Un bâtiment posé sur un terrain : type (voir city_content.js) et étape
/// de construction (0 terrain, 1 fondations, 2 structure, 3 terminé).
typedef IsoBuilding = ({String type, int stage});

/// Hauteur (en largeurs de case) de chaque bâtiment terminé : place la
/// jauge de chantier et dimensionne les vignettes.
const _kHeights = {
  'maisons': 0.75, 'petit_collectif': 0.85, 'immeuble': 1.5, 'tour': 2.15,
  'eco_quartier': 0.85, 'route': 0.6, 'parking': 0.5, 'rue_pietonne': 0.6,
  'piste_cyclable': 0.6, 'arret_bus': 0.6, 'tram': 0.55, 'borne_recharge': 0.5,
  'commerces': 0.85, 'marche': 0.55, 'supermarche': 0.65, 'bureaux': 1.2,
  'usine': 1.2, 'ecole': 0.65, 'hopital': 1.0, 'pompiers': 1.05, 'commissariat': 0.75,
  'parc': 0.65, 'jardin_partage': 0.45, 'aire_jeux': 0.55, 'stade': 0.5,
  'piscine': 0.5, 'port': 0.85, 'solaire': 0.45, 'eolienne': 1.6,
  'recyclage': 0.55,
};

// ═════════════════════════════════════════════════════════════════════════
// Géométrie du monde
// ═════════════════════════════════════════════════════════════════════════

/// Monde isométrique en « unités de terrain » (u, v) : un terrain = 1×1.
/// Les terrains sont groupés par blocs de 2×2, séparés par des rues, le tout
/// sur une île entourée d'une bande de nature (marge).
class CityWorld {
  CityWorld(this.count, {this.thumb = false, double? headroomFactor}) {
    final g = gridFor(count);
    cols = thumb ? 1 : g.$1;
    rows = thumb ? 1 : g.$2;
    margin = thumb ? 0.12 : 3.2;
    lotU = _starts(cols);
    lotV = _starts(rows);
    streetsU = thumb ? const [] : _streets(lotU);
    streetsV = thumb ? const [] : _streets(lotV);
    wu = lotU.last + 1 + (thumb ? 0 : sw) + margin;
    wv = lotV.last + 1 + (thumb ? 0 : sw) + margin;
    headroom = tw * (headroomFactor ?? (thumb ? 1.45 : 2.3));
    ox = wv * tw / 2;
    oy = headroom;
    width = (wu + wv) * tw / 2;
    height = headroom + (wu + wv) * th / 2 + (thumb ? 6 : depth + 6);
  }

  static const double tw = 96, th = 48, sw = 0.46, depth = 22;

  final int count;
  final bool thumb;
  late final int cols, rows;
  late final double margin, wu, wv, headroom, ox, oy, width, height;
  late final List<double> lotU, lotV, streetsU, streetsV;

  /// Colonnes / lignes de terrains pour [count] cases : un carré qui
  /// grandit d'une couronne à la fois (3×3, 4×4, 5×5…).
  static (int, int) gridFor(int count) {
    final side = math.max(1, math.sqrt(count).ceil());
    return (side, side);
  }

  /// Position (colonne, ligne) du terrain n°[slot]. Les terrains sont
  /// numérotés en couronnes à partir du coin : la couronne k ajoute la
  /// colonne k (lignes 0..k) puis la ligne k (colonnes 0..k-1). Un terrain
  /// garde donc sa place quand la ville s'agrandit.
  static (int, int) cellOf(int slot) {
    final k = math.sqrt(slot).floor();
    final j = slot - k * k;
    return j <= k ? (k, j) : (j - k - 1, k);
  }

  static int slotOfCell(int c, int r) {
    final k = math.max(c, r);
    return k * k + (c == k ? r : k + 1 + c);
  }

  List<double> _starts(int n) {
    final res = <double>[];
    var x = margin + (thumb ? 0 : sw);
    for (var i = 0; i < n; i++) {
      res.add(x);
      x += 1;
      if (!thumb && i.isOdd && i != n - 1) x += sw;
    }
    return res;
  }

  List<double> _streets(List<double> lots) => [
        margin,
        for (var i = 1; i < lots.length; i += 2)
          if (i != lots.length - 1) lots[i] + 1,
        lots.last + 1,
      ];

  /// Étendue (début, fin) du réseau de rues.
  double get streetMinU => streetsU.isEmpty ? 0 : streetsU.first;
  double get streetMaxU => streetsU.isEmpty ? 0 : streetsU.last + sw;
  double get streetMinV => streetsV.isEmpty ? 0 : streetsV.first;
  double get streetMaxV => streetsV.isEmpty ? 0 : streetsV.last + sw;

  /// Projection isométrique.
  Offset p(double u, double v) =>
      Offset(ox + (u - v) * tw / 2, oy + (u + v) * th / 2);

  /// Vecteurs écran de +1 u et +1 v.
  static const Offset eu = Offset(tw / 2, th / 2);
  static const Offset ev = Offset(-tw / 2, th / 2);

  int colOf(int slot) => cellOf(slot).$1;
  int rowOf(int slot) => cellOf(slot).$2;
  Offset lotCenter(int slot) =>
      p(lotU[colOf(slot)] + 0.5, lotV[rowOf(slot)] + 0.5);
  double lotDepth(int slot) => lotU[colOf(slot)] + lotV[rowOf(slot)] + 1;

  /// Terrain sous un point écran, ou null.
  int? slotAt(Offset pt) {
    final a = (pt.dx - ox) / (tw / 2), b = (pt.dy - oy) / (th / 2);
    final u = (a + b) / 2, v = (b - a) / 2;
    int? find(List<double> starts, double x) {
      for (var i = 0; i < starts.length; i++) {
        if (x >= starts[i] && x < starts[i] + 1) return i;
      }
      return null;
    }

    final c = find(lotU, u), r = find(lotV, v);
    if (c == null || r == null) return null;
    return slotOfCell(c, r);
  }

  /// Centre (u, v) de la zone construite.
  Offset get cityCenterUV => Offset(
      (streetMinU + streetMaxU) / 2 + (thumb ? wu / 2 : 0),
      (streetMinV + streetMaxV) / 2 + (thumb ? wv / 2 : 0));

  /// Largeur écran de la zone construite.
  double get cityWidthPx =>
      ((streetMaxU - streetMinU) + (streetMaxV - streetMinV)) * tw / 2;
}

/// Ce qui circule dans la ville (piloté par les caractéristiques du
/// serveur) : nombre de voitures, niveau de trafic en %, bus, trams, vélos,
/// piétons.
/// Ambiance de la ville : la pollution voile le ciel et l'île, fait sortir
/// des fumées ; une ville propre a des oiseaux.
class IsoAtmosphere {
  const IsoAtmosphere({this.pollution = 0});
  final int pollution;

  /// 0 (air pur) → 1 (très pollué).
  double get smog => ((pollution - 15) / 70).clamp(0.0, 1.0);
  bool get smoky => pollution >= 40;
  bool get clean => pollution < 25;
}

class IsoTraffic {
  const IsoTraffic({
    this.cars = 6,
    this.trafic = 30,
    this.buses = 0,
    this.trams = 0,
    this.bikes = 0,
    this.walkers = 0,
  });
  final int cars, trafic, buses, trams, bikes, walkers;

  bool get jammed => trafic >= 90;
  bool get busy => trafic >= 50;
}

// ═════════════════════════════════════════════════════════════════════════
// Widget plein écran
// ═════════════════════════════════════════════════════════════════════════

/// Ville façon SimCity BuildIt : île plein écran, rues, voitures, bâtiments
/// qui poussent. Déplacement et zoom au doigt. Tout est dessiné en code.
class IsoCityMap extends StatefulWidget {
  const IsoCityMap({
    super.key,
    required this.count,
    required this.unlocked,
    required this.buildings,
    this.finalStage = 3,
    this.onTapSlot,
    this.topInset = 0,
    this.bottomInset = 0,
    this.labels = const {},
    this.traffic = const IsoTraffic(),
    this.atmosphere = const IsoAtmosphere(),
    this.hazards = const {},
    this.cityHazards = const {},
  });

  /// Pollution visible (voile, fumées, oiseaux).
  final IsoAtmosphere atmosphere;

  /// Crises qui touchent un bâtiment : terrain → dessin (fire, flood, storm).
  final Map<int, String> hazards;

  /// Crises qui touchent toute la ville : crime, blackout, sickness,
  /// drought, storm.
  final Set<String> cityHazards;

  /// Texte affiché au-dessus d'un chantier (compte à rebours).
  final Map<int, String> labels;

  /// Circulation à animer.
  final IsoTraffic traffic;

  final int count;
  final int unlocked;
  final Map<int, IsoBuilding> buildings;
  final int finalStage;
  final void Function(int slot)? onTapSlot;

  /// Zones masquées par l'interface (en-tête, barre du bas) : la ville est
  /// centrée dans l'espace restant.
  final double topInset, bottomInset;

  @override
  State<IsoCityMap> createState() => _IsoCityMapState();
}

class _IsoCityMapState extends State<IsoCityMap> with TickerProviderStateMixin {
  late final AnimationController _clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 40))
        ..repeat();
  final Map<int, AnimationController> _grow = {};
  final _transform = TransformationController();
  Size? _fittedFor;
  int? _fittedCount;

  @override
  void initState() {
    super.initState();
    var i = 0;
    for (final slot in widget.buildings.keys) {
      _startGrow(slot, delay: Duration(milliseconds: 120 * i++));
    }
  }

  @override
  void didUpdateWidget(covariant IsoCityMap old) {
    super.didUpdateWidget(old);
    widget.buildings.forEach((slot, b) {
      final prev = old.buildings[slot];
      if (prev == null || prev.stage != b.stage || prev.type != b.type) {
        _startGrow(slot);
      }
    });
  }

  void _startGrow(int slot, {Duration delay = Duration.zero}) {
    final c = _grow.putIfAbsent(
        slot,
        () => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 1200)));
    c.value = 0;
    Future.delayed(delay, () {
      if (mounted) c.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _clock.dispose();
    for (final c in _grow.values) {
      c.dispose();
    }
    _transform.dispose();
    super.dispose();
  }

  /// Cadre initial : la zone construite occupe la largeur de l'écran.
  void _fit(Size viewport, CityWorld world) {
    if (_fittedFor == viewport && _fittedCount == widget.count) return;
    _fittedFor = viewport;
    _fittedCount = widget.count;
    final usableH = viewport.height - widget.topInset - widget.bottomInset;
    final s = (viewport.width * 0.98 / world.cityWidthPx).clamp(0.35, 1.6);
    final c = world.cityCenterUV;
    final center = world.p(c.dx, c.dy).translate(0, -CityWorld.tw * 0.25);
    final target = Offset(viewport.width / 2, widget.topInset + usableH / 2);
    _transform.value = Matrix4.identity()
      ..translateByDouble(target.dx - center.dx * s, target.dy - center.dy * s, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final world = CityWorld(widget.count);
    return LayoutBuilder(builder: (context, constraints) {
      final viewport = Size(constraints.maxWidth, constraints.maxHeight);
      _fit(viewport, world);
      final smog = widget.atmosphere.smog;
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(const Color(0xFF7ECBE6), const Color(0xFFA8A18E), smog)!,
              Color.lerp(const Color(0xFF3F9CC4), const Color(0xFF6E7468), smog)!,
            ],
          ),
        ),
        child: InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: 0.3,
          maxScale: 2.5,
          boundaryMargin: EdgeInsets.all(CityWorld.tw * 2),
          child: GestureDetector(
            onTapUp: widget.onTapSlot == null
                ? null
                : (d) {
                    final slot = world.slotAt(d.localPosition);
                    if (slot != null && slot < widget.count) {
                      widget.onTapSlot!(slot);
                    }
                  },
            child: SizedBox(
              width: world.width,
              height: world.height,
              child: Stack(children: [
                // Sol, rues, nature : couche statique mise en cache.
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _GroundPainter(
                        world: world,
                        count: widget.count,
                        unlocked: widget.unlocked,
                        built: widget.buildings.keys.toSet(),
                      ),
                    ),
                  ),
                ),
                // Bâtiments, voitures, bulles : couche animée.
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_clock, ..._grow.values]),
                    builder: (context, _) => CustomPaint(
                      painter: _CityPainter(
                        world: world,
                        count: widget.count,
                        unlocked: widget.unlocked,
                        buildings: widget.buildings,
                        finalStage: widget.finalStage,
                        clock: _clock.value,
                        labels: widget.labels,
                        traffic: widget.traffic,
                        atmosphere: widget.atmosphere,
                        hazards: widget.hazards,
                        cityHazards: widget.cityHazards,
                        grow: {
                          for (final e in _grow.entries) e.key: e.value.value
                        },
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
    });
  }
}

/// Vignette d'un seul bâtiment (catalogue, fiche).
class IsoBuildingThumb extends StatelessWidget {
  const IsoBuildingThumb({
    super.key,
    required this.type,
    required this.stage,
    this.finalStage = 3,
    this.width = 80,
  });

  final String type;
  final int stage, finalStage;
  final double width;

  @override
  Widget build(BuildContext context) {
    final world = CityWorld(1,
        thumb: true, headroomFactor: math.max(0.8, (_kHeights[type] ?? 0.6) + 0.1));
    final scale = width / world.width;
    return SizedBox(
      width: width,
      height: world.height * scale,
      child: FittedBox(
        child: SizedBox(
          width: world.width,
          height: world.height,
          child: TweenAnimationBuilder<double>(
            key: ValueKey('$type-$stage'),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            builder: (context, t, _) => CustomPaint(
              painter: _GroundPainter(
                  world: world, count: 1, unlocked: 1, built: const {0}),
              foregroundPainter: _CityPainter(
                world: world,
                count: 1,
                unlocked: 1,
                buildings: {0: (type: type, stage: stage)},
                finalStage: finalStage,
                clock: 0,
                grow: {0: t},
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════
// Palette et primitives
// ═════════════════════════════════════════════════════════════════════════

class _C {
  static const grass = Color(0xFF8FD06A);
  static const grassDark = Color(0xFF7BBF58);
  static const grassLight = Color(0xFFA5DC80);
  static const sand = Color(0xFFF0DFA8);
  static const dirtL = Color(0xFFB98A5A);
  static const dirtR = Color(0xFF9A6E44);
  static const asphalt = Color(0xFF5E646C);
  static const sidewalk = Color(0xFFDCD6C8);
  static const lot = Color(0xFFE6E0D2);
  static const lotEmpty = Color(0xFFA9DB86);
  static const locked = Color(0xFF7FB35C);
  static const wood = Color(0xFF9C6644);
  static const water = Color(0xFF5FB4D9);
}

mixin _IsoDraw {
  CityWorld get world;

  Paint fill(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  Path poly(List<Offset> pts) => Path()..addPolygon(pts, true);

  Color shade(Color c, double k) =>
      k >= 0 ? Color.lerp(c, Colors.white, k)! : Color.lerp(c, Colors.black, -k)!;

  /// Losange au sol centré sur [c] (demi-tailles en unités u / v).
  Path diamond(Offset c, double hu, double hv) => poly([
        c - CityWorld.eu * hu - CityWorld.ev * hv,
        c + CityWorld.eu * hu - CityWorld.ev * hv,
        c + CityWorld.eu * hu + CityWorld.ev * hv,
        c - CityWorld.eu * hu + CityWorld.ev * hv,
      ]);

  /// Rectangle au sol en coordonnées monde.
  Path rectUV(double u1, double v1, double u2, double v2) => poly([
        world.p(u1, v1),
        world.p(u2, v1),
        world.p(u2, v2),
        world.p(u1, v2),
      ]);

  /// Boîte posée au sol en [c]. Renvoie ses coins au sol.
  BoxPts box(Canvas canvas, Offset c, double hu, double hv, double h, Color color,
      {Color? top}) {
    final n = c - CityWorld.eu * hu - CityWorld.ev * hv;
    final e = c + CityWorld.eu * hu - CityWorld.ev * hv;
    final s = c + CityWorld.eu * hu + CityWorld.ev * hv;
    final w = c - CityWorld.eu * hu + CityWorld.ev * hv;
    final up = Offset(0, -h);
    canvas.drawPath(poly([w, s, s + up, w + up]), fill(color));
    canvas.drawPath(poly([s, e, e + up, s + up]), fill(shade(color, -0.2)));
    canvas.drawPath(
        poly([n + up, e + up, s + up, w + up]), fill(top ?? shade(color, 0.22)));
    return BoxPts(n, e, s, w, h);
  }

  /// Quadrilatère sur une face verticale a→b de hauteur h (fractions u, v).
  void faceQuad(Canvas canvas, Offset a, Offset b, double h, double u1, double u2,
      double v1, double v2, Color color) {
    Offset at(double u, double v) => Offset.lerp(a, b, u)! + Offset(0, -h * v);
    canvas.drawPath(poly([at(u1, v1), at(u2, v1), at(u2, v2), at(u1, v2)]), fill(color));
  }

  /// Grille de fenêtres sur les deux faces visibles d'une boîte.
  void windows(Canvas canvas, BoxPts p, int cols, int rows, Color color,
      {double vMin = 0.0, double vMax = 1.0}) {
    for (final (a, b, k) in [(p.w, p.s, 0.0), (p.s, p.e, -0.18)]) {
      for (var i = 0; i < cols; i++) {
        for (var j = 0; j < rows; j++) {
          final u1 = (i * 3 + 1) / (cols * 3 + 1), u2 = (i * 3 + 3) / (cols * 3 + 1);
          final span = vMax - vMin;
          final v1 = vMin + span * (j * 3 + 1) / (rows * 3 + 1);
          final v2 = vMin + span * (j * 3 + 3) / (rows * 3 + 1);
          faceQuad(canvas, a, b, p.h, u1, u2, v1, v2, shade(color, k));
        }
      }
    }
  }

  /// Ombre douce au sol, décalée vers la droite.
  void groundShadow(Canvas canvas, Offset c, double hu, double hv, double h) {
    final off = Offset(math.min(h * 0.35, 12), math.min(h * 0.08, 4));
    canvas.drawPath(
        diamond(c + off, hu + 0.04, hv + 0.04),
        Paint()
          ..color = const Color(0x2A000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
  }

  void pine(Canvas canvas, Offset c, double s) {
    final u = CityWorld.tw * s;
    canvas.drawOval(Rect.fromCenter(center: c.translate(u * 0.06, 0), width: u * 0.3, height: u * 0.12),
        fill(const Color(0x22000000)));
    box(canvas, c, 0.025 * s, 0.025 * s, u * 0.1, _C.wood);
    for (var i = 0; i < 3; i++) {
      final base = c.translate(0, -u * (0.08 + i * 0.13));
      final w = u * (0.17 - i * 0.04), h = u * 0.22;
      final top = base.translate(0, -h);
      canvas.drawPath(poly([base.translate(-w, 0), base.translate(0, w * 0.35), top]),
          fill(const Color(0xFF52B788)));
      canvas.drawPath(poly([base.translate(0, w * 0.35), base.translate(w, 0), top]),
          fill(const Color(0xFF2D6A4F)));
    }
  }

  void roundTree(Canvas canvas, Offset c, double s, {Color? color}) {
    final u = CityWorld.tw * s;
    final col = color ?? const Color(0xFF40916C);
    canvas.drawOval(Rect.fromCenter(center: c.translate(u * 0.08, 0), width: u * 0.34, height: u * 0.13),
        fill(const Color(0x22000000)));
    box(canvas, c, 0.025 * s, 0.025 * s, u * 0.14, _C.wood);
    final crown = c.translate(0, -u * 0.25);
    canvas.drawCircle(crown, u * 0.14, fill(col));
    canvas.drawCircle(crown.translate(u * 0.05, u * 0.04), u * 0.09, fill(shade(col, -0.15)));
    canvas.drawCircle(crown.translate(-u * 0.04, -u * 0.05), u * 0.07, fill(shade(col, 0.25)));
  }

  /// Ellipse au sol (cercle en perspective) de rayon r (px horizontaux).
  void groundCircle(Canvas canvas, Offset c, double r, Paint paint) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(1, 0.5);
    canvas.drawCircle(Offset.zero, r, paint);
    canvas.restore();
  }
}

class BoxPts {
  BoxPts(this.n, this.e, this.s, this.w, this.h);
  final Offset n, e, s, w;
  final double h;
}

// ═════════════════════════════════════════════════════════════════════════
// Couche statique : île, nature, rues, terrains
// ═════════════════════════════════════════════════════════════════════════

class _GroundPainter extends CustomPainter with _IsoDraw {
  _GroundPainter({
    required this.world,
    required this.count,
    required this.unlocked,
    required this.built,
  });

  @override
  final CityWorld world;
  final int count, unlocked;
  final Set<int> built;

  @override
  void paint(Canvas canvas, Size size) {
    final w = world;
    if (!w.thumb) {
      _island(canvas);
      _streets(canvas);
    }
    _lots(canvas);
    if (!w.thumb) _nature(canvas);
  }

  void _island(Canvas canvas) {
    final w = world;
    final l = w.p(0, w.wv), b = w.p(w.wu, w.wv), r = w.p(w.wu, 0);
    const down = Offset(0, CityWorld.depth);
    // Falaise de terre côté avant.
    canvas.drawPath(poly([l, b, b + down, l + down]), fill(_C.dirtL));
    canvas.drawPath(poly([b, r, r + down, b + down]), fill(_C.dirtR));
    // Plage puis herbe.
    canvas.drawPath(rectUV(0, 0, w.wu, w.wv), fill(_C.sand));
    canvas.drawPath(rectUV(0.45, 0.45, w.wu - 0.45, w.wv - 0.45), fill(_C.grass));
    // Variations d'herbe.
    final rnd = math.Random(3);
    for (var i = 0; i < (w.wu * w.wv * 0.9).round(); i++) {
      final c = w.p(0.7 + rnd.nextDouble() * (w.wu - 1.4), 0.7 + rnd.nextDouble() * (w.wv - 1.4));
      groundCircle(canvas, c, CityWorld.tw * (0.15 + rnd.nextDouble() * 0.3),
          fill((i.isEven ? _C.grassLight : _C.grassDark).withValues(alpha: 0.45)));
    }
  }

  void _streets(Canvas canvas) {
    final w = world;
    const sw = CityWorld.sw, side = 0.07;
    final u0 = w.streetMinU, u1 = w.streetMaxU, v0 = w.streetMinV, v1 = w.streetMaxV;
    // Trottoirs.
    for (final s in w.streetsU) {
      canvas.drawPath(rectUV(s - side, v0 - side, s + sw + side, v1 + side), fill(_C.sidewalk));
    }
    for (final s in w.streetsV) {
      canvas.drawPath(rectUV(u0 - side, s - side, u1 + side, s + sw + side), fill(_C.sidewalk));
    }
    // Chaussée.
    for (final s in w.streetsU) {
      canvas.drawPath(rectUV(s, v0, s + sw, v1), fill(_C.asphalt));
    }
    for (final s in w.streetsV) {
      canvas.drawPath(rectUV(u0, s, u1, s + sw), fill(_C.asphalt));
    }
    // Lignes blanches (hors carrefours) et passages piétons.
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.6;
    bool inCross(List<double> streets, double x) =>
        streets.any((s) => x > s - 0.05 && x < s + sw + 0.05);
    for (final s in w.streetsU) {
      final mid = s + sw / 2;
      for (var v = v0; v < v1; v += 0.36) {
        if (inCross(w.streetsV, v) || inCross(w.streetsV, v + 0.16)) continue;
        canvas.drawLine(w.p(mid, v), w.p(mid, v + 0.16), dash);
      }
    }
    for (final s in w.streetsV) {
      final mid = s + sw / 2;
      for (var u = u0; u < u1; u += 0.36) {
        if (inCross(w.streetsU, u) || inCross(w.streetsU, u + 0.16)) continue;
        canvas.drawLine(w.p(u, mid), w.p(u + 0.16, mid), dash);
      }
    }
    final zebra = fill(Colors.white.withValues(alpha: 0.8));
    for (final su in w.streetsU) {
      for (final sv in w.streetsV) {
        for (var k = 0; k < 4; k++) {
          final a = su + 0.04 + k * 0.11;
          canvas.drawPath(rectUV(a, sv + sw + 0.02, a + 0.06, sv + sw + 0.12), zebra);
          canvas.drawPath(rectUV(su + sw + 0.02, sv + 0.04 + k * 0.11, su + sw + 0.12, sv + 0.1 + k * 0.11), zebra);
        }
      }
    }
  }

  void _lots(Canvas canvas) {
    final w = world;
    for (var slot = 0; slot < w.cols * w.rows; slot++) {
      final u = w.lotU[w.colOf(slot)], v = w.lotV[w.rowOf(slot)];
      final Color color;
      if (slot >= count) {
        color = _C.grass;
      } else if (slot >= unlocked) {
        color = _C.locked;
      } else if (built.contains(slot)) {
        color = _C.lot;
      } else {
        color = _C.lotEmpty;
      }
      if (w.thumb) {
        final c = w.lotCenter(slot);
        canvas.drawPath(diamond(c + const Offset(0, 4), 0.5, 0.5), fill(_C.dirtR));
      }
      // Bordure de trottoir puis terrain.
      canvas.drawPath(rectUV(u, v, u + 1, v + 1), fill(shade(_C.sidewalk, -0.05)));
      canvas.drawPath(rectUV(u + 0.05, v + 0.05, u + 0.95, v + 0.95), fill(color));
      if (slot >= unlocked && slot < count) {
        // Clôture des terrains verrouillés.
        final post = fill(const Color(0xFFF5F0E6));
        for (var k = 0; k <= 4; k++) {
          for (final pt in [w.p(u + 0.1 + k * 0.2, v + 0.9), w.p(u + 0.9, v + 0.1 + k * 0.2)]) {
            canvas.drawRect(Rect.fromLTWH(pt.dx - 1, pt.dy - 7, 2, 7), post);
          }
        }
        final rail = Paint()
          ..color = const Color(0xFFF5F0E6)
          ..strokeWidth = 1.2;
        canvas.drawLine(w.p(u + 0.1, v + 0.9).translate(0, -5), w.p(u + 0.9, v + 0.9).translate(0, -5), rail);
        canvas.drawLine(w.p(u + 0.9, v + 0.1).translate(0, -5), w.p(u + 0.9, v + 0.9).translate(0, -5), rail);
      }
    }
  }

  void _nature(Canvas canvas) {
    final w = world;
    final rnd = math.Random(11);
    final trees = <(double, double, int, double)>[];
    bool inCity(double u, double v) =>
        u > w.streetMinU - 0.25 && u < w.streetMaxU + 0.25 &&
        v > w.streetMinV - 0.25 && v < w.streetMaxV + 0.25;
    final n = ((w.wu + w.wv) * 11).round();
    for (var i = 0; i < n; i++) {
      final u = 0.7 + rnd.nextDouble() * (w.wu - 1.4);
      final v = 0.7 + rnd.nextDouble() * (w.wv - 1.4);
      if (inCity(u, v)) continue;
      trees.add((u, v, rnd.nextInt(3), 0.55 + rnd.nextDouble() * 0.45));
    }
    trees.sort((a, b) => (a.$1 + a.$2).compareTo(b.$1 + b.$2));
    for (final (u, v, kind, s) in trees) {
      final c = w.p(u, v);
      if (kind == 0) {
        pine(canvas, c, s);
      } else {
        roundTree(canvas, c, s,
            color: kind == 1 ? const Color(0xFF40916C) : const Color(0xFF6A994E));
      }
    }
    // Rochers sur la plage.
    for (var i = 0; i < 14; i++) {
      final t = rnd.nextDouble();
      final c = i.isEven ? w.p(t * w.wu, w.wv - 0.22) : w.p(w.wu - 0.22, t * w.wv);
      groundCircle(canvas, c, 4 + rnd.nextDouble() * 4, fill(const Color(0xFFB8B0A0)));
    }
  }

  @override
  bool shouldRepaint(covariant _GroundPainter old) =>
      old.count != count ||
      old.unlocked != unlocked ||
      old.built.length != built.length ||
      !old.built.containsAll(built);
}

// ═════════════════════════════════════════════════════════════════════════
// Couche animée : bâtiments, voitures, bulles
// ═════════════════════════════════════════════════════════════════════════

class _CityPainter extends CustomPainter with _IsoDraw {
  _CityPainter({
    required this.world,
    required this.count,
    required this.unlocked,
    required this.buildings,
    required this.finalStage,
    required this.clock,
    required this.grow,
    this.labels = const {},
    this.traffic = const IsoTraffic(),
    this.atmosphere = const IsoAtmosphere(),
    this.hazards = const {},
    this.cityHazards = const {},
  });

  @override
  final CityWorld world;
  final IsoAtmosphere atmosphere;
  final Map<int, String> hazards;
  final Set<String> cityHazards;
  final int count, unlocked, finalStage;
  final Map<int, IsoBuilding> buildings;
  final double clock;
  final Map<int, double> grow;
  final Map<int, String> labels;
  final IsoTraffic traffic;

  @override
  void paint(Canvas canvas, Size size) {
    final w = world;
    // Éléments triés par profondeur (u + v) : bâtiments et voitures.
    final items = <(double, void Function())>[];
    buildings.forEach((slot, b) {
      if (slot >= w.cols * w.rows) return;
      items.add((w.lotDepth(slot), () => _building(canvas, slot, b)));
    });
    if (!w.thumb) {
      for (final car in _cars()) {
        items.add((car.$1 + car.$2, () => _car(canvas, car)));
      }
      for (final m in _movers()) {
        items.add((m.$1 + m.$2, () => _mover(canvas, m)));
      }
    }
    items.sort((a, b) => a.$1.compareTo(b.$1));
    for (final it in items) {
      it.$2();
    }
    if (!w.thumb) {
      _atmosphere(canvas, size);
      _hazards(canvas, size);
      _bubbles(canvas);
    }
  }

  // ── Crises (défis ratés) ───────────────────────────────────────────────

  void _hazards(Canvas canvas, Size size) {
    final w = world;
    // Crises qui touchent toute la ville : une teinte et quelques signes.
    for (final h in cityHazards) {
      switch (h) {
        case 'blackout':
          canvas.drawRect(Offset.zero & size, fill(const Color(0xFF0B1320).withValues(alpha: 0.38)));
          break;
        case 'sickness':
          canvas.drawRect(Offset.zero & size, fill(const Color(0xFF7FB069).withValues(alpha: 0.16)));
          break;
        case 'drought':
          canvas.drawRect(Offset.zero & size, fill(const Color(0xFFE9C46A).withValues(alpha: 0.22)));
          break;
        case 'storm':
          _rain(canvas, size);
          break;
        case 'crime':
          canvas.drawRect(Offset.zero & size, fill(const Color(0xFF2B2D42).withValues(alpha: 0.14)));
          // Gyrophares qui clignotent au-dessus de quelques bâtiments.
          var i = 0;
          for (final slot in buildings.keys) {
            if (i++ % 3 != 0) continue;
            final top = w.lotCenter(slot).translate(0, -CityWorld.tw * ((_kHeights[buildings[slot]!.type] ?? 0.6) + 0.2));
            final on = ((clock * 40 + slot * 0.37) % 1.0) < 0.5;
            canvas.drawCircle(top, 7, fill((on ? const Color(0xFFE63946) : const Color(0xFF1D6FB8)).withValues(alpha: 0.85)));
            canvas.drawCircle(top, 14, fill((on ? const Color(0xFFE63946) : const Color(0xFF1D6FB8)).withValues(alpha: 0.2)));
          }
          break;
      }
    }
    // Crises qui touchent un bâtiment.
    hazards.forEach((slot, h) {
      if (slot >= w.cols * w.rows) return;
      final c = w.lotCenter(slot);
      final height = CityWorld.tw * (_kHeights[buildings[slot]?.type] ?? 0.6);
      switch (h) {
        case 'fire':
          _fire(canvas, c, height, slot);
          break;
        case 'flood':
          _flood(canvas, slot);
          break;
        case 'storm':
          _stormCloud(canvas, c.translate(0, -height - 30), slot);
          break;
      }
      // Panneau d'alerte au-dessus du bâtiment.
      final bob = math.sin(clock * 2 * math.pi * 16 + slot) * 2.5;
      final p = c.translate(0, -height - (h == 'storm' ? 62 : 26) + bob);
      canvas.drawCircle(p.translate(0, 2), 12, fill(const Color(0x33000000)));
      canvas.drawCircle(p, 12, fill(const Color(0xFFD62828)));
      final tp = TextPainter(
        text: const TextSpan(
            text: '!',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p.translate(-tp.width / 2, -tp.height / 2));
    });
  }

  void _fire(Canvas canvas, Offset c, double height, int slot) {
    // Fumée noire qui monte.
    for (var i = 0; i < 4; i++) {
      final t = (clock * 8 + i / 4 + slot * 0.17) % 1.0;
      canvas.drawCircle(c.translate(-6 + t * 20, -height * 0.6 - t * 70), 6 + t * 16,
          fill(const Color(0xFF3A3A3A).withValues(alpha: (1 - t) * 0.55)));
    }
    // Flammes qui dansent.
    final flames = [
      (const Offset(-14, 0), 1.0, const Color(0xFFE85D04)),
      (const Offset(10, 4), 0.8, const Color(0xFFF48C06)),
      (const Offset(-2, -6), 1.25, const Color(0xFFDC2F02)),
      (const Offset(-4, -2), 0.7, const Color(0xFFFFBA08)),
    ];
    for (final (i, (off, scale, color)) in flames.indexed) {
      final flicker = 1 + math.sin(clock * 2 * math.pi * 90 + i * 1.7) * 0.15;
      final base = c.translate(off.dx, off.dy - height * 0.25);
      final h = 34 * scale * flicker, wd = 11 * scale;
      final path = Path()
        ..moveTo(base.dx - wd, base.dy)
        ..quadraticBezierTo(base.dx - wd, base.dy - h * 0.6, base.dx, base.dy - h)
        ..quadraticBezierTo(base.dx + wd, base.dy - h * 0.6, base.dx + wd, base.dy)
        ..close();
      canvas.drawPath(path, fill(color.withValues(alpha: 0.92)));
    }
    canvas.drawCircle(c.translate(0, -height * 0.25), 30,
        fill(const Color(0xFFFFBA08).withValues(alpha: 0.12)));
  }

  void _flood(Canvas canvas, int slot) {
    final w = world;
    final u0 = w.lotU[w.colOf(slot)] - 0.15, v0 = w.lotV[w.rowOf(slot)] - 0.15;
    final quad = Path()
      ..moveTo(w.p(u0, v0).dx, w.p(u0, v0).dy)
      ..lineTo(w.p(u0 + 1.3, v0).dx, w.p(u0 + 1.3, v0).dy)
      ..lineTo(w.p(u0 + 1.3, v0 + 1.3).dx, w.p(u0 + 1.3, v0 + 1.3).dy)
      ..lineTo(w.p(u0, v0 + 1.3).dx, w.p(u0, v0 + 1.3).dy)
      ..close();
    canvas.drawPath(quad, fill(const Color(0xFF3F88C5).withValues(alpha: 0.55)));
    final c = w.lotCenter(slot);
    final ripple = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < 3; i++) {
      final t = (clock * 10 + i / 3) % 1.0;
      ripple.color = Colors.white.withValues(alpha: (1 - t) * 0.7);
      canvas.drawOval(Rect.fromCenter(
          center: c.translate((i - 1) * 18.0, (i - 1) * 6.0), width: 10 + t * 34, height: 5 + t * 17), ripple);
    }
  }

  void _stormCloud(Canvas canvas, Offset p, int slot) {
    final drift = math.sin(clock * 2 * math.pi * 6 + slot) * 4;
    final cloud = fill(const Color(0xFF5C677D));
    for (final (dx, dy, r) in [(-16.0, 4.0, 12.0), (0.0, -2.0, 16.0), (17.0, 4.0, 12.0), (5.0, 8.0, 12.0)]) {
      canvas.drawCircle(p.translate(dx + drift, dy), r, cloud);
    }
    final rain = Paint()
      ..color = const Color(0xFF8ECAE6)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final t = (clock * 30 + i / 6) % 1.0;
      final x = p.dx + drift - 20 + i * 8;
      final y = p.dy + 16 + t * 30;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 7), rain);
    }
    // Éclair de temps en temps.
    if ((clock * 12 + slot * 0.3) % 1.0 < 0.06) {
      final bolt = Path()
        ..moveTo(p.dx + drift + 2, p.dy + 12)
        ..lineTo(p.dx + drift - 6, p.dy + 28)
        ..lineTo(p.dx + drift + 1, p.dy + 28)
        ..lineTo(p.dx + drift - 5, p.dy + 44);
      canvas.drawPath(bolt, Paint()
        ..color = const Color(0xFFFFE066)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5);
    }
  }

  void _rain(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, fill(const Color(0xFF2B3A55).withValues(alpha: 0.18)));
    final rain = Paint()
      ..color = const Color(0xFFBFD7EA).withValues(alpha: 0.5)
      ..strokeWidth = 1.2;
    for (var i = 0; i < 70; i++) {
      final x = (i * 97.0) % size.width;
      final y = ((clock * 40 + i * 0.137) % 1.0) * size.height;
      canvas.drawLine(Offset(x, y), Offset(x - 4, y + 12), rain);
    }
  }

  // ── Voitures ───────────────────────────────────────────────────────────

  /// Voies de circulation : (position fixe, début, fin, roule selon u ?,
  /// sens inverse ?) pour un décalage [off] dans la largeur de la rue.
  List<(double, double, double, bool, bool)> _lanes(double off, {bool both = true}) {
    final w = world;
    return [
      for (final s in w.streetsU) ...[
        (s + CityWorld.sw * off, w.streetMinV, w.streetMaxV, false, false),
        if (both) (s + CityWorld.sw * (1 - off), w.streetMinV, w.streetMaxV, false, true),
      ],
      for (final s in w.streetsV) ...[
        (s + CityWorld.sw * off, w.streetMinU, w.streetMaxU, true, true),
        if (both) (s + CityWorld.sw * (1 - off), w.streetMinU, w.streetMaxU, true, false),
      ],
    ];
  }

  /// Position le long d'une voie. [speed] entier : l'animation boucle sans
  /// à-coup quand l'horloge recommence.
  (double, double) _along((double, double, double, bool, bool) lane, int speed, double phase) {
    final (fixed, from, to, alongU, reverse) = lane;
    var t = (clock * speed + phase) % 1.0;
    if (reverse) t = 1 - t;
    final x = from + t * (to - from);
    return alongU ? (x, fixed) : (fixed, x);
  }

  /// (u, v, roule selon u ?, couleur). Plus il y a de voitures, plus elles
  /// sont nombreuses ; en embouteillage elles roulent au pas, collées.
  List<(double, double, bool, Color)> _cars() {
    const colors = [
      Color(0xFFE63946), Color(0xFF2A9D8F), Color(0xFFF4A261),
      Color(0xFF457B9D), Color(0xFFFFFFFF), Color(0xFF6D597A),
    ];
    final lanes = _lanes(0.3);
    if (lanes.isEmpty) return const [];
    final speed = traffic.jammed ? 1 : (traffic.busy ? 2 : 3);
    final perLane = (traffic.cars / lanes.length).ceil();
    final cars = <(double, double, bool, Color)>[];
    var k = 0;
    for (var l = 0; l < lanes.length && k < traffic.cars; l++) {
      // Écart entre voitures : réparties sur la voie, ou en file si bouchon.
      final gap = traffic.jammed ? 0.045 : 1.0 / math.max(1, perLane);
      final phase = l * 0.37;
      for (var j = 0; j < perLane && k < traffic.cars; j++, k++) {
        final (u, v) = _along(lanes[l], speed, phase + j * gap);
        cars.add((u, v, lanes[l].$4, colors[k % colors.length]));
      }
    }
    return cars;
  }

  /// Autres usagers : (u, v, roule selon u ?, genre). Genre : 0 bus, 1 tram,
  /// 2 vélo, 3 piéton.
  List<(double, double, bool, int)> _movers() {
    final out = <(double, double, bool, int)>[];
    final road = _lanes(0.7, both: false);
    for (var i = 0; i < traffic.buses && road.isNotEmpty; i++) {
      final lane = road[(i * 2 + 1) % road.length];
      final (u, v) = _along(lane, 1, i * 0.5 + 0.2);
      out.add((u, v, lane.$4, 0));
    }
    if (traffic.trams > 0 && road.isNotEmpty) {
      final lane = road.first;
      for (var i = 0; i < traffic.trams; i++) {
        final (u, v) = _along((lane.$1 - CityWorld.sw * 0.2, lane.$2, lane.$3, lane.$4, lane.$5), 1, i * 0.5);
        out.add((u, v, lane.$4, 1));
      }
    }
    final edge = _lanes(0.08);
    for (var i = 0; i < traffic.bikes && edge.isNotEmpty; i++) {
      final lane = edge[(i * 3) % edge.length];
      final (u, v) = _along(lane, 2, i * 0.29);
      out.add((u, v, lane.$4, 2));
    }
    final walk = _lanes(-0.12);
    for (var i = 0; i < traffic.walkers && walk.isNotEmpty; i++) {
      final lane = walk[(i * 5) % walk.length];
      final (u, v) = _along(lane, 1, i * 0.23 + 0.1);
      out.add((u, v, lane.$4, 3));
    }
    return out;
  }

  void _mover(Canvas canvas, (double, double, bool, int) m) {
    final (u, v, alongU, kind) = m;
    final c = world.p(u, v);
    switch (kind) {
      case 0: // Bus
        final hu = alongU ? 0.24 : 0.07, hv = alongU ? 0.07 : 0.24;
        canvas.drawPath(diamond(c.translate(3, 1), hu, hv), fill(const Color(0x30000000)));
        final p = box(canvas, c, hu, hv, 11, const Color(0xFFFFB703));
        windows(canvas, p, 4, 1, const Color(0xFF8ECAE6), vMin: 0.45, vMax: 0.9);
        break;
      case 1: // Tram
        final hu = alongU ? 0.42 : 0.07, hv = alongU ? 0.07 : 0.42;
        canvas.drawPath(diamond(c.translate(3, 1), hu, hv), fill(const Color(0x30000000)));
        final p = box(canvas, c, hu, hv, 12, Colors.white);
        windows(canvas, p, 6, 1, const Color(0xFF8ECAE6), vMin: 0.45, vMax: 0.9);
        faceQuad(canvas, p.w, p.s, p.h, 0, 1, 0.05, 0.3, const Color(0xFF2A9D8F));
        faceQuad(canvas, p.s, p.e, p.h, 0, 1, 0.05, 0.3, const Color(0xFF21867A));
        break;
      case 2: // Vélo
        _bike(canvas, c);
        break;
      default: // Piéton
        const colors = [Color(0xFFE76F51), Color(0xFF457B9D), Color(0xFF2A9D8F), Color(0xFF6D597A)];
        _person(canvas, c, colors[(u * 7 + v * 13).floor() % colors.length], small: true);
    }
  }

  void _car(Canvas canvas, (double, double, bool, Color) car) {
    final (u, v, alongU, color) = car;
    final c = world.p(u, v);
    final hu = alongU ? 0.13 : 0.065, hv = alongU ? 0.065 : 0.13;
    canvas.drawPath(diamond(c.translate(3, 1), hu, hv), fill(const Color(0x30000000)));
    box(canvas, c, hu, hv, 7, color);
    box(canvas, c.translate(0, -7), hu * 0.6, hv * 0.6, 4, shade(color, 0.1),
        top: const Color(0xFFBFE3F2));
    if (traffic.jammed) {
      final back = alongU ? c - CityWorld.eu * hu : c - CityWorld.ev * hv;
      final blink = math.sin(clock * 2 * math.pi * 30) > -0.3;
      if (blink) {
        canvas.drawCircle(back.translate(0, -4), 2.2, fill(const Color(0xFFFF1744)));
      }
      // Gaz d'échappement.
      final seed = (u * 13 + v * 7);
      final t = (clock * 12 + seed) % 1.0;
      canvas.drawCircle(back - (alongU ? CityWorld.eu : CityWorld.ev) * (0.08 * t) + Offset(0, -2 - t * 8),
          2 + t * 4, fill(const Color(0xFF9E9E9E).withValues(alpha: (1 - t) * 0.55)));
      // Klaxon de temps en temps.
      final honk = (clock * 20 + seed * 0.37) % 1.0;
      if (honk < 0.12 && seed.floor() % 3 == 0) {
        final p = c.translate(0, -22);
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 18, height: 13),
            const Radius.circular(6));
        canvas.drawRRect(r, fill(Colors.white));
        final tp = TextPainter(
          text: const TextSpan(
              text: '!!',
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFFD62828))),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  // ── Ambiance : pollution et ville propre ───────────────────────────────

  static const _smokyTypes = {'usine', 'port', 'immeuble', 'tour', 'bureaux', 'supermarche'};

  void _atmosphere(Canvas canvas, Size size) {
    final a = atmosphere;
    final w = world;
    // Panaches de fumée sur les bâtiments qui polluent.
    if (a.smoky) {
      final strength = ((a.pollution - 40) / 60).clamp(0.2, 1.0);
      buildings.forEach((slot, b) {
        if (b.stage < finalStage || !_smokyTypes.contains(b.type) || b.type == 'usine') return;
        final top = w.lotCenter(slot).translate(0, -CityWorld.tw * ((_kHeights[b.type] ?? 0.6) - 0.15));
        for (var i = 0; i < 3; i++) {
          final t = (clock * 6 + i / 3 + slot * 0.13) % 1.0;
          canvas.drawCircle(top.translate(t * 16, -t * 40), 5 + t * 13,
              fill(const Color(0xFF7D7566).withValues(alpha: (1 - t) * 0.65 * strength)));
        }
      });
    }
    // Voile de pollution sur toute la ville, avec des nappes qui dérivent.
    if (a.smog > 0) {
      canvas.drawRect(Offset.zero & size,
          fill(const Color(0xFF8A7F66).withValues(alpha: 0.32 * a.smog)));
      final haze = Paint()
        ..color = const Color(0xFF9B9178).withValues(alpha: 0.28 * a.smog)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
      for (var i = 0; i < 5; i++) {
        final x = ((clock * (i.isEven ? 1 : -1) + i * 0.21) % 1.0) * size.width;
        final y = size.height * (0.25 + i * 0.12);
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: size.width * 0.5, height: 70), haze);
      }
    }
    // Ville propre : des oiseaux traversent le ciel.
    if (a.clean) {
      final bird = Paint()
        ..color = const Color(0xFF2B2D42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final t = (clock * 3 + i * 0.25) % 1.0;
        final x = -40 + t * (size.width + 80);
        final y = w.headroom * 0.35 + i * 22 + math.sin(t * math.pi * 6 + i) * 6;
        final flap = math.sin(clock * 2 * math.pi * 60 + i) * 3;
        final p = Offset(x, y);
        canvas.drawLine(p.translate(-6, -2 - flap), p, bird);
        canvas.drawLine(p, p.translate(6, -2 - flap), bird);
      }
    }
  }

  // ── Bulles ─────────────────────────────────────────────────────────────

  void _bubbles(Canvas canvas) {
    final w = world;
    final bob = math.sin(clock * 2 * math.pi * 16) * 2.5;
    for (var slot = 0; slot < math.min(count, unlocked); slot++) {
      final b = buildings[slot];
      final c = w.lotCenter(slot);
      if (b == null) {
        // Terrain libre : bulle « + ».
        final p = c.translate(0, -22 + bob);
        canvas.drawCircle(p.translate(0, 2), 12, fill(const Color(0x33000000)));
        canvas.drawCircle(p, 12, fill(Colors.white));
        final plus = Paint()
          ..color = const Color(0xFF2D6A4F)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(p.translate(-5, 0), p.translate(5, 0), plus);
        canvas.drawLine(p.translate(0, -5), p.translate(0, 5), plus);
      } else if (b.stage < finalStage) {
        // Chantier : jauge de progression.
        final p = c.translate(0, -CityWorld.tw * (_kHeights[b.type] ?? 0.6) + bob);
        final label = labels[slot];
        TextPainter? tp;
        if (label != null) {
          tp = TextPainter(
            text: TextSpan(
              text: label,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
        }
        final boxH = tp == null ? 16.0 : 30.0;
        final boxW = math.max(46.0, (tp?.width ?? 0) + 14);
        final r = RRect.fromRectAndRadius(
            Rect.fromCenter(center: p.translate(0, tp == null ? 0 : -7), width: boxW, height: boxH),
            const Radius.circular(8));
        canvas.drawRRect(r.shift(const Offset(0, 2)), fill(const Color(0x33000000)));
        canvas.drawRRect(r, fill(Colors.white));
        for (var i = 0; i < finalStage; i++) {
          final seg = RRect.fromRectAndRadius(
              Rect.fromLTWH(p.dx - 19 + i * 13.0, p.dy - 4, 11, 8), const Radius.circular(3));
          canvas.drawRRect(
              seg, fill(i < b.stage ? const Color(0xFFF4A261) : const Color(0xFFE5E7EB)));
        }
        tp?.paint(canvas, p.translate(-tp.width / 2, -20));
      }
    }
    // Terrains à acheter : pancarte « à vendre » avec une pièce.
    for (var slot = unlocked; slot < count; slot++) {
      final base = w.lotCenter(slot).translate(0, -2);
      canvas.drawLine(base, base.translate(0, -18),
          Paint()..color = _C.wood..strokeWidth = 2);
      final panel = RRect.fromRectAndRadius(
          Rect.fromCenter(center: base.translate(0, -24 + bob * 0.4), width: 26, height: 15),
          const Radius.circular(3));
      canvas.drawRRect(panel.shift(const Offset(0, 2)), fill(const Color(0x33000000)));
      canvas.drawRRect(panel, fill(const Color(0xFFFFD166)));
      final coin = panel.center;
      canvas.drawCircle(coin.translate(-5, 0), 4.5, fill(const Color(0xFFF4A261)));
      final plus = Paint()
        ..color = const Color(0xFF9C4A1A)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(coin.translate(3, 0), coin.translate(9, 0), plus);
      canvas.drawLine(coin.translate(6, -3), coin.translate(6, 3), plus);
    }
  }

  // ── Bâtiments ──────────────────────────────────────────────────────────

  void _building(Canvas canvas, int slot, IsoBuilding b) {
    final c = world.lotCenter(slot);
    final raw = grow[slot] ?? 1.0;
    final g = Curves.elasticOut.transform(raw.clamp(0.0, 1.0));
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(g.clamp(0.0, 1.2));
    canvas.translate(-c.dx, -c.dy);
    if (b.stage >= finalStage) {
      _finished(canvas, c, b.type);
    } else {
      _site(canvas, c, b.type, b.stage);
    }
    canvas.restore();
    if (raw < 1) _sparkles(canvas, c, raw);
  }

  void _sparkles(Canvas canvas, Offset c, double t) {
    final rnd = math.Random(c.dx.toInt() * 31 + c.dy.toInt());
    for (var i = 0; i < 10; i++) {
      final a = rnd.nextDouble() * 2 * math.pi;
      final d = CityWorld.tw * (0.2 + 0.4 * t);
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d * 0.5 - CityWorld.th * 1.2 * t);
      canvas.drawCircle(p, 3.5 * (1 - t) + 0.5,
          fill((i.isEven ? Colors.white : const Color(0xFFFFD166))
              .withValues(alpha: (1 - t).clamp(0.0, 1.0))));
    }
  }

  /// Chantier : on voit le bâtiment final en transparence.
  void _site(Canvas canvas, Offset c, String type, int stage) {
    const u = CityWorld.tw;
    canvas.drawPath(diamond(c, 0.42, 0.42), fill(const Color(0xFFC9935F)));
    // Barrières orange.
    final posts = [
      c - CityWorld.eu * 0.42 - CityWorld.ev * 0.42,
      c + CityWorld.eu * 0.42 - CityWorld.ev * 0.42,
      c + CityWorld.eu * 0.42 + CityWorld.ev * 0.42,
      c - CityWorld.eu * 0.42 + CityWorld.ev * 0.42,
    ];
    final tape = Paint()
      ..color = const Color(0xFFF77F00)
      ..strokeWidth = 1.6;
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(posts[i].translate(0, -6), posts[(i + 1) % 4].translate(0, -6), tape);
    }
    for (final p in posts) {
      canvas.drawRect(Rect.fromLTWH(p.dx - 1.2, p.dy - 9, 2.4, 9), fill(const Color(0xFFF5F0E6)));
    }
    if (stage >= 1) box(canvas, c, 0.36, 0.36, u * 0.05, const Color(0xFFC4C9CF));
    // Bâtiment final en transparence.
    canvas.saveLayer(null, Paint()..color = const Color(0x8CFFFFFF));
    _finished(canvas, c, type, ghost: true);
    canvas.restore();
    if (stage >= 2) {
      final h = u * 0.6;
      final base = c.translate(0, -u * 0.05);
      final pts = [
        base - CityWorld.eu * 0.32 - CityWorld.ev * 0.32,
        base + CityWorld.eu * 0.32 - CityWorld.ev * 0.32,
        base + CityWorld.eu * 0.32 + CityWorld.ev * 0.32,
        base - CityWorld.eu * 0.32 + CityWorld.ev * 0.32,
      ];
      final beam = Paint()
        ..color = const Color(0xFF6C7A89)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (final lvl in [0.0, 0.33, 0.66, 1.0]) {
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(pts[i].translate(0, -h * lvl), pts[(i + 1) % 4].translate(0, -h * lvl), beam);
        }
      }
      for (final p in pts) {
        canvas.drawLine(p, p.translate(0, -h), beam);
      }
      // Grue.
      final crane = Paint()
        ..color = const Color(0xFFF4A261)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final mast = pts[1];
      final top = mast.translate(0, -h * 1.5);
      canvas.drawLine(mast, top, crane);
      canvas.drawLine(top - CityWorld.eu * 0.15, top + CityWorld.ev * 0.8, crane);
      final hook = top + CityWorld.ev * 0.6;
      canvas.drawLine(hook, hook.translate(0, h * 0.4),
          Paint()..color = const Color(0xFF495057)..strokeWidth = 1);
      canvas.drawRect(Rect.fromCenter(center: hook.translate(0, h * 0.45), width: 8, height: 5),
          fill(const Color(0xFF8D99AE)));
    }
  }

  void _finished(Canvas canvas, Offset c, String type, {bool ghost = false}) {
    const u = CityWorld.tw;
    const eu = CityWorld.eu, ev = CityWorld.ev;
    switch (type) {
      case 'maisons':
        // Deux maisons à toit à deux pans, haie et arbre.
        final a = c - eu * 0.17 - ev * 0.14, b = c + eu * 0.17 + ev * 0.15;
        if (!ghost) {
          groundShadow(canvas, a, 0.17, 0.14, u * 0.4);
          groundShadow(canvas, b, 0.16, 0.15, u * 0.45);
        }
        _gableHouse(canvas, a, 0.17, 0.14, u * 0.24, u * 0.16,
            const Color(0xFFFFE8D6), const Color(0xFFD1495B));
        _gableHouse(canvas, b, 0.16, 0.15, u * 0.28, u * 0.17,
            const Color(0xFFF1FAEE), const Color(0xFF3D5A80));
        if (!ghost) {
          roundTree(canvas, c - eu * 0.3 + ev * 0.3, 0.75);
          box(canvas, c + eu * 0.0 + ev * 0.42, 0.42, 0.03, u * 0.06, const Color(0xFF52B788));
        }
        break;
      case 'immeuble':
        if (!ghost) groundShadow(canvas, c, 0.3, 0.3, u * 1.3);
        final p = box(canvas, c, 0.3, 0.3, u * 1.3, const Color(0xFFA3B1C6));
        windows(canvas, p, 3, 9, const Color(0xFFFFF3B0), vMin: 0.1, vMax: 0.97);
        faceQuad(canvas, p.w, p.s, p.h, 0.08, 0.92, 0.0, 0.08, const Color(0xFF7FC8D6));
        faceQuad(canvas, p.s, p.e, p.h, 0.08, 0.92, 0.0, 0.08, const Color(0xFF65A8B5));
        final roof = c.translate(0, -u * 1.3);
        box(canvas, roof - eu * 0.08, 0.1, 0.1, u * 0.08, const Color(0xFF7B8AA3));
        canvas.drawLine(roof + eu * 0.15, roof + eu * 0.15 + Offset(0, -u * 0.3),
            Paint()..color = const Color(0xFF495057)..strokeWidth = 1.5);
        canvas.drawCircle(roof + eu * 0.15 + Offset(0, -u * 0.3), 2.5, fill(const Color(0xFFE63946)));
        break;
      case 'commerces':
        if (!ghost) groundShadow(canvas, c, 0.38, 0.32, u * 0.5);
        final p = box(canvas, c, 0.38, 0.32, u * 0.5, const Color(0xFFFFF1E6));
        for (final (a, b) in [(p.w, p.s), (p.s, p.e)]) {
          faceQuad(canvas, a, b, p.h, 0.06, 0.94, 0.05, 0.42, const Color(0xFF8ECAE6));
          for (var i = 0; i < 7; i++) {
            faceQuad(canvas, a, b, p.h, i / 7, (i + 1) / 7, 0.44, 0.56,
                i.isEven ? const Color(0xFFE63946) : Colors.white);
          }
          for (var i = 0; i < 3; i++) {
            faceQuad(canvas, a, b, p.h, 0.1 + i * 0.3, 0.3 + i * 0.3, 0.66, 0.88, const Color(0xFFBDE0FE));
          }
        }
        final top = c.translate(0, -u * 0.5);
        box(canvas, top - ev * 0.12, 0.26, 0.04, u * 0.12, const Color(0xFFE63946));
        box(canvas, top + eu * 0.2 + ev * 0.14, 0.06, 0.06, u * 0.05, const Color(0xFFB0B7C3));
        break;
      case 'route':
        // Rond-point fleuri avec voitures qui tournent.
        groundCircle(canvas, c, u * 0.36, fill(_C.asphalt));
        groundCircle(canvas, c, u * 0.36,
            Paint()
              ..color = _C.sidewalk
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3);
        groundCircle(canvas, c, u * 0.16, fill(const Color(0xFF74C69D)));
        if (!ghost) {
          for (var i = 0; i < 2; i++) {
            final a = clock * 2 * math.pi * 6 + i * math.pi;
            final pc = c + Offset(math.cos(a) * u * 0.26, math.sin(a) * u * 0.13);
            box(canvas, pc, 0.07, 0.07, 6, i == 0 ? const Color(0xFFE63946) : const Color(0xFFFFB703));
          }
          roundTree(canvas, c, 0.6, color: const Color(0xFF52B788));
        }
        break;
      case 'piste_cyclable':
        canvas.drawPath(diamond(c, 0.42, 0.42), fill(const Color(0xFF95D5B2)));
        groundCircle(canvas, c, u * 0.32,
            Paint()
              ..color = const Color(0xFF2A9D8F)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7);
        if (!ghost) {
          for (var i = 0; i < 2; i++) {
            final a = clock * 2 * math.pi * 4 + i * math.pi;
            _bike(canvas, c + Offset(math.cos(a) * u * 0.32, math.sin(a) * u * 0.16));
          }
          pine(canvas, c - ev * 0.05, 0.6);
          roundTree(canvas, c + eu * 0.36 - ev * 0.3, 0.6);
          box(canvas, c - eu * 0.3 + ev * 0.34, 0.12, 0.02, u * 0.06, const Color(0xFF6C757D));
        }
        break;
      case 'arret_bus':
        canvas.drawPath(diamond(c + ev * 0.12, 0.44, 0.2), fill(_C.asphalt));
        if (!ghost) groundShadow(canvas, c - ev * 0.26, 0.38, 0.14, u * 0.3);
        final depot = box(canvas, c - ev * 0.26, 0.38, 0.14, u * 0.32, const Color(0xFFCDE7F0));
        faceQuad(canvas, depot.w, depot.s, depot.h, 0.15, 0.85, 0.0, 0.7, const Color(0xFF7A8794));
        box(canvas, c.translate(0, -u * 0.32) - ev * 0.26, 0.4, 0.16, u * 0.03, const Color(0xFF1D3557));
        final bus = box(canvas, c + ev * 0.14, 0.32, 0.1, u * 0.18, const Color(0xFFFFB703));
        windows(canvas, bus, 5, 1, const Color(0xFF8ECAE6), vMin: 0.4, vMax: 0.95);
        // Abri voyageurs.
        final shelter = c + eu * 0.0 + ev * 0.38;
        for (final dx in [-0.16, 0.16]) {
          box(canvas, shelter + eu * dx, 0.012, 0.012, u * 0.2, const Color(0xFF1D3557));
        }
        box(canvas, shelter.translate(0, -u * 0.2), 0.2, 0.06, u * 0.025, const Color(0xFF1D3557));
        break;
      case 'parc':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFF74C69D)));
        canvas.drawPath(diamond(c, 0.44, 0.06), fill(const Color(0xFFEADBC8)));
        canvas.drawPath(diamond(c, 0.06, 0.44), fill(const Color(0xFFEADBC8)));
        groundCircle(canvas, c + eu * 0.22 + ev * 0.2, u * 0.12, fill(const Color(0xFF6EC6E6)));
        groundCircle(canvas, c, u * 0.08, fill(const Color(0xFFB8C0CC)));
        groundCircle(canvas, c.translate(0, -3), u * 0.05, fill(const Color(0xFF8ED1F0)));
        if (!ghost) {
          roundTree(canvas, c - eu * 0.26 - ev * 0.26, 1.0);
          pine(canvas, c + eu * 0.26 - ev * 0.26, 0.9);
          roundTree(canvas, c - eu * 0.26 + ev * 0.24, 0.8, color: const Color(0xFF6A994E));
          box(canvas, c + eu * 0.28 + ev * 0.02, 0.08, 0.03, u * 0.05, _C.wood);
        } else {
          box(canvas, c - eu * 0.26 - ev * 0.26, 0.1, 0.1, u * 0.35, const Color(0xFF40916C));
        }
        break;
      case 'port':
        canvas.drawPath(diamond(c + ev * 0.2, 0.44, 0.24), fill(_C.water));
        final wave = Paint()
          ..color = Colors.white.withValues(alpha: 0.6)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        for (final o in [(-0.3, 0.32), (0.18, 0.36), (0.3, 0.1)]) {
          final p = c + eu * o.$1 + ev * o.$2;
          final d = math.sin(clock * 2 * math.pi * 10 + o.$1 * 9) * 2;
          canvas.drawLine(p.translate(d, 0), p.translate(d, 0) + eu * 0.1, wave);
        }
        box(canvas, c - ev * 0.24, 0.44, 0.2, u * 0.06, const Color(0xFFB0A898));
        // Conteneurs empilés.
        final q = c.translate(0, -u * 0.06) - ev * 0.28;
        box(canvas, q - eu * 0.24, 0.12, 0.08, u * 0.1, const Color(0xFFE76F51));
        box(canvas, q - eu * 0.24 + const Offset(0, -u * 0.1), 0.12, 0.08, u * 0.1, const Color(0xFF2A9D8F));
        box(canvas, q + eu * 0.02, 0.12, 0.08, u * 0.1, const Color(0xFF457B9D));
        // Grue portique.
        final crane = Paint()
          ..color = const Color(0xFFF77F00)
          ..strokeWidth = 3;
        final l1 = q + eu * 0.28, l2 = q + eu * 0.28 + ev * 0.3;
        canvas.drawLine(l1, l1.translate(0, -u * 0.7), crane);
        canvas.drawLine(l2, l2.translate(0, -u * 0.7), crane);
        canvas.drawLine(l1.translate(0, -u * 0.7) - ev * 0.2, l2.translate(0, -u * 0.7) + ev * 0.25, crane);
        // Bateau qui tangue.
        if (!ghost) {
          final boat = c + ev * 0.24 + eu * 0.05 + Offset(0, math.sin(clock * 2 * math.pi * 8) * 1.5);
          box(canvas, boat, 0.3, 0.09, u * 0.08, const Color(0xFF1D3557));
          box(canvas, boat.translate(0, -u * 0.08) - eu * 0.12, 0.09, 0.07, u * 0.1, Colors.white);
          box(canvas, boat.translate(0, -u * 0.08) + eu * 0.08, 0.1, 0.07, u * 0.07, const Color(0xFFE76F51));
        }
        break;
      default:
        _finishedMore(canvas, c, type, ghost);
    }
  }

  /// Autres bâtiments du catalogue (logement, transports, travail,
  /// services, loisirs, énergie).
  void _finishedMore(Canvas canvas, Offset c, String type, bool ghost) {
    const u = CityWorld.tw;
    const eu = CityWorld.eu, ev = CityWorld.ev;
    final white = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.2;
    switch (type) {
      // ── Logement ──
      case 'petit_collectif':
        if (!ghost) groundShadow(canvas, c, 0.34, 0.3, u * 0.6);
        final p = box(canvas, c, 0.34, 0.3, u * 0.6, const Color(0xFFE9C46A));
        windows(canvas, p, 3, 3, const Color(0xFFFFF8E1), vMin: 0.08, vMax: 0.95);
        for (final v in [0.36, 0.68]) {
          faceQuad(canvas, p.w, p.s, p.h, 0.04, 0.96, v, v + 0.035, const Color(0xFFB5838D));
          faceQuad(canvas, p.s, p.e, p.h, 0.04, 0.96, v, v + 0.035, const Color(0xFF9D6B75));
        }
        box(canvas, c.translate(0, -u * 0.6), 0.36, 0.32, u * 0.03, const Color(0xFFD4A373));
        if (!ghost) roundTree(canvas, c + eu * 0.38 + ev * 0.38, 0.5);
        break;
      case 'tour':
        if (!ghost) groundShadow(canvas, c, 0.24, 0.24, u * 1.9);
        final p = box(canvas, c, 0.24, 0.24, u * 1.9, const Color(0xFF5FA8D3),
            top: const Color(0xFF9AD1EE));
        for (var i = 0; i < 14; i++) {
          final v = 0.04 + i * 0.068;
          faceQuad(canvas, p.w, p.s, p.h, 0, 1, v, v + 0.012, const Color(0xFF3A7CA5));
          faceQuad(canvas, p.s, p.e, p.h, 0, 1, v, v + 0.012, const Color(0xFF2C6283));
        }
        faceQuad(canvas, p.w, p.s, p.h, 0.12, 0.22, 0.05, 0.98, Colors.white.withValues(alpha: 0.25));
        final roof = c.translate(0, -u * 1.9);
        box(canvas, roof, 0.14, 0.14, u * 0.1, const Color(0xFF3A7CA5));
        canvas.drawLine(roof.translate(0, -u * 0.1), roof.translate(0, -u * 0.4),
            Paint()..color = const Color(0xFF495057)..strokeWidth = 2);
        canvas.drawCircle(roof.translate(0, -u * 0.4), 3,
            fill(Color.lerp(const Color(0xFFE63946), Colors.white,
                (math.sin(clock * 2 * math.pi * 30) + 1) / 2)!));
        break;
      case 'eco_quartier':
        final a = c - eu * 0.17 - ev * 0.12, b = c + eu * 0.17 + ev * 0.2;
        if (!ghost) {
          groundShadow(canvas, a, 0.16, 0.2, u * 0.55);
          groundShadow(canvas, b, 0.18, 0.13, u * 0.38);
        }
        final pa = box(canvas, a, 0.16, 0.2, u * 0.55, const Color(0xFFF1E3D3),
            top: const Color(0xFF74C69D));
        windows(canvas, pa, 2, 3, const Color(0xFFBDE0FE), vMin: 0.08, vMax: 0.95);
        final pb = box(canvas, b, 0.18, 0.13, u * 0.38, const Color(0xFFDDB892),
            top: const Color(0xFF74C69D));
        windows(canvas, pb, 2, 2, const Color(0xFFBDE0FE), vMin: 0.1, vMax: 0.9);
        final ta = a.translate(0, -u * 0.55);
        _solarPanel(canvas, ta - ev * 0.06, 0.1);
        if (!ghost) {
          roundTree(canvas, c + eu * 0.32 - ev * 0.3, 0.6);
          roundTree(canvas, c - eu * 0.34 + ev * 0.32, 0.55, color: const Color(0xFF6A994E));
        }
        break;

      // ── Routes et transports ──
      case 'parking':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(_C.asphalt));
        for (var i = 0; i <= 4; i++) {
          final t = -0.4 + i * 0.2;
          canvas.drawLine(c + eu * t - ev * 0.42, c + eu * t - ev * 0.1, white);
          canvas.drawLine(c + eu * t + ev * 0.1, c + eu * t + ev * 0.42, white);
        }
        if (!ghost) {
          const cols = [Color(0xFFE63946), Color(0xFF2A9D8F), Color(0xFFF4A261),
              Color(0xFF457B9D), Color(0xFFFFFFFF), Color(0xFF6D597A)];
          final spots = [(-0.3, -0.26, 0), (-0.1, -0.26, 1), (0.3, -0.26, 2),
              (-0.3, 0.26, 3), (0.1, 0.26, 4), (0.3, 0.26, 5)];
          for (final (a, b, k) in spots) {
            _parkedCar(canvas, c + eu * a + ev * b, cols[k]);
          }
        }
        _sign(canvas, c - eu * 0.44 + ev * 0.44, const Color(0xFF1D6FB8), 'P');
        break;
      case 'rue_pietonne':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFFE9DCC9)));
        final grid = Paint()
          ..color = const Color(0x22000000)
          ..strokeWidth = 0.8;
        for (var i = 1; i < 6; i++) {
          final t = -0.44 + i * 0.147;
          canvas.drawLine(c + eu * t - ev * 0.44, c + eu * t + ev * 0.44, grid);
          canvas.drawLine(c - eu * 0.44 + ev * t, c + eu * 0.44 + ev * t, grid);
        }
        for (final o in [(-0.3, -0.3), (0.3, -0.3)]) {
          final p = c + eu * o.$1 + ev * o.$2;
          box(canvas, p, 0.06, 0.06, u * 0.06, const Color(0xFFB0A898));
          if (!ghost) roundTree(canvas, p.translate(0, -u * 0.06), 0.55);
        }
        box(canvas, c - eu * 0.14, 0.1, 0.03, u * 0.05, _C.wood);
        _lamp(canvas, c + eu * 0.18 - ev * 0.05);
        if (!ghost) {
          final t = clock * 6 % 1.0;
          _person(canvas, c + eu * (-0.35 + 0.7 * t) + ev * 0.15, const Color(0xFFE76F51));
          _person(canvas, c + eu * (0.35 - 0.7 * t) + ev * 0.28, const Color(0xFF457B9D));
          _person(canvas, c + ev * (-0.3 + 0.6 * ((clock * 4 + 0.5) % 1.0)) - eu * 0.05,
              const Color(0xFF2A9D8F));
        }
        for (final o in [(-0.3, 0.3), (0.3, 0.3)]) {
          final p = c + eu * o.$1 + ev * o.$2;
          box(canvas, p, 0.06, 0.06, u * 0.06, const Color(0xFFB0A898));
          if (!ghost) roundTree(canvas, p.translate(0, -u * 0.06), 0.5, color: const Color(0xFF6A994E));
        }
        break;
      case 'tram':
        box(canvas, c - ev * 0.25, 0.46, 0.13, u * 0.06, const Color(0xFFDCD6C8));
        for (final dx in [-0.3, 0.3]) {
          box(canvas, c - ev * 0.3 + eu * dx, 0.012, 0.012, u * 0.28, const Color(0xFF6C757D));
        }
        box(canvas, (c - ev * 0.27).translate(0, -u * 0.28), 0.42, 0.12, u * 0.025,
            const Color(0xFF2A9D8F));
        canvas.drawPath(diamond(c + ev * 0.14, 0.48, 0.14), fill(const Color(0xFF8D99AE)));
        for (var t = -0.45; t <= 0.45; t += 0.09) {
          canvas.drawLine(c + eu * t + ev * 0.04, c + eu * t + ev * 0.24,
              Paint()..color = _C.wood..strokeWidth = 2);
        }
        final rail = Paint()
          ..color = const Color(0xFF495057)
          ..strokeWidth = 1.5;
        canvas.drawLine(c - eu * 0.48 + ev * 0.08, c + eu * 0.48 + ev * 0.08, rail);
        canvas.drawLine(c - eu * 0.48 + ev * 0.2, c + eu * 0.48 + ev * 0.2, rail);
        if (!ghost) {
          final tb = box(canvas, c + ev * 0.14, 0.42, 0.09, u * 0.2, Colors.white);
          windows(canvas, tb, 6, 1, const Color(0xFF8ECAE6), vMin: 0.4, vMax: 0.92);
          faceQuad(canvas, tb.w, tb.s, tb.h, 0, 1, 0.05, 0.28, const Color(0xFF2A9D8F));
          faceQuad(canvas, tb.s, tb.e, tb.h, 0, 1, 0.05, 0.28, const Color(0xFF21867A));
          final pan = (c + ev * 0.14).translate(0, -u * 0.2);
          canvas.drawLine(pan, pan.translate(6, -12), Paint()..color = const Color(0xFF495057)..strokeWidth = 1.2);
        }
        break;
      case 'borne_recharge':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(_C.asphalt));
        for (var i = 0; i < 3; i++) {
          final t = -0.28 + i * 0.28;
          box(canvas, c - ev * 0.34 + eu * t, 0.04, 0.03, u * 0.16, const Color(0xFF52B788));
          faceQuad(canvas, c - ev * 0.34 + eu * t - eu * 0.04 + ev * 0.03,
              c - ev * 0.34 + eu * t + eu * 0.04 + ev * 0.03, u * 0.16, 0.2, 0.8, 0.55, 0.85,
              const Color(0xFFE9F5EC));
          canvas.drawLine(c - eu * 0.42 + ev * (0.0), c + eu * 0.42 + ev * 0.0, white);
        }
        if (!ghost) {
          _parkedCar(canvas, c - eu * 0.28 - ev * 0.05, const Color(0xFF2A9D8F));
          _parkedCar(canvas, c + eu * 0.28 - ev * 0.05, const Color(0xFFFFFFFF));
          final cable = Paint()
            ..color = const Color(0xFF212529)
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke;
          canvas.drawLine((c - ev * 0.34 - eu * 0.28).translate(0, -u * 0.1),
              (c - eu * 0.28 - ev * 0.12).translate(0, -6), cable);
        }
        break;

      // ── Commerces et travail ──
      case 'marche':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFFE9DCC9)));
        const tents = [Color(0xFFE63946), Color(0xFFFFB703), Color(0xFF457B9D), Color(0xFF52B788)];
        final stalls = [(-0.2, -0.2), (0.2, -0.2), (-0.2, 0.2), (0.2, 0.2)];
        for (var i = 0; i < 4; i++) {
          final p = c + eu * stalls[i].$1 + ev * stalls[i].$2;
          box(canvas, p, 0.13, 0.09, u * 0.1, const Color(0xFFDDB892));
          final top = p.translate(0, -u * 0.1);
          for (final k in [0xFFFF6B6B, 0xFF95D5B2, 0xFFFFD166]) {
            canvas.drawCircle(top + eu * ((k % 3) * 0.06 - 0.06), 2.5, fill(Color(k)));
          }
          for (final s in [(-0.13, -0.09), (0.13, -0.09), (0.13, 0.09), (-0.13, 0.09)]) {
            final post = p + eu * s.$1 + ev * s.$2;
            canvas.drawLine(post, post.translate(0, -u * 0.24), Paint()..color = const Color(0xFF6C757D)..strokeWidth = 1);
          }
          box(canvas, p.translate(0, -u * 0.24), 0.16, 0.12, u * 0.03, tents[i], top: tents[i]);
          box(canvas, p.translate(0, -u * 0.24), 0.05, 0.12, u * 0.031, Colors.white, top: Colors.white);
        }
        if (!ghost) {
          _person(canvas, c + eu * (-0.4 + 0.8 * (clock * 5 % 1.0)), const Color(0xFF6D597A));
          _person(canvas, c + ev * (0.38 - 0.76 * ((clock * 3 + 0.3) % 1.0)), const Color(0xFFE76F51));
        }
        break;
      case 'supermarche':
        if (!ghost) groundShadow(canvas, c - ev * 0.1, 0.44, 0.3, u * 0.36);
        final p = box(canvas, c - ev * 0.1, 0.44, 0.3, u * 0.36, const Color(0xFFF8F9FA));
        faceQuad(canvas, p.w, p.s, p.h, 0.1, 0.9, 0.0, 0.55, const Color(0xFF8ECAE6));
        faceQuad(canvas, p.s, p.e, p.h, 0.15, 0.85, 0.1, 0.55, const Color(0xFF6FB3D2));
        faceQuad(canvas, p.w, p.s, p.h, 0, 1, 0.72, 1, const Color(0xFF2A9D8F));
        faceQuad(canvas, p.s, p.e, p.h, 0, 1, 0.72, 1, const Color(0xFF21867A));
        box(canvas, (c - ev * 0.3).translate(0, -u * 0.36), 0.22, 0.03, u * 0.1, const Color(0xFFE63946));
        canvas.drawPath(diamond(c + ev * 0.36, 0.44, 0.08), fill(_C.asphalt));
        if (!ghost) {
          box(canvas, c + ev * 0.36 - eu * 0.25, 0.12, 0.06, 7, const Color(0xFF457B9D));
          box(canvas, c + ev * 0.36 + eu * 0.2, 0.12, 0.06, 7, const Color(0xFFF4A261));
        }
        break;
      case 'bureaux':
        if (!ghost) groundShadow(canvas, c, 0.32, 0.28, u * 1.0);
        final p = box(canvas, c, 0.32, 0.28, u * 1.0, const Color(0xFF6C8EAD),
            top: const Color(0xFF9DB4C9));
        for (var i = 0; i < 8; i++) {
          final v = 0.1 + i * 0.11;
          faceQuad(canvas, p.w, p.s, p.h, 0.03, 0.97, v, v + 0.07, const Color(0xFFCFE8F7));
          faceQuad(canvas, p.s, p.e, p.h, 0.03, 0.97, v, v + 0.07, const Color(0xFFA9C9DD));
        }
        faceQuad(canvas, p.w, p.s, p.h, 0.35, 0.65, 0, 0.08, const Color(0xFF1D3557));
        final top = c.translate(0, -u * 1.0);
        box(canvas, top - eu * 0.1, 0.08, 0.12, u * 0.06, const Color(0xFF8D99AE));
        break;
      case 'usine':
        if (!ghost) groundShadow(canvas, c + ev * 0.05, 0.4, 0.26, u * 0.4);
        final p = box(canvas, c + ev * 0.05, 0.4, 0.26, u * 0.32, const Color(0xFFB08968));
        windows(canvas, p, 4, 1, const Color(0xFFFFE8A3), vMin: 0.2, vMax: 0.8);
        final up = Offset(0, -u * 0.32);
        final d = p.w - p.n;
        for (var k = 0; k < 3; k++) {
          final a0 = Offset.lerp(p.n, p.e, k / 3)! + up;
          final a1 = Offset.lerp(p.n, p.e, (k + 1) / 3)! + up;
          final h2 = Offset(0, -u * 0.13);
          canvas.drawPath(poly([a0, a0 + d, a1 + d + h2, a1 + h2]), fill(const Color(0xFF8D6E63)));
          canvas.drawPath(poly([a1, a1 + d, a1 + d + h2, a1 + h2]), fill(const Color(0xFF9CC4E4)));
        }
        final ch = c - eu * 0.3 - ev * 0.24;
        final chp = box(canvas, ch, 0.05, 0.05, u * 0.9, const Color(0xFF9D6B53));
        faceQuad(canvas, chp.w, chp.s, chp.h, 0, 1, 0.82, 0.9, Colors.white);
        faceQuad(canvas, chp.s, chp.e, chp.h, 0, 1, 0.82, 0.9, const Color(0xFFDDDDDD));
        if (!ghost) {
          for (var i = 0; i < 4; i++) {
            final t = (clock * 8 + i / 4) % 1.0;
            canvas.drawCircle(ch.translate(t * 16, -u * 0.95 - t * 40), 5 + t * 9,
                fill(const Color(0xFFADB5BD).withValues(alpha: (1 - t) * 0.6)));
          }
        }
        break;

      // ── Services publics ──
      case 'ecole':
        final sc = c - ev * 0.14;
        if (!ghost) groundShadow(canvas, sc, 0.4, 0.2, u * 0.4);
        final p = box(canvas, sc, 0.4, 0.2, u * 0.36, const Color(0xFFFFE5B4));
        windows(canvas, p, 4, 2, const Color(0xFFBDE0FE), vMin: 0.1, vMax: 0.85);
        faceQuad(canvas, p.w, p.s, p.h, 0.44, 0.56, 0, 0.4, _C.wood);
        box(canvas, sc.translate(0, -u * 0.36), 0.42, 0.22, u * 0.04, const Color(0xFFD1495B));
        canvas.drawPath(diamond(c + ev * 0.3, 0.42, 0.12), fill(const Color(0xFFF4D58D)));
        final pole = c + eu * 0.36 + ev * 0.32;
        canvas.drawLine(pole, pole.translate(0, -u * 0.5), Paint()..color = const Color(0xFF6C757D)..strokeWidth = 1.5);
        for (var i = 0; i < 3; i++) {
          canvas.drawRect(Rect.fromLTWH(pole.dx + 1 + i * 4, pole.dy - u * 0.5, 4, 8),
              fill([const Color(0xFF1D4E89), Colors.white, const Color(0xFFE63946)][i]));
        }
        if (!ghost) {
          final t = clock * 7 % 1.0;
          _person(canvas, c + ev * 0.3 + eu * (-0.3 + 0.6 * t), const Color(0xFFFFB703), small: true);
          _person(canvas, c + ev * 0.26 + eu * (0.25 - 0.5 * t), const Color(0xFF52B788), small: true);
          _person(canvas, c + ev * 0.36 - eu * 0.1, const Color(0xFFE76F51), small: true);
        }
        break;
      case 'hopital':
        final hc = c - ev * 0.06;
        if (!ghost) groundShadow(canvas, hc, 0.38, 0.3, u * 0.75);
        final p = box(canvas, hc, 0.38, 0.3, u * 0.75, const Color(0xFFF8F9FA));
        windows(canvas, p, 4, 4, const Color(0xFFBDE0FE), vMin: 0.12, vMax: 0.95);
        faceQuad(canvas, p.w, p.s, p.h, 0.3, 0.7, 0.5, 0.95, const Color(0xFFF8F9FA));
        faceQuad(canvas, p.w, p.s, p.h, 0.44, 0.56, 0.56, 0.9, const Color(0xFFE63946));
        faceQuad(canvas, p.w, p.s, p.h, 0.36, 0.64, 0.67, 0.79, const Color(0xFFE63946));
        faceQuad(canvas, p.s, p.e, p.h, 0.3, 0.7, 0, 0.14, const Color(0xFFE63946));
        final top = hc.translate(0, -u * 0.75);
        groundCircle(canvas, top, u * 0.15, fill(const Color(0xFF6C757D)));
        _text(canvas, 'H', top, 11, Colors.white);
        if (!ghost) {
          final amb = box(canvas, c + ev * 0.4 - eu * 0.15, 0.13, 0.06, u * 0.1, Colors.white);
          faceQuad(canvas, amb.w, amb.s, amb.h, 0, 1, 0.4, 0.55, const Color(0xFFE63946));
          final blink = (math.sin(clock * 2 * math.pi * 40) + 1) / 2;
          canvas.drawCircle((c + ev * 0.4 - eu * 0.15).translate(0, -u * 0.1 - 2), 2,
              fill(Color.lerp(const Color(0xFF1D6FB8), const Color(0xFF8ECAE6), blink)!));
        }
        break;
      case 'pompiers':
        final fc = c - ev * 0.08;
        if (!ghost) groundShadow(canvas, fc, 0.36, 0.26, u * 0.45);
        final p = box(canvas, fc, 0.36, 0.26, u * 0.42, const Color(0xFFD62828));
        for (var i = 0; i < 3; i++) {
          faceQuad(canvas, p.w, p.s, p.h, 0.06 + i * 0.31, 0.3 + i * 0.31, 0, 0.62, const Color(0xFFF1F1F1));
        }
        faceQuad(canvas, p.s, p.e, p.h, 0.2, 0.8, 0.7, 0.9, const Color(0xFFBDE0FE));
        box(canvas, c - eu * 0.32 - ev * 0.3, 0.08, 0.08, u * 0.85, const Color(0xFFB71C1C));
        if (!ghost) {
          final tc = c + ev * 0.36 - eu * 0.08;
          box(canvas, tc, 0.22, 0.07, u * 0.12, const Color(0xFFE63946));
          canvas.drawLine((tc - eu * 0.18).translate(0, -u * 0.13), (tc + eu * 0.16).translate(0, -u * 0.13),
              Paint()..color = const Color(0xFFDDDDDD)..strokeWidth = 2);
        }
        break;
      case 'commissariat':
        final pc = c - ev * 0.06;
        if (!ghost) groundShadow(canvas, pc, 0.34, 0.28, u * 0.6);
        final p = box(canvas, pc, 0.34, 0.28, u * 0.55, const Color(0xFF1D4E89));
        windows(canvas, p, 3, 3, const Color(0xFFBDE0FE), vMin: 0.12, vMax: 0.7);
        faceQuad(canvas, p.w, p.s, p.h, 0.0, 1.0, 0.78, 0.92, Colors.white);
        faceQuad(canvas, p.s, p.e, p.h, 0.0, 1.0, 0.78, 0.92, Colors.white);
        faceQuad(canvas, p.s, p.e, p.h, 0.35, 0.65, 0.0, 0.4, const Color(0xFF0B2545));
        if (!ghost) {
          final top = pc.translate(0, -u * 0.55);
          final blink = (math.sin(clock * 2 * math.pi * 30) + 1) / 2;
          canvas.drawCircle(top.translate(-4, -4), 3,
              fill(Color.lerp(const Color(0xFF1D6FB8), const Color(0xFFE63946), blink)!));
          canvas.drawCircle(top.translate(4, -4), 3,
              fill(Color.lerp(const Color(0xFFE63946), const Color(0xFF1D6FB8), blink)!));
          final car = box(canvas, c + ev * 0.38 + eu * 0.12, 0.16, 0.07, u * 0.08, Colors.white);
          faceQuad(canvas, car.w, car.s, car.h, 0, 1, 0.35, 0.65, const Color(0xFF1D4E89));
        }
        break;

      // ── Nature et loisirs ──
      case 'jardin_partage':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFF95D5B2)));
        _gableHouse(canvas, c - eu * 0.3 - ev * 0.3, 0.09, 0.08, u * 0.14, u * 0.08,
            const Color(0xFFA47148), const Color(0xFF6F4518));
        for (final a in [-0.18, 0.18]) {
          for (final b in [-0.05, 0.2, 0.42 - 0.1]) {
            final p = c + eu * a + ev * b;
            box(canvas, p, 0.13, 0.06, u * 0.04, const Color(0xFF8B5E3C), top: const Color(0xFF6F4518));
            for (var k = -1; k <= 1; k++) {
              canvas.drawCircle((p + eu * (k * 0.07)).translate(0, -u * 0.04 - 2), 3,
                  fill(k == 0 ? const Color(0xFFE63946) : const Color(0xFF52B788)));
            }
          }
        }
        if (!ghost) _person(canvas, c + eu * 0.36 - ev * 0.15, const Color(0xFF457B9D));
        break;
      case 'aire_jeux':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFFF6E7B4)));
        final tw0 = c - eu * 0.22 - ev * 0.18;
        box(canvas, tw0, 0.07, 0.07, u * 0.25, const Color(0xFFE63946));
        canvas.drawLine(tw0.translate(0, -u * 0.25) + eu * 0.07, c + eu * 0.12 - ev * 0.18,
            Paint()..color = const Color(0xFFFFB703)..strokeWidth = 5..strokeCap = StrokeCap.round);
        final sw0 = c + eu * 0.22 - ev * 0.22;
        final frame = Paint()
          ..color = const Color(0xFF457B9D)
          ..strokeWidth = 2;
        for (final dv in [-0.12, 0.12]) {
          canvas.drawLine(sw0 + ev * dv, (sw0 + ev * dv).translate(0, -u * 0.3), frame);
        }
        canvas.drawLine((sw0 - ev * 0.12).translate(0, -u * 0.3), (sw0 + ev * 0.12).translate(0, -u * 0.3), frame);
        final swing = math.sin(clock * 2 * math.pi * 10) * 4;
        canvas.drawLine((sw0).translate(0, -u * 0.3), sw0.translate(swing, -u * 0.08), Paint()..color = const Color(0xFF495057)..strokeWidth = 1);
        canvas.drawRect(Rect.fromCenter(center: sw0.translate(swing, -u * 0.08), width: 7, height: 2.5), fill(const Color(0xFF8B5E3C)));
        final mg = c + ev * 0.24 + eu * 0.1;
        groundCircle(canvas, mg, 13, fill(const Color(0xFF2A9D8F)));
        final rot = clock * 2 * math.pi * 6;
        for (var k = 0; k < 3; k++) {
          final a = rot + k * 2 * math.pi / 3;
          canvas.drawLine(mg.translate(0, -3), mg.translate(math.cos(a) * 12, math.sin(a) * 6 - 3),
              Paint()..color = const Color(0xFFFFD166)..strokeWidth = 2);
        }
        if (!ghost) {
          _person(canvas, c - eu * 0.05 + ev * 0.05, const Color(0xFFE76F51), small: true);
          _person(canvas, c + eu * 0.3 + ev * 0.25, const Color(0xFF6D597A), small: true);
        }
        break;
      case 'stade':
        canvas.drawPath(diamond(c, 0.47, 0.47), fill(const Color(0xFFB0A898)));
        box(canvas, c - ev * 0.38, 0.44, 0.07, u * 0.18, const Color(0xFF457B9D));
        box(canvas, c - eu * 0.4 + ev * 0.02, 0.06, 0.3, u * 0.18, const Color(0xFF1D6FB8));
        final rnd = math.Random(5);
        for (var i = 0; i < 26; i++) {
          final onBack = i.isEven;
          final pt = onBack
              ? (c - ev * 0.4 + eu * (-0.4 + rnd.nextDouble() * 0.8)).translate(0, -u * 0.18)
              : (c - eu * 0.42 + ev * (-0.25 + rnd.nextDouble() * 0.55)).translate(0, -u * 0.18);
          canvas.drawCircle(pt, 1.6, fill([const Color(0xFFFFD166), Colors.white, const Color(0xFFE63946)][i % 3]));
        }
        canvas.drawPath(diamond(c + eu * 0.06 + ev * 0.08, 0.33, 0.27), fill(const Color(0xFF52B788)));
        for (var i = 0; i < 6; i += 2) {
          final t = -0.33 + i * 0.11;
          canvas.drawPath(poly([
            c + eu * 0.06 + ev * 0.08 + eu * t - ev * 0.27,
            c + eu * 0.06 + ev * 0.08 + eu * (t + 0.11) - ev * 0.27,
            c + eu * 0.06 + ev * 0.08 + eu * (t + 0.11) + ev * 0.27,
            c + eu * 0.06 + ev * 0.08 + eu * t + ev * 0.27,
          ]), fill(const Color(0xFF63C595)));
        }
        final pc = c + eu * 0.06 + ev * 0.08;
        canvas.drawPath(diamond(pc, 0.3, 0.24), Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.2);
        canvas.drawLine(pc - ev * 0.24, pc + ev * 0.24, white);
        groundCircle(canvas, pc, 9, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.2);
        if (!ghost) {
          final bx = math.sin(clock * 2 * math.pi * 9) * 0.2;
          canvas.drawCircle(pc + eu * bx, 2.2, fill(Colors.white));
        }
        break;
      case 'piscine':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFFE9ECEF)));
        box(canvas, c - ev * 0.37, 0.4, 0.06, u * 0.2, const Color(0xFFF8F9FA));
        final pp = c + ev * 0.08;
        canvas.drawPath(diamond(pp, 0.34, 0.24), fill(const Color(0xFF0096C7)));
        canvas.drawPath(diamond(pp + const Offset(0, 1.5), 0.31, 0.21), fill(const Color(0xFF48CAE4)));
        for (final dv in [-0.1, 0.0, 0.1]) {
          canvas.drawLine(pp - eu * 0.3 + ev * dv, pp + eu * 0.3 + ev * dv,
              Paint()..color = Colors.white.withValues(alpha: 0.6)..strokeWidth = 1);
        }
        if (!ghost) {
          for (var k = 0; k < 2; k++) {
            final t = (clock * (5 + k) + k * 0.4) % 1.0;
            final x = -0.28 + 0.56 * (k.isEven ? t : 1 - t);
            canvas.drawCircle(pp + eu * x + ev * (-0.05 + k * 0.1) + const Offset(0, -1), 2.2,
                fill(const Color(0xFFFFD166)));
          }
          final par = c + eu * 0.38 + ev * 0.36;
          canvas.drawLine(par, par.translate(0, -u * 0.22), Paint()..color = const Color(0xFF6C757D)..strokeWidth = 1.2);
          groundCircle(canvas, par.translate(0, -u * 0.22), 10, fill(const Color(0xFFE63946)));
        }
        break;

      // ── Eau, énergie et déchets ──
      case 'solaire':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFF95D5B2)));
        for (var row = 0; row < 4; row++) {
          for (var col = 0; col < 3; col++) {
            _solarPanel(canvas, c + eu * (-0.3 + col * 0.3) + ev * (-0.33 + row * 0.22), 0.12);
          }
        }
        break;
      case 'eolienne':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(const Color(0xFF95D5B2)));
        for (final (pos, phase) in [(c - eu * 0.22 + ev * 0.22, 0.0), (c + eu * 0.22 - ev * 0.22, 0.33)]) {
          const h = u * 1.1;
          canvas.drawPath(poly([pos.translate(-2.5, 0), pos.translate(2.5, 0),
              pos.translate(1, -h), pos.translate(-1, -h)]), fill(const Color(0xFFF1F3F5)));
          final hub = pos.translate(0, -h);
          canvas.drawRRect(RRect.fromRectAndRadius(
              Rect.fromCenter(center: hub.translate(3, 0), width: 10, height: 5), const Radius.circular(2)),
              fill(const Color(0xFFDEE2E6)));
          final a0 = ghost ? 0.0 : clock * 2 * math.pi * 20 + phase * 2 * math.pi;
          for (var k = 0; k < 3; k++) {
            final ang = a0 + k * 2 * math.pi / 3;
            final dir = Offset(math.cos(ang), math.sin(ang));
            final perp = Offset(-dir.dy, dir.dx);
            canvas.drawPath(poly([hub + perp * 2.2, hub + dir * (u * 0.38), hub - perp * 2.2]),
                fill(k == 0 ? Colors.white : const Color(0xFFE9ECEF)));
          }
          canvas.drawCircle(hub, 2.5, fill(const Color(0xFFADB5BD)));
        }
        break;
      case 'recyclage':
        canvas.drawPath(diamond(c, 0.44, 0.44), fill(_C.lot));
        final hc = c - ev * 0.2 - eu * 0.1;
        if (!ghost) groundShadow(canvas, hc, 0.3, 0.18, u * 0.3);
        final p = box(canvas, hc, 0.3, 0.18, u * 0.3, const Color(0xFF6A994E));
        faceQuad(canvas, p.w, p.s, p.h, 0.25, 0.75, 0, 0.7, const Color(0xFF495057));
        const bins = [Color(0xFF1D6FB8), Color(0xFFFFB703), Color(0xFF52B788)];
        for (var i = 0; i < 3; i++) {
          box(canvas, c + ev * 0.28 + eu * (-0.25 + i * 0.25), 0.08, 0.07, u * 0.12, bins[i]);
        }
        if (!ghost) {
          final tr = box(canvas, c + eu * 0.33 - ev * 0.22, 0.08, 0.16, u * 0.14, const Color(0xFF2A9D8F));
          faceQuad(canvas, tr.w, tr.s, tr.h, 0, 0.3, 0.4, 0.9, const Color(0xFF8ECAE6));
        }
        break;
    }
  }

  void _solarPanel(Canvas canvas, Offset c, double hu) {
    const eu = CityWorld.eu, ev = CityWorld.ev;
    final p1 = c - eu * hu, p2 = c + eu * hu;
    final lift = const Offset(0, -7) - ev * 0.07;
    canvas.drawLine(p1, p1 + lift, Paint()..color = const Color(0xFF6C757D)..strokeWidth = 1);
    canvas.drawPath(poly([p1, p2, p2 + lift, p1 + lift]), fill(const Color(0xFF1D3557)));
    final grid = Paint()
      ..color = const Color(0xFF5FA8D3).withValues(alpha: 0.6)
      ..strokeWidth = 0.7;
    canvas.drawLine(Offset.lerp(p1, p1 + lift, 0.5)!, Offset.lerp(p2, p2 + lift, 0.5)!, grid);
    canvas.drawLine(Offset.lerp(p1, p2, 0.5)!, Offset.lerp(p1, p2, 0.5)! + lift, grid);
  }

  void _parkedCar(Canvas canvas, Offset c, Color color) {
    canvas.drawPath(diamond(c.translate(3, 1), 0.065, 0.12), fill(const Color(0x30000000)));
    box(canvas, c, 0.065, 0.12, 7, color);
    box(canvas, c.translate(0, -7), 0.045, 0.07, 4, shade(color, 0.1), top: const Color(0xFFBFE3F2));
  }

  void _person(Canvas canvas, Offset p, Color color, {bool small = false}) {
    final k = small ? 0.75 : 1.0;
    canvas.drawOval(Rect.fromCenter(center: p, width: 6 * k, height: 2.5 * k), fill(const Color(0x33000000)));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(p.dx - 2 * k, p.dy - 9 * k, 4 * k, 8 * k), Radius.circular(2 * k)),
        fill(color));
    canvas.drawCircle(p.translate(0, -11 * k), 2.3 * k, fill(const Color(0xFFF1C27D)));
  }

  void _lamp(Canvas canvas, Offset p) {
    canvas.drawLine(p, p.translate(0, -CityWorld.tw * 0.32),
        Paint()..color = const Color(0xFF495057)..strokeWidth = 1.5);
    canvas.drawCircle(p.translate(0, -CityWorld.tw * 0.32), 3, fill(const Color(0xFFFFE066)));
  }

  void _sign(Canvas canvas, Offset p, Color color, String text) {
    canvas.drawLine(p, p.translate(0, -20), Paint()..color = const Color(0xFF6C757D)..strokeWidth = 1.5);
    final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: p.translate(0, -24), width: 13, height: 13), const Radius.circular(3));
    canvas.drawRRect(r, fill(color));
    _text(canvas, text, p.translate(0, -24), 9, Colors.white);
  }

  void _text(Canvas canvas, String t, Offset center, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
          text: t, style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  /// Maison avec toit à deux pans (faîtage selon l'axe u) et cheminée.
  void _gableHouse(Canvas canvas, Offset c, double hu, double hv, double h, double rh,
      Color wall, Color roof) {
    const eu = CityWorld.eu, ev = CityWorld.ev;
    final p = box(canvas, c, hu, hv, h, wall);
    final up = Offset(0, -h);
    final n = p.n + up, e = p.e + up, s = p.s + up, w = p.w + up;
    final r1 = Offset.lerp(n, w, 0.5)! + Offset(0, -rh);
    final r2 = Offset.lerp(e, s, 0.5)! + Offset(0, -rh);
    // Débord de toit.
    final o = Offset(0, -1);
    canvas.drawPath(poly([n + o - eu * 0.03, e + o + eu * 0.03, r2, r1]), fill(shade(roof, 0.15)));
    canvas.drawPath(poly([w - eu * 0.03 + ev * 0.03, s + eu * 0.03 + ev * 0.03, r2, r1]), fill(roof));
    canvas.drawPath(poly([s, e, r2]), fill(shade(wall, -0.22)));
    // Cheminée.
    box(canvas, Offset.lerp(r1, r2, 0.75)!.translate(0, rh * 0.55) - ev * 0.03, 0.025, 0.025, rh * 0.7,
        const Color(0xFF8D6E63));
    // Porte et fenêtres.
    faceQuad(canvas, p.w, p.s, h, 0.42, 0.62, 0.0, 0.55, _C.wood);
    faceQuad(canvas, p.w, p.s, h, 0.1, 0.3, 0.35, 0.7, const Color(0xFFBDE0FE));
    faceQuad(canvas, p.w, p.s, h, 0.72, 0.9, 0.35, 0.7, const Color(0xFFBDE0FE));
    faceQuad(canvas, p.s, p.e, h, 0.35, 0.65, 0.35, 0.7, const Color(0xFF9CC4E4));
  }

  void _bike(Canvas canvas, Offset c) {
    final p = Paint()
      ..color = const Color(0xFF1D3557)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final dx in [-4.0, 4.0]) {
      canvas.save();
      canvas.translate(c.dx + dx, c.dy - 3);
      canvas.scale(1, 0.8);
      canvas.drawCircle(Offset.zero, 3, p);
      canvas.restore();
    }
    canvas.drawLine(c.translate(-4, -3), c.translate(0, -7), p);
    canvas.drawLine(c.translate(0, -7), c.translate(4, -3), p);
    canvas.drawCircle(c.translate(0, -11), 2.2, fill(const Color(0xFFE76F51)));
  }

  @override
  bool shouldRepaint(covariant _CityPainter old) => true;
}
