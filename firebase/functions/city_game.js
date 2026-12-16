// Jeu « Ma ville » : logique serveur.
//
// L'état du joueur (users/{uid}/city/state) n'est écrit QUE par ces
// fonctions — firestore.rules interdit toute écriture client — pour qu'on ne
// puisse ni se donner des pièces ni répondre deux fois au défi du jour.
// Tout le contenu (défis, bâtiments, niveaux) vient de city_content.js.

const content = require("./city_content");

const INDICATORS = ["finances", "bien_etre", "deplacements"];
const HISTORY_LIMIT = 30;

// Numéro du jour à l'heure de Paris. CITY_DAY_OFFSET (fichier .env des
// fonctions) permet de simuler les jours suivants pendant les tests.
function currentDay() {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Europe/Paris",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date()); // "YYYY-MM-DD"
  const [y, m, d] = parts.split("-").map(Number);
  const offset = parseInt(process.env.CITY_DAY_OFFSET || "0", 10) || 0;
  return Math.floor(Date.UTC(y, m - 1, d) / 86400000) + offset;
}

// Millisecondes restantes avant minuit, heure de Paris.
function msUntilNextDay() {
  const now = new Date();
  const paris = new Date(now.toLocaleString("en-US", { timeZone: "Europe/Paris" }));
  const midnight = new Date(paris);
  midnight.setHours(24, 0, 0, 0);
  return Math.max(0, midnight - paris);
}

// Ordre de passage des défis : on prend à chaque fois le thème qui a le plus
// de défis restants, sans reprendre un des thèmes des derniers tirages. Les
// questions d'un même jour portent ainsi sur des sujets différents.
const ORDERED_CHALLENGES = (() => {
  const byTheme = new Map();
  for (const c of content.CHALLENGES) {
    const t = c.theme || "mobilite";
    if (!byTheme.has(t)) byTheme.set(t, []);
    byTheme.get(t).push(c);
  }
  const gap = Math.max(1, content.QUESTIONS_PER_DAY - 1);
  const order = [];
  const recent = [];
  while (order.length < content.CHALLENGES.length) {
    const candidates = [...byTheme.entries()].filter(([, a]) => a.length > 0);
    const allowed = candidates.filter(([t]) => !recent.includes(t));
    const pool = allowed.length ? allowed : candidates;
    const [theme, arr] = pool.reduce((best, cur) => (cur[1].length > best[1].length ? cur : best));
    order.push(arr.shift());
    recent.push(theme);
    if (recent.length > gap) recent.shift();
  }
  return order;
})();

// Les questions du jour : QUESTIONS_PER_DAY défis consécutifs de l'ordre
// ci-dessus, identiques pour tous les joueurs.
function challengesForDay(day) {
  const list = ORDERED_CHALLENGES;
  const n = Math.min(content.QUESTIONS_PER_DAY, list.length);
  const out = [];
  for (let i = 0; i < n; i++) {
    const k = day * n + i;
    out.push(list[((k % list.length) + list.length) % list.length]);
  }
  return out;
}

// Choix faits aujourd'hui (null = pas encore répondu), par question. Les
// réponses ne valent que si elles portaient sur les mêmes questions (le
// contenu ou l'ordre a pu changer entre-temps).
function todayChoices(state, day, list) {
  const a = state.day_answers;
  const ids = list.map((c) => c.id);
  if (a && a.day === day && Array.isArray(a.choices) && Array.isArray(a.ids) &&
      a.ids.join() === ids.join()) {
    return ids.map((_, i) => a.choices[i] ?? null);
  }
  return ids.map(() => null);
}

function levelIndexForTitle(title) {
  const i = content.LEVELS.findIndex((l) => l.title === title);
  return i < 0 ? 0 : i;
}

function clamp(v) {
  return Math.max(0, Math.min(100, v));
}

function applyEffects(indicators, effects) {
  const out = { ...indicators };
  for (const k of INDICATORS) {
    out[k] = clamp((out[k] ?? content.START_INDICATOR) + (effects?.[k] || 0));
  }
  return out;
}

// ── Chantiers au temps ─────────────────────────────────────────────────
// Chaque bâtiment garde `built_at` (début du chantier) et `boost_ms` (temps
// gagné grâce aux défis). Son étape se déduit du temps écoulé.

const HOUR_MS = 3600000;

// Temps cumulé pour atteindre chaque étape : [0, fin étape 0, ...].
function stageThresholds() {
  const out = [0];
  for (const h of content.STAGE_HOURS) out.push(out[out.length - 1] + h * HOUR_MS);
  return out;
}

function elapsedOf(b, now) {
  return now - b.built_at + (b.boost_ms || 0);
}

function stageAt(b, now) {
  const t = stageThresholds();
  const e = elapsedOf(b, now);
  let stage = 0;
  for (let i = 1; i < t.length && i <= content.FINAL_STAGE; i++) {
    if (e >= t[i]) stage = i;
  }
  return stage;
}

