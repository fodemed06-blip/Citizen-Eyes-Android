import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'map_pagemodel_widget.dart' show MapPagemodelWidget;
import 'package:flutter/material.dart';

class MapPagemodelModel extends FlutterFlowModel<MapPagemodelWidget> {
  ///  Local state fields for this page.

  String dropdownFiltre = 'Bâtiments et équipements publics';

  String nuyuy = 'Réseaux et inondations';

  ///  State fields for stateful widgets in this page.

  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter;
  final googleMapsController = Completer<GoogleMapController>();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
