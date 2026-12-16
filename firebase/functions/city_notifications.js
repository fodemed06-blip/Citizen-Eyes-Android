// Notifications du jeu « Ma ville ».
//
// 1. Missions du jour (9 h)       : le défi du jour est prêt.
// 2. Rappel d'aménagement (18 h 30): missions restantes ou pièces à dépenser,
//                                    en citant le nom de la ville.
// 3-4. Chantiers (toutes les 15 min): changement d'étape / fin de chantier,
//                                    regroupés en une seule notification.
//
// Garde-fous : au plus une notification de chaque type par jour (1 et 2),
// rien entre 21 h et 8 h (heure de Paris), désactivable par l'utilisateur
// (users.city_notifications_enabled = false). L'envoi passe par
// ff_push_notifications, comme le reste de l'app.

const { helpers } = require("./city_game");
const { content } = helpers;

const QUIET_START = 21; // h, heure de Paris
const QUIET_END = 8;

function parisHour(now = new Date()) {
  return Number(new Intl.DateTimeFormat("en-GB", {
    timeZone: "Europe/Paris", hour: "2-digit", hour12: false,
  }).format(now)) % 24;
}

function isQuietHour(now) {
  const h = parisHour(now);
  return h >= QUIET_START || h < QUIET_END;
}