// Date (ms) du passage à l'étape suivante, ou null si terminé.
function nextStageAt(b, now) {
  const stage = stageAt(b, now);
  if (stage >= content.FINAL_STAGE) return null;
  return b.built_at - (b.boost_ms || 0) + stageThresholds()[stage + 1];
}

// Met à jour l'étape de chaque bâtiment et applique, une seule fois, les
// effets des bâtiments qui viennent d'être terminés. Renvoie leurs types.
function refreshBuildings(state, now) {
  const t = stageThresholds();
  const completed = [];
  state.buildings = (state.buildings || []).map((b) => {
    let nb = { ...b };
    // Anciens bâtiments (avant les chantiers au temps) : on garde leur
    // étape actuelle et on démarre le chrono à partir de maintenant.
    if (!nb.timed) {
      const stage = Math.min(nb.stage || 0, content.FINAL_STAGE);
      nb = { ...nb, timed: true, built_at: now - t[stage], boost_ms: 0,
        effects_applied: stage >= content.FINAL_STAGE };
    }
    nb.stage = stageAt(nb, now);
    if (nb.stage >= content.FINAL_STAGE && !nb.effects_applied) {
      const def = content.BUILDINGS.find((x) => x.type === nb.type);
      if (def) state.indicators = applyEffects(state.indicators, def.effects);
      nb.effects_applied = true;
      completed.push(nb.type);
    }
    return nb;
  });
  return completed;
}

// ── Caractéristiques de la ville ───────────────────────────────────────
// Calculées à partir des bâtiments TERMINÉS (stats dans city_content.js).
function computeStats(state) {
  const sum = { habitants: 0, emplois: 0, voitures: 0, route: 0, bus: 0, tram: 0,
    velo: 0, marche: 0, pollution: 0 };
  let finished = 0;
  const broken = brokenSlots(state); // touchés par une crise : hors service
  for (const b of state.buildings || []) {
    if (b.stage < content.FINAL_STAGE || broken.has(b.slot)) continue;
    finished++;
    const def = content.BUILDINGS.find((x) => x.type === b.type);
    for (const k of Object.keys(sum)) sum[k] += (def && def.stats && def.stats[k]) || 0;
  }
  const transit = sum.bus + sum.tram + sum.velo + sum.marche;
  // Les transports retirent des voitures de la circulation.
  const cars = Math.max(0, sum.voitures - transit * 0.5);
  const capacity = content.BASE_ROAD_CAPACITY +
    content.ROAD_CAPACITY_PER_BUILDING * finished + sum.route;
  const traffic = Math.round((cars / capacity) * 100);
  const pollution = Math.max(0, Math.min(100, Math.round(sum.pollution * 3 + cars / 10)));
  // Répartition des déplacements (en %).
  const total = cars + transit;
  const pct = (v) => (total > 0 ? Math.round((v / total) * 100) : 0);
  const occupancy = state.occupancy ?? content.CONSEQUENCES.occupancy.start;
  const residents = Math.round(sum.habitants * occupancy);
  const C = content.CONSEQUENCES;
  const taxes = Math.round((residents * C.taxPerResident + sum.emplois * C.taxPerJob) *
    (1 - (pollution >= C.pollution.bad ? C.taxPenaltyPollution : 0) -
      (traffic >= C.traffic.bad ? C.taxPenaltyTraffic : 0)));
  return {
    habitants: residents,
    logements: sum.habitants,
    occupation: Math.round(occupancy * 100),
    impots: taxes,
    emplois: sum.emplois,
    voitures: Math.round(cars),
    capacite: capacity,
    trafic: traffic,
    pollution,
    modes: {
      voiture: pct(cars), bus: pct(sum.bus), tram: pct(sum.tram),
      velo: pct(sum.velo), marche: pct(sum.marche),
    },
    transports: { bus: sum.bus, tram: sum.tram, velo: sum.velo, marche: sum.marche },
  };
}

// ── Terrains ──────────────────────────────────────────────────────────
function slotsFor(state, levelIndex) {
  return Math.min(content.MAX_SLOTS,
    content.LEVELS[levelIndex].slots + (state.extra_slots || 0));
}

// Prix du prochain agrandissement, ou null si le maximum est atteint.
function expansionCost(state, levelIndex) {
  if (slotsFor(state, levelIndex) >= content.MAX_SLOTS) return null;
  const bought = Math.round((state.extra_slots || 0) / content.EXPANSION_SIZE);
  return content.EXPANSION_BASE_COST * (bought + 1);
}

// Date (ms) du prochain changement d'étape parmi tous les chantiers, ou
// null. Sert au surveillant de chantiers (city_notifications.js).
function updateNextEvent(state, now) {
  let next = null;
  for (const b of state.buildings || []) {
    const t = nextStageAt(b, now);
    if (t != null && (next == null || t < next)) next = t;
  }
  state.next_event_at = next;
}

// Le joueur a l'app ouverte : il voit lui-même les étapes atteintes, inutile
// de les lui notifier ensuite.
function markStagesSeen(state) {
  state.buildings = (state.buildings || []).map((b) => ({ ...b, notified_stage: b.stage }));
}

