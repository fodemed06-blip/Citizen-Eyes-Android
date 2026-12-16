// Profil de commune pour toutes les villes de France.
//
// `getCityProfile({insee})` renvoie la fiche de la commune, construite à
// partir de sources publiques nationales et mise en cache dans
// `cities/{insee}` (reconstruite au-delà de 30 jours) :
//   - commune : geo.api.gouv.fr (nom, codes postaux, département, centre) ;
//   - mairie : annuaire de l'administration (service-public.fr) ;
//   - établissements scolaires : annuaire de l'éducation (data.education.gouv.fr).
// Si une source est en panne, sa partie reste vide et les autres sont gardées.

const axios = require("axios");

const MAX_AGE_MS = 30 * 24 * 3600 * 1000;
const INSEE_RE = /^(\d{5}|2[AB]\d{3})$/;
const UA = { "User-Agent": "CitizenEyes/1.0" };

// Communes à arrondissements : l'annuaire de l'éducation les indexe par
// arrondissement (751xx, 6938x, 132xx), pas par code de la commune.
const ARRONDISSEMENTS = {
  "75056": range(75101, 75120),
  "69123": range(69381, 69389),
  "13055": range(13201, 13216),
};

function range(a, b) {
  const out = [];
  for (let i = a; i <= b; i++) out.push(String(i));
  return out;
}

const DAYS = ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"];

const parseJson = (s, fallback) => {
  if (s == null || s === "") return fallback;
  if (typeof s !== "string") return s;
  try { return JSON.parse(s); } catch (_) { return fallback; }
};
const str = (v) => (v == null ? "" : String(v).trim());
const hhmm = (v) => str(v).slice(0, 5);
const num = (v) => {
  const n = parseFloat(v);
  return isFinite(n) ? n : null;
};
const firstValue = (list) => str((parseJson(list, [])[0] || {}).valeur);

/** `plage_ouverture` → 7 jours (lundi = 0) avec leurs créneaux [début, fin]. */
function parseHours(raw) {
  const days = DAYS.map(() => ({ slots: [], comment: "" }));
  for (const p of parseJson(raw, [])) {
    const a = DAYS.indexOf(str(p.nom_jour_debut).toLowerCase());
    let b = DAYS.indexOf(str(p.nom_jour_fin).toLowerCase());
    if (a < 0) continue;
    if (b < a) b = a;
    for (let d = a; d <= b; d++) {
      for (const k of ["1", "2"]) {
        const s = hhmm(p[`valeur_heure_debut_${k}`]);
        const e = hhmm(p[`valeur_heure_fin_${k}`]);
        if (s && e) days[d].slots.push([s, e]);
      }
      const c = str(p.commentaire);
      if (c) days[d].comment = c;
    }
  }
  return days.map((d) => ({ slots: d.slots.map(([s, e]) => `${s}-${e}`), comment: d.comment }));
}

async function fetchCommune(insee) {
  const res = await axios.get(`https://geo.api.gouv.fr/communes/${insee}`, {
    params: { fields: "nom,code,codesPostaux,centre,departement,population" },
    headers: UA, timeout: 15000,
  });
  const c = res.data || {};
  const coords = (c.centre && c.centre.coordinates) || [];
  return {
    insee: str(c.code) || insee,
    name: str(c.nom),
    postcodes: c.codesPostaux || [],
    department: str(c.departement && c.departement.nom),
    department_code: str(c.departement && c.departement.code),
    population: c.population || null,
    lat: num(coords[1]),
    lng: num(coords[0]),
  };
}

async function fetchMairie(insee, communeName) {
  const res = await axios.get(
    "https://api-lannuaire.service-public.fr/api/explore/v2.1/catalog/datasets/api-lannuaire-administration/records",
    {
      params: { where: `code_insee_commune="${insee}" and pivot like "mairie"`, limit: 20 },
      headers: UA, timeout: 20000,
    });
  const rows = (res.data && res.data.results) || [];
  const isMairie = (r) => parseJson(r.pivot, []).some((p) => p.type_service_local === "mairie");
  const candidates = rows.filter(isMairie);
  if (!candidates.length) return null;
  // La mairie principale s'appelle « Mairie - <commune> » ; sinon la première.
  const want = `mairie - ${communeName}`.toLowerCase();
  const r = candidates.find((x) => str(x.nom).toLowerCase() === want) ||
    candidates.find((x) => !/annexe|d[ée]l[ée]gu/i.test(str(x.nom))) || candidates[0];
  const addr = parseJson(r.adresse, []).find((a) => a.type_adresse === "Adresse") ||
    parseJson(r.adresse, [])[0] || {};
  return {
    name: str(r.nom),
    address: [str(addr.complement1), str(addr.numero_voie)].filter(Boolean).join(", "),
    postcode: str(addr.code_postal),
    city: str(addr.nom_commune),
    lat: num(addr.latitude),
    lng: num(addr.longitude),
    phone: firstValue(r.telephone),
    email: str(r.adresse_courriel),
    website: firstValue(r.site_internet),
    hours: parseHours(r.plage_ouverture),
  };
}

