/// Données statiques de l'écran « Enfance & jeunesse », par ville (`cityKey`).
///
/// Sources (relevées le 2026-12-09) :
/// - Écoles, collèges, lycées : annuaire de l'Éducation nationale
///   (data.education.gouv.fr, jeu `fr-en-annuaire-education`, commune 78383).
/// - Petite enfance, loisirs, jeunesse, démarches : maurepas.fr.
/// - Aires de jeux : OpenStreetMap (`leisure=playground`), rue la plus proche
///   d'après la Base Adresse Nationale.
/// - Positions : Base Adresse Nationale et OpenStreetMap. Pas de position
///   quand l'adresse n'est connue qu'à la rue près.

import '/backend/city_profile.dart';

enum YouthType { ecole, college, lycee, petiteEnfance, loisirs, jeunes, aireJeux }

class YouthPlace {
  const YouthPlace({
    required this.id,
    required this.type,
    required this.name,
    required this.address,
    this.lat,
    this.lng,
    this.ages = '',
    this.details = const [],
    this.phone = '',
    this.email = '',
    this.link = '',
    this.maternelle = false,
    this.elementaire = false,
    this.prive = false,
  });
  final String id;
  final YouthType type;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final String ages;
  final List<String> details;
  final String phone;
  final String email;
  final String link;

  /// Pour les écoles : niveaux et statut.
  final bool maternelle;
  final bool elementaire;
  final bool prive;

  bool get hasPosition => lat != null && lng != null;
}

/// Démarche ou fiche pratique : étapes, pièces, lien.
class YouthProcedure {
  const YouthProcedure({
    required this.id,
    required this.title,
    required this.summary,
    this.steps = const [],
    this.body = '',
    this.link = '',
    this.online = false,
  });
  final String id;
  final String title;
  final String summary;
  final List<String> steps;
  final String body;
  final String link;

  /// Vrai si la démarche se fait sur l'Espace Citoyens.
  final bool online;
}

class CityYouth {
  const CityYouth({
    required this.centerLat,
    required this.centerLng,
    required this.portalUrl,
    required this.canteenUrl,
    required this.places,
    required this.procedures,
  });
  final double centerLat;
  final double centerLng;

  /// Portail famille (inscriptions, réservations, paiements).
  final String portalUrl;

  /// Page des menus de la cantine.
  final String canteenUrl;
  final List<YouthPlace> places;
  final List<YouthProcedure> procedures;
}

const _m = 'https://www.maurepas.fr/index.php/';
const _portal =
    'https://www.espace-citoyens.net/maurepas/espace-citoyens/Home/AccueilPublic';

