import 'package:cloud_functions/cloud_functions.dart';

/// Appels aux fonctions Cloud du jeu « Ma ville » (firebase/functions/city_game.js).
/// Contrairement à makeCloudCall, les erreurs remontent avec leur message
/// (« Pas assez de pièces », « Reviens demain »…) pour être affichées.
class CityApiException implements Exception {
  CityApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

Future<CityState> _call(String name, [Map<String, dynamic>? input]) async {
  try {
    final res = await FirebaseFunctions.instance
        .httpsCallable(name,
            options: HttpsCallableOptions(timeout: const Duration(seconds: 30)))
        .call(input ?? {});
    return CityState.fromMap(Map<String, dynamic>.from(res.data as Map));
  } on FirebaseFunctionsException catch (e) {
    throw CityApiException(e.message ?? 'Erreur réseau, réessaie.');
  }
}

Future<CityState> getCityState() => _call('getCityState');

Future<CityState> answerCityChallenge(int questionIndex, int choiceIndex) =>
    _call('answerCityChallenge',
        {'questionIndex': questionIndex, 'choiceIndex': choiceIndex});

Future<CityState> buyCityExpansion() => _call('buyCityExpansion');

Future<CityState> answerCityEvent(int choiceIndex) =>
    _call('answerCityEvent', {'choiceIndex': choiceIndex});

Future<CityState> buildCityBuilding(String type, int slot) =>
    _call('buildCityBuilding', {'type': type, 'slot': slot});

/// Régler une crise : [byBuilding] = grâce au bâtiment adapté (gratuit),
/// sinon en payant.
Future<CityState> resolveCityCrisis(String key, {required bool byBuilding}) =>
    _call('resolveCityCrisis', {'key': key, 'method': byBuilding ? 'building' : 'pay'});

/// Mode vacances : [days] = durée (null = sans date de retour).
Future<CityState> setCityVacation({required bool on, int? days}) =>
    _call('setCityVacation', {'on': on, if (days != null) 'days': days});

/// Historique des défis, du plus récent au plus ancien.
Future<CityHistoryPage> getCityHistory({int? beforeDay, int limit = 62}) async {
  try {
    final res = await FirebaseFunctions.instance
        .httpsCallable('getCityHistory',
            options: HttpsCallableOptions(timeout: const Duration(seconds: 30)))
        .call({'limit': limit, if (beforeDay != null) 'beforeDay': beforeDay});
    return CityHistoryPage.fromMap(Map<String, dynamic>.from(res.data as Map));
  } on FirebaseFunctionsException catch (e) {
    throw CityApiException(e.message ?? 'Erreur réseau, réessaie.');
  }
}

/// Numéro de jour du serveur (jours depuis 1970, heure de Paris) → date.
DateTime dateOfDay(int day) => DateTime.utc(1970).add(Duration(days: day));

/// Crise en cours : déclenchée par un défi du jour raté.
class CityCrisis {
  CityCrisis({
    required this.key,
    required this.id,
    required this.emoji,
    required this.visual,
    required this.title,
    required this.situation,
    required this.day,
    required this.slot,
    required this.buildingName,
    required this.dailyEffects,
    required this.fixCost,
    required this.fixText,
    required this.fixBuildings,
    required this.fixer,
  });
  final String key;
  final String id;
  final String emoji;

  /// Dessin sur la carte : fire, flood, storm, crime, blackout, sickness,
  /// drought.
  final String visual;
  final String title;
  final String situation;

  /// Jour raté qui l'a déclenchée.
  final int day;

  /// Terrain du bâtiment touché (hors service), null = toute la ville.
  final int? slot;
  final String? buildingName;

  /// Perte quotidienne sur les jauges (finances, bien_etre, deplacements).
  final Map<String, int> dailyEffects;
  final int fixCost;
  final String fixText;

  /// Bâtiments qui permettent de la régler gratuitement.
  final List<String> fixBuildings;

  /// Bâtiment possédé qui peut la régler maintenant, ou null.
  final String? fixer;

