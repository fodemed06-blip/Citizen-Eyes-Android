import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;

import '/backend/backend.dart';

class MapCluster {
  const MapCluster({
    required this.id,
    required this.centroid,
    required this.bounds,
    required this.members,
  });

  final String id;
  final gm.LatLng centroid;
  final gm.LatLngBounds bounds;
  final List<ReportingsRecord> members;

  bool get isSingle => members.length == 1;
}

// Standard Web Mercator world-pixel projection (same math used by
// Google's own MarkerClusterer / Supercluster). Grouping in pixel space
// rather than raw lat/lng makes the cluster radius zoom-adaptive for free.
class _Point {
  const _Point(this.x, this.y);
  final double x;
  final double y;
}

_Point _project(double lat, double lng, double zoom) {
  final scale = 256 * math.pow(2, zoom);
  final x = (lng + 180) / 360 * scale;
  final sinLat = math.sin(lat * math.pi / 180);
  final y = (0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi)) *
      scale;
  return _Point(x, y);
}

List<MapCluster> clusterReportings(
  List<ReportingsRecord> reportings,
  double zoom, {
  double cellSizePixels = 64,
}) {
  final located = reportings.where((r) => r.location != null).toList();

  final cells = <String, List<ReportingsRecord>>{};
  for (final r in located) {
    final p = _project(r.location!.latitude, r.location!.longitude, zoom);
    final cellX = (p.x / cellSizePixels).floor();
    final cellY = (p.y / cellSizePixels).floor();
    final key = '${cellX}_$cellY';
    cells.putIfAbsent(key, () => []).add(r);
  }

  final zoomBucket = zoom.round();
  return cells.entries.map((entry) {
    final members = entry.value;
    final lats = members.map((m) => m.location!.latitude);
    final lngs = members.map((m) => m.location!.longitude);
    final minLat = lats.reduce(math.min);
    final maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min);
    final maxLng = lngs.reduce(math.max);

    return MapCluster(
      id: 'cluster_${zoomBucket}_${entry.key}',
      centroid: gm.LatLng(
        lats.reduce((a, b) => a + b) / members.length,
        lngs.reduce((a, b) => a + b) / members.length,
      ),
      bounds: gm.LatLngBounds(
        southwest: gm.LatLng(minLat, minLng),
        northeast: gm.LatLng(maxLat, maxLng),
      ),
      members: members,
    );
  }).toList();
}

class ClusterTier {
  const ClusterTier(this.color, this.diameter, this.fallbackHue);
  final Color color;
  final double diameter;
  // Hue for BitmapDescriptor.defaultMarkerWithHue, used as a placeholder
  // while the real numbered badge bitmap is still being generated.
  final double fallbackHue;
}

ClusterTier clusterTierForCount(int count) {
  if (count <= 5) return const ClusterTier(Color(0xFF2D6A4F), 36, 120.0);
  if (count <= 20) return const ClusterTier(Color(0xFFF59E0B), 48, 30.0);
  return const ClusterTier(Color(0xFFDC2626), 60, 0.0);
}

Future<gm.BitmapDescriptor> buildClusterBadgeBitmap(
  int count,
  double devicePixelRatio,
) async {
  final tier = clusterTierForCount(count);
  final label = count > 99 ? '99+' : '$count';
  final logicalSize = tier.diameter;
  final physicalSize = (logicalSize * devicePixelRatio).round();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final radius = physicalSize / 2;
  final center = Offset(radius, radius);

  canvas.drawCircle(center, radius, Paint()..color = tier.color);
  canvas.drawCircle(
    center,
    radius - devicePixelRatio,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 2 * devicePixelRatio,
  );

  final textPainter = TextPainter(
    text: TextSpan(
      text: label,
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 14 * devicePixelRatio,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  textPainter.paint(
    canvas,
    center - Offset(textPainter.width / 2, textPainter.height / 2),
  );

  final picture = recorder.endRecording();
  final image = await picture.toImage(physicalSize, physicalSize);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

  return gm.BitmapDescriptor.fromBytes(
    bytes!.buffer.asUint8List(),
    size: Size.square(logicalSize),
  );
}