// ── Crises, vacances, historique ──────────────────────────────────────
// Un jour dont le défi n'a pas été terminé (hors vacances) déclenche une
// crise (CRISES dans city_content.js), qui dure jusqu'à ce que le joueur la
// règle. Les jours de vacances n'ont aucune conséquence.
const R = content.CRISIS_RULES;

function crisisDef(id) {
  return content.CRISES.find((c) => c.id === id) || null;
}

function buildingName(type) {
  return (content.BUILDINGS.find((b) => b.type === type) || {}).name || type;
}

// Terrains dont le bâtiment est hors service (touché par une crise).
function brokenSlots(state) {
  return new Set((state.crises || []).filter((c) => c.slot != null).map((c) => c.slot));
}

function yearOfDay(d) {
  return new Date(d * 86400000).getUTCFullYear();
}

function vacationUsed(state, d) {
  return (state.vacation_used || {})[String(yearOfDay(d))] || 0;
}

function isVacationDay(state, d) {
  const v = state.vacation;
  return !!v && d >= v.start_day && (v.end_day == null || d <= v.end_day);
}

// Entier pseudo-aléatoire stable : même jour → même crise, même si la
// transaction est rejouée.
function hash(n) {
  let x = (n | 0) ^ 0x9e3779b9;
  x = Math.imul(x ^ (x >>> 16), 0x85ebca6b);
  x = Math.imul(x ^ (x >>> 13), 0xc2b2ae35);
  return (x ^ (x >>> 16)) >>> 0;
}

// Le défi du jour d a-t-il été terminé ? Et combien de réponses ?
function dayProgress(state, d) {
  const done = (state.done_days || []).includes(d) || state.last_challenge_day === d;
  const a = state.day_answers;
  const count = a && a.day === d && Array.isArray(a.choices) ?
    a.choices.filter((x) => x != null).length : 0;
  return { done, count };
}

// Bâtiment terminé et en service qui permet de régler la crise, ou null.
function fixerFor(state, def) {
  const broken = brokenSlots(state);
  return (state.buildings || []).find((b) => b.stage >= content.FINAL_STAGE &&
    !broken.has(b.slot) && def.fixBuildings.includes(b.type)) || null;
}

// Fait apparaître une crise pour le jour raté d. Renvoie la crise ou null.
function spawnCrisis(state, d) {
  const active = state.crises || [];
  if (active.length >= R.MAX_ACTIVE) return null;
  const broken = brokenSlots(state);
  const finished = (state.buildings || [])
    .filter((b) => b.stage >= content.FINAL_STAGE && !broken.has(b.slot));
  const ctx = {
    stats: computeStats(state),
    indicators: state.indicators || {},
    day: d,
    types: new Set(finished.map((b) => b.type)),
  };
  const activeIds = new Set(active.map((c) => c.id));
  const pool = content.CRISES
    .filter((c) => !activeIds.has(c.id))
    .filter((c) => { try { return c.when(ctx); } catch (_) { return false; } });
  if (!pool.length) return null;
  const total = pool.reduce((s, c) => s + c.weight, 0);
  let r = hash(d * 7919 + active.length) % total;
  let def = pool[pool.length - 1];
  for (const c of pool) {
    if (r < c.weight) { def = c; break; }
    r -= c.weight;
  }
  let slot = null;
  if (Array.isArray(def.targets)) {
    const cands = finished.filter((b) => def.targets.length === 0 || def.targets.includes(b.type));
    if (cands.length) slot = cands[hash(d * 104729 + 1) % cands.length].slot;
  }
  const crisis = { key: `${def.id}_${d}`, id: def.id, day: d, slot };
  state.crises = [...active, crisis];
  return crisis;
}

// Ce que le client voit d'une crise.
function publicCrisis(state, c) {
  const def = crisisDef(c.id);
  if (!def) return null;
  const b = c.slot == null ? null : (state.buildings || []).find((x) => x.slot === c.slot);
  const fixer = fixerFor(state, def);
  return {
    key: c.key,
    id: def.id,
    emoji: def.emoji,
    visual: def.visual,
    title: def.title,
    situation: def.situation,
    day: c.day,
    slot: c.slot,
    building_type: b ? b.type : null,
    building_name: b ? buildingName(b.type) : null,
    daily_effects: def.dailyEffects,
    fix_cost: def.fixCost,
    fix_text: def.fixText,
    fix_buildings: def.fixBuildings.map(buildingName),
    fixer: fixer ? buildingName(fixer.type) : null,
  };
}

function publicVacation(state, day) {
  const used = vacationUsed(state, day);
  const v = state.vacation;
  return {
    active: !!v,
    start_day: v ? v.start_day : null,
    end_day: v ? v.end_day : null,
    used,
    max: R.VACATION_MAX_DAYS_PER_YEAR,
    left: Math.max(0, R.VACATION_MAX_DAYS_PER_YEAR - used),
    max_length: R.VACATION_MAX_LENGTH,
  };
}