const kCityYouth = <String, CityYouth>{
  'maurepas': CityYouth(
    centerLat: 48.7650,
    centerLng: 1.9330,
    portalUrl: _portal,
    canteenUrl: '${_m}Restauration-scolaire?idpage=15066',
    places: [
      // ── Écoles (Éducation nationale) ──
      YouthPlace(id: 'e_haute_futaie', type: YouthType.ecole, maternelle: true, name: 'École maternelle La Haute Futaie', address: 'Avenue du Rouergue, 78310 Maurepas', lat: 48.763905, lng: 1.939963, phone: '01 30 66 53 75', email: 'ce.0780496R@ac-versailles.fr'),
      YouthPlace(id: 'e_centre', type: YouthType.ecole, maternelle: true, name: 'École maternelle Centre', address: 'Rue du Châtillonnais, 78310 Maurepas', lat: 48.763436, lng: 1.944974, phone: '01 30 66 53 68', email: 'ce.0780655N@ac-versailles.fr'),
      YouthPlace(id: 'e_malmedonne_mat', type: YouthType.ecole, maternelle: true, name: 'École maternelle La Malmedonne', address: '1 avenue du Forez, 78310 Maurepas', lat: 48.759626, lng: 1.943216, phone: '01 30 66 53 82', email: 'ce.0783269E@ac-versailles.fr'),
      YouthPlace(id: 'e_chapiteau', type: YouthType.ecole, maternelle: true, name: 'École maternelle Le Chapiteau', address: 'Rue des Tilleuls, 78310 Maurepas', lat: 48.76451, lng: 1.92515, phone: '01 30 66 53 63', email: 'ce.0781237W@ac-versailles.fr', details: ['Navette scolaire gratuite Chapiteau / La Tour']),
      YouthPlace(id: 'e_malmedonne_elem', type: YouthType.ecole, elementaire: true, name: 'École élémentaire La Malmedonne', address: 'Avenue du Rouergue, 78310 Maurepas', lat: 48.759548, lng: 1.941159, phone: '01 30 66 53 45', email: 'ce.0782103M@ac-versailles.fr', details: ['Dispositif ULIS']),
      YouthPlace(id: 'e_la_tour', type: YouthType.ecole, elementaire: true, name: 'École élémentaire La Tour', address: 'Chemin de la Mare du Bois, 78310 Maurepas', lat: 48.770021, lng: 1.91311, phone: '01 30 66 53 65', email: 'ce.0781743W@ac-versailles.fr', details: ['Navette scolaire gratuite Chapiteau / La Tour']),
      YouthPlace(id: 'e_marniere', type: YouthType.ecole, maternelle: true, elementaire: true, name: 'École primaire La Marnière', address: '24 chemin de Paris, 78310 Maurepas', lat: 48.767817, lng: 1.930216, phone: '01 30 66 53 44', email: 'ce.0780588R@ac-versailles.fr'),
      YouthPlace(id: 'e_agiot', type: YouthType.ecole, maternelle: true, elementaire: true, name: 'École primaire L\'Agiot', address: '13 square de la Tarentaise, 78310 Maurepas', lat: 48.762912, lng: 1.951989, phone: '01 30 66 53 53', email: 'ce.0780436A@ac-versailles.fr'),
      YouthPlace(id: 'e_coudrays', type: YouthType.ecole, maternelle: true, elementaire: true, name: 'École primaire Les Coudrays', address: 'Avenue de Picardie, 78310 Maurepas', lat: 48.771464, lng: 1.937438, phone: '01 30 66 53 66', email: 'ce.0780586N@ac-versailles.fr'),
      YouthPlace(id: 'e_friches', type: YouthType.ecole, maternelle: true, elementaire: true, name: 'École primaire Les Friches', address: 'Boulevard du Rhin, 78310 Maurepas', lat: 48.771766, lng: 1.941225, phone: '01 30 66 53 43', email: 'ce.0781268E@ac-versailles.fr'),
      YouthPlace(id: 'e_bessieres', type: YouthType.ecole, maternelle: true, elementaire: true, name: 'École primaire Les Bessières', address: 'Rue de Noirmoutier, 78310 Maurepas', lat: 48.762499, lng: 1.936075, phone: '01 30 66 53 42', email: 'ce.0780305H@ac-versailles.fr'),
      YouthPlace(id: 'e_montessori', type: YouthType.ecole, maternelle: true, elementaire: true, prive: true, name: 'École Montessori (Centre de rencontres enfantines)', address: '10 chemin du Vivier, 78310 Maurepas', lat: 48.778186, lng: 1.907463, phone: '01 30 66 39 61', email: 'cremontessori@free.fr', details: ['École privée']),
      // ── Collèges et lycées ──
      YouthPlace(id: 'c_pergaud', type: YouthType.college, name: 'Collège Louis Pergaud', address: '15 avenue de Limagne, 78310 Maurepas', lat: 48.763804, lng: 1.943685, phone: '01 30 50 27 01', email: '0780419G@ac-versailles.fr', link: 'https://clg-pergaud-maurepas.ac-versailles.fr/', details: ['Avec une SEGPA (section d\'enseignement général et professionnel adapté)']),
      YouthPlace(id: 'c_dumas', type: YouthType.college, name: 'Collège Alexandre Dumas', address: 'Avenue de la Villedieu, 78310 Maurepas', lat: 48.769991, lng: 1.945287, phone: '01 30 13 75 20', email: '0780720J@ac-versailles.fr', link: 'https://clg-dumas-maurepas.ac-versailles.fr/'),
      YouthPlace(id: 'l_7mares', type: YouthType.lycee, name: 'Lycée Les 7 Mares', address: '13 rue de la Beauce, 78310 Maurepas', lat: 48.767108, lng: 1.945052, phone: '01 30 13 98 98', email: '0780515l@ac-versailles.fr', link: 'https://lyc-7mares-maurepas.ac-versailles.fr/'),
      YouthPlace(id: 'l_dumont', type: YouthType.lycee, name: 'Lycée Dumont d\'Urville', address: '2 avenue de Franche-Comté, 78310 Maurepas', lat: 48.764236, lng: 1.952166, phone: '01 30 16 46 10', email: '0781883Y@ac-versailles.fr', link: 'https://lyc-dumont-maurepas.ac-versailles.fr/', details: ['Lycée polyvalent, avec une section professionnelle']),
      // ── Petite enfance ──
      YouthPlace(id: 'pe_creches', type: YouthType.petiteEnfance, name: 'Crèches collectives municipales', address: 'Maurepas', ages: 'De 10 semaines à 3 ans',
          details: ['Repas fournis par Ansamble', 'Inscription dès le 3e mois de grossesse (voir Démarches)'],
          link: '${_m}Cr%C3%A8ches-collectives-municipales?idpage=1383'),
      YouthPlace(id: 'pe_escale', type: YouthType.petiteEnfance, name: 'L\'Escale — Relais petite enfance (RPE)', address: 'Avenue de Limagne, 78310 Maurepas', ages: '0 – 6 ans',
          details: ['Relais petite enfance : informations sur les modes d\'accueil, assistants maternels'],
          phone: '01 30 66 53 16', email: 'rpe@maurepas.fr', link: '${_m}RPE-%28relais-petite-enfance%29?idpage=1392'),
      YouthPlace(id: 'pe_laep', type: YouthType.petiteEnfance, name: 'Lieu d\'accueil enfants-parents (LAEP)', address: 'Les Coudrays (rue de Bassigny) et L\'Escale', ages: 'Enfants avec leurs parents',
          details: ['Mardi 9 h 30 – 12 h aux Coudrays, rue de Bassigny', 'Jeudi 15 h – 17 h à L\'Escale'],
          link: '${_m}LAEP?idpage=151'),
      YouthPlace(id: 'pe_micro', type: YouthType.petiteEnfance, name: 'Micro-crèches privées', address: 'Maurepas',
          details: ['Contacter directement chaque structure'],
          link: '${_m}Micro-cr%C3%A8ches-priv%C3%A9es?idpage=15629'),
      YouthPlace(id: 'pe_relais_famille', type: YouthType.petiteEnfance, name: 'Relais Famille — soutien à la parentalité', address: 'Rond-point Jean Moulin, 78310 Maurepas (Relais Marianne)', lat: 48.769212, lng: 1.940838,
          details: ['Gratuit et ouvert aux familles', 'Lundi 13 h 30 – 17 h ; mardi et vendredi 8 h 30 – 12 h et 13 h 30 – 17 h ; mercredi 9 h – 12 h et 13 h 30 – 17 h ; jeudi 13 h 30 – 17 h'],
          phone: '01 30 66 53 47', email: 'relais.famille@maurepas.fr', link: '${_m}Relais-Famille?idpage=15180'),
      // ── Loisirs ──
      YouthPlace(id: 'l_clp', type: YouthType.loisirs, name: 'Centre de loisirs primaire (CLP)', address: 'Chemin des Petits Fossés, 78310 Maurepas', lat: 48.767605, lng: 1.915591, ages: '6 – 12 ans',
          details: ['De 7 h à 19 h', 'Pendant les vacances : accueil au centre de la Marnière'],
          phone: '01 30 49 95 39', email: 'clp@maurepas.fr', link: '${_m}Centre-de-loisirs-primaire?idpage=15070'),
      YouthPlace(id: 'l_marniere', type: YouthType.loisirs, name: 'Centre d\'accueil de la Marnière (vacances)', address: '24 chemin de Paris, 78310 Maurepas', lat: 48.767671, lng: 1.929689, ages: '6 – 12 ans',
          details: ['Accueil extrascolaire pendant les vacances, de 7 h à 19 h'],
          phone: '01 30 66 53 85', link: '${_m}Accueil-Extra-scolaire-%28vacances%29?idpage=15293'),
      YouthPlace(id: 'l_mat_bessieres', type: YouthType.loisirs, name: 'Centre de loisirs maternel des Bessières', address: 'Les Bessières, 78310 Maurepas', lat: 48.763265, lng: 1.935949, ages: '3 – 6 ans',
          link: '${_m}Centres-de-loisirs-maternels?idpage=15069'),
      YouthPlace(id: 'l_mat_malmedonne', type: YouthType.loisirs, name: 'Centre de loisirs maternel de la Malmedonne', address: 'La Malmedonne, 78310 Maurepas', ages: '3 – 6 ans',
          link: '${_m}Centres-de-loisirs-maternels?idpage=15069'),
      YouthPlace(id: 'l_mat_friches', type: YouthType.loisirs, name: 'Centre de loisirs maternel des Friches', address: 'Les Friches, 78310 Maurepas', ages: '3 – 6 ans',
          link: '${_m}Centres-de-loisirs-maternels?idpage=15069'),
      // ── Jeunes ──
      YouthPlace(id: 'j_mille_club', type: YouthType.jeunes, name: 'Le Mille Club', address: '7 avenue de Normandie, 78310 Maurepas', ages: '11 – 17 ans',
          details: ['Période scolaire : mardi et jeudi 16 h – 19 h, mercredi 14 h – 19 h, vendredi 16 h – 21 h, samedi 14 h – 21 h', 'Vacances : lundi, mardi et jeudi 13 h 30 – 19 h, mercredi et vendredi 13 h 30 – 21 h', 'Inscription avec le dossier jeunesse (carte jeune)'],
          phone: '01 30 66 53 86', email: 'milleclub@maurepas.fr', link: '${_m}Le-Mille-Club?idpage=15361'),
      YouthPlace(id: 'j_tridim', type: YouthType.jeunes, name: 'Le Tridim', address: 'Maurepas', ages: '16 – 25 ans',
          details: ['Espace jeunes adultes'], link: '${_m}Le-Tridim?idpage=15362'),
      YouthPlace(id: 'j_bij', type: YouthType.jeunes, name: 'Boutique Infos Jeunes (BIJ)', address: 'Maurepas',
          details: ['Information jeunesse : études, emploi, logement, projets'], link: '${_m}Boutique-Infos-Jeunes-%28BIJ%29?idpage=15360'),
      YouthPlace(id: 'j_conseil', type: YouthType.jeunes, name: 'Conseil des jeunes', address: 'Maurepas', ages: '11 – 17 ans',
          details: ['Inscription lors des campagnes de renouvellement'], link: '${_m}Conseil-des-Jeunes?idpage=15669'),
      YouthPlace(id: 'j_mission_locale', type: YouthType.jeunes, name: 'Mission locale SQY', address: 'Z.A. du Buisson de la Couldre, 1 rue des Hêtres, 78190 Trappes', ages: '16 – 25 ans',
          details: ['Orientation, formation, emploi'], phone: '01 30 80 06 03', link: 'http://www.mlsqye.org'),
      YouthPlace(id: 'j_e2c', type: YouthType.jeunes, name: 'École de la 2e chance (E2C78)', address: '20 rue Roger Hennequin, 78190 Trappes', ages: '18 – 25 ans',
          details: ['Formation pour les jeunes sans diplôme ni qualification'], phone: '01 30 16 17 07', link: 'http://www.e2c78.fr'),
      YouthPlace(id: 'j_afij', type: YouthType.jeunes, name: 'AFIJ', address: '2 bis avenue Joseph Kessel, 78180 Montigny-le-Bretonneux',
          details: ['Accompagnement vers l\'emploi des jeunes diplômés'], phone: '01 30 51 16 32', link: 'http://www.afij78.fr'),
      // ── Aires de jeux (OpenStreetMap) ──
      YouthPlace(id: 'a_val_essonne', type: YouthType.aireJeux, name: 'Aire de jeux — Allée du Val d\'Essonne', address: 'Près de l\'allée du Val d\'Essonne', lat: 48.764981, lng: 1.945939),
      YouthPlace(id: 'a_pasteur', type: YouthType.aireJeux, name: 'Aire de jeux — Avenue Louis Pasteur', address: 'Près de l\'avenue Louis Pasteur', lat: 48.761452, lng: 1.913468),
      YouthPlace(id: 'a_ajoncs', type: YouthType.aireJeux, name: 'Aire de jeux — Square des Ajoncs', address: 'Près du square des Ajoncs', lat: 48.768037, lng: 1.914685),
      YouthPlace(id: 'a_vosges', type: YouthType.aireJeux, name: 'Aire de jeux — Allée des Vosges', address: 'Près de l\'allée des Vosges', lat: 48.773625, lng: 1.936598),
      YouthPlace(id: 'a_claude_bernard', type: YouthType.aireJeux, name: 'Aire de jeux — Rue Claude Bernard', address: 'Près de la rue Claude Bernard', lat: 48.760586, lng: 1.930178),
      YouthPlace(id: 'a_gascogne', type: YouthType.aireJeux, name: 'Aire de jeux — Place de Gascogne', address: 'Place de Gascogne', lat: 48.760155, lng: 1.937956),
      YouthPlace(id: 'a_velay', type: YouthType.aireJeux, name: 'Aire de jeux — Square du Velay', address: 'Square du Velay', lat: 48.758976, lng: 1.94331),
      YouthPlace(id: 'a_penthievre', type: YouthType.aireJeux, name: 'Aire de jeux — Rue de Penthièvre', address: 'Rue de Penthièvre', lat: 48.766604, lng: 1.931939),
      YouthPlace(id: 'a_retz', type: YouthType.aireJeux, name: 'Aire de jeux — Square de Retz', address: 'Près du square de Retz', lat: 48.76318, lng: 1.936365),
      YouthPlace(id: 'a_sarthe', type: YouthType.aireJeux, name: 'Aire de jeux — Square de la Sarthe', address: 'Près du square de la Sarthe', lat: 48.765327, lng: 1.941389),
      YouthPlace(id: 'a_iroise', type: YouthType.aireJeux, name: 'Aire de jeux — Avenue de l\'Iroise', address: 'Près de l\'avenue de l\'Iroise', lat: 48.763979, lng: 1.9279),
      YouthPlace(id: 'a_anjou', type: YouthType.aireJeux, name: 'Aire de jeux — Square d\'Anjou', address: 'Square d\'Anjou', lat: 48.76425, lng: 1.936853, ages: '2 – 12 ans'),
      YouthPlace(id: 'a_val_loire', type: YouthType.aireJeux, name: 'Aire de jeux — Rue du Val de Loire', address: 'Près de la rue du Val de Loire', lat: 48.762674, lng: 1.940396),
    ],
    procedures: [
      YouthProcedure(
        id: 'creche',
        title: 'Inscrire mon enfant en crèche',
        summary: 'Dès le 3e mois de grossesse, sur rendez-vous.',
        online: true,
        steps: [
          'Ouvert aux habitants de Maurepas dès le 3e mois de grossesse',
          'Prendre rendez-vous en ligne sur l\'Espace Citoyens',
          'Pièces : justificatif de domicile de moins de 3 mois, pièces d\'identité des parents, livret de famille, certificat de grossesse, numéro d\'allocataire CAF, extrait d\'acte de naissance',
          'La demande est ensuite placée sur liste d\'attente ; des réunions d\'information sont proposées',
        ],
        link: '${_m}Inscrire-mon-enfant-en-cr%C3%A8che?idpage=15289',
      ),
      YouthProcedure(
        id: 'ecole',
        title: 'Inscrire mon enfant à l\'école',
        summary: 'Nouveaux arrivants et entrée en petite section.',
        body: 'L\'inscription concerne les nouveaux habitants et les enfants qui entrent en petite section. Les dates et pièces à fournir sont publiées sur la page de la Ville.',
        link: '${_m}Inscrire-mon-enfant-%C3%A0-l-%C3%A9cole?idpage=15179',
      ),
      YouthProcedure(
        id: 'periscolaire',
        title: 'Activités péri et extrascolaires',
        summary: 'Cantine, accueils du matin et du soir, mercredis, étude.',
        online: true,
        steps: [
          'Calculer d\'abord son quotient familial',
          'S\'inscrire avant la rentrée ou en cours d\'année, sur l\'Espace Citoyens ou en mairie',
          'Vérifier les numéros de téléphone et les contacts d\'urgence',
          'Réservations modifiables sans frais jusqu\'à la veille (J-1)',
          'Absence remboursée seulement avec un certificat médical fourni sous 5 jours',
          'Présence sans réservation : majoration de 25 %',
        ],
        link: '${_m}Inscriptions-aux-activit%C3%A9s-p%C3%A9ri-et-extrascolaires?idpage=15297',
      ),
      YouthProcedure(
        id: 'vacances',
        title: 'Inscriptions aux vacances scolaires',
        summary: 'Réserver l\'accueil de loisirs pendant les vacances.',
        online: true,
        steps: [
          'Réserver pendant la période d\'inscription annoncée par la Ville avant chaque vacances',
          'Sur l\'Espace Citoyens, par e-mail à enfance@maurepas.fr avec la fiche de réservation, ou en mairie',
          'Après la date limite : selon les places restantes, avec une majoration de 25 %',
        ],
        link: '${_m}Inscriptions-vacances-scolaires?idpage=15390',
      ),
      YouthProcedure(
        id: 'quotient',
        title: 'Calculer mon quotient familial',
        summary: 'Indispensable pour les tarifs des activités.',
        online: true,
        body: 'Le quotient familial se calcule chaque année sur l\'Espace Citoyens ou au guichet de la mairie. Il fixe le tarif de la cantine, des accueils et des centres de loisirs.',
        link: '${_m}Calculer-mon-quotient-familial?idpage=15257',
      ),
      YouthProcedure(
        id: 'etude',
        title: 'Étude surveillée',
        summary: 'Du CE1 au CM2, lundi, mardi et jeudi.',
        online: true,
        body: 'Lundi, mardi et jeudi de 16 h 30 à 17 h 30, du CE1 au CM2. Inscription sur l\'Espace Citoyens.',
        link: '${_m}Etude-surveill%C3%A9e?idpage=15294',
      ),
      YouthProcedure(
        id: 'cantine',
        title: 'Restauration scolaire',
        summary: 'Repas préparés par Sodexo, menus en ligne.',
        online: true,
        body: 'La restauration scolaire est assurée par Sodexo. Les animateurs et les ATSEM surveillent et accompagnent les enfants pendant le repas. Inscription sur l\'Espace Citoyens ; les menus et la liste des allergènes sont publiés sur la page de la Ville.',
        link: '${_m}Restauration-scolaire?idpage=15066',
      ),
      YouthProcedure(
        id: 'guide',
        title: 'Guide des familles 2026-2027',
        summary: 'Tous les services, tarifs et contacts en un document.',
        body: 'Le guide des familles rassemble les informations sur les écoles, la restauration, les accueils de loisirs et les tarifs.',
        link: 'https://www.maurepas.fr/download/KIOSQUE/2026/Guide_des_familles_2026-2027BAT16_06_2026.pdf',
      ),
    ],
  ),
};

