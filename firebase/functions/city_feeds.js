// Synchronisation du contenu municipal (accueil façon Neocity View).
//
// Lit les flux RSS officiels des villes et alimente les collections
// `city_news` et `city_events` (+ des fiches thématiques par défaut dans
// `city_pages`). Les documents ont un id stable (`<ville>_<idmetacontenu>`)
// et sont écrits en merge : relancer la synchro ne crée jamais de doublon.

const axios = require("axios");

const ADMIN_EMAIL = "contact.citizeneyes@gmail.com";

const FEEDS = [
  {
    city: "Maurepas",
    insee: "78383",
    newsUrl: "https://www.maurepas.fr/index.php/outils/rss?idpage=15021&idmetacontenu=",
    eventsUrl: "https://www.maurepas.fr/index.php/outils/rss?idpage=15008&idmetacontenu=",
    source: "maurepas.fr",
    pages: [
      { id: "demarches", theme: "demarches", order: 1, title: "Mes démarches en ligne",
        summary: "État civil, inscriptions aux activités enfance, paiement en ligne, documents administratifs : tout passe par l'Espace Citoyens.",
        link: "https://www.maurepas.fr/index.php/Mes-d%C3%A9marches?idpage=15358" },
      { id: "decouvrir", theme: "decouvrir", order: 1, title: "Visiter Maurepas",
        summary: "Nouvel habitant ? La Ville propose une matinée d'accueil : départ de l'hôtel de ville, visite en bus et verre de l'amitié.",
        link: "https://www.maurepas.fr/index.php/Visiter-Maurepas?idpage=15190" },
      { id: "culture", theme: "culture", order: 1, title: "Offre culturelle",
        summary: "Saison culturelle, conservatoire, Cobalt, médiathèque Le Phare et billetterie.",
        link: "https://www.maurepas.fr/index.php/Offre-culturelle?idpage=15693" },
      { id: "deplacer", theme: "deplacer", order: 1, title: "Transports et mobilité",
        summary: "Transports en commun, transports scolaires, stationnement et mobilité verte.",
        link: "https://www.maurepas.fr/index.php/Transports-et-mobilit%C3%A9?idpage=15650" },
      { id: "jeunesse", theme: "jeunesse", order: 1, title: "Jeunesse",
        summary: "BIJ et Le Tridim, le Mille Club et le Conseil des Jeunes.",
        link: "https://www.maurepas.fr/index.php/Jeunesse?idpage=15647" },
      { id: "petite_enfance", theme: "jeunesse", order: 2, title: "Petite enfance",
        summary: "Crèches municipales, micro-crèches, L'Escale, LAEP et relais petite enfance.",
        link: "https://www.maurepas.fr/index.php/Petite-enfance?idpage=15646" },
      { id: "periscolaire", theme: "jeunesse", order: 3, title: "Périscolaire et extrascolaire",
        summary: "Restauration scolaire, centres de loisirs, étude surveillée et accueil pendant les vacances.",
        link: "https://www.maurepas.fr/index.php/P%C3%A9riscolaire-et-extrascolaire?idpage=15663" },
      { id: "sport", theme: "sport", order: 1, title: "Sport",
        summary: "Équipements sportifs de la ville et École des sports.",
        link: "https://www.maurepas.fr/index.php/Sport?idpage=15694" },
    ],
  },
];

/** Clé de ville normalisée : minuscules, sans accents, avant la 1re virgule. */
function cityKey(name) {
  return String(name || "")
    .split(",")[0]
    .normalize("NFD")
    .replace(/[̀-ͯ]/g, "")
    .toLowerCase()
    .trim();
}

const MONTHS = {
  janvier: 0, fevrier: 1, mars: 2, avril: 3, mai: 4, juin: 5, juillet: 6,
  aout: 7, septembre: 8, octobre: 9, novembre: 10, decembre: 11,
};