// Une réponse, telle qu'enregistrée dans l'historique.
function answerEntry(c, questionIndex, choiceIndex) {
  const ch = c.choices[choiceIndex] || {};
  const theme = content.THEMES[c.theme || "mobilite"] || {};
  return {
    q: questionIndex,
    challenge_id: c.id,
    title: c.title,
    theme_emoji: theme.emoji || "",
    choice_index: choiceIndex,
    label: ch.label || "",
    coins: ch.coins || 0,
  };
}

// Documents d'historique (users/{uid}/city_history/{jour}) à écrire pour
// les statuts renvoyés par dailyTick.
function historyEntries(statuses) {
  return (statuses || []).map((s) => {
    const data = { day: s.day, status: s.status };
    if (s.crisis) {
      const def = crisisDef(s.crisis.id) || {};
      data.crisis = { key: s.crisis.key, id: s.crisis.id, emoji: def.emoji || "", title: def.title || "" };
    }
    return { day: s.day, data };
  });
}

// ── Bilan du jour (conséquences) ──────────────────────────────────────
// Applique, pour chaque jour écoulé depuis le dernier bilan (au plus
// MAX_CATCHUP_DAYS), les conséquences de l'état de la ville : jauges,
// impôts, habitants qui arrivent ou partent, dégâts des crises. Chaque jour
// écoulé reçoit un statut (réussi, partiel, raté, vacances) ; un jour raté
// déclenche une crise. Tire ensuite l'événement du jour. Renvoie le bilan
// (avec `day_statuses`, à inscrire dans l'historique par l'appelant), ou null
// s'il n'y avait rien à faire.
function dailyTick(state, day) {
  const C = content.CONSEQUENCES;
  // Les jours antérieurs à cette fonctionnalité ne comptent pas.
  if (state.missed_tracking_from == null) state.missed_tracking_from = day;
  if (state.last_tick_day == null) {
    state.last_tick_day = day; // première visite : pas de bilan
    return null;
  }
  if (state.last_tick_day >= day) return null;
  const days = Math.min(C.MAX_CATCHUP_DAYS, day - state.last_tick_day);
  const simFrom = day - days; // jours simulés : [simFrom, day - 1]
  const statusFrom = Math.max(state.last_tick_day, state.missed_tracking_from,
    day - R.HISTORY_BACKFILL_DAYS);
  const startStats = computeStats(state);
  const report = {
    day, days, taxes: 0,
    habitants_before: startStats.habitants,
    indicators_before: { ...state.indicators },
    reasons: [],
    missed_days: 0,
    vacation_days: 0,
    new_crises: [],
    crisis_damage: { finances: 0, bien_etre: 0, deplacements: 0 },
  };
  const reasons = new Set();
  const statuses = [];
  let spawned = 0;
  for (let d = Math.min(simFrom, statusFrom); d < day; d++) {
    if (d >= simFrom) simulateDay(state, d, report, reasons);
    if (d < statusFrom) continue;
    // Statut du jour d.
    const { done, count } = dayProgress(state, d);
    if (done) { statuses.push({ day: d, status: "done" }); continue; }
    if (isVacationDay(state, d)) {
      const used = vacationUsed(state, d);
      if (used < R.VACATION_MAX_DAYS_PER_YEAR) {
        state.vacation_used = { ...(state.vacation_used || {}), [String(yearOfDay(d))]: used + 1 };
        statuses.push({ day: d, status: "vacation" });
        report.vacation_days++;
        reasons.add("vacation");
        continue;
      }
      // Quota épuisé : fin des vacances, le jour compte comme raté.
      state.vacation = null;
      reasons.add("vacation_over");
    }
    report.missed_days++;
    reasons.add("missed");
    let crisis = null;
    if (d >= simFrom && spawned < R.MAX_MISSED_CATCHUP) {
      crisis = spawnCrisis(state, d);
      if (crisis) { spawned++; report.new_crises.push(crisis.key); reasons.add("crisis_new"); }
    }
    statuses.push({ day: d, status: count > 0 ? "partial" : "missed",
      crisis: crisis ? { key: crisis.key, id: crisis.id } : null });
  }
  // Vacances terminées (date de retour passée).
  if (state.vacation && state.vacation.end_day != null && state.vacation.end_day < day) {
    state.vacation = null;
    reasons.add("vacation_over");
  }
  const endStats = computeStats(state);
  report.habitants_after = endStats.habitants;
  report.indicators_after = { ...state.indicators };
  if (report.taxes > 0) reasons.add("taxes");
  if (report.habitants_after > report.habitants_before) reasons.add("pop_up");
  if (report.habitants_after < report.habitants_before) reasons.add("pop_down");
  report.reasons = [...reasons];
  state.last_tick_day = day;
  state.event = pickEvent(state, day, endStats);
  report.event_id = state.event ? state.event.id : null;
  state.last_report = report;
  return { ...report, day_statuses: statuses };
}

