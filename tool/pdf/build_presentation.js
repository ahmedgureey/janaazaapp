// Builds the app presentation (Somali, landscape A4 slides) from the app's
// data, strings and real screenshots (tool/screenshots/out, made by
// tool/screenshots/capture_web.js).
//
//   node tool/pdf/build_presentation.js
//   → dist/pdf/hage-janaazo-soo-bandhigid.html (then printed to PDF with Edge)
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '../..');
const OUT_DIR = path.join(ROOT, 'dist/pdf');
const read = (p) => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));
const l = read('lib/l10n/app_so.arb');
const steps = read('assets/content/steps.json').steps;
const duas = read('assets/content/duas.json').duas;
const illDoc = read('assets/illustrations/illustrations.json');
const manifest = read('assets/content/manifest.json');
const constants = fs.readFileSync(path.join(ROOT, 'lib/core/constants.dart'), 'utf8');
const constant = (name) => (constants.match(new RegExp(`${name} = '([^']+)'`)) || [])[1] || '';
const esc = (s) => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const rel = (p) => path.relative(OUT_DIR, path.join(ROOT, p)).split(path.sep).join('/');
const shot = (n) => rel(`tool/screenshots/out/${n}.png`);

// Facts counted from the content itself.
const refs = new Set();
const addRefs = (list) => (list || []).forEach((r) => refs.add(`${r.source_id} ${r.reference}`));
steps.forEach((s) => { addRefs(s.sources); });
duas.forEach((d) => addRefs(d.sources));
const illCount = (illDoc.illustrations || illDoc).length;
const femaleDuas = duas.filter((d) => d.arabic_text_female).length;

const STAGES = [
  [l.categoryPreparationTitle, l.categoryPreparationSubtitle],
  [l.categoryGhuslTitle, l.categoryGhuslSubtitle],
  [l.categoryKafanTitle, l.categoryKafanSubtitle],
  [l.categoryJanazahTitle, l.categoryJanazahSubtitle],
  [l.categoryBurialTitle, l.categoryBurialSubtitle],
];
const phone = (n, caption) => `<figure class="phone"><div class="frame"><img src="${shot(n)}" alt=""></div><figcaption>${esc(caption)}</figcaption></figure>`;
const feature = (icon, title, text) => `<div class="feat"><div class="ficon">${icon}</div><div><h4>${esc(title)}</h4><p>${esc(text)}</p></div></div>`;
const logo = rel('assets/branding/app_logo.png');

