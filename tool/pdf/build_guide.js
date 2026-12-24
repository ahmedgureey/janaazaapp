// Builds the printable guide booklet (Somali) from the app's own content.
//
//   node tool/pdf/build_guide.js
//   → dist/pdf/hage-janaazo-buugga-hagaha.html (then printed to PDF with Edge)
//
// Everything comes from assets/content/*.json, the illustration manifest and
// lib/l10n/app_so.arb, so the booklet always matches the app. No religious
// text is written here.
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '../..');
const OUT_DIR = path.join(ROOT, 'dist/pdf');
const read = (p) => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));

const l = read('lib/l10n/app_so.arb');
const steps = read('assets/content/steps.json').steps;
const duas = read('assets/content/duas.json').duas;
const srcDoc = read('assets/content/sources.json');
const sources = Object.fromEntries((srcDoc.sources || srcDoc).map((s) => [s.id, s]));
const manifest = read('assets/content/manifest.json');
const illDoc = read('assets/illustrations/illustrations.json');
const illustrations = Object.fromEntries((illDoc.illustrations || illDoc).map((i) => [i.id, i]));
const constants = fs.readFileSync(path.join(ROOT, 'lib/core/constants.dart'), 'utf8');
const constant = (name) => (constants.match(new RegExp(`${name} = '([^']+)'`)) || [])[1] || '';

const esc = (s) => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const so = (t) => (t && (t.so || t.en)) || '';
const rel = (p) => path.relative(OUT_DIR, path.join(ROOT, p)).split(path.sep).join('/');

const CATEGORIES = [
  ['preparation', l.categoryPreparationTitle, l.categoryPreparationSubtitle],
  ['ghusl', l.categoryGhuslTitle, l.categoryGhuslSubtitle],
  ['kafan', l.categoryKafanTitle, l.categoryKafanSubtitle],
  ['janazah', l.categoryJanazahTitle, l.categoryJanazahSubtitle],
  ['burial', l.categoryBurialTitle, l.categoryBurialSubtitle],
];
const CLASS = {
  fard_kifayah: l.classFardKifayah, wajib: l.classWajib, sunnah: l.classSunnah, mustahabb: l.classMustahabb,
  mubah: l.classMubah, makruh: l.classMakruh, haram: l.classHaram,
};
const DUA_CONTEXT = {
  at_death: l.duaContextAtDeath, janazah_prayer: l.duaContextJanazahPrayer, burial: l.duaContextBurial,
  after_burial: l.duaContextAfterBurial, visiting_graves: l.duaContextVisitingGraves, condolence: l.duaContextCondolence,
};

// Same wording as the app's reference rows: "Book · Chapter · Hadith N".
function refLabel(r) {
  const s = sources[r.source_id];
  const title = so(s && s.title) || r.source_id;
  const book = r.book && so(r.book);
  if (!book) return `${title} ${r.reference}`;
  const n = s && s.type === 'quran'
    ? l.refVerse.replace('{number}', r.reference.split(':').pop())
    : l.refHadith.replace('{number}', r.reference);
  return `${title} · ${book} · ${n}`;
}
function evidenceLabel(r) {
  if (!r) return l.originalText;
  const s = sources[r.source_id];
  if (s && s.type === 'quran') return l.evidenceQuran;
  return r.authenticity === 'athar' ? l.evidenceAthar : l.evidenceHadith;
}
const refsBlock = (refs) => !refs || !refs.length ? '' : `
  <div class="refs"><div class="refs-h">${esc(l.references)}</div>
  ${refs.map((r) => `<div class="ref">${esc(refLabel(r))}</div>`).join('')}</div>`;
const genderTag = (g) => g === 'male' ? `<span class="tag tag-m">${esc(l.genderMale)} oo keliya</span>`
  : g === 'female' ? `<span class="tag tag-f">${esc(l.genderFemale)} oo keliya</span>` : '';