  factory CityCrisis.fromMap(Map m) => CityCrisis(
        key: m['key'] as String,
        id: m['id'] as String,
        emoji: m['emoji'] as String? ?? '⚠️',
        visual: m['visual'] as String? ?? '',
        title: m['title'] as String? ?? '',
        situation: m['situation'] as String? ?? '',
        day: (m['day'] as num?)?.toInt() ?? 0,
        slot: (m['slot'] as num?)?.toInt(),
        buildingName: m['building_name'] as String?,
        dailyEffects: _intMap(m['daily_effects']),
        fixCost: (m['fix_cost'] as num?)?.toInt() ?? 0,
        fixText: m['fix_text'] as String? ?? '',
        fixBuildings: [for (final b in (m['fix_buildings'] as List? ?? const [])) b as String],
        fixer: m['fixer'] as String?,
      );
}

/// Mode vacances : les jours sans défi n'ont aucune conséquence.
class CityVacation {
  CityVacation({
    required this.active,
    required this.startDay,
    required this.endDay,
    required this.used,
    required this.max,
    required this.left,
    required this.maxLength,
  });
  final bool active;
  final int? startDay;

  /// Dernier jour de vacances inclus, null = sans date de retour.
  final int? endDay;

  /// Jours de vacances utilisés / autorisés cette année.
  final int used;
  final int max;
  final int left;
  final int maxLength;

  static final off = CityVacation(
      active: false, startDay: null, endDay: null, used: 0, max: 30, left: 30, maxLength: 30);

  factory CityVacation.fromMap(Map? m) => m == null
      ? off
      : CityVacation(
          active: m['active'] == true,
          startDay: (m['start_day'] as num?)?.toInt(),
          endDay: (m['end_day'] as num?)?.toInt(),
          used: (m['used'] as num?)?.toInt() ?? 0,
          max: (m['max'] as num?)?.toInt() ?? 30,
          left: (m['left'] as num?)?.toInt() ?? 30,
          maxLength: (m['max_length'] as num?)?.toInt() ?? 30,
        );
}

/// Une réponse enregistrée dans l'historique.
class CityHistoryAnswer {
  CityHistoryAnswer({
    required this.title,
    required this.themeEmoji,
    required this.label,
    required this.coins,
  });
  final String title;
  final String themeEmoji;
  final String label;
  final int coins;

  factory CityHistoryAnswer.fromMap(Map m) => CityHistoryAnswer(
        title: m['title'] as String? ?? '',
        themeEmoji: m['theme_emoji'] as String? ?? '',
        label: m['label'] as String? ?? '',
        coins: (m['coins'] as num?)?.toInt() ?? 0,
      );
}

/// Un jour de l'historique : done, partial, missed ou vacation.
class CityHistoryDay {
  CityHistoryDay({
    required this.day,
    required this.status,
    required this.answers,
    required this.crisisEmoji,
    required this.crisisTitle,
    required this.crisisResolved,
  });
  final int day;
  final String status;
  final List<CityHistoryAnswer> answers;
  final String? crisisEmoji;
  final String? crisisTitle;
  final bool crisisResolved;

  factory CityHistoryDay.fromMap(Map m) {
    final crisis = m['crisis'] as Map?;
    return CityHistoryDay(
      day: (m['day'] as num).toInt(),
      status: m['status'] as String? ?? 'missed',
      answers: [
        for (final a in (m['answers'] as List? ?? const []))
          if (a is Map) CityHistoryAnswer.fromMap(a)
      ],
      crisisEmoji: crisis?['emoji'] as String?,
      crisisTitle: crisis?['title'] as String?,
      crisisResolved: m['crisis_resolved'] == true,
    );
  }
}

class CityHistoryPage {
  CityHistoryPage({required this.days, required this.today, required this.hasMore});
  final List<CityHistoryDay> days;
  final int today;
  final bool hasMore;

