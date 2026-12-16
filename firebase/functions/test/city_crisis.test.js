// Tests de la logique « crises / vacances / historique » du jeu Ma ville.
// Lancer : node --test test/   (depuis firebase/functions, sans dépendance)

const test = require("node:test");
const assert = require("node:assert/strict");
const { helpers } = require("../city_game");

const { content, dailyTick, computeStats, historyEntries } = helpers;
const R = content.CRISIS_RULES;

const D = 20500; // un jour quelconque

// Ville terminée avec un parc, des logements, une caserne absente.
function city(extra = {}) {
  const done = (type, slot) => ({ type, slot, stage: content.FINAL_STAGE, timed: true,
    built_at: 0, boost_ms: 0, effects_applied: true, notified_stage: content.FINAL_STAGE });
  return {
    coins: 500,
    indicators: { finances: 50, bien_etre: 50, deplacements: 50 },
    buildings: [done("immeuble", 0), done("parc", 1), done("commerces", 2), done("maisons", 3)],
    last_tick_day: D,
    missed_tracking_from: D,
    crises: [],
    ...extra,
  };
}

test("jour terminé : aucune crise", () => {
  const s = city({ done_days: [D] });
  const r = dailyTick(s, D + 1);
  assert.equal(s.crises.length, 0);
  assert.deepEqual(r.day_statuses.map((x) => x.status), ["done"]);
});

test("ancien état (last_challenge_day) compte comme terminé", () => {
  const s = city({ last_challenge_day: D });
  dailyTick(s, D + 1);
  assert.equal(s.crises.length, 0);
});

test("jour raté : une crise apparaît et est inscrite dans l'historique", () => {
  const s = city();
  const r = dailyTick(s, D + 1);
  assert.equal(s.crises.length, 1);
  assert.equal(r.missed_days, 1);
  assert.ok(r.reasons.includes("missed") && r.reasons.includes("crisis_new"));
  const [h] = historyEntries(r.day_statuses);
  assert.equal(h.data.status, "missed");
  assert.equal(h.data.crisis.id, s.crises[0].id);
  assert.ok(h.data.crisis.title.length > 0);
});

test("défi commencé mais pas fini : statut partiel + crise", () => {
  const s = city({ day_answers: { day: D, ids: ["a", "b", "c"], choices: [0, null, null] } });
  const r = dailyTick(s, D + 1);
  assert.equal(r.day_statuses[0].status, "partial");
  assert.equal(s.crises.length, 1);
});

test("tirage déterministe", () => {
  const a = city(); const b = city();
  dailyTick(a, D + 1); dailyTick(b, D + 1);
  assert.deepEqual(a.crises, b.crises);
});

test("longue absence : au plus MAX_MISSED_CATCHUP crises, toutes différentes", () => {
  const s = city();
  const r = dailyTick(s, D + 10);
  assert.ok(s.crises.length <= R.MAX_MISSED_CATCHUP);
  assert.ok(s.crises.length >= 1);
  assert.equal(new Set(s.crises.map((c) => c.id)).size, s.crises.length);
  assert.equal(r.day_statuses.length, 10); // chaque jour inscrit
});

test("jamais plus de MAX_ACTIVE crises", () => {
  const s = city();
  for (let d = D + 1; d <= D + 15; d++) dailyTick(s, d);
  assert.ok(s.crises.length <= R.MAX_ACTIVE);
});

test("jours d'avant la fonctionnalité : aucune crise", () => {
  const s = city({ missed_tracking_from: undefined });
  const r = dailyTick(s, D + 5);
  assert.equal(s.crises.length, 0);
  assert.equal(r.day_statuses.length, 0);
  assert.equal(s.missed_tracking_from, D + 5);
});

test("vacances : aucun jour raté, aucune crise, quota décompté", () => {
  const s = city({ vacation: { start_day: D, end_day: null } });
  const r = dailyTick(s, D + 4);
  assert.equal(s.crises.length, 0);
  assert.equal(r.vacation_days, 4);
  assert.ok(r.day_statuses.every((x) => x.status === "vacation"));
  const year = String(new Date(D * 86400000).getUTCFullYear());
  assert.equal(s.vacation_used[year], 4);
});

test("vacances : les crises en cours ne font pas de dégâts", () => {
  const s = city({ vacation: { start_day: D, end_day: null },
    crises: [{ key: "secheresse_1", id: "secheresse", day: D - 1, slot: null }] });
  const before = { ...s.indicators };
  const r = dailyTick(s, D + 1);
  assert.deepEqual(r.crisis_damage, { finances: 0, bien_etre: 0, deplacements: 0 });
  assert.ok(!r.reasons.includes("crisis_damage"));
  // Les autres conséquences (pollution, trafic) peuvent jouer, pas la crise.
  assert.ok(s.indicators.bien_etre >= before.bien_etre - 1);
});

test("hors vacances : une crise fait des dégâts chaque jour", () => {
  const s = city({ done_days: [D], crises: [{ key: "epidemie_1", id: "epidemie", day: D - 1, slot: null }] });
  const r = dailyTick(s, D + 1);
  assert.equal(r.crisis_damage.bien_etre, content.CRISES.find((c) => c.id === "epidemie").dailyEffects.bien_etre);
  assert.ok(r.reasons.includes("crisis_damage"));
});

test("une crise ne frappe qu'à partir du lendemain", () => {
  const s = city();
  const r = dailyTick(s, D + 1); // crise créée pour le jour D
  assert.deepEqual(r.crisis_damage, { finances: 0, bien_etre: 0, deplacements: 0 });
});

test("quota de vacances épuisé : fin automatique et jour compté comme raté", () => {
  const year = String(new Date(D * 86400000).getUTCFullYear());
  const s = city({ vacation: { start_day: D, end_day: null },
    vacation_used: { [year]: R.VACATION_MAX_DAYS_PER_YEAR - 1 } });
  const r = dailyTick(s, D + 2);
  assert.equal(r.day_statuses[0].status, "vacation");
  assert.notEqual(r.day_statuses[1].status, "vacation");
  assert.equal(s.vacation, null);
  assert.ok(r.reasons.includes("vacation_over"));
  assert.equal(s.crises.length, 1);
});

test("date de retour passée : vacances terminées", () => {
  const s = city({ vacation: { start_day: D, end_day: D } });
  const r = dailyTick(s, D + 2);
  assert.equal(r.day_statuses[0].status, "vacation");
  assert.equal(r.day_statuses[1].status, "missed");
  assert.equal(s.vacation, null);
});

test("bâtiment touché : hors service dans les statistiques", () => {
  const s = city();
  const before = computeStats(s);
  s.crises = [{ key: "incendie_1", id: "incendie", day: D, slot: 0 }]; // l'immeuble
  const after = computeStats(s);
  assert.ok(after.logements < before.logements);
});

test("le bilan stocké ne contient pas les statuts (seulement le retour)", () => {
  const s = city();
  const r = dailyTick(s, D + 1);
  assert.ok(Array.isArray(r.day_statuses));
  assert.equal(s.last_report.day_statuses, undefined);
});

test("chaque crise du contenu est complète", () => {
  for (const c of content.CRISES) {
    assert.ok(c.id && c.emoji && c.title && c.situation && c.fixText, c.id);
    assert.ok(Number.isInteger(c.fixCost) && c.fixCost > 0, c.id);
    for (const t of c.fixBuildings) {
      assert.ok(content.BUILDINGS.some((b) => b.type === t), `${c.id}: ${t}`);
    }
    for (const t of c.targets || []) {
      assert.ok(content.BUILDINGS.some((b) => b.type === t), `${c.id}: ${t}`);
    }
  }
});
