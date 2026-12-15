import 'package:flutter/material.dart';

/// Données statiques de l'écran « Se déplacer », par ville (clé `cityKey`).
///
/// Sources (relevées le 2026-12-09) :
/// - Lignes et arrêts : open data Île-de-France Mobilités (jeux
///   `arrets-lignes` et `referentiel-des-lignes`), trajets via OpenStreetMap.
/// - Bornes de recharge : Base nationale des IRVE (data.gouv.fr).
/// - Stationnement, navette scolaire, gonflage vélo : maurepas.fr.
/// - Positions : Base Adresse Nationale et OpenStreetMap.
///
/// Étape suivante : remplacer les lignes par les prochains passages en temps
/// réel (API IDFM via une Cloud Function).

enum MobilityType { parking, borne, velo, gare }

class MobilityPlace {
  const MobilityPlace({
    required this.id,
    required this.type,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.details = const [],
  });
  final String id;
  final MobilityType type;
  final String name;
  final String address;

  /// Position, ou null si elle n'est pas connue (pas de marqueur sur la carte).
  final double? lat;
  final double? lng;

  /// Lignes d'information affichées dans la fiche (places, tarif, horaires…).
  final List<String> details;

  bool get hasPosition => lat != null && lng != null;
}

class MobilityLine {
  const MobilityLine({
    required this.number,
    required this.idfmId,
    required this.route,
    required this.network,
    required this.color,
    required this.textColor,
    required this.stops,
  });
  final String number;
  final String idfmId;

  /// Trajet (terminus), vide s'il n'est pas connu.
  final String route;
  final String network;
  final Color color;
  final Color textColor;

  /// Arrêts desservis dans la ville.
  final List<String> stops;

  String get timetableUrl =>
      'https://me-deplacer.iledefrance-mobilites.fr/fiches-horaires/bus/line%3AIDFM%3A$idfmId';
}

class MobilityInfo {
  const MobilityInfo({
    required this.id,
    required this.icon,
    required this.title,
    required this.summary,
    required this.body,
    this.link = '',
  });
  final String id;
  final IconData icon;
  final String title;
  final String summary;
  final String body;
  final String link;
}

class CityMobility {
  const CityMobility({
    required this.centerLat,
    required this.centerLng,
    required this.lines,
    required this.places,
    required this.infos,
  });
  final double centerLat;
  final double centerLng;
  final List<MobilityLine> lines;
  final List<MobilityPlace> places;
  final List<MobilityInfo> infos;
}

const _sqy = 'Saint-Quentin-en-Yvelines';
const _csy = 'Centre et Sud Yvelines';
const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

