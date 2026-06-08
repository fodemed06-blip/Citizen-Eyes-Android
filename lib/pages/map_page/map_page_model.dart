import '/flutter_flow/flutter_flow_google_map.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'map_page_widget.dart' show MapPageWidget;
import 'package:flutter/material.dart';

class MapPageModel extends FlutterFlowModel<MapPageWidget> {
  ///  Local state fields for this page.

  String dropdownFiltre = 'Bâtiments et équipements publics';

  String reseauxetinondations = 'Réseaux et inondations';

  String voirieetmobilite = 'Voirie et mobilité';

  String eclairagepublic = 'Éclairage public';

  String dechetsetproprete = 'Déchets et propreté';

  String espacesvertsetnature = 'Espaces verts et nature';

  String transportsetstationnement = 'Transports et stationnement';

  String securiteettranquillitepublique = 'Sécurité et tranquillité publique';

  String problemesliesauxchantiers = 'Problèmes liés aux chantiers';

  String violenceurbaineettroublesalordrepublic =
      'Violence urbaine et troubles à l\'ordre public';

  ///  State fields for stateful widgets in this page.

  // State field(s) for GoogleMap widget.
  LatLng? googleMapsCenter;
  final googleMapsController = Completer<GoogleMapController>();

  @override
  void initState(BuildContext context) {}

  @override
  void dispose() {}
}