// ── Textes (5 langues) ────────────────────────────────────────────────────
const T = {
  fr: {
    eventOnlyTitle: (emoji, title, city) => `${emoji} ${title} à ${city} !`,
    eventOnlyBody: "Un choix t'attend dans ta ville.",
    eventTitle: (emoji, title, city) => `${emoji} ${title} à ${city} — et tes missions t'attendent !`,
    yourCity: "ta ville",
    morningTitle: "🎯 Tes missions du jour sont prêtes !",
    morningBody: (themes, coins) => `${themes} — jusqu'à ${coins} pièces à gagner.`,
    crisisTitle: (emoji, title, city) => `${emoji} ${title} à ${city} !`,
    crisisBody: "Tu as manqué ton défi du jour : ta ville a besoin de toi pour régler la crise.",
    eveningWarn: " Sinon, un imprévu risque de frapper ta ville !",
    eveningMissionsTitle: (city) => `🏙️ ${city} t'attend !`,
    eveningMissionsBody: (n) => `Il te reste ${n} mission${n > 1 ? "s" : ""} pour faire grandir ta ville.`,
    eveningBuildTitle: (city) => `🏗️ ${city} t'attend !`,
    eveningBuildBody: (coins) => `Tu as ${coins} pièces : construis quelque chose de nouveau.`,
    doneTitle: (names, n) => (n > 1 ? `🎉 Constructions terminées : ${names} !` : `🎉 Construction terminée : ${names} !`),
    doneBody: (city, hab) => `${capitalize(city)} compte maintenant ${hab} habitants.`,
    stageTitle: (city) => `🧱 Ça avance à ${city} !`,
    stageBody: (name, stage) => `Ton chantier « ${name} » passe à l'étape ${stage}.`,
    stagesBody: (n, names) => `${n} chantiers avancent : ${names}.`,
    and: "et",
    stages: ["Terrain", "Fondations", "Structure", "Terminé"],
  },
  en: {
    eventOnlyTitle: (emoji, title, city) => `${emoji} ${title} in ${city}!`,
    eventOnlyBody: "A decision is waiting in your city.",
    eventTitle: (emoji, title, city) => `${emoji} ${title} in ${city} — and your missions are waiting!`,
    yourCity: "your city",
    morningTitle: "🎯 Your daily missions are ready!",
    morningBody: (themes, coins) => `${themes} — up to ${coins} coins to earn.`,
    crisisTitle: (emoji, title, city) => `${emoji} ${title} in ${city}!`,
    crisisBody: "You missed your daily challenge: your city needs you to handle the crisis.",
    eveningWarn: " Otherwise, trouble may strike your city!",
    eveningMissionsTitle: (city) => `🏙️ ${city} is waiting for you!`,
    eveningMissionsBody: (n) => `${n} mission${n > 1 ? "s" : ""} left to grow your city.`,
    eveningBuildTitle: (city) => `🏗️ ${city} is waiting for you!`,
    eveningBuildBody: (coins) => `You have ${coins} coins: build something new.`,
    doneTitle: (names) => `🎉 Construction finished: ${names}!`,
    doneBody: (city, hab) => `${capitalize(city)} now has ${hab} residents.`,
    stageTitle: (city) => `🧱 Progress in ${city}!`,
    stageBody: (name, stage) => `Your "${name}" site reaches the ${stage} stage.`,
    stagesBody: (n, names) => `${n} sites are moving forward: ${names}.`,
    and: "and",
    stages: ["Plot", "Foundations", "Structure", "Finished"],
  },
  es: {
    eventOnlyTitle: (emoji, title, city) => `${emoji} ¡${title} en ${city}!`,
    eventOnlyBody: "Una decisión te espera en tu ciudad.",
    eventTitle: (emoji, title, city) => `${emoji} ${title} en ${city} — ¡y tus misiones te esperan!`,
    yourCity: "tu ciudad",
    morningTitle: "🎯 ¡Tus misiones del día están listas!",
    morningBody: (themes, coins) => `${themes} — hasta ${coins} monedas.`,
    crisisTitle: (emoji, title, city) => `${emoji} ¡${title} en ${city}!`,
    crisisBody: "Te saltaste el reto del día: tu ciudad te necesita para resolver la crisis.",
    eveningWarn: " ¡Si no, un imprevisto podría golpear tu ciudad!",
    eveningMissionsTitle: (city) => `🏙️ ¡${city} te espera!`,
    eveningMissionsBody: (n) => `Te quedan ${n} misión${n > 1 ? "es" : ""} para hacer crecer tu ciudad.`,
    eveningBuildTitle: (city) => `🏗️ ¡${city} te espera!`,
    eveningBuildBody: (coins) => `Tienes ${coins} monedas: construye algo nuevo.`,
    doneTitle: (names) => `🎉 ¡Obra terminada: ${names}!`,
    doneBody: (city, hab) => `${capitalize(city)} tiene ahora ${hab} habitantes.`,
    stageTitle: (city) => `🧱 ¡${city} avanza!`,
    stageBody: (name, stage) => `Tu obra «${name}» pasa a la etapa ${stage}.`,
    stagesBody: (n, names) => `${n} obras avanzan: ${names}.`,
    and: "y",
    stages: ["Terreno", "Cimientos", "Estructura", "Terminado"],
  },
  pt: {
    eventOnlyTitle: (emoji, title, city) => `${emoji} ${title} em ${city}!`,
    eventOnlyBody: "Uma decisão espera-te na tua cidade.",
    eventTitle: (emoji, title, city) => `${emoji} ${title} em ${city} — e as tuas missões esperam-te!`,
    yourCity: "a tua cidade",
    morningTitle: "🎯 As tuas missões do dia estão prontas!",
    morningBody: (themes, coins) => `${themes} — até ${coins} moedas.`,
    crisisTitle: (emoji, title, city) => `${emoji} ${title} em ${city}!`,
    crisisBody: "Falhaste o desafio do dia: a tua cidade precisa de ti para resolver a crise.",
    eveningWarn: " Senão, um imprevisto pode atingir a tua cidade!",
    eveningMissionsTitle: (city) => `🏙️ ${city} está à tua espera!`,
    eveningMissionsBody: (n) => `Faltam ${n} missão${n > 1 ? "ões" : ""} para fazer crescer a tua cidade.`,
    eveningBuildTitle: (city) => `🏗️ ${city} está à tua espera!`,
    eveningBuildBody: (coins) => `Tens ${coins} moedas: constrói algo novo.`,
    doneTitle: (names) => `🎉 Obra concluída: ${names}!`,
    doneBody: (city, hab) => `${capitalize(city)} tem agora ${hab} habitantes.`,
    stageTitle: (city) => `🧱 ${city} avança!`,
    stageBody: (name, stage) => `A tua obra «${name}» passa à etapa ${stage}.`,
    stagesBody: (n, names) => `${n} obras avançam: ${names}.`,
    and: "e",
    stages: ["Terreno", "Fundações", "Estrutura", "Concluído"],
  },
  ar: {
    eventOnlyTitle: (emoji, title, city) => `${emoji} ${title} في ${city}!`,
    eventOnlyBody: "قرار بانتظارك في مدينتك.",
    eventTitle: (emoji, title, city) => `${emoji} ${title} في ${city} — ومهامك بانتظارك!`,
    yourCity: "مدينتك",
    morningTitle: "🎯 مهامك اليومية جاهزة!",
    morningBody: (themes, coins) => `${themes} — حتى ${coins} عملة.`,
    crisisTitle: (emoji, title, city) => `${emoji} ${title} في ${city}!`,
    crisisBody: "فاتك تحدي اليوم: مدينتك تحتاجك لحل الأزمة.",
    eveningWarn: " وإلا فقد تضرب أزمة مدينتك!",
    eveningMissionsTitle: (city) => `🏙️ ${city} بانتظارك!`,
    eveningMissionsBody: (n) => `بقي ${n} مهام لتنمية مدينتك.`,
    eveningBuildTitle: (city) => `🏗️ ${city} بانتظارك!`,
    eveningBuildBody: (coins) => `لديك ${coins} عملة: ابنِ شيئًا جديدًا.`,
    doneTitle: (names) => `🎉 اكتمل البناء: ${names}!`,
    doneBody: (city, hab) => `يسكن ${city} الآن ${hab} نسمة.`,
    stageTitle: (city) => `🧱 ${city} تتقدم!`,
    stageBody: (name, stage) => `مشروع «${name}» ينتقل إلى مرحلة ${stage}.`,
    stagesBody: (n, names) => `${n} مشاريع تتقدم: ${names}.`,
    and: "و",
    stages: ["أرض", "الأساسات", "الهيكل", "مكتمل"],
  },
};

