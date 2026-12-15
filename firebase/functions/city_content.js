// Contenu du jeu « Ma ville ».
//
// C'est le SEUL fichier à modifier pour ajuster le jeu : textes des défis,
// effets des choix, coûts et effets des bâtiments, niveaux. Les effets sont
// fixés ici à la main — aucune IA ne les calcule.
//
// Indicateurs (0 à 100, départ à 50) :
//   finances      — l'argent de la ville
//   bien_etre     — la qualité de vie des habitants
//   deplacements  — la facilité à se déplacer

const START_COINS = 100;
const START_INDICATOR = 50;

// Nombre d'étapes de construction : 0 terrain, 1 fondations, 2 structure,
// 3 terminé.
const FINAL_STAGE = 3;

// Durée (en heures) de chaque étape : terrain → fondations, fondations →
// structure, structure → terminé. Les chantiers avancent avec le temps ;
// relever le défi du jour fait passer chaque chantier à l'étape suivante.
const STAGE_HOURS = [1, 3, 6];

// Nombre de questions du défi du jour. Le défi est « complet » (et accélère
// les chantiers) quand toutes ont une réponse.
const QUESTIONS_PER_DAY = 3;

const ADEME_SOURCE = {
  label: "ADEME — Agir pour la transition",
  url: "https://agirpourlatransition.ademe.fr/",
};

// Niveaux : reprennent les rangs du profil (titleForPoints dans index.js).
// slots = nombre d'emplacements constructibles, bonus = pièces offertes une
// seule fois quand le niveau est atteint.
const LEVELS = [
  { title: "Citoyen", slots: 9, bonus: 0 },
  { title: "Observateur", slots: 12, bonus: 100 },
  { title: "Sentinelle", slots: 16, bonus: 150 },
  { title: "Gardien Civique", slots: 20, bonus: 200 },
  { title: "Expert Local", slots: 25, bonus: 250 },
  { title: "Ambassadeur", slots: 30, bonus: 300 },
  { title: "Légende Citoyenne", slots: 36, bonus: 400 },
];

// Catégories du menu de construction (icon = clé d'icône côté app).
const CATEGORIES = [
  { id: "habitat", name: "Logement", icon: "home" },
  { id: "mobilite", name: "Routes et transports", icon: "car" },
  { id: "economie", name: "Commerces et travail", icon: "store" },
  { id: "services", name: "Services publics", icon: "hospital" },
  { id: "nature", name: "Nature et loisirs", icon: "park" },
  { id: "energie", name: "Eau, énergie et déchets", icon: "bolt" },
];

// Bâtiments. `effects` s'applique une fois le bâtiment terminé.
// Les `type` existants ne doivent pas changer (ils sont enregistrés dans
// les villes des joueurs).
const B = (category, type, name, cost, finances, bien_etre, deplacements, pros, cons) =>
  ({ category, type, name, cost, effects: { finances, bien_etre, deplacements }, pros, cons });

const BUILDINGS = [
  // ── Logement ──
  B("habitat", "maisons", "Maisons", 60, 2, 4, -2,
    "Les habitants ont de la place et un jardin.",
    "Les maisons sont loin de tout : on prend plus la voiture."),
  B("habitat", "petit_collectif", "Petit immeuble", 90, 4, 2, 1,
    "Plus d'habitants sans construire trop haut.",
    "Moins de jardins individuels."),
  B("habitat", "immeuble", "Immeuble", 120, 5, -2, 2,
    "Beaucoup d'habitants sur peu de terrain, proches des services.",
    "Moins d'espace et plus de bruit pour chacun."),
  B("habitat", "tour", "Tour", 200, 8, -4, 1,
    "Énormément de logements sur un tout petit terrain.",
    "De l'ombre, du vent et beaucoup de monde au même endroit."),
  B("habitat", "eco_quartier", "Écoquartier", 180, 3, 6, 2,
    "Des logements qui consomment peu d'énergie, avec des toits verts.",
    "Plus cher à construire."),

  // ── Routes et transports ──
  B("mobilite", "route", "Rond-point", 50, 0, -3, 5,
    "Les voitures circulent sans feux rouges.",
    "Plus de bruit et un air moins propre."),
  B("mobilite", "parking", "Parking", 60, 3, -3, 3,
    "On se gare facilement.",
    "Attire encore plus de voitures en ville."),
  B("mobilite", "rue_pietonne", "Rue piétonne", 70, 2, 6, -2,
    "Calme et agréable, les commerces en profitent.",
    "Les voitures doivent faire un détour."),
  B("mobilite", "piste_cyclable", "Piste cyclable", 110, -1, 5, 4,
    "On se déplace à vélo en sécurité et sans polluer.",
    "Elle coûte cher à construire."),
  B("mobilite", "arret_bus", "Arrêt de bus", 90, -3, 2, 6,
    "Tout le monde peut se déplacer, même sans voiture.",
    "Faire rouler les bus coûte de l'argent chaque année."),
  B("mobilite", "tram", "Station de tram", 220, -4, 4, 9,
    "Transporte beaucoup de monde, vite et sans polluer.",
    "Très cher à construire."),
  B("mobilite", "borne_recharge", "Bornes de recharge", 80, -1, 3, 3,
    "Les voitures électriques peuvent se recharger.",
    "L'électricité a un coût pour la ville."),

  // ── Commerces et travail ──
  B("economie", "commerces", "Boutiques", 100, 6, 2, -3,
    "Des emplois et des courses faciles à faire.",
    "Les livraisons et les clients encombrent les rues."),
  B("economie", "marche", "Marché", 70, 3, 5, -1,
    "Des produits frais et une ambiance de quartier.",
    "Du bruit et du nettoyage après le marché."),
  B("economie", "supermarche", "Supermarché", 150, 7, 0, -4,
    "Tout au même endroit, et beaucoup d'emplois.",
    "Un grand parking et beaucoup de voitures."),
  B("economie", "bureaux", "Bureaux", 160, 8, -1, -3,
    "Des emplois près de chez les habitants.",
    "Des bouchons aux heures de pointe."),
  B("economie", "usine", "Usine", 180, 10, -7, -2,
    "Beaucoup d'emplois et d'argent pour la ville.",
    "Pollution et bruit pour les voisins."),

  // ── Services publics ──
  B("services", "ecole", "École", 130, -3, 7, -1,
    "Les enfants apprennent près de chez eux.",
    "Coûte cher à faire fonctionner."),
  B("services", "hopital", "Hôpital", 220, -5, 9, 0,
    "On se soigne sans aller loin.",
    "Très cher à faire tourner."),
  B("services", "pompiers", "Caserne de pompiers", 140, -3, 6, 1,
    "Les secours arrivent vite.",
    "Coûte de l'argent chaque année."),
  B("services", "commissariat", "Commissariat", 150, -3, 5, 1,
    "Des policiers proches des habitants : la ville est plus sûre.",
    "Coûte de l'argent chaque année."),

  // ── Nature et loisirs ──
  B("nature", "parc", "Parc", 80, -3, 7, 0,
    "De l'ombre, de la verdure et un lieu pour se détendre.",
    "Il faut l'entretenir toute l'année."),
  B("nature", "jardin_partage", "Jardin partagé", 50, 0, 5, 0,
    "Les voisins cultivent des légumes ensemble.",
    "Il faut des bénévoles pour l'entretenir."),
  B("nature", "aire_jeux", "Aire de jeux", 60, -1, 5, 0,
    "Les enfants jouent dehors en sécurité.",
    "Un peu de bruit pour les voisins."),
  B("nature", "stade", "Stade", 200, 2, 6, -4,
    "Du sport et de grands matchs pour tous.",
    "Foule et bouchons les jours de match."),
  B("nature", "piscine", "Piscine", 170, -4, 7, 0,
    "Se rafraîchir l'été et apprendre à nager.",
    "Chauffer l'eau coûte cher."),

  // ── Eau, énergie et déchets ──
  B("energie", "port", "Port", 200, 9, -3, 3,
    "Les bateaux apportent des marchandises et des emplois.",
    "Activité bruyante et polluante au bord de l'eau."),
  B("energie", "solaire", "Panneaux solaires", 150, 5, 2, 0,
    "De l'électricité propre grâce au soleil.",
    "Prend beaucoup de place au sol."),
  B("energie", "eolienne", "Éoliennes", 160, 6, 0, 0,
    "De l'électricité propre grâce au vent.",
    "Certains les trouvent bruyantes ou laides."),
  B("energie", "recyclage", "Centre de recyclage", 90, 2, 4, -1,
    "Moins de déchets : on trie et on recycle.",
    "Des allers-retours de camions."),
];

// ── Caractéristiques de la ville ───────────────────────────────────────
// Ce que chaque bâtiment TERMINÉ apporte à la ville (voir computeStats dans
// city_game.js) :
//   habitants, emplois
//   voitures   : voitures attirées (logements, emplois, routes, parkings…)
//   route      : capacité de circulation ajoutée
//   bus, tram, velo, marche : places offertes par les autres transports
//   pollution  : + pollue, − dépollue
const S = (o) => ({ habitants: 0, emplois: 0, voitures: 0, route: 0, bus: 0, tram: 0,
  velo: 0, marche: 0, pollution: 0, ...o });

