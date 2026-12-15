/// Données statiques de l'écran « Culture & découverte », par ville (`cityKey`).
///
/// Sources (relevées le 2026-12-11) :
/// - Lieux culturels, patrimoine, parcs, marché, jumelages, visite des
///   nouveaux habitants : maurepas.fr (pages Offre culturelle, Conservatoire,
///   Cobalt, Médiathèque Le Phare, Histoire et patrimoine, Parcs et espaces
///   naturels, Le marché, Jumelages, Visiter Maurepas).
/// - Positions : Base Adresse Nationale (adresses exactes) et OpenStreetMap
///   via Nominatim (étang, bois, parc, serres). Pas de position quand le site
///   de la ville ne donne pas de lieu précis.
/// - Horaires de la médiathèque : non affichés (la ville ne les donne pas).

enum CultureType { culture, patrimoine, nature, pratique }

class CultureLink {
  const CultureLink(this.label, this.url);
  final String label;
  final String url;
}

class CulturePlace {
  const CulturePlace({
    required this.id,
    required this.type,
    required this.name,
    this.address = '',
    this.lat,
    this.lng,
    this.summary = '',
    this.hours = const [],
    this.details = const [],
    this.phone = '',
    this.email = '',
    this.link = '',
    this.links = const [],
  });
  final String id;
  final CultureType type;
  final String name;
  final String address;
  final double? lat;
  final double? lng;

  /// Une phrase de présentation.
  final String summary;
  final List<String> hours;
  final List<String> details;
  final String phone;
  final String email;

  /// Page officielle.
  final String link;

  /// Liens supplémentaires (catalogue, inscription, tarifs…).
  final List<CultureLink> links;

  bool get hasPosition => lat != null && lng != null;
}

class CityCulture {
  const CityCulture({
    required this.centerLat,
    required this.centerLng,
    required this.ticketingUrl,
    required this.seasonUrl,
    required this.newcomersUrl,
    required this.newcomers,
    required this.places,
  });
  final double centerLat;
  final double centerLng;

  /// Billetterie de la saison culturelle.
  final String ticketingUrl;
  final String seasonUrl;

  /// Inscription à la visite des nouveaux habitants.
  final String newcomersUrl;
  final List<String> newcomers;
  final List<CulturePlace> places;
}