function capitalize(s) {
  return s ? s.charAt(0).toUpperCase() + s.slice(1) : s;
}

function joinNames(list, and) {
  if (list.length <= 1) return list.join("");
  return `${list.slice(0, -1).join(", ")} ${and} ${list[list.length - 1]}`;
}

function buildingName(type) {
  return (content.BUILDINGS.find((b) => b.type === type) || {}).name || type;
}

module.exports = (functions, admin, firestore, titleForPoints) => {
  // Profil du joueur : null si notifications désactivées.
  async function profileOf(stateDoc) {
    const userRef = stateDoc.ref.parent.parent;
    const userSnap = await userRef.get();
    if (!userSnap.exists) return null;
    const u = userSnap.data();
    if (u.city_notifications_enabled === false) return null;
    const t = T[u.locale] || T.fr;
    return {
      userRef,
      t,
      city: (u.game_city_name || "").trim() || t.yourCity,
      points: u.points || 0,
    };
  }

  async function send(userRef, title, text) {
    await firestore.collection("ff_push_notifications").add({
      notification_title: title,
      notification_text: text,
      initial_page_name: "CityPage",
      parameter_data: "{}",
      user_refs: userRef.path,
      status: "",
      created_at: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  function cityStates() {
    return firestore.collectionGroup("city").get()
      .then((snap) => snap.docs.filter((d) => d.id === "state"));
  }

  // ── 1. Missions du jour ────────────────────────────────────────────────
  async function runMorning() {
    const day = helpers.currentDay();
    const list = helpers.challengesForDay(day);
    let sent = 0;
    for (const doc of await cityStates()) {
      try {
        const p = await profileOf(doc);
        if (!p) continue;
        // Bilan du jour calculé dès le matin, pour connaître l'événement
        // et les crises des jours ratés (inscrits aussi dans l'historique).
        const { state, newCrises } = await firestore.runTransaction(async (tx) => {
          const st = (await tx.get(doc.ref)).data();
          const report = helpers.dailyTick(st, day);
          if (report) {
            tx.set(doc.ref, st);
            for (const e of helpers.historyEntries(report.day_statuses)) {
              tx.set(p.userRef.collection("city_history").doc(String(e.day)), e.data, { merge: true });
            }
          }
          return { state: st, newCrises: report ? report.new_crises : [] };
        });
        if (state.notif && state.notif.last_morning_day === day) continue;
        if (helpers.isVacationDay(state, day)) continue; // en vacances : on ne dérange pas
        const crisis = (state.crises || []).find((c) => newCrises.includes(c.key));
        const def = crisis && helpers.crisisDef(crisis.id);
        if (def) {
          await send(p.userRef, p.t.crisisTitle(def.emoji, def.title, capitalize(p.city)), p.t.crisisBody);
          await doc.ref.set({ notif: { ...(state.notif || {}), last_morning_day: day } }, { merge: true });
          sent++;
          continue;
        }
        const choices = helpers.todayChoices(state, day, list);
        const ev = helpers.publicEvent(state, day);
        if (choices.every((c) => c != null) && !ev) continue; // rien à faire
        const themes = [...new Set(list.map((c) => {
          const th = content.THEMES[c.theme || "mobilite"];
          return th ? `${th.emoji} ${th.name}` : "";
        }).filter(Boolean))].join(", ");
        const maxCoins = list.reduce((sum, c) => sum + Math.max(...c.choices.map((x) => x.coins)), 0);
        const missionsLeft = choices.some((c) => c == null);
        if (ev && !missionsLeft) {
          await send(p.userRef, p.t.eventOnlyTitle(ev.emoji, ev.title, capitalize(p.city)), p.t.eventOnlyBody);
        } else {
          const title = ev ? p.t.eventTitle(ev.emoji, ev.title, capitalize(p.city)) : p.t.morningTitle;
          await send(p.userRef, title, p.t.morningBody(themes, maxCoins));
        }
        await doc.ref.set({ notif: { ...(state.notif || {}), last_morning_day: day } }, { merge: true });
        sent++;
      } catch (e) {
        console.log(`cityMorningMissions error (${doc.ref.path}): ${e}`);
      }
    }
    return sent;
  }

  // ── 2. Rappel d'aménagement ────────────────────────────────────────────
  async function runEvening() {
    const day = helpers.currentDay();
    const list = helpers.challengesForDay(day);
    const cheapest = Math.min(...content.BUILDINGS.map((b) => b.cost));
    let sent = 0;
    for (const doc of await cityStates()) {
      try {
        const state = doc.data();
        if (state.notif && state.notif.last_evening_day === day) continue;
        if (helpers.isVacationDay(state, day)) continue; // en vacances : on ne dérange pas
        const p = await profileOf(doc);
        if (!p) continue;
        const remaining = helpers.todayChoices(state, day, list).filter((c) => c == null).length;
        const levelIndex = helpers.levelIndexForTitle(titleForPoints(p.points));
        const freeLots = helpers.slotsFor(state, levelIndex) - (state.buildings || []).length;
        const coins = state.coins || 0;
        let title, body;
        if (remaining > 0) {
          title = p.t.eveningMissionsTitle(capitalize(p.city));
          body = p.t.eveningMissionsBody(remaining) + p.t.eveningWarn;
        } else if (freeLots > 0 && coins >= cheapest) {
          title = p.t.eveningBuildTitle(capitalize(p.city));
          body = p.t.eveningBuildBody(coins);
        } else {
          continue; // tout est fait : on ne dérange pas
        }
        await send(p.userRef, title, body);
        await doc.ref.set({ notif: { ...(state.notif || {}), last_evening_day: day } }, { merge: true });
        sent++;
      } catch (e) {
        console.log(`cityEveningReminder error (${doc.ref.path}): ${e}`);
      }
    }
    return sent;
  }

  // ── 3-4. Chantiers ─────────────────────────────────────────────────────
  async function runConstruction(nowMs = Date.now()) {
    if (isQuietHour(new Date(nowMs))) return 0; // repris au réveil
    const due = await firestore.collectionGroup("city")
      .where("next_event_at", "<=", nowMs).get();
    let sent = 0;
    for (const doc of due.docs) {
      if (doc.id !== "state") continue;
      try {
        const p = await profileOf(doc);
        const result = await firestore.runTransaction(async (tx) => {
          const snap = await tx.get(doc.ref);
          const state = snap.data();
          helpers.refreshBuildings(state, nowMs);
          const done = [];
          const advanced = [];
          state.buildings = state.buildings.map((b) => {
            const seen = b.notified_stage ?? b.stage;
            if (b.stage > seen) {
              if (b.stage >= content.FINAL_STAGE) done.push(b.type);
              else advanced.push(b);
            }
            return { ...b, notified_stage: b.stage };
          });
          helpers.updateNextEvent(state, nowMs);
          tx.set(doc.ref, state);
          return { done, advanced, stats: helpers.computeStats(state) };
        });
        if (!p) continue; // notifications désactivées : état tenu à jour quand même
        const { t, city } = p;
        if (result.done.length) {
          const names = joinNames(result.done.map(buildingName), t.and);
          await send(p.userRef, t.doneTitle(names, result.done.length),
            t.doneBody(city, result.stats.habitants));
          sent++;
        } else if (result.advanced.length === 1) {
          const b = result.advanced[0];
          await send(p.userRef, t.stageTitle(city),
            t.stageBody(buildingName(b.type), t.stages[b.stage] || ""));
          sent++;
        } else if (result.advanced.length > 1) {
          const names = joinNames(result.advanced.map((b) => buildingName(b.type)), t.and);
          await send(p.userRef, t.stageTitle(city), t.stagesBody(result.advanced.length, names));
          sent++;
        }
      } catch (e) {
        console.log(`cityConstructionWatcher error (${doc.ref.path}): ${e}`);
      }
    }
    return sent;
  }

  // L'onglet du jeu a été retiré de l'appli (remplacé par « Mon espace »,
  // 2026-12-15) : plus aucune notification du jeu n'est envoyée.
  // Remettre à true pour les réactiver.
  const GAME_NOTIFICATIONS_ENABLED = false;
  const guard = (run) => () => (GAME_NOTIFICATIONS_ENABLED ? run() : null);

  return {
    cityMorningMissions: functions.pubsub.schedule("every day 09:00")
      .timeZone("Europe/Paris").onRun(guard(runMorning)),
    cityEveningReminder: functions.pubsub.schedule("every day 18:30")
      .timeZone("Europe/Paris").onRun(guard(runEvening)),
    cityConstructionWatcher: functions.pubsub.schedule("every 15 minutes")
      .timeZone("Europe/Paris").onRun(guard(runConstruction)),
    // Pour les tests.
    _run: { runMorning, runEvening, runConstruction },
  };
};
