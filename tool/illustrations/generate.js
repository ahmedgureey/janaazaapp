// Hagidda Janaasada — illustration generator (Phase 4).
//
// Produces symbolic, respectful vector diagrams (SVG) for guidance steps,
// plus the runtime manifest, ASSET_MANIFEST.json and ILLUSTRATION_PROMPTS.md.
// Run from the project root:   node tool/illustrations/generate.js
//
// Style rules (see ILLUSTRATION_GUIDELINES.md):
// * The deceased is ALWAYS shown fully covered (a cloth form) — never a body.
// * People are abstract shapes (circle head + rounded body), no faces.
// * No text inside images (captions are localized in the app).
// * Palette matches lib/core/theme/app_colors.dart.
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..');
const ASSET_DIR = 'assets/illustrations';
const DATE = '2026-11-26';

// ---------- palette ----------
const C = {
  bg: '#F1F7F4',       // green50 — soft neutral background
  line: '#1E5A4C',     // green700 — primary outlines
  mid: '#7FC4AE',      // green300
  soft: '#E3EFEA',     // green100
  cloth: '#FFFFFF',
  clothLine: '#9DB8AE',
  sand: '#B08D57',
  sandSoft: '#F3EBDD',
  water: '#6FA8BC',
  waterSoft: '#DCEBF0',
  earth: '#CDB792',
  earthDark: '#A88F68',
  muted: '#C9C5BC',
  dark: '#2B2B2B',
};
const W = 640, H = 360;