/// Mots-clés (sans accents, en minuscules) des actus enfance et jeunesse.
const kYouthKeywords = [
  'ecole', 'creche', 'enfant', 'jeune', 'jeunesse', 'vacances',
  'centre de loisirs', 'cantine', 'rentree', 'college', 'lycee',
  'famille', 'parent', 'mille club', 'ado', 'scolaire', 'bebe',
];

/// Écran générique pour une commune sans données relevées à la main :
/// écoles, collèges et lycées de l'annuaire de l'Éducation nationale (via
/// la fiche de commune), et site de la mairie comme portail.
CityYouth? cityYouthFromProfile(CityProfile p) {
  final places = <YouthPlace>[];
  for (final s in p.schools) {
    final type = s.isEcole
        ? YouthType.ecole
        : s.isCollege
            ? YouthType.college
            : s.isLycee
                ? YouthType.lycee
                : null;
    if (type == null) continue;
    places.add(YouthPlace(
      id: s.id.isNotEmpty ? s.id : s.name,
      type: type,
      name: s.name,
      address: [s.address, s.postcode].where((x) => x.isNotEmpty).join(', '),
      lat: s.lat,
      lng: s.lng,
      phone: s.phone,
      email: s.email,
      link: s.website,
      maternelle: s.maternelle,
      elementaire: s.elementaire,
      prive: !s.isPublic,
    ));
  }
  final lat = p.commune?.lat ?? p.mairie?.lat;
  final lng = p.commune?.lng ?? p.mairie?.lng;
  if (places.isEmpty || lat == null || lng == null) return null;
  return CityYouth(
    centerLat: lat,
    centerLng: lng,
    portalUrl: p.mairie?.website ?? '',
    canteenUrl: '',
    places: places,
    procedures: const [],
  );
}