// Conséquences d'une journée d : dégâts des crises en cours (sauf en
// vacances), jauges, impôts, habitants.
function simulateDay(state, dayNum, report, reasons) {
  const C = content.CONSEQUENCES;
  if (!isVacationDay(state, dayNum)) {
    for (const c of state.crises || []) {
      if (c.day >= dayNum) continue; // une crise frappe à partir du lendemain
      const def = crisisDef(c.id);
      if (!def) continue;
      state.indicators = applyEffects(state.indicators, def.dailyEffects);
      for (const k of INDICATORS) report.crisis_damage[k] += def.dailyEffects[k] || 0;
      reasons.add("crisis_damage");
    }
  }
  {
    const st = computeStats(state);
    const d = { finances: 0, bien_etre: 0, deplacements: 0 };
    if (st.pollution >= C.pollution.bad) { d.bien_etre += C.pollution.badEffect; reasons.add("pollution_bad"); }
    else if (st.pollution >= C.pollution.medium) { d.bien_etre += C.pollution.mediumEffect; reasons.add("pollution_medium"); }
    else if (st.pollution < C.pollution.good) { d.bien_etre += C.pollution.goodEffect; reasons.add("pollution_good"); }
    if (st.trafic >= C.traffic.bad) { d.deplacements += C.traffic.badEffect; reasons.add("traffic_bad"); }
    else if (st.trafic >= C.traffic.medium) { d.deplacements += C.traffic.mediumEffect; reasons.add("traffic_medium"); }
    else { d.deplacements += C.traffic.goodEffect; reasons.add("traffic_good"); }
    if (st.habitants >= 100 && st.emplois < st.habitants * C.jobs.minRatio) {
      d.finances += C.jobs.financesEffect; reasons.add("jobs_low");
    }
    state.indicators = applyEffects(state.indicators, d);
    // Impôts
    if (st.impots > 0) { state.coins = (state.coins || 0) + st.impots; report.taxes += st.impots; }
    // Habitants qui arrivent ou partent
    const ind = state.indicators;
    const occ = state.occupancy ?? C.occupancy.start;
    const repulsive = st.pollution >= C.repulsive.minPollution || st.trafic >= C.repulsive.minTraffic ||
      ind.bien_etre < C.repulsive.maxWellbeing;
    const attractive = !repulsive && st.pollution < C.attractive.maxPollution &&
      st.trafic < C.attractive.maxTraffic && ind.bien_etre >= C.attractive.minWellbeing;
    let next = occ;
    if (repulsive) next = occ - C.occupancy.step;
    else if (attractive) next = occ + C.occupancy.step;
    state.occupancy = Math.round(Math.max(C.occupancy.min, Math.min(C.occupancy.max, next)) * 100) / 100;
  }
}

// L'événement du jour : le plus prioritaire dont la condition est remplie
// et qui n'est pas revenu récemment.
function pickEvent(state, day, stats) {
  const C = content.CONSEQUENCES;
  const recent = (state.event_history || [])
    .filter((e) => day - e.day < C.EVENT_COOLDOWN_DAYS).map((e) => e.id);
  const ctx = { stats, indicators: state.indicators, day };
  const eligible = content.EVENTS
    .filter((e) => !recent.includes(e.id))
    .filter((e) => { try { return e.when(ctx); } catch (_) { return false; } })
    .sort((a, b) => b.priority - a.priority);
  if (!eligible.length) return null;
  const ev = eligible[0];
  state.event_history = [{ id: ev.id, day }, ...(state.event_history || [])].slice(0, 20);
  return { id: ev.id, day, answered: false, choice_index: null };
}

function eventDef(id) {
  return content.EVENTS.find((e) => e.id === id) || null;
}

// Ce que le client voit de l'événement du jour.
function publicEvent(state, day) {
  const ev = state.event;
  if (!ev || ev.day !== day) return null;
  const def = eventDef(ev.id);
  if (!def) return null;
  const res = ev.answered ? def.choices[ev.choice_index] : null;
  return {
    id: def.id,
    emoji: def.emoji,
    title: def.title,
    situation: def.situation,
    choices: def.choices.map((c) => ({ label: c.label, coins: c.coins })),
    answered: !!ev.answered,
    result: res ? { choice_index: ev.choice_index, label: res.label, result: res.result,
      coins: res.coins, effects: res.effects } : null,
  };
}

function newState() {
  const indicators = {};
  for (const k of INDICATORS) indicators[k] = content.START_INDICATOR;
  return {
    coins: content.START_COINS,
    indicators,
    buildings: [],
    last_challenge_day: null,
    history: [],
    history_migrated: true,
    crises: [],
    levels_claimed: ["Citoyen"],
  };
}

// Ce que le client voit d'un défi avant d'y répondre : pas les effets.
function publicChallenge(c) {
  const themeId = c.theme || "mobilite";
  const theme = content.THEMES[themeId] || { name: themeId, emoji: "" };
  return {
    id: c.id,
    title: c.title,
    situation: c.situation,
    choices: c.choices.map((ch) => ({ label: ch.label })),
    theme: { id: themeId, name: theme.name, emoji: theme.emoji },
    // `source: null` dans le contenu = pas de source citée ; absent = ADEME.
    source: c.source === undefined ? content.ADEME_SOURCE : c.source,
  };
}