const ENTITIES = {
  amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'", nbsp: " ",
  oelig: "œ", OElig: "Œ", aelig: "æ", AElig: "Æ", szlig: "ß",
  rsquo: "’", lsquo: "‘", ldquo: "“", rdquo: "”", laquo: "«", raquo: "»",
  hellip: "…", ndash: "–", mdash: "—", euro: "€", deg: "°", bull: "•",
  middot: "·", times: "×", copy: "©", reg: "®", trade: "™",
};
// Lettres accentuées (&eacute;, &Agrave;, &ccedil;…) : lettre + diacritique.
const DIACRITICS = { acute: "́", grave: "̀", circ: "̂",
  uml: "̈", cedil: "̧", tilde: "̃", ring: "̊" };
function decodeEntities(s) {
  return s.replace(/&(#x?[0-9a-f]+|\w+);/gi, (m, e) => {
    if (e[0] === "#") {
      const code = e[1].toLowerCase() === "x" ? parseInt(e.slice(2), 16) : parseInt(e.slice(1), 10);
      return Number.isFinite(code) ? String.fromCodePoint(code) : m;
    }
    if (ENTITIES[e] !== undefined) return ENTITIES[e];
    const accent = e.match(/^([a-zA-Z])(acute|grave|circ|uml|cedil|tilde|ring)$/);
    if (accent) return (accent[1] + DIACRITICS[accent[2]]).normalize("NFC");
    return ENTITIES[e.toLowerCase()] ?? m;
  });
}

function tag(block, name) {
  const m = block.match(new RegExp(`<${name}(?:\\s[^>]*)?>([\\s\\S]*?)</${name}>`, "i"));
  if (!m) return "";
  return m[1].replace(/^\s*<!\[CDATA\[([\s\S]*?)\]\]>\s*$/, "$1").trim();
}

/** Ligne de date générique du site (« Le Samedi 05 Décembre 2026 », « Du … au … »). */
const DATE_LINE = /^(le|du)\s+\w+\s+\d{1,2}\s+\S+\s+\d{4}(\s+au\s+\w+\s+\d{1,2}\s+\S+\s+\d{4})?$/i;

/** HTML → texte brut (paragraphes conservés), sans la ligne de date. */
function htmlToText(html) {
  const text = decodeEntities(
    html
      .replace(/<!--[\s\S]*?-->/g, "")
      .replace(/<br\s*\/?>/gi, "\n")
      .replace(/<\/(p|div|h\d|li)>/gi, "\n")
      .replace(/<li[^>]*>/gi, "• ")
      .replace(/<[^>]+>/g, ""),
  );
  return text
    .split("\n")
    .map((l) => l.replace(/\s+/g, " ").trim())
    .filter((l) => l && !DATE_LINE.test(l))
    .join("\n\n");
}

/** « Jeudi 10 Décembre 2026 » → Date (minuit, heure de Paris ≈ UTC+1). */
function parseFrenchDate(s) {
  const m = s.match(/(\d{1,2})\s+([a-zéèêûô]+)\s+(\d{4})/i);
  if (!m) return null;
  const month = MONTHS[m[2].normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase()];
  if (month === undefined) return null;
  return new Date(Date.UTC(+m[3], month, +m[1]) - 3600 * 1000);
}

function summarize(text, max = 200) {
  const flat = text.replace(/\s+/g, " ").trim();
  if (flat.length <= max) return flat;
  return flat.slice(0, max).replace(/\s+\S*$/, "") + "…";
}

// ── Page détail d'un événement (maurepas.fr / Infolive3C) ─────────────────

/** Date à l'heure de Paris (gère heure d'été / d'hiver). */
function parisDate(y, m, d, h = 0, mi = 0) {
  const guess = new Date(Date.UTC(y, m, d, h, mi));
  const paris = new Date(guess.toLocaleString("en-US", { timeZone: "Europe/Paris" }));
  const utc = new Date(guess.toLocaleString("en-US", { timeZone: "UTC" }));
  return new Date(guess.getTime() - (paris - utc));
}

