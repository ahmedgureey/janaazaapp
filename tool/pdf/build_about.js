// Builds "Ku saabsan app-ka" — a written A4 overview (Somali) explaining what
// Hage Janaazo is, for whom, what it contains, how it works and where its
// content comes from. Facts are counted from the app's own data.
//
//   node tool/pdf/build_about.js
//   → dist/pdf/hage-janaazo-ku-saabsan.html (then printed to PDF with Edge)
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '../..');
const OUT_DIR = path.join(ROOT, 'dist/pdf');
const read = (p) => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));
const l = read('lib/l10n/app_so.arb');
const steps = read('assets/content/steps.json').steps;
const duas = read('assets/content/duas.json').duas;
const srcDoc = read('assets/content/sources.json');
const sources = srcDoc.sources || srcDoc;
const illDoc = read('assets/illustrations/illustrations.json');
const manifest = read('assets/content/manifest.json');
const pubspec = fs.readFileSync(path.join(ROOT, 'pubspec.yaml'), 'utf8');
const version = (pubspec.match(/^version:\s*([0-9.]+)/m) || [])[1] || '';
const constants = fs.readFileSync(path.join(ROOT, 'lib/core/constants.dart'), 'utf8');
const constant = (name) => (constants.match(new RegExp(`${name} = '([^']+)'`)) || [])[1] || '';
const esc = (s) => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const rel = (p) => path.relative(OUT_DIR, path.join(ROOT, p)).split(path.sep).join('/');
const shot = (n) => rel(`tool/screenshots/out/${n}.png`);

const refs = new Set();
const addRefs = (list) => (list || []).forEach((r) => refs.add(`${r.source_id} ${r.reference}`));
steps.forEach((s) => { addRefs(s.sources); });
duas.forEach((d) => addRefs(d.sources));
const illCount = (illDoc.illustrations || illDoc).length;
const countIn = (cat) => {
  const list = steps.filter((s) => s.category === cat);
  const m = list.filter((s) => s.gender !== 'female').length, f = list.filter((s) => s.gender !== 'male').length;
  return m === f ? `${m} tallaabo` : `${Math.min(m, f)}–${Math.max(m, f)} tallaabo`;
};
const STAGES = [
  ['preparation', l.categoryPreparationTitle, 'Talqiinka (xusuusinta shahaadada), indhaha oo la isku qabto, meydka oo la daboolo, istirjaaca, dedejinta janaasada iyo bixinta deymaha.'],
  ['ghusl', l.categoryGhuslTitle, 'Xukunka dhaqidda, cidda dhaqaysa ninka iyo haweeneyda, asturnaanta, ka bilaabidda dhinaca midig, tirada kisiga ah iyo xaaladaha gaarka ah.'],
  ['kafan', l.categoryKafanTitle, 'Kafanka ugu yar, maryaha cad, kafanka ninka (saddex maro) iyo kafanka haweeneyda (shan maro), iyo udgoonka.'],
  ['janazah', l.categoryJanazahTitle, 'Xukunka salaadda, meesha imaamku istaagayo, afarta takbiir iyo waxa ka dambeeya mid kasta, iyo salaadda ilmaha yar.'],
  ['burial', l.categoryBurialTitle, 'Raacidda janaasada, qodista qabriga iyo lalaxda, dejinta meydka, ciidda, qaabka qabriga, ducada aaska ka dib iyo cuntada qoyska.'],
];
const byType = (t) => sources.filter((s) => s.type === t).map((s) => s.title.so);