function stepCard(st, number) {
  const ill = st.illustration_id && illustrations[st.illustration_id];
  const cls = st.classification && CLASS[st.classification];
  return `
  <article class="step">
    <header class="step-h">
      <span class="num">${number}</span>
      <div>
        <h3>${esc(so(st.title))}</h3>
        <div class="tags">${cls ? `<span class="tag">${esc(cls)}</span>` : ''}${genderTag(st.gender)}</div>
      </div>
    </header>
    ${ill ? `<figure class="ill"><img src="${rel(ill.file)}" alt="${esc(so(ill.alt))}"><figcaption>${esc(so(ill.caption))}</figcaption></figure>` : ''}
    <p class="desc">${esc(so(st.description))}</p>
    ${st.original_text ? `<div class="evidence"><div class="ev-h">${esc(evidenceLabel(st.sources && st.sources[0]))}</div><div class="ar">${esc(st.original_text)}</div></div>` : ''}
    ${st.note ? `<div class="note">${esc(so(st.note))}</div>` : ''}
    ${refsBlock(st.sources)}
  </article>`;
}

function chapter(cat, index) {
  const [id, title, subtitle] = cat;
  const list = steps.filter((s) => s.category === id)
    .sort((a, b) => a.step_number - b.step_number || (a.gender === 'female') - (b.gender === 'female'));
  const hasGender = list.some((s) => s.gender !== 'both');
  return `
  <section class="chapter" id="ch-${id}">
    <div class="ch-band"><span class="ch-num">${index + 1}</span>
      <div><h2>${esc(title)}</h2><p>${esc(subtitle)}</p></div></div>
    ${hasGender ? `<p class="gender-note">Tallaabooyinka calaamadda “${esc(l.genderMale)} oo keliya” ama “${esc(l.genderFemale)} oo keliya” leh waxay khuseeyaan hal dhinac; inta kale ragga iyo dumarka way isku mid yihiin.</p>` : ''}
    ${list.map((s) => stepCard(s, s.step_number)).join('')}
  </section>`;
}

function duaCard(d) {
  const cls = d.classification && CLASS[d.classification];
  const female = d.arabic_text_female ? `
    <div class="dua-variant">
      <div class="variant-h">${esc(l.ifWoman)}</div>
      <div class="ar ar-box">${esc(d.arabic_text_female)}</div>
      <div class="meaning-h">${esc(l.duaMeaning)}</div><p>${esc(so(d.translation_female))}</p>
    </div>` : '';
  return `
  <article class="dua">
    <h3>${esc(so(d.title))}</h3>
    <div class="tags">${cls ? `<span class="tag">${esc(cls)}</span>` : ''}</div>
    ${d.arabic_text_female ? `<div class="variant-h">${esc(l.ifMan)}</div>` : ''}
    <div class="ar ar-box">${esc(d.arabic_text)}</div>
    <div class="meaning-h">${esc(l.duaMeaning)}</div><p>${esc(so(d.translation))}</p>
    ${female}
    ${d.note ? `<div class="note">${esc(so(d.note))}</div>` : ''}
    ${refsBlock(d.sources)}
  </article>`;
}

const duaGroups = Object.keys(DUA_CONTEXT).map((c) => [c, duas.filter((d) => d.context === c)]).filter(([, list]) => list.length);
const stepCount = (id) => {
  const list = steps.filter((s) => s.category === id);
  const m = list.filter((s) => s.gender !== 'female').length, f = list.filter((s) => s.gender !== 'male').length;
  return m === f ? `${m} tallaabo` : `${Math.min(m, f)}–${Math.max(m, f)} tallaabo`;
};
const today = new Date();
const MONTHS = ['Janaayo', 'Febraayo', 'Maarso', 'Abriil', 'Maajo', 'Juun', 'Luulyo', 'Agoosto', 'Sebtembar', 'Oktoobar', 'Nofembar', 'Diseembar'];
const dateSo = `${MONTHS[today.getMonth()]} ${today.getFullYear()}`;

