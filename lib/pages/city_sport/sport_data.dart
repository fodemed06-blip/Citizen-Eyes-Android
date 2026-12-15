/// Données statiques de l'écran « Sport », par ville (clé `cityKey`).
///
/// Sources (relevées le 2026-12-09) :
/// - Équipements : maurepas.fr, pages « Équipements sportifs » (Parc des
///   Sports, Stade du Bois, Gymnases, Tennis, Skate-park, City stade, Street
///   Workout, Castalia).
/// - Clubs : annuaire des associations de maurepas.fr (fiches lues mot pour
///   mot). Les e-mails cachés derrière le formulaire « Nous écrire » ne
///   sont pas repris : seuls ceux écrits en clair dans la fiche le sont.
/// - Positions : Base Adresse Nationale et OpenStreetMap.

enum SportPlaceType { stade, gymnase, libre, piscine, tennis }

enum ClubFamily { ballon, raquette, athle, combat, danse, forme, nature, scolaire }

class SportPlace {
  const SportPlace({
    required this.id,
    required this.type,
    required this.name,
    required this.address,
    required this.sports,
    this.lat,
    this.lng,
    this.details = const [],
    this.phone = '',
    this.email = '',
    this.link = '',
    this.freeAccess = false,
  });
  final String id;
  final SportPlaceType type;
  final String name;
  final String address;

  /// Sports pratiqués, en une ligne.
  final String sports;

  /// Position, ou null si elle n'est pas connue (pas de marqueur).
  final double? lat;
  final double? lng;
  final List<String> details;
  final String phone;
  final String email;
  final String link;

  /// Accès libre, sans club ni réservation (lieux de rendez-vous).
  final bool freeAccess;

  bool get hasPosition => lat != null && lng != null;
}

class SportClub {
  const SportClub({
    required this.name,
    required this.family,
    required this.sports,
    required this.where,
    this.details = '',
    this.phone = '',
    this.email = '',
    this.website = '',
  });
  final String name;
  final ClubFamily family;

  /// Disciplines, en une ligne.
  final String sports;

  /// Lieux (et horaires quand la fiche les donne).
  final String where;

  /// Public, inscription…
  final String details;
  final String phone;
  final String email;
  final String website;
}

class SportInfo {
  const SportInfo(
      {required this.title, required this.summary, required this.body, this.link = ''});
  final String title;
  final String summary;
  final String body;
  final String link;
}

class CitySport {
  const CitySport({
    required this.centerLat,
    required this.centerLng,
    required this.places,
    required this.clubs,
    required this.infos,
    this.directoryUrl = '',
  });
  final double centerLat;
  final double centerLng;
  final List<SportPlace> places;
  final List<SportClub> clubs;
  final List<SportInfo> infos;

  /// Annuaire officiel des associations.
  final String directoryUrl;
}

const _m = 'https://www.maurepas.fr/index.php/';