const SCHOOL_FIELDS = [
  "identifiant_de_l_etablissement", "nom_etablissement", "type_etablissement",
  "statut_public_prive", "adresse_1", "code_postal", "nom_commune", "ecole_maternelle",
  "ecole_elementaire", "telephone", "mail", "web", "latitude", "longitude",
  "libelle_nature", "restauration",
].join(",");

async function fetchSchools(insee) {
  const codes = ARRONDISSEMENTS[insee] || [insee];
  const where = `code_commune in (${codes.map((c) => `"${c}"`).join(",")}) and etat="OUVERT"`;
  const out = [];
  for (let offset = 0; offset < 3000; offset += 100) {
    const res = await axios.get(
      "https://data.education.gouv.fr/api/explore/v2.1/catalog/datasets/fr-en-annuaire-education/records",
      {
        params: { where, select: SCHOOL_FIELDS, limit: 100, offset, order_by: "nom_etablissement" },
        headers: UA, timeout: 20000,
      });
    const rows = (res.data && res.data.results) || [];
    for (const r of rows) {
      out.push({
        id: str(r.identifiant_de_l_etablissement),
        name: str(r.nom_etablissement),
        type: str(r.type_etablissement),
        nature: str(r.libelle_nature),
        public: !/priv/i.test(str(r.statut_public_prive)),
        maternelle: str(r.ecole_maternelle) === "1",
        elementaire: str(r.ecole_elementaire) === "1",
        address: str(r.adresse_1),
        postcode: str(r.code_postal),
        phone: str(r.telephone),
        email: str(r.mail),
        website: str(r.web),
        canteen: str(r.restauration) === "1",
        lat: num(r.latitude),
        lng: num(r.longitude),
      });
    }
    if (rows.length < 100) break;
  }
  return out;
}

/** Construit la fiche ; chaque source en échec laisse sa partie vide. */
async function buildProfile(insee) {
  const sources = {};
  let commune = null;
  try {
    commune = await fetchCommune(insee);
    sources.commune = "ok";
  } catch (e) {
    sources.commune = `error: ${e.message}`;
  }
  const [mairie, schools] = await Promise.all([
    fetchMairie(insee, commune ? commune.name : "").then(
      (v) => { sources.mairie = v ? "ok" : "none"; return v; },
      (e) => { sources.mairie = `error: ${e.message}`; return null; }),
    fetchSchools(insee).then(
      (v) => { sources.schools = "ok"; return v; },
      (e) => { sources.schools = `error: ${e.message}`; return null; }),
  ]);
  return { insee, commune, mairie, schools, sources };
}

module.exports = (functions, admin, firestore) => {
  async function getProfile(insee, { force = false } = {}) {
    const ref = firestore.collection("cities").doc(insee);
    const snap = await ref.get();
    const cached = snap.exists ? snap.data() : null;
    const age = cached && cached.updated_at ? Date.now() - cached.updated_at.toMillis() : Infinity;
    if (cached && !force && age < MAX_AGE_MS) return cached;

    const fresh = await buildProfile(insee);
    if (!fresh.commune && !fresh.mairie && !fresh.schools) {
      // Tout est en panne : on garde l'ancienne fiche si elle existe.
      if (cached) return cached;
      throw new functions.https.HttpsError("unavailable", "Sources indisponibles");
    }
    // Une source en échec ne doit pas effacer des données encore valables.
    if (cached) {
      if (!fresh.commune) fresh.commune = cached.commune || null;
      if (!fresh.mairie && String(fresh.sources.mairie).startsWith("error")) fresh.mairie = cached.mairie || null;
      if (!fresh.schools) fresh.schools = cached.schools || null;
    }
    const doc = { ...fresh, schools: fresh.schools || [], updated_at: admin.firestore.Timestamp.now() };
    await ref.set(doc);
    return doc;
  }

  const getCityProfile = functions.runWith({ timeoutSeconds: 120, memory: "512MB" })
    .https.onCall(async (data, context) => {
      if (!context.auth) {
        throw new functions.https.HttpsError("unauthenticated", "Connexion requise");
      }
      const insee = str(data && data.insee).toUpperCase();
      if (!INSEE_RE.test(insee)) {
        throw new functions.https.HttpsError("invalid-argument", "Code INSEE invalide");
      }
      const p = await getProfile(insee);
      return {
        insee: p.insee,
        commune: p.commune || null,
        mairie: p.mairie || null,
        schools: p.schools || [],
        updated_at: p.updated_at ? p.updated_at.toMillis() : null,
      };
    });

  return { getCityProfile, _run: { getProfile } };
};

// Pour les tests.
module.exports._internal = { buildProfile, parseHours, fetchCommune, fetchMairie, fetchSchools, ARRONDISSEMENTS };
