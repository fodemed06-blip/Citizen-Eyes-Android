const test = require("node:test");
const assert = require("node:assert");
const { _internal: f } = require("../city_feeds.js");

// Extrait réel du flux agenda de maurepas.fr (décembre 2026).
const XML = `<?xml version="1.0" encoding="UTF-8"?><rss version="2.0"><channel>
<item>
  <title><![CDATA[Programme Semaine Handicap 2026]]></title>
  <link>https://www.maurepas.fr/index.php/Agenda?idpage=15008&amp;idmetacontenu=19087&amp;iddossiercontenu=465</link>
  <description><![CDATA[ <p><strong>
     Du Lundi 30 Novembre 2026 au Jeudi 10 Décembre 2026
  </strong></p> ]]></description>
  <pubDate>Fri, 16 Oct 2026 00:00:00 +0200</pubDate>
  <ev:startdate>2026-11-30T00:00:00+01:00</ev:startdate>
  <ev:enddate>2026-11-30T00:00:00+01:00</ev:enddate>
  <enclosure url="https://www.maurepas.fr/image/ACTU/2026/SemaineHandicap2026.png" length="1" type="image/jpeg" />
</item>
<item>
  <title><![CDATA[HOMMAGE A CHARLES AZNAVOUR]]></title>
  <link>https://www.maurepas.fr/index.php/Agenda?idpage=15008&amp;idmetacontenu=18996&amp;iddossiercontenu=465</link>
  <description><![CDATA[<p><strong>Du Vendredi 18 Décembre 2026 au Samedi 05 Décembre 2026</strong></p>
  <div class="resume"><p>La boh&egrave;me, J&rsquo;me voyais d&eacute;j&agrave;<!-- notionvc: x --></p></div>]]></description>
  <ev:startdate>2026-12-18T00:00:00+01:00</ev:startdate>
  <ev:enddate>2026-12-18T00:00:00+01:00</ev:enddate>
  <enclosure url="https://www.maurepas.fr/image/AGENDA/2026/TAC/12._Aznavour.jpg" type="image/jpeg" />
</item>
</channel></rss>`;

const feed = f.FEEDS[0];

test("parse les items, l'id et l'image", () => {
  const items = f.parseFeed(XML);
  assert.strictEqual(items.length, 2);
  assert.strictEqual(items[0].id, "19087");
  assert.strictEqual(items[0].link.includes("&amp;"), false);
  assert.strictEqual(items[1].imageUrl,
    "https://www.maurepas.fr/image/AGENDA/2026/TAC/12._Aznavour.jpg");
});

test("retire la ligne de date et décode les accents", () => {
  const [, az] = f.parseFeed(XML);
  assert.strictEqual(az.body, "La bohème, J’me voyais déjà");
  assert.strictEqual(f.parseFeed(XML)[0].body, "");
});

test("fin d'événement : plage de la description si cohérente, sinon rien", () => {
  const [handicap, az] = f.parseFeed(XML).map((i) => f.eventDoc(i, feed));
  // 10 décembre minuit (Paris) = 9 décembre 23h UTC.
  assert.strictEqual(handicap.end_at.toISOString(), "2026-12-09T23:00:00.000Z");
  assert.strictEqual(az.end_at, null); // « au 05 Décembre » < début → ignoré
  assert.strictEqual(az.city_key, "maurepas");
});

test("cityKey normalise la ville du profil", () => {
  assert.strictEqual(f.cityKey("Maurepas"), "maurepas");
  assert.strictEqual(f.cityKey(" Maurepas, France"), "maurepas");
  assert.strictEqual(f.cityKey("Élancourt"), "elancourt");
});

// ── Pages détail (extraits réels de maurepas.fr, décembre 2026) ──────────
const page = (inner) =>
  `<html><h2 class="titre">X</h2>${inner}</div> <!-- Fin de <div class="agenda"> --></html>`;