  factory CityHistoryPage.fromMap(Map m) => CityHistoryPage(
        days: [for (final d in (m['days'] as List? ?? const [])) CityHistoryDay.fromMap(d as Map)],
        today: (m['today'] as num?)?.toInt() ?? 0,
        hasMore: m['has_more'] == true,
      );
}

/// Crise qui vient d'être réglée (retour de resolveCityCrisis).
class CityResolved {
  CityResolved({required this.emoji, required this.title, required this.text});
  final String emoji;
  final String title;
  final String text;

  static CityResolved? fromMap(Map? m) => m == null
      ? null
      : CityResolved(
          emoji: m['emoji'] as String? ?? '',
          title: m['title'] as String? ?? '',
          text: m['text'] as String? ?? '',
        );
}

Map<String, int> _intMap(dynamic m) => m is Map
    ? m.map((k, v) => MapEntry(k.toString(), (v as num).toInt()))
    : <String, int>{};

class CityBuilding {
  CityBuilding({
    required this.type,
    required this.slot,
    required this.stage,
    required this.nextStageAt,
  });
  final String type;
  final int slot;
  final int stage;

  /// Passage à l'étape suivante (ms, horloge serveur), null si terminé.
  final int? nextStageAt;

  factory CityBuilding.fromMap(Map m) => CityBuilding(
        type: m['type'] as String,
        slot: (m['slot'] as num).toInt(),
        stage: (m['stage'] as num).toInt(),
        nextStageAt: (m['next_stage_at'] as num?)?.toInt(),
      );
}

class CityCategory {
  CityCategory({required this.id, required this.name, required this.icon});
  final String id;
  final String name;
  final String icon;

  factory CityCategory.fromMap(Map m) => CityCategory(
        id: m['id'] as String,
        name: m['name'] as String,
        icon: m['icon'] as String? ?? '',
      );
}

class BuildingDef {
  BuildingDef({
    required this.category,
    required this.type,
    required this.name,
    required this.cost,
    required this.effects,
    required this.pros,
    required this.cons,
    this.stats = const {},
  });
  final String category;
  final String type;
  final String name;
  final int cost;
  final Map<String, int> effects;
  final String pros;
  final String cons;

  /// Ce que le bâtiment terminé apporte : habitants, emplois, voitures,
  /// route, bus, tram, velo, marche, pollution.
  final Map<String, int> stats;

  factory BuildingDef.fromMap(Map m) => BuildingDef(
        category: m['category'] as String? ?? '',
        type: m['type'] as String,
        name: m['name'] as String,
        cost: (m['cost'] as num).toInt(),
        effects: _intMap(m['effects']),
        pros: m['pros'] as String? ?? '',
        cons: m['cons'] as String? ?? '',
        stats: _intMap(m['stats']),
      );
}

class CityChallenge {
  CityChallenge({
    required this.id,
    required this.title,
    required this.situation,
    required this.choices,
    required this.sourceLabel,
    required this.sourceUrl,
    required this.themeName,
    required this.themeEmoji,
  });
  final String id;
  final String title;
  final String situation;
  final List<String> choices;
  final String sourceLabel;
  final String sourceUrl;

  /// Thème de la question (ex. « Climat », « 🌡️ »).
  final String themeName;
  final String themeEmoji;

  factory CityChallenge.fromMap(Map m) {
    final source = (m['source'] as Map?) ?? const {};
    final theme = (m['theme'] as Map?) ?? const {};
    return CityChallenge(
      id: m['id'] as String,
      title: m['title'] as String,
      situation: m['situation'] as String,
      choices: [
        for (final c in (m['choices'] as List)) (c as Map)['label'] as String
      ],
      sourceLabel: source['label'] as String? ?? '',
      sourceUrl: source['url'] as String? ?? '',
      themeName: theme['name'] as String? ?? '',
      themeEmoji: theme['emoji'] as String? ?? '',
    );
  }
}

class ChallengeResult {
  ChallengeResult({
    required this.choiceIndex,
    required this.label,
    required this.result,
    required this.coins,
    required this.effects,
  });
  final int choiceIndex;
  final String label;
  final String result;
  final int coins;
  final Map<String, int> effects;