const BUILDING_STATS = {
  // Logement
  maisons: S({ habitants: 40, voitures: 30, pollution: 1 }),
  petit_collectif: S({ habitants: 80, voitures: 30 }),
  immeuble: S({ habitants: 150, voitures: 45 }),
  tour: S({ habitants: 300, voitures: 80, pollution: 2 }),
  eco_quartier: S({ habitants: 120, voitures: 15, pollution: -2 }),
  // Routes et transports
  route: S({ route: 60, voitures: 50, pollution: 2 }),
  parking: S({ route: 20, voitures: 45, pollution: 1 }),
  rue_pietonne: S({ marche: 20, voitures: -10, pollution: -1 }),
  piste_cyclable: S({ velo: 40, pollution: -1 }),
  arret_bus: S({ bus: 60 }),
  tram: S({ tram: 150, emplois: 10 }),
  borne_recharge: S({ pollution: -2 }),
  // Commerces et travail
  commerces: S({ emplois: 30, voitures: 10 }),
  marche: S({ emplois: 15, marche: 10 }),
  supermarche: S({ emplois: 60, voitures: 40, pollution: 1 }),
  bureaux: S({ emplois: 150, voitures: 50, pollution: 1 }),
  usine: S({ emplois: 200, voitures: 40, pollution: 8 }),
  // Services publics
  ecole: S({ emplois: 25, marche: 10 }),
  hopital: S({ emplois: 80, voitures: 20 }),
  pompiers: S({ emplois: 20 }),
  commissariat: S({ emplois: 25 }),
  // Nature et loisirs
  parc: S({ pollution: -4, marche: 10 }),
  jardin_partage: S({ pollution: -2 }),
  aire_jeux: S({ marche: 5 }),
  stade: S({ emplois: 20, voitures: 30, pollution: 1 }),
  piscine: S({ emplois: 10 }),
  // Eau, énergie et déchets
  port: S({ emplois: 120, voitures: 20, pollution: 5 }),
  solaire: S({ pollution: -3 }),
  eolienne: S({ pollution: -3 }),
  recyclage: S({ emplois: 15, pollution: -3 }),
};
for (const b of BUILDINGS) b.stats = BUILDING_STATS[b.type] || S({});

// Capacité des rues de base : un socle, plus un peu pour chaque bâtiment
// terminé (chaque terrain est bordé de rues).
const BASE_ROAD_CAPACITY = 150;
const ROAD_CAPACITY_PER_BUILDING = 15;

// Agrandissement : terrains achetés par lot, prix qui augmente à chaque
// achat (EXPANSION_BASE_COST × numéro de l'achat), plafond total de terrains.
const EXPANSION_SIZE = 4;
const EXPANSION_BASE_COST = 150;
const MAX_SLOTS = 64;

// ── Conséquences quotidiennes (« bilan du jour ») ──────────────────────
// Appliquées une fois par jour par dailyTick (city_game.js), à partir des
// caractéristiques de la ville. Absence de plusieurs jours : rattrapage
// limité à MAX_CATCHUP_DAYS.
const CONSEQUENCES = {
  MAX_CATCHUP_DAYS: 7,
  // Jauges
  pollution: { bad: 60, medium: 40, good: 20, badEffect: -3, mediumEffect: -1, goodEffect: 1 },
  traffic: { bad: 90, medium: 50, badEffect: -3, mediumEffect: -1, goodEffect: 1 },
  jobs: { minRatio: 0.3, financesEffect: -2 },
  // Impôts journaliers (pièces)
  taxPerResident: 0.05,
  taxPerJob: 0.08,
  taxPenaltyPollution: 0.2,
  taxPenaltyTraffic: 0.2,
  // Population : taux d'occupation des logements
  occupancy: { start: 0.9, min: 0.5, max: 1.0, step: 0.05 },
  attractive: { maxPollution: 40, maxTraffic: 50, minWellbeing: 50 },
  repulsive: { minPollution: 60, minTraffic: 90, maxWellbeing: 30 },
  // Un même événement ne revient pas avant ce nombre de jours.
  EVENT_COOLDOWN_DAYS: 3,
};