const html = `<!DOCTYPE html>
<html lang="so"><head><meta charset="utf-8">
<title>${esc(l.appName)} — Buugga Hagaha</title>
<style>
  @page { size: A4; margin: 18mm 16mm 20mm;
    @bottom-center { content: counter(page); font: 9pt 'Segoe UI'; color: #5E6A66; }
    @bottom-left { content: "${esc(l.appName)}"; font: 9pt 'Segoe UI'; color: #9AA39F; } }
  @page :first { margin: 0; @bottom-center { content: none; } @bottom-left { content: none; } }
  :root { --green: #1E5A4C; --green-d: #123B32; --tint: #E3EFEA; --tint2: #F1F7F4; --sand: #B08D57; --ink: #1C2321; --muted: #5E6A66; --line: #DDE5E1; }
  * { box-sizing: border-box; }
  html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }
  body { margin: 0; font-family: 'Segoe UI', Tahoma, sans-serif; color: var(--ink); font-size: 10.5pt; line-height: 1.5; }
  h1, h2, h3 { margin: 0; line-height: 1.25; }
  .ar { font-family: 'Traditional Arabic', 'Sakkal Majalla', 'Arabic Typesetting', serif; direction: rtl; text-align: right; font-size: 19pt; line-height: 1.75; }

  /* Cover */
  .cover { height: 297mm; display: flex; flex-direction: column; justify-content: space-between; padding: 30mm 22mm 22mm;
    background: linear-gradient(160deg, var(--green-d) 0%, var(--green) 70%, #2F7A68 100%); color: #fff; page-break-after: always; }
  .cover .brand { display: flex; align-items: center; gap: 14px; font-size: 12pt; letter-spacing: .5px; opacity: .9; }
  .cover .brand img { width: 46px; height: 46px; border-radius: 11px; }
  .cover h1 { font-size: 46pt; font-weight: 700; margin-top: 30mm; }
  .cover .sub { font-size: 16pt; opacity: .92; margin-top: 6px; }
  .cover .ayah { margin-top: 22mm; border-top: 1px solid rgba(255,255,255,.25); border-bottom: 1px solid rgba(255,255,255,.25); padding: 10mm 0; text-align: center; }
  .cover .ayah .ar { text-align: center; font-size: 30pt; color: #fff; }
  .cover .ayah .m { font-size: 12pt; opacity: .9; }
  .cover .ayah .r { font-size: 9.5pt; color: #E9D9B8; margin-top: 4px; letter-spacing: .3px; }
  .cover .logo-big { width: 120px; height: 120px; border-radius: 28px; box-shadow: 0 10px 30px rgba(0,0,0,.25); }
  .cover .foot { display: flex; justify-content: space-between; align-items: flex-end; font-size: 9.5pt; opacity: .85; }

  /* Front matter */
  .page { page-break-after: always; }
  .kicker { color: var(--sand); font-weight: 600; font-size: 9pt; letter-spacing: 1.5px; text-transform: uppercase; }
  .title-xl { font-size: 24pt; color: var(--green-d); margin: 4px 0 14px; }
  .toc { list-style: none; padding: 0; margin: 10mm 0 0; }
  .toc li { display: flex; align-items: center; gap: 14px; padding: 12px 0; border-bottom: 1px solid var(--line); }
  .toc .n { width: 30px; height: 30px; border-radius: 50%; background: var(--tint); color: var(--green-d); display: grid; place-items: center; font-weight: 700; flex: none; }
  .toc .t { font-weight: 600; font-size: 12pt; }
  .toc .s { color: var(--muted); font-size: 9.5pt; }
  .toc .c { margin-left: auto; color: var(--green); font-size: 9.5pt; font-weight: 600; white-space: nowrap; }
  .intro p { max-width: 150mm; }
  .callout { border-left: 3px solid var(--sand); background: #FBF6EC; padding: 10px 14px; border-radius: 0 8px 8px 0; margin: 12px 0; font-size: 10pt; }

  /* Chapters */
  .chapter { page-break-before: always; }
  .ch-band { display: flex; align-items: center; gap: 16px; background: var(--green); color: #fff; padding: 16px 20px; border-radius: 14px; margin-bottom: 12px; }
  .ch-num { width: 44px; height: 44px; border-radius: 50%; background: rgba(255,255,255,.15); display: grid; place-items: center; font-size: 18pt; font-weight: 700; flex: none; }
  .ch-band h2 { font-size: 20pt; }
  .ch-band p { margin: 2px 0 0; opacity: .85; font-size: 10.5pt; }
  .gender-note { color: var(--muted); font-size: 9.5pt; margin: 0 0 8px; }
  .step, .dua { border: 1px solid var(--line); border-radius: 12px; padding: 14px 16px; margin: 0 0 10px; -webkit-box-decoration-break: clone; box-decoration-break: clone; }
  /* A long step may continue on the next page, but its parts stay whole. */
  .step-h, .ill, .evidence, .refs, .ar-box, .note, .dua h3, .dua-variant { break-inside: avoid; }
  .step-h, .dua h3, .ev-h, .variant-h, .meaning-h, .refs-h { break-after: avoid; }
  .step-h { display: flex; gap: 12px; align-items: flex-start; }
  .num { width: 28px; height: 28px; border-radius: 50%; background: var(--tint); color: var(--green-d); font-weight: 700; display: grid; place-items: center; flex: none; margin-top: 1px; }
  .step h3, .dua h3 { font-size: 13pt; color: var(--green-d); }
  .tags { display: flex; gap: 6px; margin-top: 4px; flex-wrap: wrap; }
  .tag { font-size: 8.5pt; font-weight: 600; background: var(--tint); color: var(--green-d); padding: 1px 8px; border-radius: 999px; }
  .tag-m { background: #E6EEF8; color: #23466E; } .tag-f { background: #F8E9EE; color: #7A2E48; }
  .ill { margin: 10px 0 4px; text-align: center; }
  .ill img { width: 100%; max-height: 42mm; object-fit: contain; background: var(--tint2); border-radius: 10px; }
  .ill figcaption { font-size: 8.5pt; color: var(--muted); margin-top: 3px; text-align: left; }
  .desc { margin: 8px 0 0; }
  .evidence { background: var(--tint2); border-radius: 10px; padding: 8px 14px; margin-top: 10px; }
  .ev-h, .meaning-h, .variant-h, .refs-h { font-size: 8.5pt; font-weight: 600; color: var(--muted); letter-spacing: .3px; }
  .variant-h { color: var(--green); margin-top: 8px; }
  .note { border-left: 3px solid var(--sand); padding: 2px 0 2px 10px; margin-top: 10px; color: var(--muted); font-size: 9.5pt; }
  .refs { margin-top: 10px; padding-top: 6px; border-top: 1px dashed var(--line); }
  .ref { font-size: 8.5pt; color: var(--muted); }
  .ar-box { background: var(--tint2); border-radius: 10px; padding: 6px 14px; margin: 8px 0; }
  .dua p { margin: 2px 0 0; }
  .dua-variant { border-top: 1px solid var(--line); margin-top: 10px; padding-top: 2px; }
  .ctx-h { font-size: 11pt; color: var(--sand); font-weight: 700; margin: 14px 0 8px; letter-spacing: .3px; }

  /* Contact */
  .contact { page-break-before: always; display: flex; flex-direction: column; justify-content: center; min-height: 240mm; }
  .contact-card { border: 1px solid var(--line); border-radius: 16px; padding: 22px 24px; max-width: 120mm; }
  .crow { display: flex; align-items: center; gap: 14px; padding: 10px 0; }
  .cico { width: 46px; height: 46px; border-radius: 12px; display: grid; place-items: center; font-size: 18pt; font-weight: 700; }
  .clabel { font-size: 9pt; color: var(--muted); } .cval { font-size: 14pt; font-weight: 700; }
</style></head>
<body>

<section class="cover">
  <div class="brand"><img src="${rel('assets/branding/app_logo.png')}" alt="">${esc(l.appName)}</div>
  <div>
    <img class="logo-big" src="${rel('assets/branding/app_logo.png')}" alt="">
    <h1>${esc(l.appName)}</h1>
    <div class="sub">${esc(l.appTagline)} — tallaabo tallaabo</div>
    <div class="ayah">
      <div class="ar">كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ</div>
      <div class="m">${esc(l.homeAyahMeaning)}</div>
      <div class="r">${esc(l.homeAyahRef)}</div>
    </div>
  </div>
  <div class="foot"><div>Buugga hagaha · Nuxurka ${esc(manifest.content_version)}</div><div>${dateSo}</div></div>
</section>

<section class="page intro">
  <div class="kicker">Hordhac</div>
  <h1 class="title-xl">Ku saabsan buuggan</h1>
  <p>${esc(l.aboutBody)}</p>
  <p>Buuggan wuxuu ka kooban yahay nuxurka app-ka <b>${esc(l.appName)}</b>: shanta marxaladood ee janaasada (marka qofku dhinto, dhaqidda, kafanidda, salaadda iyo aaska) iyo ducooyinka la xiriira. Tallaabo kasta waxay leedahay sharaxaad kooban, daliilkeeda (aayad ama xadiis) iyo tixraacyada laga helo.</p>
  <div class="callout"><b>${esc(l.disclaimerTitle)}:</b> ${esc(l.disclaimerBody)}</div>
  <div class="kicker" style="margin-top:12mm">Tusmada</div>
  <ul class="toc">
    ${CATEGORIES.map(([id, t, s], i) => `<li><span class="n">${i + 1}</span><div><div class="t">${esc(t)}</div><div class="s">${esc(s)}</div></div><span class="c">${stepCount(id)}</span></li>`).join('')}
    <li><span class="n">6</span><div><div class="t">${esc(l.duasTitle)}</div><div class="s">${esc(l.duasIntro)}</div></div><span class="c">${duas.length} duco</span></li>
    <li><span class="n">7</span><div><div class="t">${esc(l.contactTitle)}</div><div class="s">WhatsApp iyo Email</div></div></li>
  </ul>
</section>

${CATEGORIES.map(chapter).join('')}

<section class="chapter">
  <div class="ch-band"><span class="ch-num">6</span><div><h2>${esc(l.duasTitle)}</h2><p>${esc(l.duasIntro)}</p></div></div>
  ${duaGroups.map(([c, list]) => `<div class="ctx-h">${esc(DUA_CONTEXT[c])}</div>${list.map(duaCard).join('')}`).join('')}
</section>

<section class="contact">
  <div class="kicker">7</div>
  <h1 class="title-xl">${esc(l.contactTitle)}</h1>
  <p style="max-width:130mm;color:var(--muted)">Haddii aad buuggan ama app-ka ku aragto wax u baahan in la saxo, fadlan nala soo xiriir.</p>
  <div class="contact-card">
    <div class="crow"><div class="cico" style="background:#E3F7EA;color:#168A45">✆</div><div><div class="clabel">${esc(l.contactWhatsApp)}</div><div class="cval">${esc(constant('contactPhone'))}</div></div></div>
    <div class="crow"><div class="cico" style="background:var(--tint);color:var(--green)">✉</div><div><div class="clabel">${esc(l.contactEmail)}</div><div class="cval">${esc(constant('contactEmail'))}</div></div></div>
  </div>
  <p style="margin-top:14mm;color:var(--muted);font-size:9pt">${esc(l.appName)} · ${esc(l.appTagline)} · Nuxurka ${esc(manifest.content_version)}</p>
</section>
</body></html>`;

fs.mkdirSync(OUT_DIR, { recursive: true });
const out = path.join(OUT_DIR, 'hage-janaazo-buugga-hagaha.html');
fs.writeFileSync(out, html);
console.log(out, `${steps.length} steps, ${duas.length} duas`);