  factory ChallengeResult.fromMap(Map m) => ChallengeResult(
        choiceIndex: (m['choice_index'] as num).toInt(),
        label: m['label'] as String,
        result: m['result'] as String,
        coins: (m['coins'] as num).toInt(),
        effects: _intMap(m['effects']),
      );
}

/// Caractéristiques de la ville calculées par le serveur (computeStats).
class CityStats {
  CityStats({
    required this.habitants,
    this.logements = 0,
    this.occupation = 0,
    this.impots = 0,
    required this.emplois,
    required this.voitures,
    required this.capacite,
    required this.trafic,
    required this.pollution,
    required this.modes,
    required this.transports,
  });
  final int habitants;

  /// Capacité des logements, taux d'occupation (%) et impôts du jour.
  final int logements;
  final int occupation;
  final int impots;
  final int emplois;
  final int voitures;
  final int capacite;

  /// Voitures ÷ capacité des routes, en % (peut dépasser 100).
  final int trafic;
  final int pollution;

  /// Part de chaque mode de déplacement en % : voiture, bus, tram, velo, marche.
  final Map<String, int> modes;

  /// Places offertes par mode : bus, tram, velo, marche.
  final Map<String, int> transports;

  static final empty = CityStats(
      habitants: 0, emplois: 0, voitures: 0, capacite: 150, trafic: 0,
      pollution: 0, modes: const {}, transports: const {});

  factory CityStats.fromMap(Map? m) => m == null
      ? empty
      : CityStats(
          habitants: (m['habitants'] as num?)?.toInt() ?? 0,
          logements: (m['logements'] as num?)?.toInt() ?? 0,
          occupation: (m['occupation'] as num?)?.toInt() ?? 0,
          impots: (m['impots'] as num?)?.toInt() ?? 0,
          emplois: (m['emplois'] as num?)?.toInt() ?? 0,
          voitures: (m['voitures'] as num?)?.toInt() ?? 0,
          capacite: (m['capacite'] as num?)?.toInt() ?? 150,
          trafic: (m['trafic'] as num?)?.toInt() ?? 0,
          pollution: (m['pollution'] as num?)?.toInt() ?? 0,
          modes: _intMap(m['modes']),
          transports: _intMap(m['transports']),
        );
}

/// Bilan du jour : conséquences appliquées par le serveur (dailyTick).
class CityReport {
  CityReport({
    required this.day,
    required this.days,
    required this.taxes,
    required this.habitantsBefore,
    required this.habitantsAfter,
    required this.indicatorsBefore,
    required this.indicatorsAfter,
    required this.reasons,
    this.missedDays = 0,
    this.vacationDays = 0,
    this.newCrises = const [],
    this.crisisDamage = const {},
  });
  final int day;
  final int days;
  final int taxes;

  /// Jours de défi ratés / passés en vacances depuis le dernier bilan.
  final int missedDays;
  final int vacationDays;

  /// Clés des crises apparues.
  final List<String> newCrises;

  /// Pertes de jauges dues aux crises en cours.
  final Map<String, int> crisisDamage;
  final int habitantsBefore;
  final int habitantsAfter;
  final Map<String, int> indicatorsBefore;
  final Map<String, int> indicatorsAfter;

  /// Raisons : pollution_bad, pollution_medium, pollution_good,
  /// traffic_bad, traffic_medium, traffic_good, jobs_low, taxes, pop_up,
  /// pop_down, missed, crisis_new, crisis_damage, vacation, vacation_over.
  final List<String> reasons;

  int get habitantsDelta => habitantsAfter - habitantsBefore;