const kCityCulture = <String, CityCulture>{
  'maurepas': CityCulture(
    centerLat: 48.7665,
    centerLng: 1.9330,
    ticketingUrl: 'https://www.kiosq.sqy.fr/?city=Maurepas',
    seasonUrl: 'https://www.maurepas.fr/index.php/Saison-culturelle?idpage=15758',
    newcomersUrl:
        'https://www.espace-citoyens.net/maurepas/espace-citoyens/Demande/ChoixTypeDemandeCache',
    newcomers: [
      'Une matinée de rencontre et de découverte, un samedi de 10 h à 13 h.',
      'Rendez-vous à l\'hôtel de ville (grand escalier, place Charles-de-Gaulle).',
      'Visite de la ville en car, puis verre de l\'amitié.',
      'Inscription en ligne sur l\'Espace Citoyens, rubrique « nouveaux arrivants ». La prochaine date sera annoncée par la ville.',
    ],
    places: [
      // ── Lieux culturels ──────────────────────────────────────────────────
      CulturePlace(
        id: 'mediatheque',
        type: CultureType.culture,
        name: 'Médiathèque Le Phare',
        address: 'Place de Bretagne, 78310 Maurepas',
        lat: 48.764649, lng: 1.933703,
        summary: 'Médiathèque du réseau de Saint-Quentin-en-Yvelines : prêt, catalogue en ligne et animations.',
        details: [
          'Membre du réseau des médiathèques de SQY depuis le 1er janvier 2018.',
          'Horaires et animations : sur le portail e-médiathèque.',
        ],
        phone: '01 30 16 02 40',
        email: 'mediatheque-phare@sqy.fr',
        link: 'https://www.maurepas.fr/index.php/M%C3%A9diath%C3%A8que-Le-Phare?idpage=15541',
        links: [
          CultureLink('Catalogue et horaires (e-médiathèque)',
              'https://e-mediatheque.sqy.fr/mediatheque-le-phare.aspx'),
        ],
      ),
      CulturePlace(
        id: 'conservatoire',
        type: CultureType.culture,
        name: 'Conservatoire de musique et d\'art dramatique',
        address: '4 rue de la Beauce, 78310 Maurepas',
        lat: 48.766537, lng: 1.944706,
        summary: 'Plus de 500 élèves, 30 professeurs, 30 disciplines : musique dès 4 ans, théâtre dès 6 ans.',
        hours: [
          'Secrétariat (hors vacances scolaires) :',
          'Lundi, mardi, jeudi, vendredi : 14 h – 18 h',
          'Mercredi : 9 h – 12 h 30 et 14 h – 18 h',
          'Samedi : 9 h – 13 h',
        ],
        details: [
          'Une cinquantaine de concerts et spectacles par an.',
          'Parc d\'instruments en location pour les débutants (une année scolaire).',
          'Élèves inscrits : réinscription dès mai sur DuoNET.',
          'Nouveaux élèves : préinscription en ligne du 1er juin au 2 septembre, ensuite directement auprès du conservatoire.',
        ],
        phone: '01 30 66 55 00',
        email: 'conservatoire@maurepas.fr',
        link: 'https://www.maurepas.fr/index.php/Conservatoire?idpage=15537',
        links: [
          CultureLink('Préinscription (DuoNET)',
              'https://monespace.duonet.fr/preinscription?key=TrPE1mkjZco%3d&id=jCB5FqUW0LxI9WXy7XJiLIxIe7bYEmHJKpHe0M2TE9m%2fkVOoRlnoRQ%3d%3d'),
          CultureLink('Espace élève (DuoNET)',
              'https://monespace.duonet.fr/fr/login?key=TrPE1mkjZco%3D'),
          CultureLink('Dates et modalités d\'inscription',
              'https://www.maurepas.fr/index.php/Inscriptions?idpage=15546'),
          CultureLink('Tarifs 2026-2027 (PDF)',
              'https://www.maurepas.fr/download/CONSERVATOIRE/Tarifs_conservatoire_2026-2027.pdf'),
        ],
      ),
      CulturePlace(
        id: 'cobalt',
        type: CultureType.culture,
        name: 'Cobalt, studios de musiques actuelles',
        address: 'Café de la Plage, rond-point Jean-Moulin, 78310 Maurepas',
        summary: 'Deux studios équipés pour les groupes (45 m² et 34 m²), soirées « Bœufs » et Festival des studios.',
        hours: [
          'Mardi : 20 h – 22 h 30',
          'Mercredi, jeudi, vendredi : 17 h 30 – 1 h',
          'Samedi : 12 h 30 – 17 h 30',
          'Dimanche : 12 h 30 – 20 h',
          'Selon le calendrier scolaire, plus une semaine pendant les vacances de la Toussaint, d\'hiver et de printemps.',
        ],
        details: [
          'Répétitions par créneaux de 2 h 30.',
          'Créneaux à l\'année : réunion début septembre. Séances ponctuelles : à réserver à tout moment par téléphone ou e-mail.',
        ],
        phone: '01 30 66 55 13',
        email: 'cobalt@maurepas.fr',
        link: 'https://www.maurepas.fr/index.php/Cobalt%2C-Studios-de-musiques-actuelles?idpage=15539',
        links: [
          CultureLink('Tarifs des studios 2026-2027 (PDF)',
              'https://www.maurepas.fr/download/QUE_FAIRE_A_MAUREPAS/Offre_culturelle/Cobalt/Tarifs_studios_2026-2027.pdf'),
        ],
      ),

      // ── Patrimoine ───────────────────────────────────────────────────────
      CulturePlace(
        id: 'donjon',
        type: CultureType.patrimoine,
        name: 'Donjon de Maurepas',
        address: '2 rue de l\'Église, 78310 Maurepas',
        lat: 48.772828, lng: 1.921503,
        summary: 'Vestige du château de Malrepast, détruit par les Anglais en 1432 : il reste une partie haute de 20 m du donjon.',
        details: ['Inscrit aux monuments historiques depuis 1926.'],
        link: 'https://www.maurepas.fr/index.php/Donjon?idpage=15318',
      ),
      CulturePlace(
        id: 'eglise',
        type: CultureType.patrimoine,
        name: 'Église Saint-Sauveur',
        address: '1 rue de l\'Église, 78310 Maurepas',
        lat: 48.773069, lng: 1.920141,
        summary: 'Église du vieux village : chapelle seigneuriale en bois au IXe siècle, reconstruite en meulière au XIe siècle.',
        details: ['La messe y est dite chaque dimanche.'],
        link: 'https://www.maurepas.fr/index.php/Eglise-Saint-Sauveur?idpage=15167',
      ),
      CulturePlace(
        id: 'art_ville',
        type: CultureType.patrimoine,
        name: 'Art dans la Ville',
        summary: 'Une cinquantaine d\'œuvres d\'art urbain (sculptures, mosaïques…) dans les rues, places et squares.',
        details: ['Parcours-découverte avec carte et 22 fiches d\'œuvres sur la page de la ville.'],
        link: 'https://www.maurepas.fr/index.php/Art-dans-la-Ville?idpage=15568',
      ),
      CulturePlace(
        id: 'rigoles',
        type: CultureType.patrimoine,
        name: 'Rigoles royales',
        summary: 'Vestiges du réseau creusé sous Louis XIV, à partir des années 1680, pour alimenter les fontaines de Versailles.',
        details: ['Panneaux historiques et sentiers balisés pour la promenade.'],
        link: 'https://www.maurepas.fr/index.php/Rigoles-royales?idpage=15756',
      ),
      CulturePlace(
        id: 'personnalites',
        type: CultureType.patrimoine,
        name: 'Personnalités locales',
        summary: 'Erich von Stroheim, le fresquiste Robert Lesbounit, le comte de Maurepas, le sculpteur Gérard Ramon.',
        link: 'https://www.maurepas.fr/index.php/Personnalit%C3%A9s-locales?idpage=15701',
      ),

      // ── Parcs et nature ──────────────────────────────────────────────────
      CulturePlace(
        id: 'courance',
        type: CultureType.nature,
        name: 'Bassin de la Courance',
        address: 'Départ du parking du Bassin de la Courance, près du cimetière de Villeneuve',
        lat: 48.776331, lng: 1.923644,
        summary: 'Promenade balisée de 3,14 km autour de l\'étang, devant l\'église, le donjon et un chêne remarquable.',
        details: ['Balisage jaune.', 'Parcours sensoriel et parcours de santé.'],
        link: 'https://www.maurepas.fr/index.php/Bassin-de-la-Courance?idpage=15173',
      ),
      CulturePlace(
        id: 'foret',
        type: CultureType.nature,
        name: 'Forêt domaniale de Maurepas',
        address: 'Mare aux Biches',
        lat: 48.778627, lng: 1.931836,
        summary: 'Forêt domaniale fréquentée par les randonneurs.',
        details: ['Quatre panneaux pédagogiques de l\'ONF à la Mare aux Biches.', 'Plan de la forêt (PDF) sur la page de la ville.'],
        link: 'https://www.maurepas.fr/index.php/For%C3%AAt?idpage=15172',
      ),
      CulturePlace(
        id: 'bois_nogent',
        type: CultureType.nature,
        name: 'Bois communaux (Bois de Nogent)',
        lat: 48.765398, lng: 1.945318,
        summary: 'Site naturel au cœur de la ville : bancs, jeux d\'enfants et terrain de pétanque avec gloriette.',
        link: 'https://www.maurepas.fr/index.php/Les-Bois-communaux?idpage=15605',
      ),
      CulturePlace(
        id: 'explorateurs',
        type: CultureType.nature,
        name: 'Parc des Explorateurs',
        lat: 48.762103, lng: 1.925022,
        link: 'https://www.maurepas.fr/index.php/Parc-des-Explorateurs?idpage=15747',
      ),
      CulturePlace(
        id: 'serres',
        type: CultureType.nature,
        name: 'Serres municipales',
        lat: 48.769578, lng: 1.918072,
        summary: 'Plantes de saison, vivaces, aromatiques et indigènes pour fleurir la ville, cultivées sans pesticides.',
        details: ['Ateliers et visites proposés.'],
        link: 'https://www.maurepas.fr/index.php/Les-serres-municipales?idpage=15727',
      ),
      CulturePlace(
        id: 'jardins',
        type: CultureType.nature,
        name: 'Jardins familiaux',
        summary: 'Parcelles réservées aux Maurepasiens, gérées par une association (ouverts en juin 2013).',
        details: ['Attribution par une commission d\'élus, avec liste d\'attente.', 'Inscription : fiche de renseignements à déposer en mairie.'],
        link: 'https://www.maurepas.fr/index.php/Jardins-Familiaux?idpage=15177',
      ),

      // ── Vivre à Maurepas ─────────────────────────────────────────────────
      CulturePlace(
        id: 'mairie',
        type: CultureType.pratique,
        name: 'Hôtel de ville',
        address: '1 place Charles-de-Gaulle, 78310 Maurepas',
        lat: 48.761987, lng: 1.945342,
        summary: 'Point de départ de la visite des nouveaux habitants.',
        hours: [
          'Lundi : 14 h – 17 h',
          'Mardi, mercredi, vendredi : 8 h 30 – 12 h 30 et 14 h – 17 h',
          'Jeudi : 14 h – 17 h',
          'Samedi : 9 h – 12 h 30 (hors vacances scolaires)',
        ],
        phone: '01 30 66 54 00',
        email: 'mairie@maurepas.fr',
        link: 'https://www.maurepas.fr/index.php/Visiter-Maurepas?idpage=15190',
      ),
      CulturePlace(
        id: 'marche',
        type: CultureType.pratique,
        name: 'Le marché',
        address: 'Centre-ville',
        summary: 'Mercredi matin et samedi matin.',
        details: [
          'Depuis l\'incendie de 2019, les commerces alimentaires sont installés dans une halle temporaire de 800 m².',
          'Une nouvelle halle de 1 500 m² est en projet.',
        ],
        link: 'https://www.maurepas.fr/index.php/Le-march%C3%A9?idpage=15092',
        links: [
          CultureLink('Projet de la nouvelle halle',
              'https://www.maurepas.fr/index.php/Nouvelle-halle-du-march%C3%A9?idpage=15553&afficheMenuContextuel=true'),
        ],
      ),
      CulturePlace(
        id: 'jumelages',
        type: CultureType.pratique,
        name: 'Jumelages',
        summary: 'Henstedt-Ulzburg et Usedom (Allemagne), Waterlooville (Angleterre), Tirat-Carmel (Israël).',
        details: [
          'Henstedt-Ulzburg : depuis le 22 février 1986.',
          'Usedom : officialisé en 1994.',
          'Waterlooville et Tirat-Carmel : depuis 1995.',
          'Les activités du Comité de jumelage ont lieu à la Maison de Sologne.',
        ],
        link: 'https://www.maurepas.fr/index.php/Jumelages?idpage=15228',
      ),
    ],
  ),
};

/// Mots-clés pour repérer les actus culturelles dans `city_news`
/// (minuscules sans accents : comparés au texte passé par `stripAccents`).
const kCultureKeywords = <String>[
  'concert', 'spectacle', 'exposition', 'theatre', 'mediatheque',
  'conservatoire', 'cobalt', 'patrimoine', 'festival', 'cinema', 'lecture',
  'saison culturelle', 'musique', 'danse', 'conte', 'artiste', 'jumelage',
  'marche ', 'balade', 'foret', 'donjon',
];