const CARMEN = page(`
<span class="crit1 etiquettecritere label label-primary" >Spectacle </span>
<span class="crit1 etiquettecritere label label-primary" >Tout Public </span>
<span class="crit1 etiquettecritere label label-primary" >Théâtre Albert Camus </span>
<span class="crit1 etiquettecritere label label-primary" >Musique classique </span>
<div class="date_manif date_start"><div class="wrapp_date-start">
<span class="date-start_jour_nbre">17</span><span class="date-start_mois_nbre hidden">01</span>
<span class="date-start_annee">2027</span></div></div>
<span class="heuremanif"><i class="ti-time mr-5"></i>A 16h</span>
<div class="resume"><p><strong>Un op&eacute;ra incandescent</strong></p></div>
<div class="detail"><style>.x{}</style><div class="event-content"><p>Avec <em>Carmen</em>, Bizet a cr&eacute;&eacute; un op&eacute;ra.</p>
<div class="videodetector"><iframe src="https://www.youtube.com/embed/vnQOg87igCE?autohide=1"></iframe></div>
<div class="info-box"><h3>Informations pratiques</h3><p><strong>Tarif :</strong> de 10 &euro; &agrave; 19 &euro;</p>
<p><strong>Vente de billet : <a href="https://indiv.themisweb.fr/0441/fChoixSeance.aspx?EventId=3989" target="_blank">KIOSQ</a></strong></p>
<p><strong>Renseignements :</strong></p><p>01 30 66 55 10</p><p><a href="mailto:resa.camus@maurepas.fr">resa.camus@maurepas.fr</a></p></div></div></div>`);

const BOEUF = page(`
<span class="crit1 etiquettecritere label label-primary" >Musique </span>
<span class="crit1 etiquettecritere label label-primary" >Cobalt </span>
<span class="date-start_jour_nbre">12</span><span class="date-start_mois_nbre hidden">12</span><span class="date-start_annee">2026</span>
<span class="heuremanif"><i class="ti-time mr-5"></i>20h30</span>
<div class="resume"></div>
<div class="detail"><div class="practical-info-block"><h3>Informations pratiques</h3>
<p><strong>Date :</strong> Samedi 12 d&eacute;cembre</p>
<p><strong>Lieu :</strong> Caf&eacute; de la Plage, plage Jean-Moulin, 78310 Maurepas</p>
<p><strong>Tarif :</strong> Entr&eacute;e libre et bar sur place</p></div></div>`);

const HANDICAP = page(`
<span class="date-start_jour_nbre">30</span><span class="date-start_mois_nbre hidden">11</span><span class="date-start_annee">2026</span>
<span class="date-end_jour_nbre">10</span><span class="date-end_mois_nbre hidden">12</span><span class="date-end_annee">2026</span>
<span class="heuremanif"><i class="ti-time mr-5"></i>Différents horaires</span>
<div class="resume"></div><div class="detail"><p>La Semaine du Handicap.</p></div>`);

test("page Carmen : étiquettes, lieu, heure, infos pratiques, contacts", () => {
  const p = f.parseEventPage(CARMEN);
  assert.deepStrictEqual(p.tags, ["Spectacle", "Tout Public", "Musique classique"]);
  assert.strictEqual(p.location_name, "Théâtre Albert Camus");
  assert.strictEqual(p.time_label, "À 16h");
  assert.strictEqual(p.start_at.toISOString(), "2027-01-17T15:00:00.000Z"); // 16h Paris (hiver)
  assert.strictEqual(p.summary, "Un opéra incandescent");
  assert.strictEqual(p.description, "Avec Carmen, Bizet a créé un opéra.");
  assert.deepStrictEqual(p.practical_info[0], { label: "Tarif", value: "de 10 € à 19 €" });
  assert.deepStrictEqual(p.practical_info.at(-1),
    { label: "Renseignements", value: "01 30 66 55 10 · resa.camus@maurepas.fr" });
  assert.strictEqual(p.phone, "01 30 66 55 10");
  assert.strictEqual(p.email, "resa.camus@maurepas.fr");
  assert.match(p.ticket_url, /themisweb/);
  assert.strictEqual(p.video_url, "https://www.youtube.com/watch?v=vnQOg87igCE");
});

test("page Le Boeuf : le « Lieu » des infos pratiques prime sur l'étiquette", () => {
  const p = f.parseEventPage(BOEUF);
  assert.strictEqual(p.location_name, "Café de la Plage, plage Jean-Moulin, 78310 Maurepas");
  assert.strictEqual(p.start_at.toISOString(), "2026-12-12T19:30:00.000Z");
  assert.ok(!p.practical_info.some((x) => x.label === "Date"));
  assert.strictEqual(p.description, "");
});

test("page Semaine Handicap : plage de dates, pas d'heure", () => {
  const p = f.parseEventPage(HANDICAP);
  assert.strictEqual(p.time_label, "Différents horaires");
  assert.strictEqual(p.start_at.toISOString(), "2026-11-29T23:00:00.000Z");
  const doc = f.mergeEventPage({ start_at: null, description: "rss" }, p, "https://x/");
  assert.strictEqual(doc.end_at.toISOString(), "2026-12-09T23:00:00.000Z");
  assert.strictEqual(doc.description, "La Semaine du Handicap.");
  assert.strictEqual(doc.page_url, "https://x/");
});