const html = `<!DOCTYPE html>
<html lang="so"><head><meta charset="utf-8">
<title>${esc(l.appName)} — Soo bandhigid</title>
<style>
  @page { size: A4 landscape; margin: 0; }
  :root { --green: #1E5A4C; --green-d: #123B32; --tint: #E3EFEA; --tint2: #F1F7F4; --sand: #B08D57; --ink: #1C2321; --muted: #5E6A66; --line: #DDE5E1; --bg: #FAF8F4; }
  * { box-sizing: border-box; }
  html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  body { margin: 0; font-family: 'Segoe UI', Tahoma, sans-serif; color: var(--ink); }
  .slide { width: 297mm; height: 210mm; padding: 16mm 18mm; position: relative; overflow: hidden; page-break-after: always; background: var(--bg); }
  .slide:last-child { page-break-after: auto; }
  .ar { font-family: 'Traditional Arabic', 'Sakkal Majalla', serif; direction: rtl; }
  .kicker { color: var(--sand); font-weight: 700; font-size: 10pt; letter-spacing: 2px; text-transform: uppercase; }
  h2 { font-size: 26pt; color: var(--green-d); margin: 4px 0 6mm; line-height: 1.15; }
  .lead { font-size: 13pt; color: var(--muted); max-width: 150mm; line-height: 1.5; margin: 0; }
  .foot { position: absolute; left: 18mm; right: 18mm; bottom: 8mm; display: flex; justify-content: space-between; font-size: 8.5pt; color: #9AA39F; }
  .foot b { color: var(--green); font-weight: 600; }

  /* Cover */
  .cover { background: linear-gradient(150deg, var(--green-d) 0%, var(--green) 62%, #2F7A68 100%); color: #fff; display: grid; grid-template-columns: 1.2fr 1fr; align-items: center; gap: 10mm; }
  .cover .brand { display: flex; align-items: center; gap: 12px; font-size: 11pt; opacity: .9; margin-bottom: 14mm; }
  .cover .brand img { width: 40px; height: 40px; border-radius: 10px; }
  .cover h1 { font-size: 50pt; margin: 0; line-height: 1.05; }
  .cover .sub { font-size: 17pt; opacity: .92; margin-top: 8px; }
  .cover .ayah { margin-top: 14mm; padding-left: 14px; border-left: 3px solid var(--sand); }
  .cover .ayah .ar { font-size: 28pt; text-align: left; }
  .cover .ayah div { font-size: 11pt; opacity: .9; }
  .cover .ayah .r { color: #E9D9B8; font-size: 9.5pt; }
  .cover .art { display: flex; justify-content: center; }
  .cover .art .frame { width: 74mm; border: 6px solid #0d2b25; border-radius: 30px; overflow: hidden; box-shadow: 0 20px 50px rgba(0,0,0,.35); background: #000; }
  .cover .art img { display: block; width: 100%; }
  .cover .foot { color: rgba(255,255,255,.7); }
  .cover .foot b { color: #fff; }

  /* Why */
  .two { display: grid; grid-template-columns: 1fr 1fr; gap: 12mm; margin-top: 4mm; }
  .card { background: #fff; border: 1px solid var(--line); border-radius: 16px; padding: 10mm; min-height: 105mm; }
  .card h3 { margin: 0 0 12px; font-size: 17pt; color: var(--green-d); }
  .card ul { margin: 0; padding-left: 20px; color: var(--ink); font-size: 13.5pt; line-height: 1.6; } .card li { margin-bottom: 10px; }
  .card.dark { background: var(--green); color: #fff; border: none; }
  .card.dark h3 { color: #fff; } .card.dark ul { color: #fff; }

  /* Stats + stages */
  .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 6mm; margin: 2mm 0 9mm; }
  .stat { background: #fff; border: 1px solid var(--line); border-radius: 16px; padding: 6mm; }
  .stat b { display: block; font-size: 30pt; color: var(--green); line-height: 1; }
  .stat span { color: var(--muted); font-size: 10.5pt; }
  .stages { display: grid; grid-template-columns: repeat(5, 1fr); gap: 4mm; }
  .stage { background: var(--tint2); border-radius: 14px; padding: 5mm; position: relative; }
  .stage .n { width: 30px; height: 30px; border-radius: 50%; background: var(--green); color: #fff; display: grid; place-items: center; font-weight: 700; margin-bottom: 8px; }
  .stage h4 { margin: 0; font-size: 12pt; color: var(--green-d); }
  .stage p { margin: 3px 0 0; font-size: 9.5pt; color: var(--muted); }

  /* Screens */
  .screens { display: flex; justify-content: center; gap: 12mm; margin-top: 2mm; }
  .phone { margin: 0; text-align: center; }
  .phone .frame { width: 56mm; border: 5px solid #1b2422; border-radius: 26px; overflow: hidden; background: #000; box-shadow: 0 12px 30px rgba(18,59,50,.18); }
  .phone img { display: block; width: 100%; }
  .phone figcaption { margin-top: 8px; font-size: 10.5pt; color: var(--muted); font-weight: 600; }
  .ex { font-size: 17pt; color: var(--green-d); }
  .row { display: grid; grid-template-columns: auto 1fr; gap: 12mm; align-items: center; }

  /* Features */
  .feats { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6mm; }
  .feat { display: flex; gap: 12px; background: #fff; border: 1px solid var(--line); border-radius: 16px; padding: 6mm; }
  .ficon { width: 42px; height: 42px; flex: none; border-radius: 12px; background: var(--tint); color: var(--green); display: grid; place-items: center; font-size: 18pt; font-weight: 700; }
  .feat h4 { margin: 0 0 4px; font-size: 12pt; color: var(--green-d); }
  .feat p { margin: 0; font-size: 10pt; color: var(--muted); line-height: 1.45; }

  /* How */
  .how { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8mm; margin-top: 6mm; }
  .how > div { background: #fff; border: 1px solid var(--line); border-radius: 16px; padding: 9mm 8mm; min-height: 78mm; }
  .how .n { font-size: 44pt; font-weight: 800; color: var(--tint); -webkit-text-stroke: 1.5px var(--green); line-height: 1; }
  .how h4 { margin: 10px 0 6px; font-size: 15pt; color: var(--green-d); }
  .how p { margin: 0; color: var(--muted); font-size: 12pt; line-height: 1.55; }
  .note { margin-top: 10mm; font-size: 11.5pt !important; border-left: 3px solid var(--sand); background: #FBF6EC; padding: 10px 14px; border-radius: 0 10px 10px 0; font-size: 10.5pt; max-width: 200mm; }

  /* Contact */
  .contact { background: linear-gradient(150deg, var(--green-d) 0%, var(--green) 70%); color: #fff; display: flex; flex-direction: column; justify-content: center; }
  .contact h2 { color: #fff; font-size: 34pt; }
  .contact .lead { color: rgba(255,255,255,.85); }
  .cards { display: flex; gap: 8mm; margin-top: 10mm; }
  .ccard { background: rgba(255,255,255,.1); border: 1px solid rgba(255,255,255,.2); border-radius: 16px; padding: 7mm 9mm; min-width: 95mm; }
  .ccard span { display: block; font-size: 10pt; opacity: .8; }
  .ccard b { font-size: 17pt; }
  .contact .foot { color: rgba(255,255,255,.7); }
  .contact .foot b { color: #fff; }
</style></head>
<body>

<section class="slide cover">
  <div>
    <div class="brand"><img src="${logo}" alt="">${esc(l.appName)}</div>
    <h1>${esc(l.appName)}</h1>
    <div class="sub">${esc(l.appTagline)} — tallaabo tallaabo, af-Soomaali</div>
    <div class="ayah"><div class="ar">كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ</div><div>${esc(l.homeAyahMeaning)}</div><div class="r">${esc(l.homeAyahRef)}</div></div>
  </div>
  <div class="art"><div class="frame"><img src="${shot('01_home')}" alt=""></div></div>
  <div class="foot"><span><b>${esc(l.appName)}</b> · Soo bandhigidda app-ka</span><span>Android · iOS · Web</span></div>
</section>

<section class="slide">
  <div class="kicker">Ujeeddada</div>
  <h2>Hage la isku halleyn karo, marka loogu baahida badan yahay</h2>
  <div class="two">
    <div class="card"><h3>Caqabadda</h3><ul>
      <li>Marka geeri dhacdo, qoyska iyo mutadawiciintu waxay u baahan yihiin tilmaamo degdeg ah oo cad.</li>
      <li>Macluumaadka janaasada badanaa waa kala firirsan yihiin, ama af kale ayay ku qoran yihiin.</li>
      <li>Farqiga ragga iyo dumarka (dhaqidda, kafanka, salaadda) si sahlan looma helo.</li>
    </ul></div>
    <div class="card dark"><h3>Xalka: ${esc(l.appName)}</h3><ul>
      <li>Shan marxaladood oo isku xiga, tallaabo kasta oo sharaxaad kooban leh.</li>
      <li>Daliil kasta (aayad ama xadiis) iyo tixraaca laga helo.</li>
      <li>Af-Soomaali fudud, wuxuuna shaqeeyaa internet la'aan.</li>
    </ul></div>
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>2</span></div>
</section>

<section class="slide">
  <div class="kicker">Nuxurka</div>
  <h2>Janaasada oo dhan, hal meel</h2>
  <div class="stats">
    <div class="stat"><b>${steps.length}</b><span>tallaabo oo sharaxan</span></div>
    <div class="stat"><b>${duas.length}</b><span>duco, ${femaleDuas} ka mid ah nooca dumarka leh</span></div>
    <div class="stat"><b>${illCount}</b><span>sawir tilmaan ah</span></div>
    <div class="stat"><b>${refs.size}</b><span>tixraac (Qur'aan iyo xadiis)</span></div>
  </div>
  <div class="stages">
    ${STAGES.map(([t, s], i) => `<div class="stage"><div class="n">${i + 1}</div><h4>${esc(t)}</h4><p>${esc(s)}</p></div>`).join('')}
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>3</span></div>
</section>

<section class="slide">
  <div class="kicker">App-ka</div>
  <h2>Fudud, deggan, oo si toos ah u hagaya</h2>
  <div class="screens">
    ${phone('01_home', 'Hagaha: shanta marxaladood')}
    ${phone('02_stage', 'Liiska tallaabooyinka · Rag | Dumar')}
    ${phone('03_step', 'Tallaabo: sawir, sharaxaad, daliil')}
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>4</span></div>
</section>

<section class="slide">
  <div class="row">
    <div class="screens">
      ${phone('04_duas', 'Ducooyin · nooca dumarka')}
      ${phone('05_settings', 'Dejinta · Xiriirka')}
    </div>
    <div>
      <div class="kicker">Ducooyinka iyo dejinta</div>
      <h2>Ducada saxda ah, qofka saxda ah</h2>
      <p class="lead">Badhanka <b>Rag | Dumar</b> ayaa erayada ducada u beddela sida ay ugu habboon tahay meydka (tusaale: <bdi class="ar ex" dir="rtl">لَهُ</bdi> &nbsp;→&nbsp; <bdi class="ar ex" dir="rtl">لَهَا</bdi>). Qof kasta wuxuu dooran karaa luqadda, midabka shaashadda iyo cabbirka qoraalka.</p>
    </div>
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>5</span></div>
</section>

<section class="slide">
  <div class="kicker">Astaamaha</div>
  <h2>Loo dhisay qof kasta</h2>
  <div class="feats">
    ${feature('♂♀', 'Rag iyo dumar', 'Tallaabooyinka iyo ducooyinka kala duwan waxay muujiyaan labada dhinac.')}
    ${feature('📖', 'Daliil iyo tixraac', 'Tallaabo kasta: aayad ama xadiis, iyo kitaabka, qaybta iyo lambarka xadiiska.')}
    ${feature('⇣', 'Internet la\'aan', 'Nuxurka oo dhan app-ka ayuu ku jiraa; meel kasta wuu shaqeeyaa.')}
    ${feature('Aa', 'Saddex luqadood', 'Af-Soomaali, Carabi iyo Ingiriis. Carabigu wuxuu leeyahay xarakaad buuxa.')}
    ${feature('◐', 'Akhris fudud', 'Cabbirka qoraalka, Iftiin / Mugdi / Bunni, iyo taageerada akhriyaha shaashadda.')}
    ${feature('🔒', 'Bilaash, xog la\'aan', 'Koonto ma jirto, is-diiwaangelin ma jirto, xog shakhsi ah lama ururiyo.')}
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>6</span></div>
</section>

<section class="slide">
  <div class="kicker">Sida loo isticmaalo</div>
  <h2>Saddex tallaabo oo keliya</h2>
  <div class="how">
    <div><div class="n">1</div><h4>Dooro marxaladda</h4><p>Bogga hore waxaa ku yaal shanta marxaladood si ay u kala horreeyaan, laga bilaabo marka qofku dhinto ilaa aaska.</p></div>
    <div><div class="n">2</div><h4>Dooro Rag ama Dumar</h4><p>Tallaabooyinka iyo ducooyinka waxay isu beddelaan sida ay ugu habboon yihiin meydka.</p></div>
    <div><div class="n">3</div><h4>Raac tallaabooyinka</h4><p>“Xiga” iyo “Kii hore” ayaa lagu socdaa; tallaabada ugu dambeysa waxay ku geynaysaa marxaladda xigta.</p></div>
  </div>
  <div class="note"><b>${esc(l.disclaimerTitle)}:</b> ${esc(l.disclaimerBody)}</div>
  <div class="foot"><span><b>${esc(l.appName)}</b></span><span>7</span></div>
</section>

<section class="slide contact">
  <div class="kicker" style="color:#E9D9B8">${esc(l.contactTitle)}</div>
  <h2>Nala soo xiriir</h2>
  <p class="lead">Talo, sixitaan ama iskaashi: waan ku faraxsan nahay inaad nala soo xiriirto.</p>
  <div class="cards">
    <div class="ccard"><span>${esc(l.contactWhatsApp)}</span><b>${esc(constant('contactPhone'))}</b></div>
    <div class="ccard"><span>${esc(l.contactEmail)}</span><b>${esc(constant('contactEmail'))}</b></div>
  </div>
  <div class="foot"><span><b>${esc(l.appName)}</b> · ${esc(l.appTagline)}</span><span>Nuxurka ${esc(manifest.content_version)}</span></div>
</section>
</body></html>`;

fs.mkdirSync(OUT_DIR, { recursive: true });
const out = path.join(OUT_DIR, 'hage-janaazo-soo-bandhigid.html');
fs.writeFileSync(out, html);
console.log(out, `steps ${steps.length}, duas ${duas.length}, illustrations ${illCount}, refs ${refs.size}`);