function choiceResult(c, choiceIndex) {
  const ch = c.choices[choiceIndex];
  return {
    choice_index: choiceIndex,
    label: ch.label,
    result: ch.result,
    coins: ch.coins,
    effects: ch.effects,
  };
}

module.exports = (functions, admin, firestore, titleForPoints) => {
  const stateRef = (uid) =>
    firestore.collection("users").doc(uid).collection("city").doc("state");
  // Historique complet des défis : un document par jour, jamais supprimé.
  const historyCol = (uid) =>
    firestore.collection("users").doc(uid).collection("city_history");
  const historyRef = (uid, day) => historyCol(uid).doc(String(day));

  // Recopie une seule fois l'ancien historique (30 dernières réponses)
  // dans city_history. Renvoie true si quelque chose a été fait.
  function migrateHistory(tx, uid, state) {
    if (state.history_migrated) return false;
    const byDay = new Map();
    for (const h of state.history || []) {
      const c = content.CHALLENGES.find((x) => x.id === h.challenge_id);
      if (!c || h.day == null) continue;
      if (!byDay.has(h.day)) byDay.set(h.day, []);
      const list = byDay.get(h.day);
      list.push(answerEntry(c, list.length, h.choice_index));
    }
    for (const [day, answers] of byDay) {
      answers.reverse().forEach((a, i) => { a.q = i; }); // history est du plus récent au plus ancien
      const status = state.last_challenge_day === day || answers.length >= content.QUESTIONS_PER_DAY ?
        "done" : "partial";
      tx.set(historyRef(uid, day), { day, status, answers }, { merge: true });
    }
    state.history_migrated = true;
    return true;
  }

  function requireAuth(context) {
    if (!context.auth) {
      throw new functions.https.HttpsError("unauthenticated", "Connexion requise.");
    }
    return context.auth.uid;
  }

  // Charge (ou crée) l'état et verse les bonus des niveaux atteints.
  async function loadState(tx, uid) {
    const [stateSnap, userSnap] = await Promise.all([
      tx.get(stateRef(uid)),
      tx.get(firestore.collection("users").doc(uid)),
    ]);
    const state = stateSnap.exists ? stateSnap.data() : newState();
    const points = (userSnap.exists && userSnap.data().points) || 0;
    const levelIndex = levelIndexForTitle(titleForPoints(points));

    const claimed = new Set(state.levels_claimed || []);
    let bonus = 0;
    const newLevels = [];
    for (let i = 0; i <= levelIndex; i++) {
      const lvl = content.LEVELS[i];
      if (!claimed.has(lvl.title)) {
        claimed.add(lvl.title);
        bonus += lvl.bonus;
        newLevels.push(lvl.title);
      }
    }
    state.coins = (state.coins || 0) + bonus;
    state.levels_claimed = [...claimed];

    const now = Date.now();
    const before = JSON.stringify(state.buildings || []);
    const completed = refreshBuildings(state, now);
    const tickBefore = state.last_tick_day;
    const trackingBefore = state.missed_tracking_from;
    const report = dailyTick(state, currentDay());
    // Écritures seulement : toutes les lectures de la transaction sont faites.
    if (report) {
      for (const e of historyEntries(report.day_statuses)) {
        tx.set(historyRef(uid, e.day), e.data, { merge: true });
      }
    }
    const migrated = stateSnap.exists && migrateHistory(tx, uid, state);
    const nextBefore = state.next_event_at ?? null;
    markStagesSeen(state);
    updateNextEvent(state, now);
    const changed = !stateSnap.exists || newLevels.length > 0 ||
      before !== JSON.stringify(state.buildings) || nextBefore !== state.next_event_at ||
      tickBefore !== state.last_tick_day || trackingBefore !== state.missed_tracking_from ||
      migrated;
    return { state, levelIndex, changed, bonus, newLevels, completed, now, report };
  }

  function view(state, levelIndex, day, extra = {}) {
    const now = Date.now();
    const list = challengesForDay(day);
    const choices = todayChoices(state, day, list);
    const next = content.LEVELS[levelIndex + 1] || null;
    return {
      coins: state.coins,
      indicators: state.indicators,
      buildings: (state.buildings || []).map((b) => ({
        type: b.type,
        slot: b.slot,
        stage: b.stage,
        next_stage_at: nextStageAt(b, now),
      })),
      server_now: now,
      stage_hours: content.STAGE_HOURS,
      level: content.LEVELS[levelIndex].title,
      slots: slotsFor(state, levelIndex),
      next_level: next ? { title: next.title, slots: Math.min(content.MAX_SLOTS,
        next.slots + (state.extra_slots || 0)) } : null,
      max_slots: content.MAX_SLOTS,
      expansion_cost: expansionCost(state, levelIndex),
      expansion_size: content.EXPANSION_SIZE,
      stats: computeStats(state),
      report: state.last_report && state.last_report.day === day ? state.last_report : null,
      event: publicEvent(state, day),
      crises: (state.crises || []).map((c) => publicCrisis(state, c)).filter(Boolean),
      broken_slots: [...brokenSlots(state)],
      vacation: publicVacation(state, day),
      today: day,
      catalog: content.BUILDINGS,
      categories: content.CATEGORIES,
      final_stage: content.FINAL_STAGE,
      challenges: list.map(publicChallenge),
      results: list.map((c, i) => (choices[i] == null ? null : choiceResult(c, choices[i]))),
      answered_count: choices.filter((x) => x != null).length,
      answered_today: choices.every((x) => x != null),
      ms_until_next: msUntilNextDay(),
      ...extra,
    };
  }

  const getCityState = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex, changed, bonus, newLevels, completed } =
        await loadState(tx, uid);
      if (changed) tx.set(stateRef(uid), state);
      return view(state, levelIndex, day,
        { level_bonus: bonus, new_levels: newLevels, completed });
    });
  });

  const answerCityChallenge = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    const list = challengesForDay(day);
    const questionIndex = Number(data?.questionIndex ?? 0);
    const choiceIndex = Number(data?.choiceIndex);
    const c = list[questionIndex];
    if (!c || !Number.isInteger(choiceIndex) || !c.choices[choiceIndex]) {
      throw new functions.https.HttpsError("invalid-argument", "Choix invalide.");
    }
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex, completed: doneByTime, now } = await loadState(tx, uid);
      const choices = todayChoices(state, day, list);
      if (choices[questionIndex] != null) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Tu as déjà répondu à cette question. Reviens demain !",
        );
      }
      const choice = c.choices[choiceIndex];
      state.coins += choice.coins;
      state.indicators = applyEffects(state.indicators, choice.effects);
      choices[questionIndex] = choiceIndex;
      state.day_answers = { day, ids: list.map((x) => x.id), choices };

      // Défi du jour complet (toutes les questions) : coup d'accélérateur,
      // chaque chantier passe à l'étape suivante.
      const dayComplete = choices.every((x) => x != null);
      let completed = doneByTime;
      if (dayComplete) {
        const t = stageThresholds();
        state.buildings = state.buildings.map((b) => {
          if (b.stage >= content.FINAL_STAGE) return b;
          const gain = Math.max(0, t[b.stage + 1] - elapsedOf(b, now));
          return { ...b, boost_ms: (b.boost_ms || 0) + gain };
        });
        completed = [...doneByTime, ...refreshBuildings(state, now)];
        state.last_challenge_day = day;
        state.done_days = [day, ...(state.done_days || []).filter((d) => d !== day)]
          .slice(0, R.DONE_DAYS_KEPT);
      }

      // Cache des dernières réponses ; l'historique complet est dans
      // city_history (un document par jour, conservé pour toujours).
      state.history = [
        { day, challenge_id: c.id, choice_index: choiceIndex },
        ...(state.history || []),
      ].slice(0, HISTORY_LIMIT);
      tx.set(historyRef(uid, day), {
        day,
        status: dayComplete ? "done" : "partial",
        answers: list.map((x, i) => (choices[i] == null ? null : answerEntry(x, i, choices[i])))
          .filter(Boolean),
      }, { merge: true });

      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day, { completed, day_complete: dayComplete });
    });
  });

  const buildCityBuilding = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    const type = String(data?.type || "");
    const slot = Number(data?.slot);
    const def = content.BUILDINGS.find((b) => b.type === type);
    if (!def) {
      throw new functions.https.HttpsError("invalid-argument", "Bâtiment inconnu.");
    }
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex, now } = await loadState(tx, uid);
      const slots = slotsFor(state, levelIndex);
      if (!Number.isInteger(slot) || slot < 0 || slot >= slots) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Cet emplacement n'est pas encore débloqué.",
        );
      }
      if ((state.buildings || []).some((b) => b.slot === slot)) {
        throw new functions.https.HttpsError("failed-precondition", "Emplacement déjà occupé.");
      }
      if (state.coins < def.cost) {
        throw new functions.https.HttpsError("failed-precondition", "Pas assez de pièces.");
      }
      state.coins -= def.cost;
      state.buildings = [
        ...(state.buildings || []),
        { type, slot, stage: 0, notified_stage: 0, built_at: now, boost_ms: 0, timed: true,
          effects_applied: false },
      ];
      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day);
    });
  });

  // Agrandir la ville : +EXPANSION_SIZE terrains, prix croissant.
  const buyCityExpansion = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex } = await loadState(tx, uid);
      const cost = expansionCost(state, levelIndex);
      if (cost == null) {
        throw new functions.https.HttpsError("failed-precondition", "Ta ville a atteint sa taille maximale.");
      }
      if (state.coins < cost) {
        throw new functions.https.HttpsError("failed-precondition", "Pas assez de pièces.");
      }
      state.coins -= cost;
      state.extra_slots = (state.extra_slots || 0) + content.EXPANSION_SIZE;
      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day, { expanded: content.EXPANSION_SIZE });
    });
  });

  const answerCityEvent = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    const choiceIndex = Number(data?.choiceIndex);
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex } = await loadState(tx, uid);
      const ev = state.event;
      const def = ev && ev.day === day ? eventDef(ev.id) : null;
      if (!def) {
        throw new functions.https.HttpsError("failed-precondition", "Pas d'événement en cours.");
      }
      if (ev.answered) {
        throw new functions.https.HttpsError("failed-precondition", "Tu as déjà répondu à cet événement.");
      }
      const choice = def.choices[choiceIndex];
      if (!Number.isInteger(choiceIndex) || !choice) {
        throw new functions.https.HttpsError("invalid-argument", "Choix invalide.");
      }
      if (choice.coins < 0 && (state.coins || 0) < -choice.coins) {
        throw new functions.https.HttpsError("failed-precondition", "Pas assez de pièces.");
      }
      state.coins = (state.coins || 0) + choice.coins;
      state.indicators = applyEffects(state.indicators, choice.effects);
      state.event = { ...ev, answered: true, choice_index: choiceIndex };
      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day);
    });
  });

  // Régler une crise : en payant, ou grâce à un bâtiment adapté.
  const resolveCityCrisis = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    const key = String(data?.key || "");
    const method = data?.method === "building" ? "building" : "pay";
    return firestore.runTransaction(async (tx) => {
      const { state, levelIndex } = await loadState(tx, uid);
      const crisis = (state.crises || []).find((c) => c.key === key);
      if (!crisis) {
        throw new functions.https.HttpsError("failed-precondition", "Cette crise est déjà réglée.");
      }
      const def = crisisDef(crisis.id);
      if (def && method === "building") {
        if (!fixerFor(state, def)) {
          throw new functions.https.HttpsError("failed-precondition",
            def.fixBuildings.length ?
              `Il te faut d'abord : ${def.fixBuildings.map(buildingName).join(" ou ")}.` :
              "Aucun bâtiment ne peut régler cette crise.");
        }
      } else if (def) {
        if ((state.coins || 0) < def.fixCost) {
          throw new functions.https.HttpsError("failed-precondition", "Pas assez de pièces.");
        }
        state.coins -= def.fixCost;
      }
      state.crises = state.crises.filter((c) => c.key !== key);
      tx.set(historyRef(uid, crisis.day), {
        crisis_resolved: true, crisis_resolved_day: day, crisis_resolved_by: method,
      }, { merge: true });
      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day, {
        resolved: def ? { key, emoji: def.emoji, title: def.title, text: def.fixText, method } : null,
      });
    });
  });

  // Mode vacances : démarre aujourd'hui (jamais dans le passé) pour `days`
  // jours, ou sans date de retour (jusqu'à épuisement du quota annuel).
  const setCityVacation = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const day = currentDay();
    const on = data?.on === true;
    const days = data?.days == null ? null : Number(data.days);
    if (on && days != null && (!Number.isInteger(days) || days < 1 || days > R.VACATION_MAX_LENGTH)) {
      throw new functions.https.HttpsError("invalid-argument",
        `Choisis entre 1 et ${R.VACATION_MAX_LENGTH} jours.`);
    }
    return firestore.runTransaction(async (tx) => {
      // loadState évalue d'abord les jours passés : activer les vacances
      // n'efface jamais un jour déjà raté.
      const { state, levelIndex } = await loadState(tx, uid);
      if (on) {
        if (vacationUsed(state, day) >= R.VACATION_MAX_DAYS_PER_YEAR) {
          throw new functions.https.HttpsError("failed-precondition",
            "Tu as utilisé tous tes jours de vacances cette année.");
        }
        state.vacation = {
          start_day: state.vacation ? state.vacation.start_day : day,
          end_day: days == null ? null : day + days - 1,
        };
      } else {
        state.vacation = null;
      }
      markStagesSeen(state);
      updateNextEvent(state, Date.now());
      tx.set(stateRef(uid), state);
      return view(state, levelIndex, day);
    });
  });

  // Historique des défis, du plus récent au plus ancien.
  const getCityHistory = functions.https.onCall(async (data, context) => {
    const uid = requireAuth(context);
    const limit = Math.min(120, Math.max(1, Number(data?.limit) || 62));
    let q = historyCol(uid).orderBy("day", "desc");
    if (data?.beforeDay != null && Number.isFinite(Number(data.beforeDay))) {
      q = q.where("day", "<", Number(data.beforeDay));
    }
    const snap = await q.limit(limit).get();
    return { days: snap.docs.map((d) => d.data()), today: currentDay(), has_more: snap.size === limit };
  });

  return {
    getCityState, answerCityChallenge, buildCityBuilding, buyCityExpansion, answerCityEvent,
    resolveCityCrisis, setCityVacation, getCityHistory,
  };
};

// Outils partagés avec city_notifications.js.
module.exports.helpers = {
  content,
  currentDay,
  challengesForDay,
  todayChoices,
  refreshBuildings,
  updateNextEvent,
  computeStats,
  publicEvent,
  dailyTick,
  historyEntries,
  isVacationDay,
  crisisDef,
  slotsFor,
  levelIndexForTitle,
};