  static CityReport? fromMap(Map? m) => m == null
      ? null
      : CityReport(
          day: (m['day'] as num?)?.toInt() ?? 0,
          days: (m['days'] as num?)?.toInt() ?? 1,
          taxes: (m['taxes'] as num?)?.toInt() ?? 0,
          habitantsBefore: (m['habitants_before'] as num?)?.toInt() ?? 0,
          habitantsAfter: (m['habitants_after'] as num?)?.toInt() ?? 0,
          indicatorsBefore: _intMap(m['indicators_before']),
          indicatorsAfter: _intMap(m['indicators_after']),
          reasons: [for (final r in (m['reasons'] as List? ?? const [])) r as String],
          missedDays: (m['missed_days'] as num?)?.toInt() ?? 0,
          vacationDays: (m['vacation_days'] as num?)?.toInt() ?? 0,
          newCrises: [for (final k in (m['new_crises'] as List? ?? const [])) k as String],
          crisisDamage: _intMap(m['crisis_damage']),
        );
}

/// Événement du jour, déclenché par l'état de la ville.
class CityEvent {
  CityEvent({
    required this.id,
    required this.emoji,
    required this.title,
    required this.situation,
    required this.choices,
    required this.choiceCoins,
    required this.answered,
    required this.result,
  });
  final String id;
  final String emoji;
  final String title;
  final String situation;
  final List<String> choices;

  /// Pièces gagnées (+) ou dépensées (−) par chaque choix.
  final List<int> choiceCoins;
  final bool answered;
  final ChallengeResult? result;

  static CityEvent? fromMap(Map? m) {
    if (m == null) return null;
    final choices = (m['choices'] as List? ?? const []).cast<Map>();
    final result = m['result'] as Map?;
    return CityEvent(
      id: m['id'] as String,
      emoji: m['emoji'] as String? ?? '',
      title: m['title'] as String? ?? '',
      situation: m['situation'] as String? ?? '',
      choices: [for (final c in choices) c['label'] as String],
      choiceCoins: [for (final c in choices) (c['coins'] as num?)?.toInt() ?? 0],
      answered: m['answered'] == true,
      result: result == null ? null : ChallengeResult.fromMap(result),
    );
  }
}

class CityState {
  CityState({
    required this.coins,
    required this.indicators,
    required this.buildings,
    required this.level,
    required this.slots,
    required this.nextLevelTitle,
    required this.nextLevelSlots,
    required this.catalog,
    required this.categories,
    required this.finalStage,
    required this.challenges,
    required this.results,
    required this.answeredCount,
    required this.answeredToday,
    required this.dayComplete,
    required this.msUntilNext,
    required this.levelBonus,
    required this.newLevels,
    required this.completed,
    required this.serverNow,
    required this.stageHours,
    required this.stats,
    required this.maxSlots,
    required this.expansionCost,
    required this.expansionSize,
    this.report,
    this.event,
    this.crises = const [],
    this.brokenSlots = const {},
    CityVacation? vacation,
    this.today = 0,
    this.resolved,
  }) : vacation = vacation ?? CityVacation.off;

  /// Crises en cours (défis ratés), à régler.
  final List<CityCrisis> crises;

  /// Terrains dont le bâtiment est hors service à cause d'une crise.
  final Set<int> brokenSlots;
  final CityVacation vacation;

  /// Numéro du jour serveur (voir dateOfDay).
  final int today;

  /// Crise qui vient d'être réglée.
  final CityResolved? resolved;

  final int coins;
  final Map<String, int> indicators;
  final List<CityBuilding> buildings;
  final String level;
  final int slots;
  final String? nextLevelTitle;
  final int? nextLevelSlots;
  final List<BuildingDef> catalog;
  final List<CityCategory> categories;
  final int finalStage;
  /// Les questions du défi du jour et, pour chacune, le résultat si elle a
  /// déjà une réponse.
  final List<CityChallenge> challenges;
  final List<ChallengeResult?> results;
  final int answeredCount;

  /// Toutes les questions du jour ont une réponse.
  final bool answeredToday;

  /// La réponse qui vient d'être donnée a complété le défi du jour.
  final bool dayComplete;