const PRACTICAL_LABELS = [
  "date", "dates", "horaire", "horaires", "public", "type", "lieu", "adresse",
  "tarif", "tarifs", "prix", "réservation", "reservation", "inscription",
  "inscriptions", "billetterie", "vente de billet", "vente de billets",
  "renseignements", "contact", "téléphone", "telephone", "durée", "duree",
  "âge", "age", "organisateur", "accès", "acces",
];
const LABEL_LINE = /^(?:•\s*)?([A-Za-zÀ-ÿ' ]{2,25}?)\s*:\s*(.*)$/;
const isLabel = (s) => PRACTICAL_LABELS.includes(s.toLowerCase().trim());

// Étiquettes du site : catégorie, public, lieu, genre (dans cet ordre en
// général). On reconnaît le public et le lieu, le reste devient des tags.
const AUDIENCE = /public|\bans\b|famille|senior|enfant|adulte|jeune/i;
const VENUE = /^(th[ée][âa]tre\s+\S|cin[ée]ma|conservatoire|cobalt|m[ée]diath[èe]que|salle|gymnase|h[ôo]tel de ville|[ée]glise|parc|espace|centre|complexe|stade|piscine|mille club|tridim|halle|caf[ée])/i;

/** Texte entre l'ouverture d'un bloc et le marqueur suivant. */
function between(html, start, end) {
  const i = html.indexOf(start);
  if (i < 0) return "";
  const j = html.indexOf(end, i + start.length);
  return html.slice(i + start.length, j < 0 ? undefined : j);
}

function cleanText(s) {
  return decodeEntities(s.replace(/<[^>]+>/g, " ")).replace(/\s+/g, " ").trim();
}

/** HTML de description → lignes de texte (sans styles, titres doublons…). */
function detailLines(html) {
  const text = decodeEntities(
    html
      .replace(/<(style|script)[\s\S]*?<\/\1>/gi, "")
      .replace(/<(meta|link)[^>]*>/gi, "")
      .replace(/<!--[\s\S]*?-->/g, "")
      .replace(/<h1[^>]*class="event-title"[\s\S]*?<\/h1>/gi, "")
      .replace(/<a[^>]*class="poster-button"[\s\S]*?<\/a>/gi, "")
      .replace(/<iframe[\s\S]*?<\/iframe>/gi, "")
      .replace(/<br\s*\/?>/gi, "\n")
      .replace(/<\/(p|div|h\d|li|ul)>/gi, "\n")
      .replace(/<li[^>]*>/gi, "\n• ")
      .replace(/<[^>]+>/g, ""),
  );
  return text
    .split("\n")
    .map((l) => l.replace(/\s+/g, " ").trim())
    .filter((l) => l && l !== "•" && !DATE_LINE.test(l));
}

/**
 * Extrait d'une page événement : étiquettes, lieu, horaire, dates, résumé,
 * description, infos pratiques, contacts, billetterie, vidéo.
 */
function parseEventPage(html) {
  // Le marqueur de fin est dans un commentaire HTML : on retire le « <!-- ».
  const main = between(html, 'class="titre"', 'Fin de <div class="agenda">')
    .replace(/<!--\s*$/, "");
  if (!main) return null;
  const out = { tags: [], practical_info: [] };

  // Étiquettes.
  const labels = [...main.matchAll(/etiquettecritere[^>]*>([^<]*)</g)]
    .map((m) => cleanText(m[1]))
    .filter(Boolean);
  for (const l of labels) {
    if (VENUE.test(l) && !out.location_name) out.location_name = l;
    else if (!out.tags.includes(l)) out.tags.push(l);
  }

  // Dates et horaire.
  const span = (cls) => cleanText((main.match(new RegExp(`class="${cls}[^"]*">([^<]*)<`)) || [])[1] || "");
  const date = (p) => {
    const d = +span(`date-${p}_jour_nbre`);
    const m = +span(`date-${p}_mois_nbre`);
    const y = +span(`date-${p}_annee`);
    return d && m && y ? { y, m: m - 1, d } : null;
  };
  const time = cleanText((main.match(/class="heuremanif"[^>]*>([\s\S]*?)<\/span>/) || [])[1] || "");
  if (time) out.time_label = time.replace(/^[aà]\s+/i, "À ");
  const hm = time.match(/(\d{1,2})\s*h\s*(\d{2})?/i);
  const start = date("start");
  if (start) {
    out.start_at = hm
      ? parisDate(start.y, start.m, start.d, +hm[1], +(hm[2] || 0))
      : parisDate(start.y, start.m, start.d);
  }
  const end = date("end");
  if (end) out.end_at = parisDate(end.y, end.m, end.d);

  // Résumé (premier bloc .resume non vide) et description.
  const resume = (main.match(/<div class="resume">([\s\S]*?)<\/div>/) || [])[1] || "";
  const summary = detailLines(resume).join("\n\n");
  const detailHtml = between(main, '<div class="detail">', "\u0000");
  const lines = detailLines(detailHtml);

  // Infos pratiques « Label : valeur » ; une valeur vide prend les lignes
  // suivantes (ex. « Renseignements : » puis téléphone et e-mail).
  const desc = [];
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (/^informations pratiques$/i.test(line)) continue;
    const m = line.match(LABEL_LINE);
    if (m && isLabel(m[1])) {
      let value = m[2].trim();
      if (!value) {
        const extra = [];
        while (i + 1 < lines.length && extra.length < 3) {
          const next = lines[i + 1];
          const nm = next.match(LABEL_LINE);
          if (nm && isLabel(nm[1])) break;
          if (/^informations pratiques$/i.test(next)) break;
          extra.push(next.replace(/^•\s*/, ""));
          i++;
        }
        value = extra.join(" · ");
      }
      const label = m[1].trim();
      const key = label.toLowerCase();
      if (value && !["date", "dates"].includes(key)) {
        out.practical_info.push({ label: label[0].toUpperCase() + label.slice(1), value });
      }
      if (key === "lieu" && value) out.location_name = value;
      continue;
    }
    desc.push(line);
  }
  out.summary = summary;
  out.description = desc.join("\n\n").replace(/\n\n• /g, "\n• ");

  // Contacts, billetterie, vidéo.
  const plain = cleanText(detailHtml);
  const phone = plain.match(/\b0\d(?:[ .]?\d{2}){4}\b/);
  if (phone) out.phone = phone[0].replace(/[ .]/g, "").replace(/(\d{2})(?=\d)/g, "$1 ").trim();
  const mail = detailHtml.match(/mailto:([^"'?]+)/i);
  if (mail) out.email = decodeEntities(mail[1]).trim();
  for (const a of detailHtml.matchAll(/<a[^>]*href="([^"]+)"[^>]*>([\s\S]*?)<\/a>/gi)) {
    const href = decodeEntities(a[1]);
    if (/kiosq|themisweb|billet|helloasso|weezevent|placeminute/i.test(href + " " + a[2])) {
      out.ticket_url = href;
      break;
    }
  }
  const yt = detailHtml.match(/youtube(?:-nocookie)?\.com\/embed\/([\w-]{6,})/i);
  if (yt) out.video_url = `https://www.youtube.com/watch?v=${yt[1]}`;
  return out;
}

/** Découpe un flux RSS en items normalisés. */
function parseFeed(xml) {
  const items = [];
  for (const m of xml.matchAll(/<item>([\s\S]*?)<\/item>/gi)) {
    const block = m[1];
    const title = decodeEntities(tag(block, "title")).replace(/\s+/g, " ").trim();
    const link = decodeEntities(tag(block, "link"));
    const id = (link.match(/idmetacontenu=(\d+)/) || [])[1];
    const rawDesc = tag(block, "description");
    const enclosure = (block.match(/<enclosure[^>]*url="([^"]+)"/i) || [])[1] || "";
    const pub = tag(block, "pubDate");
    const start = tag(block, "ev:startdate");
    const end = tag(block, "ev:enddate");

    // Plage de dates annoncée dans la description (plus fiable que ev:enddate).
    const plain = decodeEntities(rawDesc.replace(/<[^>]+>/g, " ")).replace(/\s+/g, " ");
    const range = plain.match(/du\s+\w+\s+(\d{1,2}\s+\S+\s+\d{4})\s+au\s+\w+\s+(\d{1,2}\s+\S+\s+\d{4})/i);

    items.push({
      id,
      title,
      link,
      body: htmlToText(rawDesc),
      imageUrl: enclosure ? encodeURI(decodeURI(decodeEntities(enclosure))) : "",
      publishedAt: pub ? new Date(pub) : null,
      startAt: start ? new Date(start) : null,
      endAt: end ? new Date(end) : null,
      rangeEnd: range ? parseFrenchDate(range[2]) : null,
    });
  }
  return items;
}

// ── Flux RSS / Atom génériques (toutes les autres communes) ───────────────

/** Identifiant stable d'un item : hash court de son guid ou de son lien. */
function genericId(s) {
  return require("crypto").createHash("sha1").update(String(s)).digest("hex").slice(0, 16);
}

/**
 * Flux quelconque → items normalisés. Gère RSS 2.0 (<item>) et Atom
 * (<entry>). Images : enclosure, media:content, media:thumbnail ou 1re <img>.
 * Dates d'événement : ev:startdate / ev:enddate, sinon « du … au … » dans
 * la description. Jamais la date de publication (ce ne serait pas la date
 * de l'événement).
 */
function parseGenericFeed(xml) {
  const items = [];
  const blocks = [...xml.matchAll(/<(item|entry)(?:\s[^>]*)?>([\s\S]*?)<\/\1>/gi)].map((m) => m[2]);
  for (const block of blocks) {
    const title = decodeEntities(tag(block, "title").replace(/<[^>]+>/g, "")).replace(/\s+/g, " ").trim();
    let link = decodeEntities(tag(block, "link"));
    if (!link) link = decodeEntities((block.match(/<link[^>]*href="([^"]+)"/i) || [])[1] || "");
    const guid = decodeEntities(tag(block, "guid") || tag(block, "id")) || link || title;
    const rawDesc = tag(block, "content:encoded") || tag(block, "description") ||
      tag(block, "content") || tag(block, "summary");
    const img =
      (block.match(/<enclosure[^>]*url="([^"]+)"[^>]*type="image/i) || [])[1] ||
      (block.match(/<enclosure[^>]*type="image[^"]*"[^>]*url="([^"]+)"/i) || [])[1] ||
      (block.match(/<media:content[^>]*url="([^"]+)"/i) || [])[1] ||
      (block.match(/<media:thumbnail[^>]*url="([^"]+)"/i) || [])[1] ||
      (decodeEntities(rawDesc).match(/<img[^>]*src="([^"]+)"/i) || [])[1] || "";
    const pub = tag(block, "pubDate") || tag(block, "published") || tag(block, "updated") || tag(block, "dc:date");
    const start = tag(block, "ev:startdate");
    const end = tag(block, "ev:enddate");
    const plain = decodeEntities(decodeEntities(rawDesc).replace(/<[^>]+>/g, " ")).replace(/\s+/g, " ");
    const range = plain.match(/du\s+(?:\w+\s+)?(\d{1,2}\s+\S+\s+\d{4})\s+au\s+(?:\w+\s+)?(\d{1,2}\s+\S+\s+\d{4})/i);
    const single = plain.match(/\b(?:le\s+)?(?:lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche)\s+(\d{1,2}\s+\S+\s+\d{4})/i);
    items.push({
      id: genericId(guid),
      title,
      link,
      body: htmlToText(decodeEntities(rawDesc).includes("<") ? decodeEntities(rawDesc) : rawDesc),
      imageUrl: img ? decodeEntities(img) : "",
      publishedAt: pub ? new Date(pub) : null,
      startAt: start ? new Date(start) : (range ? parseFrenchDate(range[1]) : (single ? parseFrenchDate(single[1]) : null)),
      endAt: end ? new Date(end) : null,
      rangeEnd: range ? parseFrenchDate(range[2]) : null,
    });
  }
  return items;
}

const valid = (d) => d instanceof Date && !isNaN(d.getTime());

function newsDoc(item, feed) {
  return {
    title: item.title,
    summary: summarize(item.body),
    body: item.body,
    image_url: item.imageUrl,
    link_url: item.link,
    published_at: valid(item.publishedAt) ? item.publishedAt : null,
    city: feed.city,
    city_key: cityKey(feed.city),
    city_insee: feed.insee || "",
    source: feed.source,
  };
}

function eventDoc(item, feed) {
  const start = valid(item.startAt) ? item.startAt : null;
  // Le flux contient des fins incohérentes : on ne garde une fin que si
  // elle est après le début (description en priorité, sinon ev:enddate).
  let end = null;
  for (const c of [item.rangeEnd, item.endAt]) {
    if (start && valid(c) && c > start) { end = c; break; }
  }
  return {
    title: item.title,
    description: item.body,
    image_url: item.imageUrl,
    link_url: item.link,
    start_at: start,
    end_at: end,
    location_name: "",
    city: feed.city,
    city_key: cityKey(feed.city),
    city_insee: feed.insee || "",
    source: feed.source,
  };
}

/** Complète le document issu du flux RSS avec les infos de la page détail. */
function mergeEventPage(doc, page, pageUrl) {
  if (!page) return doc;
  const out = { ...doc };
  if (valid(page.start_at)) out.start_at = page.start_at;
  if (valid(page.end_at) && out.start_at && page.end_at > out.start_at) {
    out.end_at = page.end_at;
  }
  if (page.location_name) out.location_name = page.location_name;
  if (page.description) out.description = page.description;
  out.summary = page.summary || "";
  out.time_label = page.time_label || "";
  out.tags = page.tags || [];
  out.practical_info = page.practical_info || [];
  out.phone = page.phone || "";
  out.email = page.email || "";
  out.ticket_url = page.ticket_url || "";
  out.video_url = page.video_url || "";
  if (pageUrl) out.page_url = pageUrl;
  return out;
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

module.exports = (functions, admin, firestore) => {
  async function fetchFeed(url) {
    const res = await axios.get(url, { responseType: "text", timeout: 20000 });
    return parseFeed(String(res.data));
  }

  /** Page détail d'un événement ; null si inaccessible (on garde le RSS). */
  async function fetchEventPage(url) {
    try {
      const res = await axios.get(url, { responseType: "text", timeout: 20000 });
      const finalUrl = res.request?.res?.responseUrl || url;
      return { page: parseEventPage(String(res.data)), url: finalUrl };
    } catch (e) {
      console.log(`city_feeds: page ${url} error: ${e}`);
      return { page: null, url };
    }
  }

  async function syncFeed(feed) {
    const key = cityKey(feed.city);
    const batch = firestore.batch();
    let news = 0;
    let events = 0;

    try {
      for (const item of await fetchFeed(feed.newsUrl)) {
        if (!item.id || !item.title) continue;
        batch.set(firestore.collection("city_news").doc(`${key}_${item.id}`),
          newsDoc(item, feed), { merge: true });
        news++;
      }
    } catch (e) {
      console.log(`city_feeds: news ${feed.city} error: ${e}`);
    }

    try {
      for (const item of await fetchFeed(feed.eventsUrl)) {
        if (!item.id || !item.title || !valid(item.startAt)) continue;
        // Une page à la fois, avec une petite pause, pour ménager le site.
        const { page, url } = await fetchEventPage(item.link);
        await sleep(300);
        batch.set(firestore.collection("city_events").doc(`${key}_${item.id}`),
          mergeEventPage(eventDoc(item, feed), page, url), { merge: true });
        events++;
      }
    } catch (e) {
      console.log(`city_feeds: events ${feed.city} error: ${e}`);
    }

    for (const p of feed.pages || []) {
      batch.set(firestore.collection("city_pages").doc(`${key}_${p.id}`), {
        theme: p.theme,
        order: p.order,
        title: p.title,
        summary: p.summary,
        body: p.summary,
        image_url: "",
        link_url: p.link,
        city: feed.city,
        city_key: key,
        source: feed.source,
      }, { merge: true });
    }

    await batch.commit();
    console.log(`city_feeds: ${feed.city} → ${news} actus, ${events} événements`);
    return { news, events };
  }

  /**
   * Commune ajoutée par l'admin (`city_sources/{insee}`) : flux génériques,
   * sans enrichissement par page détail.
   */
  async function syncSource(insee, src) {
    let name = String(src.name || "").trim();
    if (!name) {
      const city = await firestore.collection("cities").doc(insee).get();
      name = (city.exists && city.data().commune && city.data().commune.name) || "";
    }
    if (!name) throw new Error(`commune ${insee} sans nom`);
    const feed = { city: name, insee, source: String(src.source || "rss") };
    const key = cityKey(name);
    const batch = firestore.batch();
    const out = { news: 0, events: 0, errors: [] };

    const load = async (url) => {
      const res = await axios.get(url, {
        responseType: "text", timeout: 20000,
        headers: { "User-Agent": "CitizenEyes/1.0 (+flux RSS municipal)" },
      });
      return parseGenericFeed(String(res.data));
    };

    if (src.news_rss) {
      try {
        for (const item of (await load(src.news_rss)).slice(0, 40)) {
          if (!item.title) continue;
          batch.set(firestore.collection("city_news").doc(`${key}_${item.id}`),
            newsDoc(item, feed), { merge: true });
          out.news++;
        }
      } catch (e) {
        out.errors.push(`actus : ${e.message}`);
      }
    }
    if (src.events_rss) {
      try {
        for (const item of (await load(src.events_rss)).slice(0, 60)) {
          // Sans date d'événement fiable, on n'invente rien : l'item est ignoré.
          if (!item.title || !valid(item.startAt)) continue;
          batch.set(firestore.collection("city_events").doc(`${key}_${item.id}`),
            eventDoc(item, feed), { merge: true });
          out.events++;
        }
      } catch (e) {
        out.errors.push(`agenda : ${e.message}`);
      }
    }
    await batch.commit();
    await firestore.collection("city_sources").doc(insee).set({
      last_sync_at: admin.firestore.FieldValue.serverTimestamp(),
      last_result: { news: out.news, events: out.events, errors: out.errors },
    }, { merge: true });
    console.log(`city_feeds: ${name} (${insee}) → ${out.news} actus, ${out.events} événements`);
    return out;
  }

  async function runSync() {
    const out = {};
    for (const feed of FEEDS) out[feed.city] = await syncFeed(feed);
    const sources = await firestore.collection("city_sources").where("enabled", "==", true).get();
    for (const doc of sources.docs) {
      if (FEEDS.some((f) => f.insee === doc.id)) continue;
      try {
        out[doc.id] = await syncSource(doc.id, doc.data());
      } catch (e) {
        console.log(`city_feeds: source ${doc.id} error: ${e}`);
      }
    }
    return out;
  }

  /** Bouton « Synchroniser maintenant » de l'écran admin. */
  const syncCityNow = functions.runWith({ timeoutSeconds: 300 })
    .https.onCall(async (data, context) => {
      const email = context.auth && context.auth.token && context.auth.token.email;
      if (email !== ADMIN_EMAIL) {
        throw new functions.https.HttpsError("permission-denied", "Réservé à l'administrateur");
      }
      const insee = String((data && data.insee) || "").trim().toUpperCase();
      const feed = FEEDS.find((f) => f.insee === insee);
      if (feed) return await syncFeed(feed);
      const snap = await firestore.collection("city_sources").doc(insee).get();
      if (!snap.exists) {
        throw new functions.https.HttpsError("not-found", "Aucune source pour cette commune");
      }
      return await syncSource(insee, snap.data());
    });

  return {
    syncMaurepasContent: functions.runWith({ timeoutSeconds: 300 })
      .pubsub.schedule("every 6 hours")
      .timeZone("Europe/Paris").onRun(() => runSync()),
    syncCityNow,
    _run: { runSync, syncSource },
  };
};

// Pour les tests.
module.exports._internal = { parseFeed, parseGenericFeed, genericId, parseEventPage, mergeEventPage, newsDoc, eventDoc, cityKey, htmlToText, FEEDS };