// ---------- primitives ----------
const svg = (body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">\n` +
  `<defs><marker id="ah" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">` +
  `<path d="M0 0 L10 5 L0 10 z" fill="${C.line}"/></marker></defs>\n` +
  `<rect width="${W}" height="${H}" fill="${C.bg}"/>\n${body}\n</svg>\n`;

const arrow = (x1, y1, x2, y2, dash = false) =>
  `<line x1="${x1}" y1="${y1}" x2="${x2}" y2="${y2}" stroke="${C.line}" stroke-width="3" stroke-linecap="round"${dash ? ' stroke-dasharray="8 7"' : ''} marker-end="url(#ah)"/>`;

const dots = (x, y, n, filled = n, r = 7, gap = 22, color = C.line) =>
  Array.from({ length: n }, (_, i) =>
    `<circle cx="${x + i * gap}" cy="${y}" r="${r}" fill="${i < filled ? color : 'none'}" stroke="${color}" stroke-width="2.5"/>`).join('');

/** Covered (shrouded / sheeted) form seen from above. Head end at `x`. */
const coveredTop = (x, y, len = 300, w = 70, fill = C.cloth, stroke = C.clothLine) => {
  const r = w * 0.42, bx = x + r * 1.3, bl = len - r * 1.3;
  const shapes = (attrs) =>
    `<circle cx="${x + r}" cy="${y}" r="${r}" ${attrs}/>` +
    `<rect x="${bx}" y="${y - w / 2}" width="${bl}" height="${w}" rx="${w / 2.4}" ${attrs}/>`;
  return `<g>${shapes(`fill="${fill}" stroke="${stroke}" stroke-width="5"`)}${shapes(`fill="${fill}"`)}</g>`;
};

/** Covered form seen from the side (lying), head at `x`. */
const coveredSide = (x, y, len = 220, h = 46, fill = C.cloth) =>
  `<rect x="${x}" y="${y - h / 2}" width="${len}" height="${h}" rx="${h / 2}" fill="${fill}" stroke="${C.clothLine}" stroke-width="4"/>` +
  `<circle cx="${x + h * 0.55}" cy="${y - 2}" r="${h * 0.36}" fill="none" stroke="${C.clothLine}" stroke-width="2" stroke-dasharray="4 4"/>`;

/** Abstract standing person, front view, no face. */
const person = (x, y, s = 1, fill = C.line) =>
  `<circle cx="${x}" cy="${y - 52 * s}" r="${13 * s}" fill="${fill}"/>` +
  `<rect x="${x - 17 * s}" y="${y - 36 * s}" width="${34 * s}" height="${60 * s}" rx="${15 * s}" fill="${fill}"/>`;

/** Person seen from above (a dot with shoulders). */
const personTop = (x, y, fill = C.mid, r = 13) =>
  `<ellipse cx="${x}" cy="${y}" rx="${r * 1.45}" ry="${r * 0.8}" fill="${fill}" opacity="0.55"/>` +
  `<circle cx="${x}" cy="${y}" r="${r * 0.72}" fill="${fill}"/>`;

/** Kaaba glyph indicating the qiblah direction. */
const qibla = (x, y, s = 1) =>
  `<g><rect x="${x - 14 * s}" y="${y - 14 * s}" width="${28 * s}" height="${28 * s}" rx="${3 * s}" fill="${C.dark}"/>` +
  `<rect x="${x - 14 * s}" y="${y - 7 * s}" width="${28 * s}" height="${4 * s}" fill="${C.sand}"/></g>`;

const ground = (y, x1 = 30, x2 = 610) =>
  `<line x1="${x1}" y1="${y}" x2="${x2}" y2="${y}" stroke="${C.earthDark}" stroke-width="4" stroke-linecap="round"/>`;

const panel = (x, y, w, h, fill = C.soft) =>
  `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="18" fill="${fill}"/>`;

// ---------- illustrations ----------
const L = (so, ar, en) => ({ so, ar, en });
const items = [];
const add = (o) => items.push(o);

// GHUSL ------------------------------------------------------------------
add({
  id: 'ghusl_privacy', folder: 'ghusl/common', steps: ['ghusl.privacy'], status: 'draft',
  caption: L('Meydka oo dhan waa la daboolaa; cawrada maro gaar ah ayaa lagu asturaa, meeshuna waa qarsoon tahay.',
    'يُغطّى الميت كله وتُستر عورته بثوب، ويكون المكان مستورًا.',
    'The deceased stays fully covered, the private area under an extra cloth, in a screened place.'),
  alt: L('Sawir sare: miis maydhid ah oo meyd maro ku daboolan saaran yahay, maro kale oo dhexda saaran, laba darbi oo qarinaya.',
    'منظر علوي: طاولة غسل عليها ميت مغطى بثوب، وثوب آخر على وسطه، وساتران على الجانبين.',
    'Top view: a washing table with a fully covered form, an extra cloth across the middle, and privacy screens on both sides.'),
  draw: () =>
    `<rect x="70" y="40" width="10" height="280" rx="5" fill="${C.muted}"/><rect x="560" y="40" width="10" height="280" rx="5" fill="${C.muted}"/>` +
    `<rect x="120" y="105" width="400" height="150" rx="20" fill="${C.soft}" stroke="${C.line}" stroke-width="4"/>` +
    `<circle cx="500" cy="235" r="7" fill="${C.line}" opacity="0.5"/>` +
    coveredTop(150, 180, 330, 78) +
    `<rect x="290" y="132" width="90" height="96" rx="14" fill="${C.sandSoft}" stroke="${C.sand}" stroke-width="3"/>`,
  visual: 'Top-down view of a raised washing table inside a screened area. The deceased is a smooth, fully sheeted form; a second sand-coloured cloth lies across the middle (navel-to-knee region). Two vertical privacy screens at left and right. No body contours.',
});
add({
  id: 'ghusl_start_right_wudu', folder: 'ghusl/common', steps: ['ghusl.start_right_wudu'], status: 'pending_verification',
  caption: L('Ka bilow dhinaca midig iyo xubnaha weysada.', 'ابدأ بالميامن ومواضع الوضوء.', 'Begin with the right side and the places of wudu.'),
  alt: L('Sawir sare: meyd daboolan oo dhinaciisa midig la muujiyay, tilmaamo yaryar oo xubnaha weysada ah, iyo fallaar muujinaysa bilowga.',
    'منظر علوي: ميت مغطى مع إبراز جانبه الأيمن وعلامات صغيرة لمواضع الوضوء وسهم يبيّن البداية.',
    'Top view: a covered form with its right side highlighted, small markers at the places of wudu, and an arrow showing where to begin.'),
  draw: () =>
    coveredTop(140, 170, 370, 92) +
    // Deceased lies on the back, head at left: their right side faces the viewer's bottom.
    `<clipPath id="body"><circle cx="178.6" cy="170" r="38.6"/><rect x="190.2" y="124" width="319.8" height="92" rx="38.3"/></clipPath>` +
    `<rect x="140" y="170" width="370" height="46" fill="${C.mid}" opacity="0.45" clip-path="url(#body)"/>` +
    `<circle cx="178" cy="170" r="9" fill="${C.sand}"/><circle cx="300" cy="222" r="9" fill="${C.sand}"/><circle cx="300" cy="118" r="9" fill="${C.sand}"/>` +
    `<circle cx="500" cy="196" r="9" fill="${C.sand}"/><circle cx="500" cy="144" r="9" fill="${C.sand}"/>` +
    arrow(240, 300, 300, 236),
  visual: 'Top-down covered form, head to the left, lying on its back. The deceased\'s right half (towards the viewer\'s bottom edge) is tinted green. Small sand dots mark the face, hands and feet (places of wudu). One arrow points to the right side as the starting point.',
  note: 'Check orientation: with the head at left and the deceased on the back, the deceased\'s right side is the lower half of the image.',
});
add({
  id: 'ghusl_odd_washes', folder: 'ghusl/common', steps: ['ghusl.odd_washes'], status: 'pending_verification',
  caption: L('Biyo, sidir iyo kaafuur. Maydh tiro kisi ah: saddex, shan ama in ka badan.',
    'ماء وسدر وكافور، والغسل وترًا: ثلاثًا أو خمسًا أو أكثر.',
    'Water, sidr and camphor. Wash an odd number of times: three, five or more.'),
  alt: L('Weel biyo ah, baaquli caleen sidir ah, weel yar oo kaafuur ah, iyo laba saf oo dhibco ah: saddex iyo shan.',
    'إبريق ماء ووعاء أوراق سدر وإناء صغير للكافور، وصفّان من النقاط: ثلاث وخمس.',
    'A water jug, a bowl of sidr leaves, a small jar of camphor, and two rows of dots: three and five.'),
  draw: () =>
    // jug
    `<path d="M120 120 h70 l10 30 v95 a20 20 0 0 1 -20 20 h-50 a20 20 0 0 1 -20 -20 v-95 z" fill="${C.waterSoft}" stroke="${C.water}" stroke-width="4"/>` +
    `<path d="M200 160 q35 10 20 50" fill="none" stroke="${C.water}" stroke-width="5"/>` +
    `<rect x="118" y="190" width="84" height="70" rx="12" fill="${C.water}" opacity="0.35"/>` +
    // sidr bowl
    `<path d="M260 205 h140 a70 50 0 0 1 -140 0 z" fill="${C.soft}" stroke="${C.line}" stroke-width="4"/>` +
    [0, 1, 2, 3, 4].map((i) => `<ellipse cx="${290 + i * 20}" cy="${198 - (i % 2) * 8}" rx="14" ry="7" fill="${C.mid}" transform="rotate(${-20 + i * 10} ${290 + i * 20} ${198 - (i % 2) * 8})"/>`).join('') +
    // camphor jar
    `<rect x="450" y="180" width="70" height="80" rx="12" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/><rect x="458" y="165" width="54" height="20" rx="6" fill="${C.sand}"/>` +
    `<circle cx="475" cy="225" r="6" fill="${C.muted}"/><circle cx="492" cy="235" r="5" fill="${C.muted}"/><circle cx="485" cy="215" r="4" fill="${C.muted}"/>` +
    dots(232, 312, 3) + dots(352, 312, 5),
  visual: 'Equipment still life on a soft background: a water jug (left), a shallow bowl of green sidr (lote) leaves (centre), a small white jar of camphor (right). Beneath: a row of three dots and a row of five dots to represent odd numbers of washes.',
});
add({
  id: 'ghusl_female_hair', folder: 'ghusl/female', steps: ['ghusl.female_hair'], status: 'pending_verification',
  caption: L('Timaha haweeneyda saddex tidcood ayaa loo tidcaa, gadaasheedana la dhigaa.',
    'يُضفر شعر المرأة ثلاثة قرون ويُلقى خلفها.',
    'A woman\'s hair is braided into three braids and placed behind her.'),
  alt: L('Calaamad madax oo aan weji lahayn iyo saddex tidcood oo gadaal u dhacaya.',
    'رسم رمزي لرأس بلا ملامح وثلاث ضفائر خلفه.',
    'A symbolic head with no features and three braids falling behind it.'),
  draw: () =>
    `<circle cx="320" cy="110" r="56" fill="${C.soft}" stroke="${C.line}" stroke-width="4"/>` +
    [-38, 0, 38].map((dx) =>
      Array.from({ length: 6 }, (_, i) =>
        `<ellipse cx="${320 + dx + (i % 2 ? 5 : -5)}" cy="${168 + i * 26}" rx="11" ry="15" fill="${C.sand}" opacity="${0.95 - i * 0.08}"/>`).join('')).join('') +
    dots(298, 335, 3, 3, 7, 22, C.sand),
  visual: 'Back view of a symbolic head (plain circle, no features). Three braids of equal length fall downward behind it, drawn as chains of small sand-coloured ovals. Three dots below reinforce "three braids".',
});

// KAFAN ------------------------------------------------------------------
add({
  id: 'kafan_minimum', folder: 'kafan/common', steps: ['kafan.minimum'], status: 'pending_verification',
  caption: L('Ugu yaraan: hal maro oo jidhka oo dhan qarisa.', 'أقل الكفن: ثوب واحد يستر جميع البدن.', 'The minimum: one cloth covering the whole body.'),
  alt: L('Maro hal ah oo la fidiyay iyo meyd daboolan oo dushiisa saaran, kadib fallaar iyo meydka oo gebi ahaanba lagu duudduubay.',
    'ثوب واحد مبسوط عليه ميت مغطى، ثم سهم، ثم الميت ملفوف بالكامل.',
    'One spread cloth with a covered form on it, an arrow, then the form fully wrapped.'),
  draw: () =>
    `<rect x="40" y="70" width="250" height="220" rx="16" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    coveredTop(70, 180, 190, 56, C.soft, C.line) +
    arrow(305, 180, 360, 180) +
    coveredTop(385, 180, 220, 74),
  visual: 'Two panels: (1) a single large white sheet spread flat with a covered form lying on it; (2) after an arrow, the same form completely wrapped in the one sheet. No ties, no body shape.',
});
add({
  id: 'kafan_white', folder: 'kafan/common', steps: ['kafan.white'], status: 'pending_verification',
  caption: L('Kafanka waxaa la jecel yahay inuu noqdo maro cad oo nadiif ah.', 'يُستحب أن يكون الكفن أبيض نظيفًا.', 'A white, clean cloth is recommended.'),
  alt: L('Marooyin cad oo laablaaban oo is dul saaran.', 'أثواب بيضاء مطوية بعضها فوق بعض.', 'A stack of folded white cloths.'),
  draw: () =>
    [0, 1, 2].map((i) => `<rect x="${200 + i * 8}" y="${230 - i * 46}" width="${240 - i * 16}" height="40" rx="10" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>`).join('') +
    `<line x1="210" y1="250" x2="430" y2="250" stroke="${C.soft}" stroke-width="3"/>`,
  visual: 'A neat stack of three folded white cloths on a soft green background; clean outlines only.',
});
add({
  id: 'kafan_male', folder: 'kafan/male', steps: ['kafan.male'], status: 'pending_verification',
  caption: L('Ninka waxaa lagu duudduubaa saddex maro oo cad.', 'يُلفّ الرجل في ثلاث لفائف بيض.', 'A man is wrapped in three white sheets.'),
  alt: L('Saddex maro oo is dul fidsan iyo meyd daboolan oo dushooda saaran, saddex dhibcood, kadib meydka oo la duudduubay.',
    'ثلاث لفائف مبسوطة بعضها فوق بعض عليها ميت مغطى، وثلاث نقاط، ثم الميت ملفوفًا.',
    'Three sheets spread one over another with a covered form on top, three dots, then the wrapped form.'),
  draw: () =>
    [0, 1, 2].map((i) => `<rect x="${40 + i * 12}" y="${60 + i * 12}" width="${250 - i * 24}" height="${230 - i * 24}" rx="14" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>`).join('') +
    coveredTop(85, 175, 160, 50, C.soft, C.line) +
    dots(143, 320, 3) +
    arrow(305, 175, 360, 175) +
    coveredTop(385, 175, 220, 74),
  visual: 'Three white sheets layered with slight offsets (showing three edges), a covered form lying on top; three dots underneath. Arrow to the right, then the form fully wrapped. No shirt, no turban.',
});
add({
  id: 'kafan_female', folder: 'kafan/female', steps: ['kafan.female'], status: 'draft',
  caption: L('Shan maro: maro hoose, qamiis, khimaar iyo laba maro oo lagu duudduubo (xadiisku waa daciif).',
    'خمسة أثواب: إزار وقميص وخمار ولفافتان (الحديث ضعيف).',
    'Five pieces: lower wrap, shirt, head covering and two wrapping sheets (the hadith is weak).'),
  alt: L('Shan maro oo kala dhigan: maro hoose, qamiis, khimaar iyo laba maro waaweyn, iyo shan dhibcood.',
    'خمس قطع مصفوفة: إزار وقميص وخمار ولفافتان كبيرتان، وخمس نقاط.',
    'Five pieces laid out separately: a lower wrap, a shirt, a head covering and two large sheets, with five dots.'),
  draw: () =>
    // two wrappers
    `<rect x="40" y="60" width="170" height="230" rx="14" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    `<rect x="230" y="60" width="170" height="230" rx="14" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    // qamis
    `<path d="M440 70 l40 -10 l40 10 l40 25 l-18 30 l-22 -12 v100 h-80 v-100 l-22 12 l-18 -30 z" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    // khimar
    `<path d="M440 255 q40 -55 80 0 q-40 20 -80 0 z" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    // izar
    `<rect x="535" y="230" width="70" height="55" rx="8" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
    dots(276, 325, 5),
  visual: 'Flat lay of five separate white pieces: two large rectangular wrapping sheets (left), a simple long shirt (qamis, top right), a head covering (khimar, rounded shape) and a lower wrap (izar, small rectangle). Five dots beneath.',
  note: 'Underlying step is DRAFT (Abu Dawud 3157 is da\'if). Do not approve the illustration before the step.',
});
add({
  id: 'kafan_perfume', folder: 'kafan/common', steps: ['kafan.perfume'], status: 'pending_verification',
  caption: L('Kaafuur iyo barfuun ayaa la mariyaa, marka laga reebo qofka ihraamka ku dhintay.',
    'يُطيَّب الميت بالكافور والطيب، إلا المحرم.',
    'Camphor and perfume are applied, except for a person who died in ihram.'),
  alt: L('Weel kaafuur ah iyo dhalo barfuun oo dhibic u daadinaysa maro cad.',
    'إناء كافور وقارورة طيب تقطر على ثوب أبيض.',
    'A camphor jar and a perfume bottle dripping onto a white cloth.'),
  draw: () =>
    `<rect x="150" y="150" width="80" height="90" rx="12" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/><rect x="158" y="134" width="64" height="22" rx="6" fill="${C.sand}"/>` +
    `<rect x="300" y="120" width="56" height="90" rx="20" fill="${C.sandSoft}" stroke="${C.sand}" stroke-width="4"/><rect x="316" y="98" width="24" height="26" rx="5" fill="${C.sand}"/>` +
    `<path d="M328 225 q-8 14 0 22 q8 -8 0 -22 z" fill="${C.sand}"/>` +
    `<rect x="250" y="262" width="240" height="44" rx="12" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>`,
  visual: 'A small white camphor jar and a sand-coloured perfume bottle; a single drop falls onto a folded white cloth below.',
});

// PRAYER -----------------------------------------------------------------
const prayerLayout = (imamX) =>
  qibla(320, 38) + arrow(320, 75, 320, 56) +
  `<rect x="150" y="95" width="340" height="80" rx="16" fill="${C.soft}" stroke="${C.line}" stroke-width="3"/>` +
  coveredTop(170, 135, 300, 56) +
  `<line x1="${imamX}" y1="180" x2="${imamX}" y2="208" stroke="${C.line}" stroke-width="3" stroke-dasharray="5 5"/>` +
  personTop(imamX, 225, C.line, 15) +
  [0, 1].map((row) => [0, 1, 2, 3, 4, 5].map((i) => personTop(185 + i * 54, 280 + row * 44)).join('')).join('');
add({
  id: 'janazah_position_male', folder: 'prayer', steps: ['janazah.position.male'], status: 'pending_verification',
  caption: L('Imaamku wuxuu ka istaagaa madaxa ninka; jamaacadu waxay ka dambeeyaan iyagoo qibladda u jeeda.',
    'يقف الإمام عند رأس الرجل، والمصلّون خلفه مستقبلين القبلة.',
    'The imam stands level with the man\'s head; the congregation stands behind, facing the qiblah.'),
  alt: L('Sawir sare: qibladda xagga sare, meyd daboolan oo hor yaal, imaamka oo la siman madaxa, iyo laba saf oo jamaaco ah gadaashiisa.',
    'منظر علوي: القبلة في الأعلى، والميت المغطى أمام الإمام، والإمام بمحاذاة الرأس، وصفّان خلفه.',
    'Top view: qiblah at the top, the covered deceased in front, the imam level with the head, and two rows behind him.'),
  draw: () => prayerLayout(200),
  visual: 'Top-down plan. Qiblah marker (Kaaba glyph) at the top centre with an arrow. Below it, the bier with a covered form lying horizontally, head at the left. The imam (dark dot) stands directly behind the bier aligned with the head end (dashed guide line). Two rows of congregation dots behind the imam.',
});
add({
  id: 'janazah_position_female', folder: 'prayer', steps: ['janazah.position.female'], status: 'pending_verification',
  caption: L('Imaamku wuxuu ka istaagaa dhexda haweeneyda; jamaacadu waxay ka dambeeyaan iyagoo qibladda u jeeda.',
    'يقف الإمام عند وسط المرأة، والمصلّون خلفه مستقبلين القبلة.',
    'The imam stands level with the woman\'s middle; the congregation stands behind, facing the qiblah.'),
  alt: L('Sawir sare: qibladda xagga sare, meyd daboolan oo hor yaal, imaamka oo la siman dhexda, iyo laba saf oo jamaaco ah.',
    'منظر علوي: القبلة في الأعلى، والميت المغطى أمام الإمام، والإمام بمحاذاة الوسط، وصفّان خلفه.',
    'Top view: qiblah at the top, the covered deceased in front, the imam level with the middle, and two rows behind him.'),
  draw: () => prayerLayout(320),
  visual: 'Same plan as the male version, but the imam is aligned with the middle of the covered form.',
  note: 'Shows the majority/hadith position. The schools differ (Hanafi: chest for both; Maliki: shoulders for a woman) — the step lists these differences.',
});
const takbir = (n) => () =>
  person(150, 250, 1.6, C.line) +
  `<line x1="230" y1="180" x2="230" y2="180" stroke="none"/>` +
  [0, 1, 2, 3].map((i) => {
    const x = 290 + i * 80, done = i < n - 1, cur = i === n - 1;
    return `<circle cx="${x}" cy="180" r="${cur ? 28 : 20}" fill="${cur ? C.line : done ? C.mid : 'none'}" stroke="${C.line}" stroke-width="4"/>` +
      (i < 3 ? `<line x1="${x + (cur ? 30 : 22)}" y1="180" x2="${x + 80 - 22}" y2="180" stroke="${C.muted}" stroke-width="3"/>` : '');
  }).join('');
const takbirText = [
  [L('Takbiirta 1aad: Faatixada.', 'التكبيرة الأولى: الفاتحة.', '1st takbir: al-Fatihah.'), 'takbir1'],
  [L('Takbiirta 2aad: salawaadka Nebiga (scw).', 'التكبيرة الثانية: الصلاة على النبي ﷺ.', '2nd takbir: blessings on the Prophet ﷺ.'), 'takbir2'],
  [L('Takbiirta 3aad: ducada meydka.', 'التكبيرة الثالثة: الدعاء للميت.', '3rd takbir: supplication for the deceased.'), 'takbir3'],
  [L('Takbiirta 4aad ka dibna salaanta.', 'التكبيرة الرابعة ثم التسليم.', '4th takbir, then the taslim.'), 'takbir4'],
];
takbirText.forEach(([cap, key], i) => add({
  id: `janazah_${key}`, folder: 'prayer', steps: [`janazah.${key}`],
  status: i === 1 || i === 2 ? 'draft' : 'pending_verification',
  caption: cap,
  alt: L(`Qof taagan iyo afar goobood; goobada ${i + 1}aad ayaa la muujiyay.`,
    `شخص قائم وأربع دوائر، والدائرة رقم ${i + 1} مُبرزة.`,
    `A standing figure and four circles; circle ${i + 1} is highlighted.`),
  draw: takbir(i + 1),
  visual: `A simple standing figure (no face) at left; to the right, four circles in a row representing the four takbirs. Circle ${i + 1} is large and filled, earlier ones lightly filled, later ones outlined. No rukuʿ or sujud shown.`,
  note: i === 1 || i === 2 ? 'Underlying step is DRAFT (placement after this takbir lacks a checked source).' : undefined,
}));

// BURIAL -----------------------------------------------------------------
add({
  id: 'burial_follow', folder: 'burial', steps: ['burial.follow'], status: 'pending_verification',
  caption: L('Janaasada waa la qaadaa, waana la raacaa ilaa la aaso.', 'تُحمل الجنازة وتُتبع حتى تُدفن.', 'The bier is carried and followed until the burial.'),
  alt: L('Afar qof oo qaadaya naxash ay saaran tahay meyd daboolan, iyo fallaar hore u socota.',
    'أربعة أشخاص يحملون نعشًا عليه ميت مغطى، وسهم إلى الأمام.',
    'Four figures carrying a bier with a covered form, and an arrow pointing forward.'),
  draw: () =>
    `<rect x="150" y="152" width="340" height="16" rx="8" fill="${C.earthDark}"/>` +
    coveredSide(175, 130, 290, 40) +
    [190, 270, 370, 450].map((x) => person(x, 250, 1.25, C.line)).join('') +
    ground(286) + arrow(500, 320, 590, 320),
  visual: 'Side view: four abstract figures (no faces) carry a bier on their shoulders; on the bier lies a covered form. A ground line beneath and an arrow showing forward movement.',
});
const graveSection = (inner = '') =>
  `<rect x="0" y="120" width="${W}" height="${H - 120}" fill="${C.earth}" opacity="0.55"/>` + ground(120, 0, W) + inner;
add({
  id: 'burial_grave', folder: 'burial', steps: ['burial.grave'], status: 'pending_verification',
  caption: L('Lalaxda (god dhinaca qibladda) ayaa ka fiican shaqqa (god dhexda) haddii carradu oggolaato.',
    'اللحد أفضل من الشق إذا كانت الأرض صلبة.',
    'A lahd (niche on the qiblah side) is better than a shaqq (central trench) where the soil allows.'),
  alt: L('Laba qaybood oo qabri ah: bidix lalax leh god dhinaca qibladda, midig shaqq dhexda ah.',
    'مقطعان لقبرين: اليسار لحد بتجويف جهة القبلة، واليمين شق في الوسط.',
    'Two grave cross-sections: left a lahd with a niche on the qiblah side, right a central shaqq trench.'),
  draw: () =>
    graveSection(
      // lahd (preferred) — qiblah to the left
      `<path d="M120 120 v190 h110 v-190 z" fill="${C.bg}"/>` +
      `<path d="M120 250 h-60 a28 28 0 0 0 0 60 h60 z" fill="${C.soft}" stroke="${C.line}" stroke-width="4"/>` +
      `<rect x="120" y="120" width="110" height="190" fill="none" stroke="${C.line}" stroke-width="4"/>` +
      qibla(60, 70, 0.9) + arrow(110, 70, 82, 70) +
      // shaqq — muted
      `<path d="M400 120 v190 h150 v-190 z" fill="${C.bg}" opacity="0.8"/>` +
      `<rect x="452" y="250" width="46" height="60" fill="${C.muted}" opacity="0.6"/>` +
      `<rect x="400" y="120" width="150" height="190" fill="none" stroke="${C.muted}" stroke-width="4"/>`),
  visual: 'Cross-section of earth with two graves. Left (highlighted, green outlines): a deep pit with a side niche (lahd) cut into the qiblah wall; a Kaaba glyph and arrow at top-left show the qiblah side. Right (muted grey): a pit with a narrow central trench (shaqq).',
});
const lowering = (screen) => () =>
  graveSection(
    `<path d="M170 120 v180 h300 v-180 z" fill="${C.bg}"/><rect x="170" y="120" width="300" height="180" fill="none" stroke="${C.line}" stroke-width="4"/>` +
    coveredSide(220, 150, 220, 44) +
    arrow(540, 60, 450, 140) +
    (screen
      ? `<rect x="150" y="40" width="340" height="22" rx="8" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="3" stroke-dasharray="10 6"/>` +
        person(130, 110, 0.9, C.mid) + person(510, 110, 0.9, C.mid)
      : ''));
add({
  id: 'burial_lowering_male', folder: 'burial', steps: ['burial.lowering.male'], status: 'pending_verification',
  caption: L('Meydka waxaa qabriga la geliyaa dhinaca lugaha.', 'يُدخل الميت القبر من جهة رجليه.', 'The deceased is brought into the grave from the foot end.'),
  alt: L('Qaybta qabriga: meyd daboolan oo la dejinayo, fallaar ka imanaysa dhinaca lugaha.',
    'مقطع قبر: ميت مغطى يُنزَل، وسهم من جهة الرجلين.',
    'Grave cross-section: a covered form being lowered, with an arrow coming from the foot end.'),
  draw: lowering(false),
  visual: 'Cross-section of an open grave. A covered form (head end at left, marked by a faint dashed circle) is being lowered; an arrow enters from the upper right (foot end).',
});
add({
  id: 'burial_lowering_female', folder: 'burial', steps: ['burial.lowering.female'], status: 'pending_verification',
  caption: L('Marka haweeneyda la dejinayo, qabriga maro ayaa lagu daboolaa.', 'يُستر القبر بثوب عند إدخال المرأة.', 'The grave is screened with a cloth while a woman is lowered.'),
  alt: L('Qaybta qabriga: meyd daboolan oo la dejinayo, maro dusha ka fidsan oo laba qof hayaan.',
    'مقطع قبر: ميت مغطى يُنزَل، وثوب مبسوط فوقه يمسكه شخصان.',
    'Grave cross-section: a covered form being lowered, a cloth held above the grave by two figures.'),
  draw: lowering(true),
  visual: 'Same as the male lowering diagram, plus a white cloth stretched horizontally above the grave, held at each end by an abstract figure, screening the grave.',
});
add({
  id: 'burial_placing', folder: 'burial', steps: ['burial.placing'], status: 'pending_verification',
  caption: L('Meydka waxaa lagu dhigaa dhinaciisa midig isagoo qibladda u jeeda, lalaxdana leben ayaa lagu xiraa.',
    'يوضع الميت على جنبه الأيمن مستقبل القبلة، ثم يُنصب اللبن على اللحد.',
    'The deceased is laid on the right side facing the qiblah, then the niche is closed with bricks.'),
  alt: L('Qaybta qabriga oo dhinaca lugaha laga eegayo: meyd daboolan oo lalaxda ku jira, fallaar u jeedda qibladda, iyo leben xiraya.',
    'مقطع قبر من جهة الرجلين: ميت مغطى داخل اللحد، وسهم نحو القبلة، ولبن يسد اللحد.',
    'Grave cross-section seen from the foot end: a covered form inside the niche, an arrow towards the qiblah, and bricks closing the niche.'),
  draw: () =>
    graveSection(
      `<path d="M260 120 v190 h120 v-190 z" fill="${C.bg}"/><rect x="260" y="120" width="120" height="190" fill="none" stroke="${C.line}" stroke-width="4"/>` +
      `<path d="M260 230 h-110 a40 40 0 0 0 0 80 h110 z" fill="${C.soft}" stroke="${C.line}" stroke-width="4"/>` +
      `<ellipse cx="200" cy="278" rx="52" ry="26" fill="${C.cloth}" stroke="${C.clothLine}" stroke-width="4"/>` +
      `<circle cx="168" cy="270" r="14" fill="none" stroke="${C.clothLine}" stroke-width="2" stroke-dasharray="4 4"/>` +
      [0, 1, 2].map((i) => `<rect x="${262 + i * 4}" y="${236 + i * 24}" width="18" height="22" rx="3" fill="${C.sand}" transform="rotate(-12 ${270 + i * 4} ${247 + i * 24})"/>`).join('') +
      qibla(70, 70, 0.9) + arrow(150, 250, 90, 250)),
  visual: 'Cross-section seen from the foot end: a pit with a lahd niche on the left (qiblah) side. Inside, a covered oval form lies on its right side, oriented towards the qiblah (arrow and Kaaba glyph). Sand-coloured unbaked bricks lean to close the niche.',
  note: 'Check: "right side facing qiblah" in a cross-section is symbolic; reviewer to confirm the orientation reads correctly.',
});
add({
  id: 'burial_soil', folder: 'burial', steps: ['burial.soil'], status: 'pending_verification',
  caption: L('Saddex sacab oo carro ah ayaa la shubaa, dhinaca madaxa.', 'تُحثى ثلاث حثيات من قِبَل الرأس.', 'Three handfuls of soil are scattered from the head side.'),
  alt: L('Sawir sare: qabri, saddex fallaarood oo carro ah oo ka imanaya dhinaca madaxa, iyo saddex dhibcood.',
    'منظر علوي: قبر، وثلاثة أسهم للتراب من جهة الرأس، وثلاث نقاط.',
    'Top view: a grave, three soil arrows coming from the head side, and three dots.'),
  draw: () =>
    `<rect x="210" y="110" width="330" height="140" rx="14" fill="${C.earth}" opacity="0.6" stroke="${C.earthDark}" stroke-width="4"/>` +
    coveredTop(235, 180, 280, 60, C.cloth, C.clothLine) +
    [140, 180, 220].map((y) => `<circle cx="120" cy="${y}" r="14" fill="${C.earthDark}"/>` + arrow(140, y, 200, y)).join('') +
    dots(98, 300, 3, 3, 7, 22, C.earthDark),
  visual: 'Top-down view of a grave containing a covered form (head at left). Three small soil mounds with arrows approach from the head side. Three dots below.',
});
add({
  id: 'burial_grave_shape', folder: 'burial', steps: ['burial.grave_shape'], status: 'pending_verification',
  caption: L('Qabriga waxaa laga kor qaadaa qiyaas taako; lama dhiso. Qaabka (kuus ama siman) waa lagu kala duwan yahay.',
    'يُرفع القبر قدر شبر ولا يُبنى عليه، واختُلف في تسنيمه أو تسطيحه.',
    'The grave is raised about a hand-span and not built over; scholars differ on humped or flat.'),
  alt: L('Laba qabri oo dhinaca laga eegayo: mid kuus ah iyo mid siman, labaduba qiyaas taako ah.',
    'قبران من الجانب: مسنَّم ومسطَّح، وكلاهما بارتفاع شبر.',
    'Two graves from the side: one humped and one flat, both about a hand-span high.'),
  draw: () =>
    ground(250) +
    `<path d="M80 250 q120 -70 240 0 z" fill="${C.earth}" stroke="${C.earthDark}" stroke-width="4"/>` +
    `<rect x="380" y="214" width="200" height="36" rx="6" fill="${C.earth}" stroke="${C.earthDark}" stroke-width="4"/>` +
    // hand-span measure
    `<line x1="345" y1="250" x2="345" y2="214" stroke="${C.line}" stroke-width="3"/>` +
    `<line x1="337" y1="214" x2="353" y2="214" stroke="${C.line}" stroke-width="3"/><line x1="337" y1="250" x2="353" y2="250" stroke="${C.line}" stroke-width="3"/>` +
    `<path d="M330 205 l15 -14 l15 14" fill="none" stroke="${C.line}" stroke-width="2.5"/>`,
  visual: 'Side view at ground level: left a gently humped (musannam) mound, right a flat (musattah) mound, both about one hand-span high, with a small height bracket between them. No buildings, plaster or markers.',
  note: 'Both shapes are shown because the schools differ (majority humped, Shafi\'i flat).',
});

// ---------- prompts (for future raster production) ----------
const STYLE = 'clean minimal educational flat vector illustration, soft neutral mint background (#F1F7F4), deep green outlines (#1E5A4C), white cloth, muted sand accents (#B08D57), consistent perspective, no text, no shadows, generous whitespace, respectful Islamic funeral guidance';
const NEGATIVE = 'face, facial features, skin, nudity, exposed body, awrah, body contours under cloth, blood, injury, wound, gore, realistic photo, photorealistic, corpse, horror, dramatic lighting, heavy shadows, gradients, decoration, text, letters, watermark, logo, crosses, candles, flowers wreath, coffin lid, tombstone carving';

// ---------- write outputs ----------
const runtime = [];
const full = [];
for (const it of items) {
  const rel = `${ASSET_DIR}/${it.folder}/${it.id}.svg`;
  const abs = path.join(ROOT, rel);
  fs.mkdirSync(path.dirname(abs), { recursive: true });
  const content = svg(it.draw());
  fs.writeFileSync(abs, content);
  const bytes = Buffer.byteLength(content);
  const entry = { id: it.id, file: rel, step_ids: it.steps, caption: it.caption, alt: it.alt, status: it.status };
  runtime.push(entry);
  full.push({
    ...entry,
    format: 'svg', dimensions: `${W}x${H} (16:9)`, size_bytes: bytes,
    visual_description: it.visual,
    prompt: `${STYLE}. ${it.visual}`,
    negative_prompt: NEGATIVE,
    raster_recommendation: { format: 'webp', dimensions: '1600x900', max_kb: 120 },
    review: { status: it.status, reviewers: [], note: it.note ?? null },
    license: 'Original work created for this project (generated vector code). No third-party images.',
    created: DATE,
  });
}
fs.writeFileSync(path.join(ROOT, ASSET_DIR, 'illustrations.json'),
  JSON.stringify({ schema_version: 1, illustrations: runtime }, null, 2) + '\n');
fs.writeFileSync(path.join(ROOT, 'ASSET_MANIFEST.json'),
  JSON.stringify({
    schema_version: 1, generated: DATE, generator: 'tool/illustrations/generate.js',
    style: { palette: C, canvas: `${W}x${H}`, global_prompt: STYLE, global_negative_prompt: NEGATIVE },
    illustrations: full,
  }, null, 2) + '\n');

// prompts markdown
let md = `# Illustration Prompts — Hagidda Janaasada\n\n> Generated by \`tool/illustrations/generate.js\` on ${DATE}. These prompts are for **future raster artwork** (e.g. by a commissioned illustrator or an image model). The app currently ships the symbolic SVG diagrams described here. **No raster image has been generated.**\n\n## Global style prompt\n\n\`\`\`\n${STYLE}\n\`\`\`\n\n## Global negative prompt\n\n\`\`\`\n${NEGATIVE}\n\`\`\`\n\n**Output:** WebP, 1600×900 (16:9), ≤ 120 KB, saved next to the SVG with the same id.\n\n`;
for (const f of full) {
  md += `## ${f.id}\n\n- **Steps:** ${f.step_ids.join(', ')}\n- **File (current SVG):** \`${f.file}\`\n- **Review status:** \`${f.status}\`${f.review.note ? `\n- **Reviewer note:** ${f.review.note}` : ''}\n\n**Prompt**\n\n\`\`\`\n${f.prompt}\n\`\`\`\n\n**Captions**\n- SO: ${f.caption.so}\n- AR: ${f.caption.ar}\n- EN: ${f.caption.en}\n\n**Accessibility (EN):** ${f.alt.en}\n\n`;
}
fs.writeFileSync(path.join(ROOT, 'ILLUSTRATION_PROMPTS.md'), md);

const total = full.reduce((s, f) => s + f.size_bytes, 0);
console.log(`illustrations=${full.length} total_bytes=${total} max=${Math.max(...full.map((f) => f.size_bytes))}`);