const html = `<!DOCTYPE html>
<html lang="so"><head><meta charset="utf-8">
<title>${esc(l.appName)} — Ku saabsan app-ka</title>
<style>
  @page { size: A4; margin: 16mm 16mm 18mm;
    @bottom-center { content: counter(page) " / " counter(pages); font: 8.5pt 'Segoe UI'; color: #8A938F; }
    @bottom-left { content: "${esc(l.appName)} · Ku saabsan app-ka"; font: 8.5pt 'Segoe UI'; color: #9AA39F; } }
  :root { --green: #1E5A4C; --green-d: #123B32; --tint: #E3EFEA; --tint2: #F1F7F4; --sand: #B08D57; --ink: #1C2321; --muted: #5E6A66; --line: #DDE5E1; }
  * { box-sizing: border-box; }
  html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  body { margin: 0; font-family: 'Segoe UI', Tahoma, sans-serif; color: var(--ink); font-size: 10.5pt; line-height: 1.55; }
  .ar { font-family: 'Traditional Arabic', 'Sakkal Majalla', serif; direction: rtl; }
  h2 { font-size: 15pt; color: var(--green-d); margin: 0 0 6px; display: flex; align-items: center; gap: 10px; }
  h2 .i { width: 26px; height: 26px; border-radius: 8px; background: var(--tint); color: var(--green); display: grid; place-items: center; font-size: 11pt; font-weight: 700; flex: none; }
  section { margin: 0 0 6mm; break-inside: avoid; }
  p { margin: 0 0 6px; }
  .muted { color: var(--muted); }

  .hero { display: grid; grid-template-columns: 1fr 46mm; gap: 9mm; align-items: center; background: linear-gradient(150deg, var(--green-d), var(--green) 70%); color: #fff; border-radius: 18px; padding: 8mm 10mm; margin-bottom: 6mm; }
  .hero .brand { display: flex; gap: 10px; align-items: center; font-size: 10pt; opacity: .9; }
  .hero .brand img { width: 34px; height: 34px; border-radius: 9px; }
  .hero h1 { margin: 5mm 0 2mm; font-size: 30pt; line-height: 1.1; }
  .hero .tag { font-size: 13pt; opacity: .92; }
  .hero .sum { font-size: 10pt; opacity: .9; margin-top: 4mm; line-height: 1.55; }
  .hero .phone { border: 4px solid #0d2b25; border-radius: 22px; overflow: hidden; box-shadow: 0 12px 28px rgba(0,0,0,.3); }
  .hero .phone img { display: block; width: 100%; }

  .facts { display: grid; grid-template-columns: repeat(6, 1fr); gap: 3mm; margin-bottom: 6mm; }
  .fact { border: 1px solid var(--line); border-radius: 12px; padding: 3.5mm 3mm; text-align: center; }
  .fact b { display: block; font-size: 17pt; color: var(--green); line-height: 1.1; }
  .fact span { font-size: 8.5pt; color: var(--muted); }

  .who { display: grid; grid-template-columns: repeat(4, 1fr); gap: 3mm; }
  .who div { background: var(--tint2); border-radius: 12px; padding: 4mm; }
  .who b { display: block; color: var(--green-d); font-size: 10.5pt; }
  .who span { font-size: 9pt; color: var(--muted); }

  .stages { border: 1px solid var(--line); border-radius: 14px; overflow: hidden; }
  .stage { display: grid; grid-template-columns: 30px 1fr auto; gap: 10px; padding: 4mm 5mm; border-top: 1px solid var(--line); align-items: start; }
  .stage:first-child { border-top: none; }
  .stage .n { width: 26px; height: 26px; border-radius: 50%; background: var(--green); color: #fff; display: grid; place-items: center; font-weight: 700; font-size: 10pt; }
  .stage b { color: var(--green-d); }
  .stage p { margin: 1px 0 0; font-size: 9.5pt; color: var(--muted); }
  .stage .c { font-size: 9pt; font-weight: 600; color: var(--green); white-space: nowrap; }

  .how { display: grid; grid-template-columns: repeat(3, 1fr); gap: 5mm; }
  .how figure { margin: 0; }
  .how .ph { border: 3px solid #1b2422; border-radius: 18px; overflow: hidden; }
  .how img { display: block; width: 100%; }
  .how figcaption { font-size: 9pt; margin-top: 6px; }
  .how figcaption b { color: var(--green-d); display: block; font-size: 10pt; }

  .feats { display: grid; grid-template-columns: 1fr 1fr; gap: 3mm 6mm; }
  .feat { display: flex; gap: 10px; }
  .feat .d { width: 8px; height: 8px; border-radius: 50%; background: var(--sand); margin-top: 7px; flex: none; }
  .feat b { color: var(--green-d); }

  .src { display: grid; grid-template-columns: repeat(2, 1fr); gap: 4mm; }
  .src div { border: 1px solid var(--line); border-radius: 12px; padding: 4mm; }
  .src h4 { margin: 0 0 4px; font-size: 10pt; color: var(--sand); text-transform: uppercase; letter-spacing: 1px; }
  .src ul { margin: 0; padding-left: 16px; font-size: 9.5pt; }
  .callout { border-left: 3px solid var(--sand); background: #FBF6EC; padding: 8px 12px; border-radius: 0 10px 10px 0; font-size: 9.5pt; margin-top: 4mm; }

  .two { display: grid; grid-template-columns: 1fr 1fr; gap: 6mm; }
  .box { border: 1px solid var(--line); border-radius: 14px; padding: 5mm; }
  .contact { display: flex; gap: 6mm; }
  .contact div { flex: 1; background: var(--tint2); border-radius: 12px; padding: 4mm 5mm; }
  .contact span { font-size: 9pt; color: var(--muted); display: block; }
  .contact b { font-size: 12.5pt; }
  .pb { break-before: page; }
</style></head>
<body>

<div class="hero">
  <div>
    <div class="brand"><img src="${rel('assets/branding/app_logo.png')}" alt="">Ku saabsan app-ka</div>
    <h1>${esc(l.appName)}</h1>
    <div class="tag">${esc(l.appTagline)}, tallaabo tallaabo</div>
    <div class="sum">${esc(l.aboutBody)} Wuxuu sharxayaa shanta marxaladood ee janaasada, laga bilaabo marka qofku dhinto ilaa aaska, iyo ducooyinka la xiriira. Tallaabo kasta waxay leedahay daliilkeeda iyo tixraaca laga helo.</div>
  </div>
  <div class="phone"><img src="${shot('01_home')}" alt=""></div>
</div>

<div class="facts">
  <div class="fact"><b>5</b><span>marxaladood</span></div>
  <div class="fact"><b>${steps.length}</b><span>tallaabo</span></div>
  <div class="fact"><b>${duas.length}</b><span>duco</span></div>
  <div class="fact"><b>${illCount}</b><span>sawir tilmaan</span></div>
  <div class="fact"><b>${refs.size}</b><span>tixraac</span></div>
  <div class="fact"><b>3</b><span>luqadood</span></div>
</div>

<section>
  <h2><span class="i">?</span>Waa maxay ${esc(l.appName)}?</h2>
  <p>${esc(l.appName)} waa app taleefan oo af-Soomaali ah oo qofka u sharxaya sida loo diyaariyo janaasada muslimka, si sunnada waafaqsan. Marka geeri dhacdo, qoyska iyo dadka gacan-qabanaya waxay u baahan yihiin tilmaamo degdeg ah, cad oo la isku halleyn karo. App-ku wuxuu isugu keenayaa hal meel waxa la sameeyo, sida loo sameeyo iyo daliilka ka dambeeya, isagoo isticmaalaya luqad fudud.</p>
  <p class="muted">Waa bilaash, kuma baahna koonto ama internet, waxaana loo dhisay Android, iOS iyo web. Nooca app-ka: ${esc(version)} · Nooca nuxurka: ${esc(manifest.content_version)}.</p>
</section>

<section>
  <h2><span class="i">◎</span>Cidda loogu talagalay</h2>
  <div class="who">
    <div><b>Qoysaska</b><span>Marka qof qoyska ka mid ah uu geeriyoodo.</span></div>
    <div><b>Mutadawiciinta</b><span>Dadka dhaqa, kafana ama aasa meydka.</span></div>
    <div><b>Imaamyada iyo masaajidda</b><span>Hage la wadaagi karo jamaacada.</span></div>
    <div><b>Ardayda iyo bulshada</b><span>Qof kasta oo doonaya inuu barto axkaamta janaasada.</span></div>
  </div>
</section>

<section>
  <h2><span class="i">≡</span>Waxa ku jira app-ka</h2>
  <div class="stages">
    ${STAGES.map(([id, t, d], i) => `<div class="stage"><span class="n">${i + 1}</span><div><b>${esc(t)}</b><p>${esc(d)}</p></div><span class="c">${countIn(id)}</span></div>`).join('')}
    <div class="stage"><span class="n">♥</span><div><b>${esc(l.duasTitle)}</b><p>${duas.length} duco oo loo qaybiyay xilliyada: marka qofku dhinto, salaadda janaasada, aaska, booqashada qabuuraha iyo tacsida. ${duas.filter((d) => d.arabic_text_female).length} ka mid ah waxay leeyihiin nooca haweeneyda.</p></div><span class="c">${duas.length} duco</span></div>
  </div>
</section>

<section class="pb">
  <h2><span class="i">▶</span>Sida uu u shaqeeyo</h2>
  <div class="how">
    <figure><div class="ph"><img src="${shot('02_stage')}" alt=""></div><figcaption><b>1. Dooro marxaladda iyo Rag/Dumar</b>Liiska tallaabooyinka ayaa soo baxa; farqiga ragga iyo dumarka hal meel ayuu ku muuqdaa.</figcaption></figure>
    <figure><div class="ph"><img src="${shot('03_step')}" alt=""></div><figcaption><b>2. Raac tallaabo tallaabo</b>Tallaabo kasta: sawir, sharaxaad kooban, daliilka (aayad ama xadiis) iyo tixraacyada.</figcaption></figure>
    <figure><div class="ph"><img src="${shot('04_duas')}" alt=""></div><figcaption><b>3. Ducooyinka</b>Carabi xarakaysan iyo macnaha af-Soomaaliga; erayadu waxay u beddelmaan nin ama haweeney.</figcaption></figure>
  </div>
</section>

<section>
  <h2><span class="i">★</span>Astaamaha muhiimka ah</h2>
  <div class="feats">
    <div class="feat"><span class="d"></span><div><b>Daliil iyo tixraac:</b> tallaabo kasta waxay sheegtaa aayadda ama xadiiska, kitaabka, qaybta iyo lambarka xadiiska.</div></div>
    <div class="feat"><span class="d"></span><div><b>Ragga iyo dumarka:</b> tallaabooyinka iyo ducooyinka kala duwan labada dhinac ayay muujiyaan.</div></div>
    <div class="feat"><span class="d"></span><div><b>Internet la'aan:</b> nuxurka oo dhan app-ka ayuu ku jiraa; meel kasta wuu shaqeeyaa.</div></div>
    <div class="feat"><span class="d"></span><div><b>Saddex luqadood:</b> af-Soomaali, Carabi (midig-ilaa-bidix) iyo Ingiriis.</div></div>
    <div class="feat"><span class="d"></span><div><b>Akhris fudud:</b> cabbirka qoraalka, Iftiin / Mugdi / Bunni, iyo taageerada akhriyaha shaashadda.</div></div>
    <div class="feat"><span class="d"></span><div><b>Sawirro tilmaan ah:</b> ${illCount} sawir oo fudud oo muujinaya tallaabooyinka muhiimka ah.</div></div>
    <div class="feat"><span class="d"></span><div><b>Hab fudud:</b> "Xiga" iyo "Kii hore"; tallaabada ugu dambeysa waxay ku geynaysaa marxaladda xigta.</div></div>
  </div>
</section>

<section>
  <h2><span class="i">✎</span>Ilaha nuxurka</h2>
  <p>Nuxurka waxaa laga soo xigtay Qur'aanka Kariimka iyo kutubta xadiiska ee la yaqaan. Tixraac kasta wuxuu sheegayaa kitaabka iyo lambarka, si qofku u hubin karo.</p>
  <div class="src">
    <div><h4>Qur'aan</h4><ul>${byType('quran').map((t) => `<li>${esc(t)}</li>`).join('')}</ul></div>
    <div><h4>Xadiis</h4><ul>${byType('hadith').map((t) => `<li>${esc(t)}</li>`).join('')}</ul></div>
  </div>
  <div class="callout"><b>${esc(l.disclaimerTitle)}:</b> ${esc(l.disclaimerBody)}</div>
</section>

<section class="two">
  <div class="box">
    <h2><span class="i">🔒</span>Asturnaanta</h2>
    <p>Ma jiro is-diiwaangelin ama koonto. App-ku xog shakhsi ah ma ururiyo, mana la wadaago. Luqadda, midabka shaashadda, cabbirka qoraalka iyo doorashada rag/dumar waxay ku kaydsan yihiin taleefanka oo keliya.</p>
  </div>
  <div class="box">
    <h2><span class="i">☏</span>${esc(l.contactTitle)}</h2>
    <p class="muted">Talo, sixitaan ama su'aal: nala soo xiriir.</p>
    <div class="contact">
      <div><span>${esc(l.contactWhatsApp)}</span><b>${esc(constant('contactPhone'))}</b></div>
    </div>
    <div class="contact" style="margin-top:3mm"><div><span>${esc(l.contactEmail)}</span><b>${esc(constant('contactEmail'))}</b></div></div>
  </div>
</section>

</body></html>`;

fs.mkdirSync(OUT_DIR, { recursive: true });
const out = path.join(OUT_DIR, 'hage-janaazo-ku-saabsan.html');
fs.writeFileSync(out, html);
console.log(out);