// ── Événements ────────────────────────────────────────────────────────
// Déclenchés par l'état de la ville (au plus un par jour). `when` reçoit
// { stats, indicators, day } ; le plus prioritaire l'emporte.
// Chaque choix : coins (négatif = coût), effects (-10 à +10), result.
const EVENTS = [
  {
    id: "pic_pollution", emoji: "🏭", priority: 10,
    when: ({ stats }) => stats.pollution >= 60,
    title: "Pic de pollution",
    situation: "L'air est très pollué aujourd'hui. Les médecins conseillent de rester à l'intérieur. Que fais-tu ?",
    choices: [
      { label: "Interdire les voitures en ville pour la journée", coins: -20, effects: { finances: -2, bien_etre: 6, deplacements: -4 },
        result: "L'air respire mieux en quelques heures. Certains habitants ont dû changer leurs plans." },
      { label: "Ne rien faire et attendre le vent", coins: 0, effects: { finances: 0, bien_etre: -5, deplacements: 0 },
        result: "Le pic dure deux jours de plus. Les habitants toussent et râlent." },
    ],
  },
  {
    id: "ville_bloquee", emoji: "🚗", priority: 9,
    when: ({ stats }) => stats.trafic >= 90,
    title: "La ville est bloquée",
    situation: "Ce matin, plus rien ne bouge : les bouchons sont partout. Que fais-tu ?",
    choices: [
      { label: "Rendre les bus gratuits ce week-end", coins: -30, effects: { finances: -3, bien_etre: 3, deplacements: 6 },
        result: "Beaucoup découvrent le bus et laissent leur voiture." },
      { label: "Envoyer des agents pour faire circuler", coins: -10, effects: { finances: -1, bien_etre: 0, deplacements: 3 },
        result: "Ça circule un peu mieux aujourd'hui, mais le problème reviendra." },
    ],
  },
  {
    id: "mecontents", emoji: "😟", priority: 8,
    when: ({ indicators }) => indicators.bien_etre < 30,
    title: "Les habitants sont mécontents",
    situation: "Une pétition circule : les habitants trouvent que la vie en ville se dégrade. Que fais-tu ?",
    choices: [
      { label: "Organiser une réunion pour les écouter", coins: -10, effects: { finances: 0, bien_etre: 6, deplacements: 0 },
        result: "Les habitants se sentent écoutés et proposent des idées." },
      { label: "Offrir une fête gratuite en ville", coins: -40, effects: { finances: -3, bien_etre: 8, deplacements: -1 },
        result: "Une belle soirée, mais les problèmes de fond restent." },
    ],
  },
  {
    id: "caisses_vides", emoji: "💸", priority: 8,
    when: ({ indicators }) => indicators.finances < 30,
    title: "Les caisses sont vides",
    situation: "La ville n'a presque plus d'argent pour entretenir ses rues et ses bâtiments. Que fais-tu ?",
    choices: [
      { label: "Reporter certains travaux", coins: 20, effects: { finances: 6, bien_etre: -3, deplacements: -1 },
        result: "Les comptes respirent, mais quelques rues attendront." },
      { label: "Demander une aide à la région", coins: 30, effects: { finances: 5, bien_etre: 0, deplacements: 0 },
        result: "La région accepte d'aider, cette fois." },
    ],
  },
  {
    id: "jeunes_partent", emoji: "💼", priority: 7,
    when: ({ stats }) => stats.habitants >= 100 && stats.emplois < stats.habitants * 0.3,
    title: "Les jeunes partent travailler ailleurs",
    situation: "Faute d'emplois en ville, de plus en plus de jeunes vont travailler loin, en voiture. Que fais-tu ?",
    choices: [
      { label: "Aider une entreprise à s'installer", coins: -30, effects: { finances: 4, bien_etre: 2, deplacements: 1 },
        result: "Une entreprise ouvre et embauche des jeunes du quartier." },
      { label: "Ouvrir un lieu de formation", coins: -20, effects: { finances: 1, bien_etre: 4, deplacements: 0 },
        result: "Les jeunes apprennent de nouveaux métiers." },
    ],
  },
  {
    id: "canicule", emoji: "🌡️", priority: 6,
    when: ({ stats, indicators }) => stats.pollution >= 40 && indicators.bien_etre < 60,
    title: "Canicule",
    situation: "Il fait très chaud, et l'air pollué rend la chaleur encore plus pénible. Que fais-tu ?",
    choices: [
      { label: "Ouvrir des salles fraîches et distribuer de l'eau", coins: -20, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Les personnes fragiles passent la journée au frais." },
      { label: "Arroser les rues le soir", coins: -10, effects: { finances: -1, bien_etre: 3, deplacements: 0 },
        result: "Un peu de fraîcheur le soir, c'est déjà ça." },
    ],
  },
  {
    id: "bouchons_ecole", emoji: "🏫", priority: 5,
    when: ({ stats }) => stats.trafic >= 50 && stats.trafic < 90 && stats.habitants >= 100,
    title: "Bouchons devant les écoles",
    situation: "Les voitures des parents bloquent les rues des écoles chaque matin. Que fais-tu ?",
    choices: [
      { label: "Créer un pédibus avec des parents volontaires", coins: 10, effects: { finances: 0, bien_etre: 4, deplacements: 3 },
        result: "Les enfants viennent à pied en groupe, les rues se libèrent." },
      { label: "Ajouter des places de dépose-minute", coins: -10, effects: { finances: -1, bien_etre: -1, deplacements: 2 },
        result: "Les parents se garent plus vite, mais il y a toujours autant de voitures." },
    ],
  },
  {
    id: "greve_bus", emoji: "🚌", priority: 4,
    when: ({ stats, day }) => (stats.transports.bus || 0) > 0 && day % 4 === 0,
    title: "Grève des chauffeurs de bus",
    situation: "Les chauffeurs de bus demandent de meilleures conditions de travail. Que fais-tu ?",
    choices: [
      { label: "Négocier et améliorer leurs conditions", coins: -30, effects: { finances: -3, bien_etre: 3, deplacements: 4 },
        result: "Les bus reprennent dès demain, avec des chauffeurs motivés." },
      { label: "Attendre que la grève s'arrête", coins: 0, effects: { finances: 1, bien_etre: -3, deplacements: -5 },
        result: "Pendant trois jours, tout le monde reprend sa voiture." },
    ],
  },
  {
    id: "entreprise_veut_venir", emoji: "🏢", priority: 3,
    when: ({ stats }) => stats.habitants >= 200 && stats.emplois < stats.habitants * 0.6,
    title: "Une entreprise veut s'installer",
    situation: "Une grande entreprise veut s'installer en ville, mais demande un terrain près de la nature. Que fais-tu ?",
    choices: [
      { label: "Accepter : des emplois pour les habitants", coins: 40, effects: { finances: 5, bien_etre: -2, deplacements: -2 },
        result: "Des emplois arrivent, mais un coin de nature disparaît." },
      { label: "Proposer plutôt un bâtiment vide du centre", coins: 20, effects: { finances: 3, bien_etre: 1, deplacements: 1 },
        result: "L'entreprise accepte de s'installer dans le centre, accessible en bus." },
    ],
  },
  {
    id: "label_vert", emoji: "🌳", priority: 3,
    when: ({ stats }) => stats.pollution < 20 && stats.habitants > 200,
    title: "Label « ville verte »",
    situation: "Ta ville est citée en exemple pour son air pur ! Un prix t'est remis. Que fais-tu de la prime ?",
    choices: [
      { label: "Planter encore plus d'arbres", coins: 30, effects: { finances: 0, bien_etre: 5, deplacements: 0 },
        result: "La ville devient encore plus verte et agréable." },
      { label: "Garder la prime pour les finances", coins: 60, effects: { finances: 3, bien_etre: 0, deplacements: 0 },
        result: "Les caisses de la ville sont mieux remplies." },
    ],
  },
  {
    id: "fete_quartier", emoji: "🎉", priority: 2,
    when: ({ stats, indicators }) => indicators.bien_etre >= 60 && stats.habitants >= 100,
    title: "Les habitants veulent faire la fête",
    situation: "Il fait bon vivre en ville : des habitants proposent une grande fête de quartier. Que fais-tu ?",
    choices: [
      { label: "Prêter tables, chaises et sono", coins: -10, effects: { finances: 0, bien_etre: 6, deplacements: -1 },
        result: "Une soirée mémorable, les voisins se rencontrent." },
      { label: "Les laisser s'organiser seuls", coins: 10, effects: { finances: 1, bien_etre: 2, deplacements: 0 },
        result: "La fête est plus petite, mais réussie." },
    ],
  },
  {
    id: "ville_pleine", emoji: "🏘️", priority: 2,
    when: ({ stats }) => stats.occupation >= 98 && stats.habitants >= 100,
    title: "Tout le monde veut habiter ici",
    situation: "Ta ville est si agréable que tous les logements sont pleins. Des familles cherchent encore à s'installer. Que fais-tu ?",
    choices: [
      { label: "Encourager la colocation et les logements partagés", coins: 20, effects: { finances: 2, bien_etre: 2, deplacements: 0 },
        result: "Quelques familles trouvent une place. Pense à construire de nouveaux logements !" },
      { label: "Annoncer de futurs logements", coins: 30, effects: { finances: 3, bien_etre: 1, deplacements: 0 },
        result: "Les familles attendent avec impatience. À toi de construire !" },
    ],
  },
];

// ── Crises (défi du jour raté) ─────────────────────────────────────────
// Un jour où le défi n'a pas été terminé (et hors vacances), une crise
// frappe la ville (dailyTick, city_game.js). Elle dure jusqu'à ce que le
// joueur la règle : en payant `fixCost` pièces, ou gratuitement s'il possède
// un des `fixBuildings` terminé. Chaque jour (hors vacances) elle applique
// `dailyEffects` aux jauges. Si elle touche un bâtiment (`targets`), celui-ci
// est hors service tant qu'elle dure.
const CRISIS_RULES = {
  MAX_ACTIVE: 3, // crises en même temps, au plus
  MAX_MISSED_CATCHUP: 3, // crises créées au plus après une longue absence
  VACATION_MAX_DAYS_PER_YEAR: 30,
  VACATION_MAX_LENGTH: 30, // durée maximale d'une période choisie (jours)
  HISTORY_BACKFILL_DAYS: 60, // jours ratés inscrits au plus dans l'historique
  DONE_DAYS_KEPT: 14,
};

const HOUSING = ["maisons", "petit_collectif", "immeuble", "tour", "eco_quartier"];

// `when` reçoit { stats, indicators, day, types } (types = Set des
// bâtiments terminés et en service). `visual` pilote le dessin sur la carte.
const CRISES = [
  {
    id: "feu_foret", emoji: "🔥", visual: "fire", weight: 3,
    when: ({ types }) => ["parc", "jardin_partage", "aire_jeux"].some((t) => types.has(t)),
    targets: ["parc", "jardin_partage", "aire_jeux"],
    title: "Feu de forêt",
    situation: "Un feu s'est déclaré dans la verdure de ta ville. Le parc est fermé et la fumée gêne les habitants.",
    dailyEffects: { finances: -1, bien_etre: -3, deplacements: 0 },
    fixCost: 80, fixBuildings: ["pompiers"],
    fixText: "Les flammes sont éteintes. La nature repoussera.",
  },
  {
    id: "incendie", emoji: "🧯", visual: "fire", weight: 2,
    when: ({ types }) => HOUSING.some((t) => types.has(t)),
    targets: HOUSING,
    title: "Incendie dans un immeuble",
    situation: "Un incendie a touché des logements. Les habitants ont dû quitter leur appartement.",
    dailyEffects: { finances: -2, bien_etre: -2, deplacements: 0 },
    fixCost: 90, fixBuildings: ["pompiers"],
    fixText: "L'incendie est maîtrisé et les logements sont réparés.",
  },
  {
    id: "delinquance", emoji: "🚨", visual: "crime", weight: 3,
    when: ({ stats }) => stats.habitants >= 100,
    targets: null,
    title: "Hausse de la délinquance",
    situation: "Vols et dégradations se multiplient. Les habitants ne se sentent plus en sécurité le soir.",
    dailyEffects: { finances: -1, bien_etre: -3, deplacements: -1 },
    fixCost: 70, fixBuildings: ["commissariat"],
    fixText: "Des patrouilles et des médiateurs ramènent le calme dans les rues.",
  },
  {
    id: "inondation", emoji: "🌊", visual: "flood", weight: 2,
    when: () => true,
    targets: ["route", "parking", "rue_pietonne", "arret_bus", "maisons", "commerces", "marche"],
    title: "Inondation",
    situation: "De fortes pluies ont inondé une partie de la ville. Des rues sont fermées.",
    dailyEffects: { finances: -1, bien_etre: -1, deplacements: -3 },
    fixCost: 70, fixBuildings: ["parc", "jardin_partage"],
    fixText: "L'eau s'est retirée. Les espaces verts absorbent maintenant mieux la pluie.",
  },
  {
    id: "panne_electrique", emoji: "⚡", visual: "blackout", weight: 2,
    when: ({ stats, types }) => stats.habitants >= 50 && !types.has("solaire") && !types.has("eolienne"),
    targets: null,
    title: "Grande panne d'électricité",
    situation: "Le courant est coupé dans toute la ville : plus de lumière, plus de feux tricolores.",
    dailyEffects: { finances: -2, bien_etre: -2, deplacements: -1 },
    fixCost: 60, fixBuildings: ["solaire", "eolienne"],
    fixText: "La lumière revient. Produire son électricité rend la ville plus solide.",
  },
  {
    id: "epidemie", emoji: "🦠", visual: "sickness", weight: 2,
    when: ({ stats, types }) => stats.habitants >= 100 && !types.has("hopital"),
    targets: null,
    title: "Épidémie de grippe",
    situation: "Beaucoup d'habitants sont malades et il n'y a pas d'hôpital pour les soigner.",
    dailyEffects: { finances: -1, bien_etre: -4, deplacements: 0 },
    fixCost: 90, fixBuildings: ["hopital"],
    fixText: "Les malades sont soignés et l'épidémie recule.",
  },
  {
    id: "tempete", emoji: "🌪️", visual: "storm", weight: 1,
    when: () => true,
    targets: [], // [] = n'importe quel bâtiment terminé
    title: "Tempête",
    situation: "Une violente tempête a arraché des toits et fait tomber des arbres.",
    dailyEffects: { finances: -1, bien_etre: -1, deplacements: -2 },
    fixCost: 50, fixBuildings: [],
    fixText: "Les dégâts sont réparés et les rues dégagées.",
  },
  {
    id: "secheresse", emoji: "🏜️", visual: "drought", weight: 1,
    when: () => true,
    targets: null,
    title: "Sécheresse",
    situation: "Il n'a pas plu depuis des semaines : l'eau est rationnée et les espaces verts jaunissent.",
    dailyEffects: { finances: -1, bien_etre: -2, deplacements: 0 },
    fixCost: 50, fixBuildings: [],
    fixText: "Des camions-citernes et des économies d'eau aident la ville à tenir.",
  },
];

// Thèmes des défis du jour (affichés sur chaque question).
const THEMES = {
  mobilite: { name: 'Mobilité', emoji: '🚲' },
  climat: { name: 'Climat', emoji: '🌡️' },
  habitat: { name: 'Logement', emoji: '🏠' },
  demographie: { name: 'Population', emoji: '👨‍👩‍👧' },
  entretien: { name: 'Entretien', emoji: '🛠️' },
  loisirs: { name: 'Loisirs', emoji: '🎡' },
  commerce: { name: 'Commerce', emoji: '🛍️' },
  energie: { name: 'Énergie', emoji: '⚡' },
  dechets: { name: 'Déchets', emoji: '♻️' },
  eau: { name: 'Eau', emoji: '💧' },
  sante: { name: 'Santé', emoji: '🏥' },
  education: { name: 'Éducation', emoji: '🎒' },
  nature: { name: 'Nature', emoji: '🌳' },
  securite: { name: 'Sécurité', emoji: '🚨' },
};

// Défis du jour — thème : mobilité. Langage simple, sans jargon.
// Aucun chiffre n'est donné : n'en ajouter que s'il est vérifiable sur la
// source citée. Chaque choix : coins (20 à 40), effects (-10 à +10),
// result (ce qui se passe ensuite).
const CHALLENGES = [
  {
    id: "mob_01",
    title: "Bouchons devant l'école",
    situation:
      "Le matin, les voitures des parents bloquent la rue de l'école. Les enfants traversent au milieu des voitures. Que fais-tu ?",
    choices: [
      {
        label: "Fermer la rue aux voitures aux heures d'école",
        coins: 30,
        effects: { finances: 0, bien_etre: 8, deplacements: -4 },
        result: "Les enfants arrivent à pied ou à vélo en sécurité. Certains parents râlent car ils doivent se garer plus loin.",
      },
      {
        label: "Créer un « pédibus » : des parents accompagnent les enfants à pied",
        coins: 35,
        effects: { finances: 2, bien_etre: 6, deplacements: 2 },
        result: "Moins de voitures, et les enfants marchent ensemble. Il faut trouver des parents volontaires chaque semaine.",
      },
      {
        label: "Agrandir le parking devant l'école",
        coins: 20,
        effects: { finances: -6, bien_etre: -3, deplacements: 4 },
        result: "Les parents se garent plus vite, mais il y a encore plus de voitures devant l'école.",
      },
    ],
  },
  {
    id: "mob_02",
    title: "Le vieux bus",
    situation:
      "La ligne de bus principale est toujours pleine et le bus passe rarement. Les habitants se plaignent. Que fais-tu ?",
    choices: [
      {
        label: "Faire passer le bus plus souvent",
        coins: 25,
        effects: { finances: -6, bien_etre: 4, deplacements: 8 },
        result: "Plus d'habitants laissent leur voiture au garage. Ça coûte cher à la ville.",
      },
      {
        label: "Réserver une voie aux bus pour qu'ils aillent plus vite",
        coins: 35,
        effects: { finances: -2, bien_etre: 3, deplacements: 6 },
        result: "Le bus double les bouchons. Les automobilistes ont une voie en moins.",
      },
      {
        label: "Ne rien changer pour l'instant",
        coins: 20,
        effects: { finances: 4, bien_etre: -5, deplacements: -4 },
        result: "La ville économise, mais les habitants reprennent leur voiture.",
      },
    ],
  },
  {
    id: "mob_03",
    title: "Vélos sans abri",
    situation:
      "Les gens aimeraient venir en vélo au centre-ville, mais ils ont peur de se le faire voler. Que fais-tu ?",
    choices: [
      {
        label: "Installer des parkings à vélos sécurisés",
        coins: 35,
        effects: { finances: -3, bien_etre: 5, deplacements: 5 },
        result: "Les vélos arrivent en nombre au centre-ville. Il a fallu prendre quelques places de voiture.",
      },
      {
        label: "Proposer des vélos en location dans toute la ville",
        coins: 30,
        effects: { finances: -6, bien_etre: 4, deplacements: 7 },
        result: "Plus besoin d'avoir son propre vélo. Le service coûte à entretenir.",
      },
      {
        label: "Laisser les commerçants s'en occuper",
        coins: 20,
        effects: { finances: 2, bien_etre: 0, deplacements: 1 },
        result: "Quelques arceaux apparaissent devant les boutiques, pas beaucoup plus.",
      },
    ],
  },
  {
    id: "mob_04",
    title: "Tous seuls en voiture",
    situation:
      "Chaque matin, beaucoup de voitures roulent vers la zone de travail avec une seule personne dedans. Que fais-tu ?",
    choices: [
      {
        label: "Lancer une appli de covoiturage pour la ville",
        coins: 35,
        effects: { finances: -2, bien_etre: 3, deplacements: 6 },
        result: "Des voisins partent ensemble et partagent les frais. Il faut du temps pour que l'habitude prenne.",
      },
      {
        label: "Créer des places de parking réservées au covoiturage",
        coins: 30,
        effects: { finances: -1, bien_etre: 2, deplacements: 4 },
        result: "Un vrai avantage pour ceux qui partagent leur voiture.",
      },
      {
        label: "Élargir la route vers la zone de travail",
        coins: 20,
        effects: { finances: -8, bien_etre: -4, deplacements: 5 },
        result: "Ça roule mieux… quelque temps, puis de nouvelles voitures arrivent.",
      },
    ],
  },
  {
    id: "mob_05",
    title: "La grande rue commerçante",
    situation:
      "La rue des magasins est pleine de voitures et de bruit. Certains proposent de la rendre piétonne. Que fais-tu ?",
    choices: [
      {
        label: "La rendre piétonne toute l'année",
        coins: 30,
        effects: { finances: 3, bien_etre: 8, deplacements: -4 },
        result: "Les gens flânent et s'installent en terrasse. Les livraisons doivent se faire tôt le matin.",
      },
      {
        label: "La rendre piétonne le week-end seulement",
        coins: 35,
        effects: { finances: 4, bien_etre: 5, deplacements: -1 },
        result: "Un bon compromis : animation le week-end, voitures en semaine.",
      },
      {
        label: "Garder les voitures et ajouter des places de parking",
        coins: 20,
        effects: { finances: 1, bien_etre: -5, deplacements: 3 },
        result: "On se gare facilement, mais la rue reste bruyante.",
      },
    ],
  },
  {
    id: "mob_06",
    title: "Trop vite en ville",
    situation:
      "Des habitants trouvent que les voitures roulent trop vite dans les quartiers. Que fais-tu ?",
    choices: [
      {
        label: "Limiter la vitesse à 30 dans les quartiers",
        coins: 35,
        effects: { finances: 0, bien_etre: 7, deplacements: -2 },
        result: "Les rues sont plus calmes et plus sûres. Les trajets en voiture prennent un peu plus de temps.",
      },
      {
        label: "Installer des ralentisseurs",
        coins: 30,
        effects: { finances: -4, bien_etre: 4, deplacements: -1 },
        result: "Les voitures ralentissent là où il y en a. Certains conducteurs trouvent ça pénible.",
      },
      {
        label: "Ne rien changer",
        coins: 20,
        effects: { finances: 2, bien_etre: -5, deplacements: 2 },
        result: "Rien ne bouge, et les habitants restent inquiets.",
      },
    ],
  },
  {
    id: "mob_07",
    title: "Les camions de livraison",
    situation:
      "Les camions de livraison se garent en double file en centre-ville et bloquent tout. Que fais-tu ?",
    choices: [
      {
        label: "Créer des zones de livraison et des horaires fixes",
        coins: 35,
        effects: { finances: 1, bien_etre: 3, deplacements: 5 },
        result: "Les camions ont leur place et la circulation redevient fluide.",
      },
      {
        label: "Faire livrer le dernier bout du trajet à vélo-cargo",
        coins: 30,
        effects: { finances: -3, bien_etre: 6, deplacements: 4 },
        result: "Moins de camions en ville et moins de bruit. Il faut un entrepôt à l'entrée de la ville.",
      },
      {
        label: "Mettre des amendes",
        coins: 20,
        effects: { finances: 4, bien_etre: -1, deplacements: 1 },
        result: "La ville encaisse, mais les livreurs n'ont toujours pas où se garer.",
      },
    ],
  },
  {
    id: "mob_08",
    title: "Le trottoir encombré",
    situation:
      "Les trottoirs sont étroits et encombrés. Les poussettes et les fauteuils roulants passent sur la route. Que fais-tu ?",
    choices: [
      {
        label: "Élargir les trottoirs en retirant des places de parking",
        coins: 30,
        effects: { finances: -3, bien_etre: 7, deplacements: 1 },
        result: "Tout le monde marche à l'aise. Il faut se garer un peu plus loin.",
      },
      {
        label: "Ranger les poubelles et les panneaux qui gênent",
        coins: 35,
        effects: { finances: -1, bien_etre: 4, deplacements: 2 },
        result: "Pas cher et efficace, même si les trottoirs restent étroits.",
      },
      {
        label: "Laisser comme ça",
        coins: 20,
        effects: { finances: 2, bien_etre: -5, deplacements: -2 },
        result: "Les personnes en fauteuil évitent maintenant ce quartier.",
      },
    ],
  },
  {
    id: "mob_09",
    title: "Recharger sa voiture électrique",
    situation:
      "De plus en plus d'habitants ont une voiture électrique, mais il n'y a presque pas de bornes pour la recharger. Que fais-tu ?",
    choices: [
      {
        label: "Installer des bornes sur les parkings publics",
        coins: 30,
        effects: { finances: -5, bien_etre: 4, deplacements: 4 },
        result: "Les conducteurs rechargent facilement. Les bornes coûtent à installer.",
      },
      {
        label: "Aider les immeubles à installer leurs propres bornes",
        coins: 35,
        effects: { finances: -2, bien_etre: 3, deplacements: 3 },
        result: "Les habitants rechargent chez eux la nuit.",
      },
      {
        label: "Miser plutôt sur le bus et le vélo",
        coins: 25,
        effects: { finances: -3, bien_etre: 3, deplacements: 4 },
        result: "Moins de voitures en tout genre. Ceux qui ont déjà une voiture électrique sont déçus.",
      },
    ],
  },
  {
    id: "mob_10",
    title: "Le bateau-bus",
    situation:
      "La ville est traversée par une rivière, mais on ne peut la traverser que par un seul pont toujours bouché. Que fais-tu ?",
    choices: [
      {
        label: "Lancer une navette en bateau",
        coins: 35,
        effects: { finances: -4, bien_etre: 5, deplacements: 6 },
        result: "Une traversée agréable et sans bouchons. Il faut construire des pontons.",
      },
      {
        label: "Construire une passerelle pour piétons et vélos",
        coins: 30,
        effects: { finances: -6, bien_etre: 6, deplacements: 5 },
        result: "Les deux rives se rapprochent. Les voitures restent sur l'ancien pont.",
      },
      {
        label: "Construire un deuxième pont pour les voitures",
        coins: 20,
        effects: { finances: -10, bien_etre: -2, deplacements: 6 },
        result: "Ça circule mieux, mais c'est très cher.",
      },
    ],
  },
  {
    id: "mob_11",
    title: "Le parking de la gare",
    situation:
      "Le parking de la gare est plein dès le matin. Ceux qui arrivent tard ratent leur train. Que fais-tu ?",
    choices: [
      {
        label: "Ajouter un bus qui relie les quartiers à la gare",
        coins: 35,
        effects: { finances: -4, bien_etre: 3, deplacements: 7 },
        result: "Beaucoup n'ont plus besoin de venir en voiture à la gare.",
      },
      {
        label: "Construire un parking à étages",
        coins: 20,
        effects: { finances: -8, bien_etre: -2, deplacements: 4 },
        result: "Plus de places, mais plus de voitures autour de la gare.",
      },
      {
        label: "Créer un grand abri à vélos à la gare",
        coins: 30,
        effects: { finances: -2, bien_etre: 4, deplacements: 5 },
        result: "Le vélo + train devient une habitude pour beaucoup.",
      },
    ],
  },
  {
    id: "mob_12",
    title: "Les trottinettes partout",
    situation:
      "Des trottinettes en location sont garées n'importe où et gênent les piétons. Que fais-tu ?",
    choices: [
      {
        label: "Créer des emplacements obligatoires pour les garer",
        coins: 35,
        effects: { finances: 1, bien_etre: 5, deplacements: 2 },
        result: "Les trottoirs sont libérés et les trottinettes restent pratiques.",
      },
      {
        label: "Interdire les trottinettes en location",
        coins: 25,
        effects: { finances: 0, bien_etre: 3, deplacements: -4 },
        result: "Les trottoirs sont dégagés, mais un moyen de transport disparaît.",
      },
      {
        label: "Laisser faire",
        coins: 20,
        effects: { finances: 2, bien_etre: -5, deplacements: 2 },
        result: "Les plaintes des piétons s'accumulent.",
      },
    ],
  },
  {
    id: "mob_13",
    title: "Les villages autour",
    situation:
      "Les habitants des villages voisins n'ont pas de bus et doivent tous venir en voiture. Que fais-tu ?",
    choices: [
      {
        label: "Créer un bus à la demande qu'on réserve par téléphone",
        coins: 35,
        effects: { finances: -4, bien_etre: 4, deplacements: 6 },
        result: "Les personnes âgées et les jeunes sans permis peuvent enfin se déplacer.",
      },
      {
        label: "Créer un parking-relais à l'entrée de la ville, relié au bus",
        coins: 30,
        effects: { finances: -5, bien_etre: 3, deplacements: 5 },
        result: "On laisse sa voiture à l'entrée et on finit en bus. Moins de voitures en centre-ville.",
      },
      {
        label: "C'est aux villages de s'en occuper",
        coins: 20,
        effects: { finances: 3, bien_etre: -3, deplacements: -3 },
        result: "Rien ne change et les bouchons continuent à l'entrée de la ville.",
      },
    ],
  },
  {
    id: "mob_14",
    title: "Canicule sur le bitume",
    situation:
      "En été, les grandes rues en béton deviennent brûlantes. Personne ne veut marcher ou attendre le bus. Que fais-tu ?",
    choices: [
      {
        label: "Planter des arbres le long des rues",
        coins: 35,
        effects: { finances: -3, bien_etre: 8, deplacements: 2 },
        result: "De l'ombre et de la fraîcheur. Les arbres mettent quelques années à grandir.",
      },
      {
        label: "Installer des abris ombragés aux arrêts de bus",
        coins: 30,
        effects: { finances: -2, bien_etre: 4, deplacements: 3 },
        result: "Attendre le bus devient supportable.",
      },
      {
        label: "Ne rien faire, l'été finira",
        coins: 20,
        effects: { finances: 2, bien_etre: -6, deplacements: -2 },
        result: "Chaque été, les rues se vident l'après-midi.",
      },
    ],
  },
  {
    id: "mob_15",
    title: "La journée sans voiture",
    situation:
      "Un groupe d'habitants propose une journée sans voiture dans toute la ville une fois par an. Que fais-tu ?",
    choices: [
      {
        label: "Accepter et organiser des animations",
        coins: 35,
        effects: { finances: -2, bien_etre: 7, deplacements: 1 },
        result: "Les rues se remplissent de vélos et de familles. Beaucoup découvrent d'autres façons de se déplacer.",
      },
      {
        label: "Accepter seulement dans le centre-ville",
        coins: 30,
        effects: { finances: 0, bien_etre: 4, deplacements: 1 },
        result: "Une fête plus petite, mais sans gêner ceux qui doivent travailler.",
      },
      {
        label: "Refuser, ça gênerait trop de monde",
        coins: 20,
        effects: { finances: 1, bien_etre: -3, deplacements: 0 },
        result: "Le groupe d'habitants est déçu.",
      },
    ],
  },
  // ═══ Autres thèmes ═══════════════════════════════════════════════════
  // `theme` : voir THEMES. `source` : null = pas de source citée (sujet
  // général) ; absent = ADEME.

  // ── Climat ──
  {
    id: "cli_01", theme: "climat",
    title: "Vague de chaleur",
    situation: "Il fait très chaud depuis une semaine. Les personnes âgées souffrent dans leurs appartements. Que fais-tu ?",
    choices: [
      { label: "Ouvrir des salles fraîches dans les bâtiments publics", coins: 35, effects: { finances: -3, bien_etre: 8, deplacements: 0 },
        result: "Les habitants viennent se rafraîchir à la mairie et à la bibliothèque. Il faut du personnel pour accueillir." },
      { label: "Appeler chaque personne âgée isolée", coins: 30, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Des bénévoles prennent des nouvelles tous les jours. Personne n'est oublié." },
      { label: "Distribuer des ventilateurs", coins: 20, effects: { finances: -5, bien_etre: 3, deplacements: 0 },
        result: "Ça soulage un peu, mais l'air reste chaud dans les logements." },
    ],
  },
  {
    id: "cli_02", theme: "climat",
    title: "Cour d'école brûlante",
    situation: "La cour de l'école est tout en bitume. En juin, elle devient un four. Que fais-tu ?",
    choices: [
      { label: "Remplacer le bitume par de la terre, de l'herbe et des arbres", coins: 35, effects: { finances: -5, bien_etre: 8, deplacements: 0 },
        result: "La cour devient un petit jardin frais. Les enfants adorent, les travaux prennent un été." },
      { label: "Installer de grandes toiles pour faire de l'ombre", coins: 30, effects: { finances: -2, bien_etre: 4, deplacements: 0 },
        result: "C'est rapide et ça protège du soleil, mais le sol reste chaud." },
      { label: "Garder les enfants à l'intérieur quand il fait chaud", coins: 20, effects: { finances: 1, bien_etre: -3, deplacements: 0 },
        result: "Ça ne coûte rien, mais les enfants ne peuvent plus jouer dehors." },
    ],
  },
  {
    id: "cli_03", theme: "climat",
    title: "Orage et inondation",
    situation: "Un gros orage a inondé une rue : l'eau n'arrive pas à s'écouler dans le sol. Que fais-tu ?",
    choices: [
      { label: "Remplacer le béton par des sols qui laissent passer l'eau", coins: 35, effects: { finances: -4, bien_etre: 5, deplacements: 1 },
        result: "L'eau de pluie s'infiltre au lieu de ruisseler. Les prochains orages font moins de dégâts." },
      { label: "Creuser des fossés plantés le long des rues", coins: 30, effects: { finances: -3, bien_etre: 4, deplacements: 0 },
        result: "Les fossés verts récupèrent l'eau et embellissent la rue." },
      { label: "Agrandir les égouts", coins: 20, effects: { finances: -7, bien_etre: 2, deplacements: -1 },
        result: "Ça marche, mais les travaux sont longs et coûteux." },
    ],
  },

  // ── Logement ──
  {
    id: "hab_01", theme: "habitat", source: null,
    title: "Trop peu de logements",
    situation: "Beaucoup de jeunes veulent habiter en ville, mais il n'y a pas assez de logements. Que fais-tu ?",
    choices: [
      { label: "Transformer des bureaux vides en appartements", coins: 35, effects: { finances: 2, bien_etre: 4, deplacements: 1 },
        result: "Des bâtiments inutilisés reprennent vie, sans construire sur la nature." },
      { label: "Construire un nouveau quartier en bordure de ville", coins: 25, effects: { finances: 4, bien_etre: 1, deplacements: -4 },
        result: "Beaucoup de logements d'un coup, mais loin du centre." },
      { label: "Ajouter un étage aux immeubles existants", coins: 30, effects: { finances: 3, bien_etre: 1, deplacements: 1 },
        result: "On gagne de la place sans s'étaler. Les voisins doivent supporter les travaux." },
    ],
  },
  {
    id: "hab_02", theme: "habitat",
    title: "Logements mal isolés",
    situation: "L'hiver, certains habitants ont froid chez eux et paient des factures de chauffage énormes. Que fais-tu ?",
    choices: [
      { label: "Aider les habitants à isoler murs et toits", coins: 35, effects: { finances: -4, bien_etre: 8, deplacements: 0 },
        result: "Les logements gardent la chaleur. Les factures baissent et on a moins froid." },
      { label: "Distribuer une aide pour payer le chauffage", coins: 25, effects: { finances: -6, bien_etre: 4, deplacements: 0 },
        result: "Ça soulage cet hiver, mais le problème reviendra l'année prochaine." },
      { label: "Organiser des ateliers pour apprendre à économiser l'énergie", coins: 30, effects: { finances: -1, bien_etre: 3, deplacements: 0 },
        result: "Les habitants apprennent des gestes simples. Pas cher, mais l'effet reste limité." },
    ],
  },
  {
    id: "hab_03", theme: "habitat", source: null,
    title: "Immeuble abandonné",
    situation: "Un vieil immeuble est vide depuis des années et se dégrade au cœur du quartier. Que fais-tu ?",
    choices: [
      { label: "Le rénover pour en faire des logements à petit prix", coins: 35, effects: { finances: -3, bien_etre: 6, deplacements: 0 },
        result: "Des familles s'installent et le quartier reprend vie." },
      { label: "Le démolir et faire un jardin", coins: 30, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Un espace vert apparaît, mais on perd des logements possibles." },
      { label: "Le vendre à une entreprise privée", coins: 25, effects: { finances: 6, bien_etre: 0, deplacements: 0 },
        result: "La ville gagne de l'argent, mais ne décide plus de ce qu'il devient." },
    ],
  },

  // ── Population ──
  {
    id: "dem_01", theme: "demographie", source: null,
    title: "Beaucoup de nouveaux bébés",
    situation: "Il y a de plus en plus de naissances. Les crèches sont pleines. Que fais-tu ?",
    choices: [
      { label: "Ouvrir une nouvelle crèche", coins: 30, effects: { finances: -6, bien_etre: 8, deplacements: 0 },
        result: "Les parents trouvent une place et peuvent retourner travailler." },
      { label: "Aider les assistantes maternelles à s'installer", coins: 35, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Plus de places de garde, près de chez les familles." },
      { label: "Attendre de voir si ça continue", coins: 20, effects: { finances: 2, bien_etre: -5, deplacements: 0 },
        result: "Certaines familles déménagent dans une autre ville." },
    ],
  },
  {
    id: "dem_02", theme: "demographie", source: null,
    title: "Une ville qui vieillit",
    situation: "Il y a de plus en plus de personnes âgées, et certaines vivent seules. Que fais-tu ?",
    choices: [
      { label: "Créer un club où jeunes et anciens se retrouvent", coins: 35, effects: { finances: -2, bien_etre: 7, deplacements: 0 },
        result: "Les générations se mélangent : les jeunes aident, les anciens transmettent." },
      { label: "Adapter les trottoirs et ajouter des bancs", coins: 30, effects: { finances: -3, bien_etre: 5, deplacements: 2 },
        result: "Les personnes âgées sortent plus facilement de chez elles." },
      { label: "Construire une maison de retraite", coins: 25, effects: { finances: -6, bien_etre: 4, deplacements: 0 },
        result: "Des places pour ceux qui en ont besoin, mais loin de leur quartier." },
    ],
  },
  {
    id: "dem_03", theme: "demographie", source: null,
    title: "Les jeunes s'en vont",
    situation: "Après le lycée, beaucoup de jeunes quittent la ville pour étudier ou travailler ailleurs. Que fais-tu ?",
    choices: [
      { label: "Ouvrir un lieu pour créer son entreprise", coins: 35, effects: { finances: 4, bien_etre: 3, deplacements: 0 },
        result: "Des jeunes lancent leurs projets ici au lieu de partir." },
      { label: "Proposer des logements pour étudiants", coins: 30, effects: { finances: -3, bien_etre: 4, deplacements: 0 },
        result: "Les étudiants peuvent rester et la ville reste animée." },
      { label: "Organiser plus de concerts et de fêtes", coins: 25, effects: { finances: -2, bien_etre: 4, deplacements: -1 },
        result: "La ville est plus vivante, mais ça ne crée pas d'emplois." },
    ],
  },

  // ── Entretien ──
  {
    id: "ent_01", theme: "entretien", source: null,
    title: "Nids-de-poule partout",
    situation: "Après l'hiver, les routes sont pleines de trous. Les vélos et les voitures s'abîment. Que fais-tu ?",
    choices: [
      { label: "Refaire entièrement les rues les plus abîmées", coins: 30, effects: { finances: -6, bien_etre: 3, deplacements: 6 },
        result: "Des rues comme neuves, mais on ne peut pas tout refaire d'un coup." },
      { label: "Boucher les trous rapidement partout", coins: 35, effects: { finances: -3, bien_etre: 2, deplacements: 4 },
        result: "Rapide et pas trop cher, mais il faudra recommencer." },
      { label: "Créer une appli pour signaler les trous", coins: 30, effects: { finances: -1, bien_etre: 2, deplacements: 3 },
        result: "Les habitants signalent les problèmes et les équipes savent où aller." },
    ],
  },
  {
    id: "ent_02", theme: "entretien", source: null,
    title: "Lampadaires en panne",
    situation: "Plusieurs rues sont plongées dans le noir le soir. Les habitants ne se sentent pas en sécurité. Que fais-tu ?",
    choices: [
      { label: "Remplacer les lampes par des modèles économes", coins: 35, effects: { finances: -3, bien_etre: 5, deplacements: 1 },
        result: "Les rues sont éclairées et la ville dépense moins d'électricité ensuite." },
      { label: "Réparer seulement les lampadaires cassés", coins: 30, effects: { finances: -1, bien_etre: 3, deplacements: 1 },
        result: "Le problème est réglé pour l'instant." },
      { label: "Éteindre la nuit dans les rues calmes", coins: 25, effects: { finances: 3, bien_etre: -2, deplacements: 0 },
        result: "Moins de dépenses et on voit mieux les étoiles, mais certains ont peur." },
    ],
  },
  {
    id: "ent_03", theme: "entretien", source: null,
    title: "Le pont qui vieillit",
    situation: "Les ingénieurs disent que le vieux pont a besoin de réparations. Que fais-tu ?",
    choices: [
      { label: "Fermer le pont et le réparer tout de suite", coins: 30, effects: { finances: -6, bien_etre: 2, deplacements: -4 },
        result: "Le pont est sûr, mais il faut faire un détour pendant des mois." },
      { label: "Réparer petit à petit, la nuit", coins: 35, effects: { finances: -5, bien_etre: 1, deplacements: -1 },
        result: "C'est plus long, mais la circulation continue le jour." },
      { label: "Interdire seulement les camions", coins: 25, effects: { finances: 0, bien_etre: 0, deplacements: -2 },
        result: "Le pont tient le coup, mais il faudra le réparer un jour." },
    ],
  },

  // ── Loisirs ──
  {
    id: "loi_01", theme: "loisirs", source: null,
    title: "Rien à faire le week-end",
    situation: "Les familles trouvent qu'il n'y a pas grand-chose à faire le week-end en ville. Que fais-tu ?",
    choices: [
      { label: "Organiser un marché et des animations chaque samedi", coins: 35, effects: { finances: 2, bien_etre: 6, deplacements: -1 },
        result: "Le centre-ville s'anime et les commerçants sont contents." },
      { label: "Ouvrir les cours d'école le week-end pour jouer", coins: 30, effects: { finances: -1, bien_etre: 5, deplacements: 0 },
        result: "Les enfants ont de nouveaux terrains de jeu près de chez eux." },
      { label: "Construire un grand parc d'attractions", coins: 20, effects: { finances: -4, bien_etre: 4, deplacements: -4 },
        result: "C'est spectaculaire, mais ça attire beaucoup de voitures." },
    ],
  },
  {
    id: "loi_02", theme: "loisirs", source: null,
    title: "La salle de sport est pleine",
    situation: "Le gymnase est réservé tout le temps. Les clubs n'ont plus de créneaux. Que fais-tu ?",
    choices: [
      { label: "Installer des appareils de sport en plein air", coins: 35, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Tout le monde peut faire du sport gratuitement dans les parcs." },
      { label: "Construire un nouveau gymnase", coins: 25, effects: { finances: -7, bien_etre: 6, deplacements: 0 },
        result: "Les clubs ont de la place, mais ça coûte cher." },
      { label: "Ouvrir le gymnase plus tard le soir", coins: 30, effects: { finances: -1, bien_etre: 3, deplacements: 0 },
        result: "Plus de créneaux, mais il faut payer un gardien." },
    ],
  },
  {
    id: "loi_03", theme: "loisirs", source: null,
    title: "La fête de quartier",
    situation: "Des habitants veulent organiser une grande fête dans la rue cet été. Que fais-tu ?",
    choices: [
      { label: "Fermer la rue et prêter tables et chaises", coins: 35, effects: { finances: -1, bien_etre: 7, deplacements: -1 },
        result: "Les voisins se rencontrent enfin. Une belle soirée !" },
      { label: "Autoriser la fête dans le parc plutôt que dans la rue", coins: 30, effects: { finances: 0, bien_etre: 5, deplacements: 0 },
        result: "Moins de gêne pour la circulation, mais moins d'ambiance de rue." },
      { label: "Refuser à cause du bruit", coins: 20, effects: { finances: 1, bien_etre: -4, deplacements: 0 },
        result: "C'est calme, mais les habitants sont déçus." },
    ],
  },

  // ── Commerce ──
  {
    id: "com_01", theme: "commerce", source: null,
    title: "Boutiques qui ferment",
    situation: "Plusieurs boutiques du centre-ville ont fermé. Les vitrines vides donnent un air triste. Que fais-tu ?",
    choices: [
      { label: "Louer les boutiques vides à petit prix aux jeunes créateurs", coins: 35, effects: { finances: 1, bien_etre: 5, deplacements: 0 },
        result: "De nouvelles boutiques originales ouvrent et attirent du monde." },
      { label: "Rendre le stationnement gratuit le samedi", coins: 25, effects: { finances: -3, bien_etre: 1, deplacements: -2 },
        result: "Plus de clients en voiture, mais aussi plus de bouchons." },
      { label: "Décorer les vitrines vides avec des œuvres d'art", coins: 30, effects: { finances: -1, bien_etre: 3, deplacements: 0 },
        result: "La rue est plus jolie en attendant de nouveaux commerces." },
    ],
  },
  {
    id: "com_02", theme: "commerce", source: null,
    title: "Le grand centre commercial",
    situation: "Une entreprise veut construire un grand centre commercial à l'entrée de la ville. Que fais-tu ?",
    choices: [
      { label: "Accepter : ça crée des emplois", coins: 25, effects: { finances: 7, bien_etre: -2, deplacements: -5 },
        result: "Des emplois arrivent, mais les petits commerces du centre souffrent." },
      { label: "Refuser et aider plutôt les commerces du centre", coins: 30, effects: { finances: -1, bien_etre: 4, deplacements: 1 },
        result: "Le centre-ville reste vivant, mais l'entreprise s'installe dans la ville voisine." },
      { label: "Accepter s'il est plus petit et accessible en bus", coins: 35, effects: { finances: 4, bien_etre: 1, deplacements: -1 },
        result: "Un compromis : des emplois sans trop de voitures." },
    ],
  },
  {
    id: "com_03", theme: "commerce", source: null,
    title: "Produits d'ici",
    situation: "Les agriculteurs des alentours ont du mal à vendre leurs légumes en ville. Que fais-tu ?",
    choices: [
      { label: "Ouvrir un marché de producteurs chaque semaine", coins: 35, effects: { finances: 3, bien_etre: 5, deplacements: -1 },
        result: "Des produits frais et les agriculteurs vivent mieux." },
      { label: "Servir leurs produits dans les cantines", coins: 30, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Les enfants mangent local et les agriculteurs ont des clients sûrs." },
      { label: "Ne rien changer", coins: 20, effects: { finances: 1, bien_etre: -2, deplacements: 0 },
        result: "Les agriculteurs continuent à vendre loin d'ici." },
    ],
  },

  // ── Énergie ──
  {
    id: "nrj_01", theme: "energie",
    title: "La facture d'électricité de la ville",
    situation: "Les bâtiments publics consomment beaucoup d'électricité et la facture augmente. Que fais-tu ?",
    choices: [
      { label: "Mettre des panneaux solaires sur les toits des écoles", coins: 35, effects: { finances: 3, bien_etre: 3, deplacements: 0 },
        result: "Les écoles produisent une partie de leur électricité." },
      { label: "Baisser un peu le chauffage dans les bâtiments", coins: 30, effects: { finances: 4, bien_etre: -1, deplacements: 0 },
        result: "Des économies tout de suite, mais il faut garder un pull." },
      { label: "Payer la facture sans rien changer", coins: 20, effects: { finances: -5, bien_etre: 0, deplacements: 0 },
        result: "Rien ne change, sauf le budget qui fond." },
    ],
  },
  {
    id: "nrj_02", theme: "energie",
    title: "Chauffer tout un quartier",
    situation: "On propose de chauffer tout un quartier avec un seul réseau de chaleur, au lieu d'une chaudière par logement. Que fais-tu ?",
    choices: [
      { label: "Construire le réseau avec une chaudière au bois local", coins: 35, effects: { finances: -4, bien_etre: 5, deplacements: 0 },
        result: "Un chauffage partagé et une énergie produite près d'ici." },
      { label: "Récupérer la chaleur perdue d'une usine voisine", coins: 35, effects: { finances: 2, bien_etre: 4, deplacements: 0 },
        result: "Une chaleur qui était gaspillée chauffe maintenant les logements." },
      { label: "Laisser chacun gérer son chauffage", coins: 20, effects: { finances: 1, bien_etre: -1, deplacements: 0 },
        result: "Pas de travaux, mais rien ne change." },
    ],
  },
  {
    id: "nrj_03", theme: "energie",
    title: "Vitrines allumées la nuit",
    situation: "Beaucoup de magasins laissent leurs vitrines et enseignes allumées toute la nuit. Que fais-tu ?",
    choices: [
      { label: "Demander d'éteindre après la fermeture", coins: 35, effects: { finances: 1, bien_etre: 3, deplacements: 0 },
        result: "Moins d'électricité gaspillée et la nuit est plus calme." },
      { label: "Aider les magasins à passer à des lampes économes", coins: 30, effects: { finances: -2, bien_etre: 2, deplacements: 0 },
        result: "Les vitrines restent belles en consommant moins." },
      { label: "Laisser faire, ça rend la ville plus vivante", coins: 20, effects: { finances: 0, bien_etre: -2, deplacements: 0 },
        result: "Les rues brillent, mais l'énergie est gaspillée." },
    ],
  },

  // ── Déchets ──
  {
    id: "dec_01", theme: "dechets",
    title: "Poubelles qui débordent",
    situation: "Les poubelles débordent dans certaines rues, surtout le week-end. Que fais-tu ?",
    choices: [
      { label: "Installer des bacs de tri dans chaque rue", coins: 35, effects: { finances: -3, bien_etre: 5, deplacements: 0 },
        result: "Les habitants trient plus et les poubelles se remplissent moins vite." },
      { label: "Passer ramasser plus souvent", coins: 25, effects: { finances: -5, bien_etre: 4, deplacements: -1 },
        result: "Les rues sont propres, mais les camions coûtent cher." },
      { label: "Donner des amendes aux dépôts sauvages", coins: 30, effects: { finances: 2, bien_etre: 2, deplacements: 0 },
        result: "Moins de sacs abandonnés, mais le problème de fond reste." },
    ],
  },
  {
    id: "dec_02", theme: "dechets",
    title: "Épluchures et restes de repas",
    situation: "Une grande partie des poubelles, ce sont des épluchures et des restes de repas. Que fais-tu ?",
    choices: [
      { label: "Installer des composteurs dans les quartiers", coins: 35, effects: { finances: -1, bien_etre: 5, deplacements: 0 },
        result: "Les restes deviennent de l'engrais pour les jardins." },
      { label: "Ramasser les déchets de cuisine à part", coins: 30, effects: { finances: -3, bien_etre: 4, deplacements: 0 },
        result: "Ils sont transformés en compost ou en énergie." },
      { label: "Tout garder dans la même poubelle", coins: 20, effects: { finances: 0, bien_etre: -2, deplacements: 0 },
        result: "Simple, mais beaucoup de déchets utiles sont jetés." },
    ],
  },
  {
    id: "dec_03", theme: "dechets",
    title: "Objets cassés jetés",
    situation: "Beaucoup d'objets encore réparables finissent à la poubelle. Que fais-tu ?",
    choices: [
      { label: "Ouvrir un atelier de réparation gratuit", coins: 35, effects: { finances: -1, bien_etre: 5, deplacements: 0 },
        result: "Des bénévoles apprennent aux habitants à réparer grille-pain et vélos." },
      { label: "Ouvrir une boutique d'objets d'occasion", coins: 35, effects: { finances: 2, bien_etre: 4, deplacements: 0 },
        result: "Les objets trouvent une seconde vie à petit prix." },
      { label: "Organiser une grande collecte par an", coins: 25, effects: { finances: -1, bien_etre: 2, deplacements: 0 },
        result: "Ça aide un peu, une fois par an." },
    ],
  },

  // ── Eau ──
  {
    id: "eau_01", theme: "eau",
    title: "Sécheresse",
    situation: "Il n'a pas plu depuis longtemps et les réserves d'eau baissent. Que fais-tu ?",
    choices: [
      { label: "Interdire d'arroser les pelouses et de laver les voitures", coins: 30, effects: { finances: 0, bien_etre: -1, deplacements: 0 },
        result: "On économise beaucoup d'eau. Les pelouses jaunissent un peu." },
      { label: "Récupérer l'eau de pluie pour arroser les parcs", coins: 35, effects: { finances: -2, bien_etre: 4, deplacements: 0 },
        result: "La prochaine fois, la ville aura des réserves pour ses espaces verts." },
      { label: "Ne rien changer et espérer la pluie", coins: 20, effects: { finances: 1, bien_etre: -5, deplacements: 0 },
        result: "Les réserves continuent de baisser dangereusement." },
    ],
  },
  {
    id: "eau_02", theme: "eau",
    title: "Fuites dans les tuyaux",
    situation: "Une partie de l'eau potable se perd dans des tuyaux qui fuient sous les rues. Que fais-tu ?",
    choices: [
      { label: "Changer les tuyaux les plus vieux", coins: 35, effects: { finances: -5, bien_etre: 4, deplacements: -2 },
        result: "Moins d'eau perdue, mais des rues en travaux." },
      { label: "Installer des capteurs pour repérer les fuites", coins: 35, effects: { finances: -2, bien_etre: 3, deplacements: 0 },
        result: "Les équipes trouvent et réparent les fuites plus vite." },
      { label: "Augmenter le prix de l'eau", coins: 20, effects: { finances: 5, bien_etre: -4, deplacements: 0 },
        result: "La ville gagne de l'argent, mais les habitants paient plus cher." },
    ],
  },
  {
    id: "eau_03", theme: "eau", source: null,
    title: "Se baigner dans la rivière",
    situation: "Les habitants rêvent de se baigner dans la rivière l'été, mais l'eau n'est pas assez propre. Que fais-tu ?",
    choices: [
      { label: "Nettoyer la rivière et ouvrir une baignade surveillée", coins: 35, effects: { finances: -5, bien_etre: 8, deplacements: 0 },
        result: "Après des années d'efforts, on peut enfin nager en ville !" },
      { label: "Installer une piscine flottante dans la rivière", coins: 30, effects: { finances: -4, bien_etre: 5, deplacements: 0 },
        result: "On se baigne sur la rivière, dans une eau filtrée." },
      { label: "Laisser l'interdiction", coins: 20, effects: { finances: 1, bien_etre: -2, deplacements: 0 },
        result: "La rivière reste un simple paysage." },
    ],
  },

  // ── Santé ──
  {
    id: "san_01", theme: "sante", source: null,
    title: "Pas assez de médecins",
    situation: "Il faut attendre des semaines pour voir un médecin. Certains habitants ne se soignent plus. Que fais-tu ?",
    choices: [
      { label: "Ouvrir une maison de santé avec plusieurs médecins", coins: 35, effects: { finances: -5, bien_etre: 8, deplacements: 0 },
        result: "Des médecins s'installent ensemble et les rendez-vous sont plus rapides." },
      { label: "Proposer des consultations par vidéo", coins: 30, effects: { finances: -1, bien_etre: 4, deplacements: 1 },
        result: "Pratique pour les petits soucis, mais pas pour tout." },
      { label: "Offrir un logement aux jeunes médecins qui s'installent", coins: 30, effects: { finances: -3, bien_etre: 6, deplacements: 0 },
        result: "Quelques jeunes médecins choisissent la ville." },
    ],
  },
  {
    id: "san_02", theme: "sante", source: null,
    title: "Bouger plus",
    situation: "Beaucoup d'habitants passent leurs journées assis et ne font pas d'exercice. Que fais-tu ?",
    choices: [
      { label: "Tracer des parcours de marche balisés dans la ville", coins: 35, effects: { finances: -1, bien_etre: 6, deplacements: 2 },
        result: "Les habitants découvrent leur ville à pied." },
      { label: "Offrir des séances de sport gratuites dans les parcs", coins: 30, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Chaque dimanche matin, les parcs se remplissent de sportifs." },
      { label: "Faire une campagne d'affiches", coins: 20, effects: { finances: -1, bien_etre: 1, deplacements: 0 },
        result: "Les gens voient les affiches, mais peu changent leurs habitudes." },
    ],
  },
  {
    id: "san_03", theme: "sante", source: null,
    title: "Air pollué près de l'école",
    situation: "Une école se trouve au bord d'une grande route très fréquentée. Les parents s'inquiètent pour l'air. Que fais-tu ?",
    choices: [
      { label: "Planter une haie d'arbres entre la route et l'école", coins: 35, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Les arbres font écran et la cour est plus agréable." },
      { label: "Dévier les camions vers une autre route", coins: 30, effects: { finances: 0, bien_etre: 5, deplacements: -3 },
        result: "Moins de camions devant l'école, mais plus ailleurs." },
      { label: "Installer des appareils pour mesurer l'air", coins: 25, effects: { finances: -1, bien_etre: 2, deplacements: 0 },
        result: "On sait enfin ce qu'on respire, mais il faudra agir ensuite." },
    ],
  },

  // ── Éducation ──
  {
    id: "edu_01", theme: "education", source: null,
    title: "Classes surchargées",
    situation: "Les classes de l'école sont trop pleines et les enfants ont du mal à suivre. Que fais-tu ?",
    choices: [
      { label: "Agrandir l'école avec de nouvelles classes", coins: 30, effects: { finances: -6, bien_etre: 7, deplacements: 0 },
        result: "Moins d'élèves par classe, les enfants apprennent mieux." },
      { label: "Proposer de l'aide aux devoirs après l'école", coins: 35, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Les enfants qui ont du mal sont accompagnés." },
      { label: "Installer des classes provisoires dans la cour", coins: 25, effects: { finances: -3, bien_etre: 2, deplacements: 0 },
        result: "Rapide, mais les enfants perdent une partie de la cour." },
    ],
  },
  {
    id: "edu_02", theme: "education", source: null,
    title: "La bibliothèque est vide",
    situation: "Presque plus personne ne va à la bibliothèque. Que fais-tu ?",
    choices: [
      { label: "En faire un lieu de vie : jeux, ateliers, café", coins: 35, effects: { finances: -2, bien_etre: 6, deplacements: 0 },
        result: "Les familles reviennent, pour lire mais aussi pour se retrouver." },
      { label: "Ouvrir le soir et le dimanche", coins: 30, effects: { finances: -3, bien_etre: 4, deplacements: 0 },
        result: "Ceux qui travaillent peuvent enfin y aller." },
      { label: "La fermer pour faire des économies", coins: 20, effects: { finances: 5, bien_etre: -5, deplacements: 0 },
        result: "La ville économise, mais perd un lieu de culture." },
    ],
  },
  {
    id: "edu_03", theme: "education", source: null,
    title: "Apprendre l'écologie",
    situation: "Les enseignants aimeraient que les enfants apprennent à protéger la nature. Que fais-tu ?",
    choices: [
      { label: "Créer un potager dans chaque école", coins: 35, effects: { finances: -1, bien_etre: 6, deplacements: 0 },
        result: "Les enfants plantent, arrosent et récoltent leurs propres légumes." },
      { label: "Organiser des sorties en forêt", coins: 30, effects: { finances: -2, bien_etre: 5, deplacements: -1 },
        result: "Les enfants découvrent les animaux et les plantes en vrai." },
      { label: "Distribuer des livres sur la nature", coins: 25, effects: { finances: -1, bien_etre: 2, deplacements: 0 },
        result: "Utile, mais moins marquant qu'une vraie expérience." },
    ],
  },

  // ── Nature ──
  {
    id: "nat_01", theme: "nature", source: null,
    title: "Les abeilles disparaissent",
    situation: "Il y a de moins en moins d'abeilles et de papillons en ville. Que fais-tu ?",
    choices: [
      { label: "Semer des fleurs sauvages le long des routes", coins: 35, effects: { finances: -1, bien_etre: 5, deplacements: 0 },
        result: "Les abeilles reviennent butiner et les bords de route sont fleuris." },
      { label: "Arrêter les produits chimiques dans les parcs", coins: 35, effects: { finances: 0, bien_etre: 4, deplacements: 0 },
        result: "Quelques herbes folles poussent, mais les insectes sont de retour." },
      { label: "Installer des ruches sur les toits", coins: 30, effects: { finances: 1, bien_etre: 3, deplacements: 0 },
        result: "La ville produit son propre miel !" },
    ],
  },
  {
    id: "nat_02", theme: "nature", source: null,
    title: "Un terrain vague",
    situation: "Un grand terrain vague au milieu de la ville est envahi par les herbes. Que fais-tu ?",
    choices: [
      { label: "Le laisser en nature et créer un sentier", coins: 35, effects: { finances: 0, bien_etre: 5, deplacements: 0 },
        result: "Une petite forêt urbaine où oiseaux et promeneurs se retrouvent." },
      { label: "Y construire des logements", coins: 25, effects: { finances: 5, bien_etre: -2, deplacements: 0 },
        result: "Des habitants en plus, mais un espace vert en moins." },
      { label: "En faire des jardins partagés", coins: 30, effects: { finances: -1, bien_etre: 6, deplacements: 0 },
        result: "Les voisins cultivent ensemble et se rencontrent." },
    ],
  },
  {
    id: "nat_03", theme: "nature", source: null,
    title: "Arbres malades",
    situation: "Les grands arbres d'une avenue sont malades et risquent de tomber. Que fais-tu ?",
    choices: [
      { label: "Les remplacer par des espèces variées et résistantes", coins: 35, effects: { finances: -3, bien_etre: 5, deplacements: -1 },
        result: "Une avenue qui sera de nouveau ombragée dans quelques années." },
      { label: "Soigner ceux qui peuvent l'être", coins: 30, effects: { finances: -2, bien_etre: 3, deplacements: 0 },
        result: "On garde de vieux arbres, mais certains finiront par tomber." },
      { label: "Les couper sans les remplacer", coins: 20, effects: { finances: 2, bien_etre: -6, deplacements: 0 },
        result: "L'avenue devient nue et brûlante en été." },
    ],
  },

  // ── Sécurité ──
  {
    id: "sec_01", theme: "securite", source: null,
    title: "Carrefour dangereux",
    situation: "Un carrefour a déjà connu plusieurs accidents. Que fais-tu ?",
    choices: [
      { label: "Le transformer en rond-point", coins: 30, effects: { finances: -4, bien_etre: 4, deplacements: 3 },
        result: "Les voitures ralentissent et les accidents diminuent." },
      { label: "Ajouter des feux et un passage piéton bien visible", coins: 35, effects: { finances: -2, bien_etre: 4, deplacements: 1 },
        result: "Les piétons traversent en sécurité." },
      { label: "Mettre un panneau « Attention danger »", coins: 20, effects: { finances: 0, bien_etre: 1, deplacements: 0 },
        result: "Pas cher, mais les conducteurs ne le voient plus au bout de quelques jours." },
    ],
  },
  {
    id: "sec_02", theme: "securite", source: null,
    title: "Le parc la nuit",
    situation: "Certains habitants n'osent plus traverser le parc le soir. Que fais-tu ?",
    choices: [
      { label: "Éclairer les allées principales", coins: 35, effects: { finances: -2, bien_etre: 5, deplacements: 1 },
        result: "On se sent plus en sécurité en rentrant le soir." },
      { label: "Organiser des activités le soir pour animer le parc", coins: 30, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Un parc animé est un parc plus sûr." },
      { label: "Fermer le parc à la tombée de la nuit", coins: 25, effects: { finances: 0, bien_etre: 0, deplacements: -2 },
        result: "Plus de problème la nuit, mais il faut faire le tour." },
    ],
  },
  {
    id: "sec_03", theme: "securite", source: null,
    title: "Se préparer aux catastrophes",
    situation: "Les habitants ne savent pas quoi faire en cas d'inondation ou de tempête. Que fais-tu ?",
    choices: [
      { label: "Organiser un exercice avec les pompiers", coins: 35, effects: { finances: -2, bien_etre: 5, deplacements: 0 },
        result: "Les habitants connaissent les bons gestes et les lieux d'abri." },
      { label: "Distribuer un guide dans chaque boîte aux lettres", coins: 30, effects: { finances: -1, bien_etre: 3, deplacements: 0 },
        result: "Tout le monde a les informations à portée de main." },
      { label: "Créer une alerte par SMS", coins: 35, effects: { finances: -2, bien_etre: 4, deplacements: 0 },
        result: "En cas de danger, les habitants sont prévenus immédiatement." },
    ],
  },
];

module.exports = {
  START_COINS,
  START_INDICATOR,
  FINAL_STAGE,
  STAGE_HOURS,
  QUESTIONS_PER_DAY,
  ADEME_SOURCE,
  LEVELS,
  CATEGORIES,
  BUILDINGS,
  BASE_ROAD_CAPACITY,
  ROAD_CAPACITY_PER_BUILDING,
  EXPANSION_SIZE,
  EXPANSION_BASE_COST,
  MAX_SLOTS,
  THEMES,
  CHALLENGES,
  CONSEQUENCES,
  EVENTS,
  CRISIS_RULES,
  CRISES,
};