  /// Index de la prochaine question sans réponse, ou null.
  int? get nextQuestion {
    final i = results.indexWhere((r) => r == null);
    return i < 0 ? null : i;
  }
  final int msUntilNext;
  final int levelBonus;
  final List<String> newLevels;
  final List<String> completed;

  /// Heure serveur au moment de la réponse, pour corriger l'horloge locale.
  final int serverNow;
  final List<int> stageHours;

  final CityStats stats;
  final int maxSlots;

  /// Prix du prochain agrandissement, null si la ville est au maximum.
  final int? expansionCost;
  final int expansionSize;

  /// Bilan du jour (null si pas encore de bilan aujourd'hui).
  final CityReport? report;

  /// Événement du jour (null s'il n'y en a pas).
  final CityEvent? event;

  /// Décalage horloge serveur - horloge locale (ms).
  late final int clockOffset = serverNow - DateTime.now().millisecondsSinceEpoch;

  int get serverTimeNow => DateTime.now().millisecondsSinceEpoch + clockOffset;

  BuildingDef? defFor(String type) =>
      catalog.where((d) => d.type == type).firstOrNull;

  CityBuilding? buildingAt(int slot) =>
      buildings.where((b) => b.slot == slot).firstOrNull;

  factory CityState.fromMap(Map<String, dynamic> m) {
    final next = m['next_level'] as Map?;
    return CityState(
      coins: (m['coins'] as num).toInt(),
      indicators: _intMap(m['indicators']),
      buildings: [
        for (final b in (m['buildings'] as List? ?? const []))
          CityBuilding.fromMap(b as Map)
      ],
      level: m['level'] as String,
      slots: (m['slots'] as num).toInt(),
      nextLevelTitle: next?['title'] as String?,
      nextLevelSlots: (next?['slots'] as num?)?.toInt(),
      catalog: [
        for (final d in (m['catalog'] as List? ?? const []))
          BuildingDef.fromMap(d as Map)
      ],
      categories: [
        for (final c in (m['categories'] as List? ?? const []))
          CityCategory.fromMap(c as Map)
      ],
      finalStage: (m['final_stage'] as num?)?.toInt() ?? 3,
      challenges: [
        for (final c in (m['challenges'] as List? ?? const []))
          CityChallenge.fromMap(c as Map)
      ],
      results: [
        for (final r in (m['results'] as List? ?? const []))
          r == null ? null : ChallengeResult.fromMap(r as Map)
      ],
      answeredCount: (m['answered_count'] as num?)?.toInt() ?? 0,
      answeredToday: m['answered_today'] == true,
      dayComplete: m['day_complete'] == true,
      msUntilNext: (m['ms_until_next'] as num?)?.toInt() ?? 0,
      levelBonus: (m['level_bonus'] as num?)?.toInt() ?? 0,
      newLevels: [
        for (final l in (m['new_levels'] as List? ?? const [])) l as String
      ],
      completed: [
        for (final c in (m['completed'] as List? ?? const [])) c as String
      ],
      serverNow: (m['server_now'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
      stats: CityStats.fromMap(m['stats'] as Map?),
      maxSlots: (m['max_slots'] as num?)?.toInt() ?? 64,
      expansionCost: (m['expansion_cost'] as num?)?.toInt(),
      expansionSize: (m['expansion_size'] as num?)?.toInt() ?? 4,
      report: CityReport.fromMap(m['report'] as Map?),
      event: CityEvent.fromMap(m['event'] as Map?),
      crises: [
        for (final c in (m['crises'] as List? ?? const [])) CityCrisis.fromMap(c as Map)
      ],
      brokenSlots: {
        for (final s in (m['broken_slots'] as List? ?? const [])) (s as num).toInt()
      },
      vacation: CityVacation.fromMap(m['vacation'] as Map?),
      today: (m['today'] as num?)?.toInt() ?? 0,
      resolved: CityResolved.fromMap(m['resolved'] as Map?),
      stageHours: [
        for (final h in (m['stage_hours'] as List? ?? const [1, 3, 6]))
          (h as num).toInt()
      ],
    );
  }
}