const kCityMobility = <String, CityMobility>{
  'maurepas': CityMobility(
    centerLat: 48.7625,
    centerLng: 1.9330,
    lines: [
      MobilityLine(number: '5107', idfmId: 'C01530', route: 'La Verrière Gare ↔ Trappes Gare', network: _sqy, color: Color(0xFFFF5A00), textColor: _black, stops: ['Centre Commercial', 'Les Pyramides']),
      MobilityLine(number: '5120', idfmId: 'C01524', route: 'La Verrière Gare ↔ Pissaloup', network: _sqy, color: Color(0xFF00A092), textColor: _white, stops: ['Centre Commercial', 'Les Pyramides']),
      MobilityLine(number: '5121', idfmId: 'C01522', route: '', network: _sqy, color: Color(0xFFFF82B4), textColor: _black, stops: ['Bretagne', 'Centre Aqualudique Castalia', 'Cornouaille', 'La Croix Blanche', 'La Villeparc', 'Le Bois Joli', 'Normandie', 'Îles Glénan']),
      MobilityLine(number: '5122', idfmId: 'C01526', route: 'La Verrière Gare ↔ Les Côtes', network: _sqy, color: Color(0xFF82DC73), textColor: _black, stops: ['Centre Aqualudique Castalia', 'Centre Commercial', 'Collège Alexandre Dumas', 'La Villeparc', 'Le Bois Joli', 'Les Pyramides']),
      MobilityLine(number: '5123', idfmId: 'C02216', route: 'Gare de La Verrière (circulaire via Maurepas)', network: _sqy, color: Color(0xFF6E6E00), textColor: _white, stops: ['Bretagne', 'Centre Commercial', 'Cornouaille', "Grand'Mare", 'Gutenberg', 'Lavoisier', 'Les Louveries', 'Marie Curie', 'Pariwest', 'Pasteur', 'Square de Ré', 'Square de la Marche', 'Stade du Bout des Clos']),
      MobilityLine(number: '5124', idfmId: 'C02217', route: 'Gare de La Verrière (circulaire via Les Louveries)', network: _sqy, color: Color(0xFFD2D200), textColor: _black, stops: ['Cornouaille', 'La Croix Blanche', 'Lavoisier', 'Les Louveries', 'Pasteur', 'Rond-Point Schwartz', 'Îles Glénan']),
      MobilityLine(number: '5125', idfmId: 'C02218', route: 'La Verrière Gare ↔ France Miniature', network: _sqy, color: Color(0xFF82C8E6), textColor: _black, stops: ['Centre Commercial', 'Les Pyramides']),
      MobilityLine(number: '5134', idfmId: 'C01521', route: 'Maurepas Village ↔ Gare de Versailles Chantiers', network: _sqy, color: Color(0xFF00643C), textColor: _white, stops: ['Béarn', 'Hypermarché', 'Les Gâtines', 'Les Pyramides', 'Marie Curie', 'Normandie', 'Rond-Point Schwartz', 'Village']),
      MobilityLine(number: '5189', idfmId: 'C00536', route: '', network: _sqy, color: Color(0xFFDC9600), textColor: _black, stops: ['Centre Aqualudique Castalia', 'La Villeparc']),
      MobilityLine(number: '5190', idfmId: 'C00537', route: '', network: _sqy, color: Color(0xFFFFBE00), textColor: _black, stops: ['Armorique', 'Bretagne', 'Centre Aqualudique Castalia', 'Collège Alexandre Dumas', 'Cornouaille', "Grand'Mare", 'La Croix Blanche', 'La Villeparc', 'Le Bois Joli', 'Les Pyramides', 'Lycée des Sept Mares', 'Normandie', 'Îles Glénan']),
      MobilityLine(number: '5298', idfmId: 'C01991', route: '', network: _csy, color: Color(0xFF640082), textColor: _white, stops: ['Armorique', 'Bretagne', 'Centre Aqualudique Castalia', 'Centre Commercial', "Grand'Mare", 'Le Bois Joli', 'Les Louveries', 'Les Pyramides']),
      MobilityLine(number: '5327', idfmId: 'C00402', route: 'Gare de La Verrière ↔ Place Foch (La Poste)', network: _csy, color: Color(0xFF0055C8), textColor: _white, stops: ['Béarn', 'Centre Commercial', 'Square de Ré', 'Square de la Marche', 'Écoquartier']),
      MobilityLine(number: 'N161', idfmId: 'C01646', route: 'Noctilien : Gare de La Verrière ↔ Gare Montparnasse', network: _csy, color: Color(0xFF82DC73), textColor: _black, stops: ['Les Pyramides']),
    ],
    places: [
      // ── Parkings (maurepas.fr, page Stationnement ; OSM) ──
      MobilityPlace(id: 'p_nivernais', type: MobilityType.parking, name: 'Place du Nivernais', address: 'Place du Nivernais, 78310 Maurepas', details: ['46 places, dont 2 PMR', 'Zone bleue de 7 h à 14 h', 'Jours de marché (mercredi et samedi matin) : 1 h 30 maximum']),
      MobilityPlace(id: 'p_marche', type: MobilityType.parking, name: 'Square de la Marche', address: 'Square de la Marche, 78310 Maurepas', lat: 48.761308, lng: 1.940717, details: ['30 places, dont 2 PMR', 'Jours de marché (mercredi et samedi matin) : 1 h 30 maximum']),
      MobilityPlace(id: 'p_forez', type: MobilityType.parking, name: 'Avenue du Forez (commerces)', address: 'Avenue du Forez, 78310 Maurepas', lat: 48.760555, lng: 1.944005, details: ['61 places, dont 2 PMR', 'Zone bleue : 2 h maximum']),
      MobilityPlace(id: 'p_morvan', type: MobilityType.parking, name: 'Square du Morvan', address: 'Square du Morvan, 78310 Maurepas', lat: 48.761584, lng: 1.943897, details: ['Gratuit']),
      MobilityPlace(id: 'p_palais_sports', type: MobilityType.parking, name: 'Parking du Palais des Sports', address: 'Maurepas', lat: 48.766929, lng: 1.945428, details: ['Gratuit']),
      // ── Bornes de recharge (Base nationale des IRVE) ──
      MobilityPlace(id: 'b_langres', type: MobilityType.borne, name: 'Avenue de Langres', address: 'Avenue de Langres, 78310 Maurepas', lat: 48.7613722, lng: 1.9449556, details: ['4 points de charge, 22 kW', 'Bouygues Energies & Services', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_cotentin', type: MobilityType.borne, name: 'Avenue du Cotentin', address: 'Avenue du Cotentin, 78310 Maurepas', lat: 48.764985, lng: 1.934556, details: ['2 points de charge, 22 kW', 'Bouygues Energies & Services', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_rhin', type: MobilityType.borne, name: 'Boulevard du Rhin', address: 'Boulevard du Rhin, 78310 Maurepas', lat: 48.773141, lng: 1.939284, details: ['2 points de charge, 22 kW', 'Bouygues Energies & Services', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_vendee', type: MobilityType.borne, name: 'Avenue de Vendée', address: 'Avenue de Vendée, 78310 Maurepas', lat: 48.7616497, lng: 1.9413567, details: ['2 points de charge, 22 kW', 'Bouygues Energies & Services', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_monod', type: MobilityType.borne, name: 'Rue Jacques Monod (Burger King)', address: '92 rue Jacques Monod, 78310 Maurepas', lat: 48.7604533, lng: 1.9173204, details: ['4 points de charge rapide, 200 kW', 'Allego', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_pariwest', type: MobilityType.borne, name: 'ZA Pariwest (Tissus des Ursules)', address: 'Rond-point Laurent Schwartz, 78310 Maurepas', lat: 48.759175, lng: 1.92099, details: ['8 points de charge, 50 kW', 'Power Dot', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_lapeyre', type: MobilityType.borne, name: 'N10 (Lapeyre)', address: '85 N10, 78310 Maurepas', lat: 48.7490675, lng: 1.9273336, details: ['5 points de charge rapide, 150 kW', 'e-Totem', 'Accès libre, 24 h/24, payant']),
      MobilityPlace(id: 'b_kastler', type: MobilityType.borne, name: 'Rue Alfred Kastler (Volvo)', address: '8 rue Alfred Kastler, 78310 Maurepas', lat: 48.759224, lng: 1.917627, details: ['6 points de charge, 22 kW', 'Driveco', 'Aux horaires du garage, payant']),
      // ── Vélo : stations de gonflage (maurepas.fr, Mobilité verte) ──
      MobilityPlace(id: 'v_riboud', type: MobilityType.velo, name: 'Station de gonflage — Place Jacques Riboud', address: 'Place Jacques Riboud, 78310 Maurepas', lat: 48.761713, lng: 1.9424922, details: ['Gonflage de pneus de vélo, en libre accès']),
      MobilityPlace(id: 'v_stade_bois', type: MobilityType.velo, name: 'Station de gonflage — Stade du Bois', address: 'Stade du Bois, 78310 Maurepas', lat: 48.7678463, lng: 1.9406462, details: ['Gonflage de pneus de vélo, en libre accès']),
      MobilityPlace(id: 'v_bout_clos', type: MobilityType.velo, name: 'Station de gonflage — Stade du Bout des Clos', address: 'Stade du Bout des Clos, 78310 Maurepas', lat: 48.7647885, lng: 1.9113541, details: ['Gonflage de pneus de vélo, en libre accès']),
      // ── Gare (open data IDFM) ──
      MobilityPlace(id: 'g_verriere', type: MobilityType.gare, name: 'Gare de La Verrière', address: 'La Verrière (gare desservant Maurepas)', lat: 48.755185, lng: 1.94305, details: ['Ligne N : Paris-Montparnasse et Rambouillet', 'Ligne U : La Défense et Saint-Quentin-en-Yvelines', 'Paris-Saint-Lazare via correspondance RER C']),
    ],
    infos: [
      MobilityInfo(
        id: 'transports',
        icon: Icons.directions_bus_outlined,
        title: 'Transports en commun',
        summary: 'Bus SQY et Centre et Sud Yvelines, train via la gare de La Verrière.',
        body: 'Les bus sont gérés par Île-de-France Mobilités avec Saint-Quentin-en-Yvelines. Depuis avril 2024, les lignes de SQY commencent par « 51 » : les deux derniers chiffres identifient la ligne. Les itinéraires et horaires sont inchangés.\n\nLa gare de La Verrière dessert Maurepas : ligne N vers Paris-Montparnasse et Rambouillet, ligne U vers La Défense et Saint-Quentin-en-Yvelines, et Paris-Saint-Lazare via une correspondance avec le RER C.',
        link: 'https://www.maurepas.fr/index.php/Transports-en-commun?idpage=15604',
      ),
      MobilityInfo(
        id: 'scolaire',
        icon: Icons.school_outlined,
        title: 'Transports scolaires',
        summary: 'Navette gratuite Chapiteau / La Tour et carte SCOL\'R.',
        body: 'Navette Chapiteau / La Tour : ramassage gratuit, matin et soir, des élèves de la maternelle Chapiteau et de l\'élémentaire La Tour. Inscription en mairie ou en renvoyant la fiche de liaison à enfance@maurepas.fr. Renseignements : service Enfance/Éducation, 01 30 66 54 47.\n\nCarte SCOL\'R : les élèves allant au collège de la Mare aux Saules (Coignières) ou au lycée des 7 Mares bénéficient d\'une carte annuelle pour la ligne S78L026, délivrée par Île-de-France Mobilités (ts.iledefrance-mobilites.fr).',
        link: 'https://www.maurepas.fr/index.php/Transports-scolaires?idpage=15062',
      ),
      MobilityInfo(
        id: 'stationnement',
        icon: Icons.local_parking_outlined,
        title: 'Stationnement et zone bleue',
        summary: 'Stationnement gratuit, zone bleue dans certains secteurs, carte résident.',
        body: 'Le stationnement sur les places matérialisées est gratuit. Une zone bleue s\'applique dans certains secteurs : le disque européen, avec l\'heure d\'arrivée, doit être placé derrière le pare-brise (en vente chez les commerçants).\n\nQuartier de la Malmedonne : stationnement résidentiel. Deux cartes par foyer, délivrées en mairie sans rendez-vous (Pôle Citoyen, 01 30 66 54 30), sur présentation des cartes grises, d\'un justificatif de domicile et d\'une pièce d\'identité.\n\nLe stationnement sur trottoir est interdit (amende de 135 €).',
        link: 'https://www.maurepas.fr/index.php/Stationnement?idpage=15063',
      ),
      MobilityInfo(
        id: 'velo',
        icon: Icons.pedal_bike_outlined,
        title: 'Vélo et mobilité verte',
        summary: 'Réseau cyclable de SQY et stations de gonflage en libre accès.',
        body: 'Pistes et voies partagées du réseau cyclable de Saint-Quentin-en-Yvelines. Trois stations de gonflage de pneus de vélo, issues du budget participatif : Stade du Bout des Clos, Place Riboud et Stade du Bois.',
        link: 'https://www.maurepas.fr/index.php/Mobilit%C3%A9-verte?idpage=15525',
      ),
      MobilityInfo(
        id: 'covoiturage',
        icon: Icons.people_outline,
        title: 'Covoiturage et navette locale',
        summary: 'Covoiturage encouragé par SQY et IDFM, navette dans certains quartiers.',
        body: 'Saint-Quentin-en-Yvelines et Île-de-France Mobilités encouragent le covoiturage pour les trajets domicile-travail. Une navette locale dessert certains quartiers : infos pratiques auprès de la mairie.',
        link: 'https://www.maurepas.fr/index.php/Transports-en-commun?idpage=15604',
      ),
    ],
  ),
};

/// Mots-clés (sans accents, en minuscules) des actus « trafic & travaux ».
const kTrafficKeywords = [
  'travaux', 'circulation', 'voirie', 'stationnement', 'fermeture',
  'deviation', 'chaussee', 'bus', 'transport', 'route', 'parking',
  'trafic', 'velo', 'stationner',
];