const kCitySport = <String, CitySport>{
  'maurepas': CitySport(
    centerLat: 48.7650,
    centerLng: 1.9300,
    directoryUrl: '${_m}Annuaire-des-associations?idpage=15261',
    places: [
      // ── Accès libre ──
      SportPlace(id: 'stade_bois', type: SportPlaceType.libre, freeAccess: true, name: 'Stade du Bois', address: 'Place Henstedt-Ulzburg, 78310 Maurepas', lat: 48.767807, lng: 1.940677,
          sports: 'Athlétisme, basket, street workout, multisport, skate',
          details: ['Espace en accès libre', 'Piste synthétique éclairée de 250 m (4 couloirs)', '10 paniers de basket, aires de sauts et de lancers', 'Street workout, city stade et skate-park sur place'],
          email: 'stade@maurepas.fr', link: '${_m}Stade-du-Bois?idpage=15157'),
      SportPlace(id: 'street_workout', type: SportPlaceType.libre, freeAccess: true, name: 'Street workout', address: 'Stade du Bois, place Henstedt-Ulzburg',
          sports: 'Musculation au poids du corps, gainage, équilibre',
          details: ['Accès libre', 'Agrès extérieurs de renforcement musculaire, de gymnastique et d\'équilibre'],
          link: '${_m}Street-Workout?idpage=15162'),
      SportPlace(id: 'city_stade', type: SportPlaceType.libre, freeAccess: true, name: 'City stade', address: 'Stade du Bois, place Henstedt-Ulzburg',
          sports: 'Foot, basket, hand, volley, badminton',
          details: ['Accès libre et gratuit, sans réservation ni club', 'Terrain synthétique d\'environ 575 m²'],
          link: '${_m}City-stade?idpage=15161'),
      SportPlace(id: 'skate_park', type: SportPlaceType.libre, freeAccess: true, name: 'Skate-park', address: 'Stade du Bois, place Henstedt-Ulzburg',
          sports: 'Skate, roller, BMX, trottinette',
          details: ['Accès libre, à partir de 8 ans', 'Skate-park en béton de 72 m de long (362 m²) : bowl, rails, rampes, curbs, pyramide'],
          link: '${_m}Skate-park?idpage=15160'),
      SportPlace(id: 'parcours_sportif', type: SportPlaceType.libre, freeAccess: true, name: 'Parcours sportif', address: 'Nord de Maurepas (d\'après OpenStreetMap)', lat: 48.7746, lng: 1.9245,
          sports: 'Course, agrès de fitness',
          details: ['Accès libre', 'Une dizaine d\'agrès de fitness le long du parcours']),
      // ── Stades ──
      SportPlace(id: 'parc_bout_clos', type: SportPlaceType.stade, name: 'Parc des Sports du Bout des Clos', address: 'RD 13, 78310 Maurepas', lat: 48.766147, lng: 1.91358,
          sports: 'Football, rugby, athlétisme, pétanque, tir à l\'arc, danse',
          details: ['3 terrains en herbe et un terrain synthétique éclairé', 'Piste d\'athlétisme de 400 m', 'Terrain de basket 3x3 et beach-volley', 'Boulodrome et pas de tir à l\'arc éclairés', 'Club-house, 2 000 places, 16 vestiaires'],
          phone: '01 34 61 21 10', email: 'stade@maurepas.fr', link: '${_m}Parc-des-Sports?idpage=15156'),
      // ── Gymnases ──
      SportPlace(id: 'gym_malmedonne', type: SportPlaceType.gymnase, name: 'Gymnase de la Malmedonne', address: 'Avenue du Rouergue, 78310 Maurepas', lat: 48.760156, lng: 1.940811,
          sports: 'Basket, badminton, hand, gymnastique, twirling',
          details: ['Salle de basket de 600 m² (200 places)', 'Grande salle multisport de 1 100 m² (360 places)'],
          phone: '01 30 66 55 12', email: 'gymnase@maurepas.fr', link: '${_m}Gymnases?idpage=15158'),
      SportPlace(id: 'gym_bois', type: SportPlaceType.gymnase, name: 'Gymnase du Bois (COSEC)', address: 'Avenue de Normandie, 78310 Maurepas', lat: 48.76675, lng: 1.939574,
          sports: 'Gymnastique aux agrès, arts martiaux, musculation',
          details: ['2 097 m², dont une salle de musculation'],
          phone: '01 30 66 53 41', email: 'gymnase@maurepas.fr', link: '${_m}Gymnases?idpage=15158'),
      SportPlace(id: 'gym_bessieres', type: SportPlaceType.gymnase, name: 'Gymnase des Bessières', address: '1 rue du Raz, 78310 Maurepas', lat: 48.763272, lng: 1.934612,
          sports: 'Tennis de table, escrime, volley, basket, hand, danse, escalade, futsal',
          details: ['2 280 m²', 'Aussi : gymnastique, tir à l\'arc, twirling'],
          phone: '01 30 66 53 49', email: 'gymnase@maurepas.fr', link: '${_m}Gymnases?idpage=15158'),
      SportPlace(id: 'cesa', type: SportPlaceType.gymnase, name: 'Centre éducatif et sportif de l\'Agiot (CESA)', address: 'Square du Dauphiné, 78310 Maurepas', lat: 48.762983, lng: 1.950516,
          sports: 'Danse, judo, karaté, boxe française, gymnastique, yoga',
          details: ['695 m²', 'Aussi : sanshidô, shorinji-kempo'],
          phone: '01 30 66 53 40', link: '${_m}Gymnases?idpage=15158'),
      // ── Tennis et piscine ──
      SportPlace(id: 'tennis', type: SportPlaceType.tennis, name: 'Tennis municipaux', address: '31 bis rue de Chevreuse, 78310 Maurepas', lat: 48.763139, lng: 1.927427,
          sports: 'Tennis, mini-tennis',
          details: ['6 courts extérieurs (dont 4 éclairés) et 3 courts couverts éclairés', 'Mur d\'entraînement et club-house', 'Du lundi au vendredi 9 h – 22 h, samedi et dimanche 9 h – 20 h'],
          phone: '01 34 61 21 12', link: '${_m}Tennis-municipaux?idpage=15159'),
      SportPlace(id: 'castalia', type: SportPlaceType.piscine, name: 'Centre aqualudique Castalia', address: '1 avenue de Picardie, 78310 Maurepas', lat: 48.768855, lng: 1.940101,
          sports: 'Natation, plongée',
          details: ['Centre aquatique intercommunal Élancourt – Maurepas'],
          link: '${_m}Centre-Aqualudique-Castalia-?idpage=1522'),
    ],
    clubs: [
      // ── Sports de ballon ──
      SportClub(name: 'AS Maurepas Football (ASM)', family: ClubFamily.ballon, sports: 'Football', where: 'Parc des Sports du Bout des Clos (club-house)', details: 'École de football reconnue par la FFF.', phone: '06 82 49 55 56', website: 'http://www.maurepasas.fr'),
      SportClub(name: 'Basket Club de Maurepas (BCM)', family: ClubFamily.ballon, sports: 'Basket, mini-basket (4–11 ans), loisir', where: 'Gymnases de la Malmedonne et des Bessières', details: 'Inscription au Forum et sur place en septembre.', phone: '06 14 59 80 25', website: 'http://www.bcmaurepas.com'),
      SportClub(name: 'Élancourt Maurepas Handball (EMHB)', family: ClubFamily.ballon, sports: 'Handball, dès 7 ans', where: 'Malmedonne (mardi, jeudi), Bessières (lundi), Lionel Terray à Élancourt', details: 'Compétition ou loisir, jeunes et adultes.', phone: '06 20 13 32 59', website: 'http://www.emhb.org'),
      SportClub(name: 'Maurepas Volley-ball', family: ClubFamily.ballon, sports: 'Volley loisir, dès 16 ans', where: 'Gymnase des Bessières', details: 'Championnat 4x4 possible en semaine.', phone: '06 26 87 25 08'),
      // ── Raquettes ──
      SportClub(name: 'Tennis Club de Maurepas (TCM)', family: ClubFamily.raquette, sports: 'Tennis, école de 4 à 18 ans, adultes', where: 'Tennis municipaux, rue de Chevreuse', details: 'Inscription au Forum et en septembre au club-house.', phone: '01 34 61 21 12', website: 'https://bit.ly/3q0TBad'),
      SportClub(name: 'Club Badminton Maurepas (CBM78)', family: ClubFamily.raquette, sports: 'Badminton, loisir et compétition', where: 'Gymnase de la Malmedonne', details: '150 licenciés. Inscription dès la rentrée au gymnase.', phone: '06 12 17 79 56', website: 'https://badmintonmaurepas.jimdofree.com'),
      SportClub(name: 'AS Maurepas Tennis de Table (ASMTT)', family: ClubFamily.raquette, sports: 'Tennis de table, tous âges', where: 'Gymnase des Bessières', details: 'Loisir ou compétition.', phone: '06 16 35 09 62', website: 'http://www.maurepasping.fr'),
      // ── Athlétisme et gymnastique ──
      SportClub(name: 'Entente Athlétique SQY (EASQY)', family: ClubFamily.athle, sports: 'Athlétisme dès 4 ans, running, athlé santé', where: 'Parc des Sports du Bout des Clos, gymnase Malmedonne l\'hiver', details: 'Section pour les personnes en situation de handicap.', phone: '06 41 07 16 93', website: 'https://easqy.fr'),
      SportClub(name: 'Gymnastique Volontaire Maurepas (GVM)', family: ClubFamily.athle, sports: 'Sport santé : renfo, cardio, pilates, marche nordique…', where: 'Gymnases des Bessières, du Bois et CESA', details: '43 heures de cours par semaine.', phone: '06 73 58 93 48', website: 'http://www.gv-maurepas.fr'),
      SportClub(name: 'Gymnastique Élancourt-Maurepas (GEM)', family: ClubFamily.athle, sports: 'Gymnastique aux agrès, parcours pour les petits', where: 'Gymnase du Bois', details: 'Inscription au Forum.'),
      SportClub(name: 'GR Élancourt Maurepas', family: ClubFamily.athle, sports: 'Gymnastique rythmique, baby gym, remise en forme', where: 'Gymnase des Bessières, complexe de l\'Europe et Palais des sports (Élancourt)'),
      SportClub(name: 'Twirling-Bâton', family: ClubFamily.athle, sports: 'Twirling, dès 6 ans', where: 'Gymnases Chastanier (mardi) et Lionel Terray (vendredi) à Élancourt', phone: '06 81 22 60 32', email: 'muriel.louveau@wanadoo.fr'),
      // ── Arts martiaux et combat ──
      SportClub(name: 'Agiot Maurepas Judo 78', family: ClubFamily.combat, sports: 'Judo, jujitsu, taïso, ne-waza, dès 4 ans', where: 'CESA : lundi, mercredi et samedi', details: 'Certificat médical obligatoire.', phone: '06 08 96 29 36', email: 'lecourts@wanadoo.fr', website: 'http://stephjudo.free.fr/blog/'),
      SportClub(name: 'Sport et Santé Taekwondo-Karaté-Full Contact', family: ClubFamily.combat, sports: 'Taekwondo, karaté, full-contact, dès 6 ans', where: 'CESA (vendredi) et Élancourt', details: '2 cours d\'essai offerts.', phone: '06 63 65 43 63'),
      SportClub(name: 'École de Boxe Française (EBFEM)', family: ClubFamily.combat, sports: 'Savate boxe française, savate forme, canne de combat', where: 'Gymnase du Bois, Stade du Bois, Bessières et Élancourt', details: 'Ados et adultes, loisir ou compétition.', phone: '06 13 33 40 02', website: 'http://ebfem78.wix.com/ebfem-ecole-boxe-78'),
      SportClub(name: 'AITO Maurepas', family: ClubFamily.combat, sports: 'Self-défense, combat, enfants dès 4 ans, handisport', where: 'Gymnase du Bois', phone: '06 50 97 27 75', website: 'http://www.aito-78.fr'),
      SportClub(name: 'Aïki-Taï-Do Club de Maurepas', family: ClubFamily.combat, sports: 'Self-défense sans compétition, dès 7 ans', where: 'Gymnase du Bois', phone: '06 12 04 83 73', website: 'http://www.aikitaido-club-maurepas.org'),
      SportClub(name: 'Sanshido Maurepas', family: ClubFamily.combat, sports: 'Arts martiaux et fitness (HIIT), self-défense', where: 'CESA', phone: '06 67 36 58 67', website: 'http://sanshido.wordpress.com/'),
      SportClub(name: 'Masque de Fer — cercle d\'escrime', family: ClubFamily.combat, sports: 'Escrime (sabre), enfants à adultes', where: 'Gymnase des Bessières : mardi, jeudi et samedi matin', details: 'Séance d\'essai. Certificat médical obligatoire.', phone: '06 60 16 75 03', website: 'http://masquedefer.fr'),
      SportClub(name: 'Nunchaku 78', family: ClubFamily.combat, sports: 'Nunchaku combat, technique et artistique', where: 'Lieu non précisé', phone: '06 64 81 73 19', website: 'http://nunchaku78.free.fr'),
      // ── Danse ──
      SportClub(name: 'Factory Dance', family: ClubFamily.danse, sports: 'Hip-hop, jazz, dès 8 ans', where: 'Gymnase des Bessières, lundi 19 h – 22 h', website: 'http://www.factorydance.fr'),
      SportClub(name: 'Modern\'Dance', family: ClubFamily.danse, sports: 'Hip-hop, dès 8 ans et adultes', where: 'Gymnase des Bessières', phone: '06 61 93 55 49'),
      SportClub(name: 'D-Light', family: ClubFamily.danse, sports: 'Hip-hop, dès 6 ans', where: 'Gymnase des Bessières, mardi et jeudi', phone: '06 72 57 81 63'),
      SportClub(name: 'World Step Events (WSE)', family: ClubFamily.danse, sports: 'Hip-hop, break, house, tous publics', where: 'CESA et gymnase des Bessières', phone: '06 51 41 44 80'),
      SportClub(name: 'Multy K\'Dances', family: ClubFamily.danse, sports: 'Zumba, kizomba, salsa, west coast, danse africaine', where: 'Parc des Sports du Bout des Clos, lundi au jeudi 18 h – 22 h', phone: '07 69 94 54 65', website: 'http://www.multykdances.com'),
      SportClub(name: 'École de Danse Classique (EDCM)', family: ClubFamily.danse, sports: 'Danse classique dès 4 ans, adultes', where: 'Gymnase des Bessières', phone: '06 83 17 18 04', website: 'https://ecole-danse-classique-maurepas.fr/'),
      SportClub(name: 'Agiot Loisirs', family: ClubFamily.danse, sports: 'Danse enfants et adultes, bien-être, fitness', where: 'Maurepas', phone: '06 98 40 88 17', website: 'https://agiot-loisirs-maurepas.com'),
      SportClub(name: 'Association Country RN10', family: ClubFamily.danse, sports: 'Danse country en ligne, tous niveaux', where: 'Maison du Voisinage des Coudrays, jeudi 18 h – 21 h', details: 'Séance d\'essai possible.', phone: '06 14 96 88 92', website: 'http://country-rn10-13.webself.net'),
      SportClub(name: 'Farandole', family: ClubFamily.danse, sports: 'Danses d\'Israël et traditionnelles', where: 'Maison du Voisinage des Coudrays, mercredi 19 h 30 – 22 h', details: '2 premiers cours gratuits.', phone: '06 87 26 32 78', website: 'http://78farandole.eklablog.com'),
      SportClub(name: 'Mien-Sa', family: ClubFamily.danse, sports: 'Danse d\'Afrique de l\'Ouest, percussions', where: 'Maurepas', phone: '06 01 20 38 85'),
      // ── Forme et bien-être ──
      SportClub(name: 'Fitness Club Maurepas', family: ClubFamily.forme, sports: 'Musculation', where: 'Gymnase du Bois (COSEC), chaque soir et samedi après-midi', phone: '06 14 63 41 66'),
      SportClub(name: 'Cercle de Yoga de Maurepas', family: ClubFamily.forme, sports: 'Viniyoga, tous niveaux', where: 'CESA : mardi, mercredi et vendredi', phone: '06 79 15 84 31'),
      SportClub(name: 'Yoga pour tous', family: ClubFamily.forme, sports: 'Yoga, cours de 1 h 30', where: 'CESA et gymnase du Bois', phone: '06 60 87 47 62', website: 'http://www.yptweb.com'),
      SportClub(name: 'Sports et Loisirs Seniors', family: ClubFamily.forme, sports: 'Gym douce, tai-chi, yoga, marche, piscine… (57 ans et +)', where: 'Gymnases des Bessières, du Bois et CESA', website: 'http://sportsloisirsseniors.fr'),
      // ── Plein air et autres ──
      SportClub(name: 'Maurepas Pétanque', family: ClubFamily.nature, sports: 'Pétanque, loisir et compétition', where: 'Boulodrome du Parc des Sports, tous les jours à 14 h 30', phone: '06 16 63 46 10', website: 'http://www.maurepas-petanque.com'),
      SportClub(name: 'Maurepas Tir à l\'Arc (AMTA)', family: ClubFamily.nature, sports: 'Tir à l\'arc, initiation à compétition', where: 'Parc des Sports du Bout des Clos et gymnase des Bessières', phone: '06 21 09 86 84', website: 'https://amta-maurepas.fr'),
      SportClub(name: 'Cyclotourisme de Maurepas (CTM)', family: ClubFamily.nature, sports: 'Vélo loisir, vélo adapté', where: 'Local : 5 A allée du Bourbonnais', details: 'Sorties mercredi, samedi après-midi et dimanche matin.', phone: '06 89 66 25 22', website: 'https://www.ctmaurepas.fr/'),
      SportClub(name: 'Agiot VTT', family: ClubFamily.nature, sports: 'VTT sans compétition, dès 18 ans', where: 'Départ parking de l\'école maternelle de l\'Agiot', details: 'Samedi 14 h – 17 h, dimanche 9 h – 12 h 30.', phone: '06 28 06 77 16', website: 'http://agiotvtt-maurepas.fr/'),
      SportClub(name: 'Club de Plongée SQY (CPSQY)', family: ClubFamily.nature, sports: 'Plongée dès 10 ans, apnée, nage avec palmes', where: 'Centre aqualudique Castalia', website: 'https://www.cpsqy.fr'),
      SportClub(name: 'Les Cavaliers du Donjon', family: ClubFamily.nature, sports: 'Équitation', where: '1 rue de l\'Église, Maurepas', phone: '01 34 61 21 71'),
      SportClub(name: 'Centre équestre La Clairière d\'Epona', family: ClubFamily.nature, sports: 'Équitation', where: 'Rue Monfort', phone: '01 30 50 12 97', website: 'http://www.clairiere-epona.com'),
      SportClub(name: 'Comité de la Randonnée Pédestre des Yvelines', family: ClubFamily.nature, sports: 'Randonnée pédestre', where: '7 rue Paul Drussant, Maurepas', phone: '01 30 51 94 65', email: 'yvelines@ffrandonnee.fr', website: 'https://yvelines.ffrandonnee.fr'),
      SportClub(name: 'Les Amis de la Nature', family: ClubFamily.nature, sports: 'Randonnées pédestres', where: 'Élancourt', phone: '06 72 95 06 10'),
      SportClub(name: 'Grimp\'Forth', family: ClubFamily.nature, sports: 'Escalade, cours et compétition', where: 'Pariwest (Maurepas) et gymnase Paul Mahier (Trappes)', phone: '07 49 00 86 14', website: 'https://www.grimpforth-escalade.fr'),
      SportClub(name: 'Modélisme Maurepas Club', family: ClubFamily.nature, sports: 'Voitures radiocommandées', where: '2 rue du Commerce (Pariwest) et Mille Club', phone: '06 89 16 80 56', email: 'contact@mmc78.com', website: 'https://mmc78.com'),
      // ── Sport scolaire (UNSS) ──
      SportClub(name: 'AS du Lycée Dumont d\'Urville', family: ClubFamily.scolaire, sports: 'Volley, basket, tennis de table, athlé, natation, danse', where: '2 avenue de Franche-Comté', details: 'Élèves du lycée, inscription à la rentrée.', phone: '01 30 16 46 10'),
      SportClub(name: 'AS du Lycée des Sept Mares', family: ClubFamily.scolaire, sports: 'Volley, badminton, water-polo, rugby, athlé', where: '13 rue de la Beauce, le mercredi après-midi', details: 'Élèves du lycée.', phone: '01 30 13 98 98'),
      SportClub(name: 'AS du Collège Louis Pergaud', family: ClubFamily.scolaire, sports: 'Athlé, escalade, course d\'orientation, natation, triathlon', where: 'Gymnases, stades et piscine, mercredi 13 h 30 – 16 h 30', details: 'Élèves du collège.', phone: '01 30 50 27 01'),
    ],
    infos: [
      SportInfo(
        title: 'École des sports',
        summary: 'Faire découvrir le sport à tous les enfants.',
        body: 'L\'École des sports de la Ville permet aux enfants de découvrir différentes disciplines pour choisir ensuite leur sport. Âges, activités et inscriptions : voir la page de la Ville ou contacter la mairie au 01 30 66 54 00.',
        link: '${_m}Ecole-des-sports?idpage=15163',
      ),
    ],
  ),
};

/// Mots-clés (sans accents, en minuscules) des actus sport.
const kSportKeywords = [
  'sport', 'match', 'tournoi', 'stade', 'gymnase', 'course', 'piscine',
  'castalia', 'foulees', 'football', 'basket', 'tennis', 'judo', 'danse',
  'athletisme', 'velo', 'randonnee', 'championnat', 'competition',
];

/// Sports proposés quand on crée une session.
const kMeetupSports = [
  'Football', 'Basket', 'Street workout', 'Course à pied', 'Tennis',
  'Volley', 'Badminton', 'Skate / roller', 'Vélo', 'Marche', 'Autre',
];
