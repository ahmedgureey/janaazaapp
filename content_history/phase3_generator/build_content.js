// One-time generator for assets/content/*.json (Phase 3).
// Arabic hadith wording is copied verbatim from sunnah.com pages as reported by
// the verification step; Qur'an text is read from Quran.com API responses.
// After generation, the JSON files are the source of truth.
const fs = require('fs');
const path = require('path');

const SCRATCH = __dirname;
const OUT = process.argv[2];
const DATE = '2026-11-26';
const VERSION = '2026.11.26-1';

const quran = (key) => {
  const f = path.join(SCRATCH, 'quran_api', `imlaei_${key.replace(':', '_')}.json`);
  return JSON.parse(fs.readFileSync(f, 'utf8')).verses[0].text_imlaei;
};

// ---------- references ----------
const SN = (c, n) => `https://sunnah.com/${c}:${n}`;
const B = (n) => ({ source_id: 'bukhari', reference: String(n), url: SN('bukhari', n), authenticity: 'sahih', checked_online: true });
const M = (n) => ({ source_id: 'muslim', reference: String(n), url: SN('muslim', n), authenticity: 'sahih', checked_online: true });
const AD = (n, a, g = 'al-Albani') => ({ source_id: 'abudawud', reference: String(n), url: SN('abudawud', n), authenticity: a, grader: g, checked_online: true });
const TI = (n, a, g = 'Darussalam') => ({ source_id: 'tirmidhi', reference: String(n), url: SN('tirmidhi', n), authenticity: a, grader: g, checked_online: true });
const NS = (n, a, g = 'Darussalam') => ({ source_id: 'nasai', reference: String(n), url: SN('nasai', n), authenticity: a, grader: g, checked_online: true });
const IM = (n, a, g = 'Darussalam') => ({ source_id: 'ibnmajah', reference: String(n), url: SN('ibnmajah', n), authenticity: a, grader: g, checked_online: true });
const Q = (k) => ({ source_id: 'quran', reference: k, url: `https://quran.com/${k.replace(':', '/')}`, authenticity: 'quran', checked_online: true });
const BIDAYAT = { source_id: 'bidayat', reference: 'Kitab Ahkam al-Mayyit', url: 'https://ar.wikisource.org/wiki/%D8%A8%D8%AF%D8%A7%D9%8A%D8%A9_%D8%A7%D9%84%D9%85%D8%AC%D8%AA%D9%87%D8%AF_-_%D9%83%D8%AA%D8%A7%D8%A8_%D8%A3%D8%AD%D9%83%D8%A7%D9%85_%D8%A7%D9%84%D9%85%D9%8A%D8%AA', checked_online: true };
const IFTA = (n) => ({ source_id: 'daralifta', reference: `Fatwa ${n}`, url: `https://www.dar-alifta.org/ar/fatwa/details/${n}`, checked_online: true });
const IQA = (n) => ({ source_id: 'islamqa', reference: `Answer ${n}`, url: `https://islamqa.info/ar/answers/${n}`, checked_online: true });
const DORAR = (n) => ({ source_id: 'dorar', reference: `Feqhia ${n}`, url: `https://dorar.net/feqhia/${n}`, checked_online: false });

const T = (so, ar, en) => ({ so, ar, en });
const op = (school, so, ar, en) => ({ school, opinion: T(so, ar, en) });
const ver = (status, notes) => ({ status, reviewers: [], notes });
const PENDING = 'pending_verification';

let steps = [];
const step = (o) => steps.push({
  illustration_id: o.illustration_id ?? `${o.id.replace(/\./g, '_')}`,
  content_version: 1,
  last_updated: DATE,
  ...o,
});

// ================= PREPARATION =================
step({
  id: 'preparation.talqin', category: 'preparation', step_number: 1, gender: 'both',
  title: T('Ku xusuusi kalimada shahaadada', 'تلقين المحتضر الشهادة', 'Prompt the dying person with the shahadah'),
  description: T(
    'Marka qofku geeriyoodo, si deggan ugu xusuusi "Laa ilaaha illallaah" si uu u yiraahdo. Ha ku cadaadin, hana ku celcelin si uu u dhibsado.',
    'يُلقَّن المحتضر كلمة التوحيد «لا إله إلا الله» برفق ليقولها، من غير إلحاح يُضجره.',
    'Gently prompt the dying person to say "La ilaha illallah", without pressing or repeating it in a way that distresses them.'),
  original_text: 'لَقِّنُوا مَوْتَاكُمْ لاَ إِلَهَ إِلاَّ اللَّهُ',
  classification: 'mustahabb',
  sources: [M('916a')],
  verification: ver(PENDING, 'Classification (mustahabb) and the advice not to press the dying person need scholar confirmation.'),
});
step({
  id: 'preparation.close_eyes', category: 'preparation', step_number: 2, gender: 'both',
  title: T('Indhaha u dabool meydka, una ducee', 'إغماض عينيه والدعاء له', 'Close the eyes and pray for the deceased'),
  description: T(
    'Marka uu dhinto, indhaha u dabool meydka. Joogayaashu waxay ku hadlaan oo kaliya wax khayr ah, waayo malaa\'igtu "aamiin" ayay ku dhahaan waxa la yiraahdo. Ugu duceey denbi dhaaf iyo naxariis.',
    'إذا مات أُغمضت عيناه، ولا يقول الحاضرون إلا خيرًا فإن الملائكة يؤمّنون على ما يقولون، ويُدعى له بالمغفرة والرحمة.',
    'When death occurs, close the eyes. Those present should say only good words, since the angels say "amin" to what is said, and pray for the deceased\'s forgiveness and mercy.'),
  original_text: 'إِنَّ الرُّوحَ إِذَا قُبِضَ تَبِعَهُ الْبَصَرُ',
  classification: 'sunnah',
  sources: [M('920a')],
  verification: ver(PENDING),
});
step({
  id: 'preparation.cover_body', category: 'preparation', step_number: 3, gender: 'both',
  title: T('Meydka ku dabool maro', 'تغطية الميت بثوب', 'Cover the body with a cloth'),
  description: T(
    'Jidhka meydka oo dhan ku dabool maro nadiif ah ilaa laga maydhayo.',
    'يُغطّى بدن الميت كله بثوب إلى أن يُغسَّل.',
    'Cover the whole body with a clean cloth until it is washed.'),
  classification: 'mustahabb',
  sources: [B(5814), M('942a')],
  verification: ver(PENDING, 'Hadith reports that the Prophet\'s body was covered with a hibarah cloth; the general recommendation is derived — confirm wording.'),
});
step({
  id: 'preparation.istirja', category: 'preparation', step_number: 4, gender: 'both',
  title: T('Samir oo dheh "Innaa lillaahi…"', 'الصبر والاسترجاع', 'Be patient and say "Inna lillahi…"'),
  description: T(
    'Musiibada waxaa lagu qaabilaa samir iyo in la yiraahdo "Innaa lillaahi wa innaa ilayhi raajicuun" iyo ducada la xiriirta (eeg Ducooyinka).',
    'تُستقبل المصيبة بالصبر وقول «إنا لله وإنا إليه راجعون» والدعاء الوارد (انظر الأدعية).',
    'Meet the loss with patience and say "Inna lillahi wa inna ilayhi raji\'un" with the related supplication (see Duas).'),
  original_text: quran('2:156'),
  classification: 'mustahabb',
  sources: [Q('2:156'), M('918a')],
  verification: ver(PENDING),
});
step({
  id: 'preparation.hasten', category: 'preparation', step_number: 5, gender: 'both',
  title: T('Dedeji diyaarinta janaasada', 'الإسراع بتجهيز الجنازة', 'Hasten the funeral'),
  description: T(
    'Waxaa la dedejiyaa diyaarinta iyo qaadista janaasada, iyadoo aan lagu degdegin si dhib leh.',
    'يُسرَع بتجهيز الجنازة وحملها، من غير عجلة تضرّ.',
    'Hasten the preparation and carrying of the funeral, without harmful haste.'),
  original_text: 'أَسْرِعُوا بِالْجِنَازَةِ، فَإِنْ تَكُ صَالِحَةً فَخَيْرٌ تُقَدِّمُونَهَا {إِلَيْهِ}، وَإِنْ يَكُ سِوَى ذَلِكَ فَشَرٌّ تَضَعُونَهُ عَنْ رِقَابِكُمْ',
  classification: 'sunnah',
  sources: [B(1315), M('944a')],
  verification: ver(PENDING, 'The hadith concerns hastening the bier; extending it to the whole preparation follows the scholars — confirm. "without harmful haste" is an editorial addition to confirm.'),
});
step({
  id: 'preparation.debts', category: 'preparation', step_number: 6, gender: 'both',
  title: T('Bixi deymaha meydka', 'قضاء دين الميت', 'Settle the deceased\'s debts'),
  description: T(
    'Deymaha meydka waa in laga bixiyaa hantidiisa sida ugu dhakhsaha badan, ka hor qaybinta dhaxalka.',
    'تُقضى ديون الميت من تركته في أسرع وقت، قبل قسمة الميراث.',
    'The deceased\'s debts should be paid from the estate as soon as possible, before the inheritance is divided.'),
  original_text: 'نَفْسُ الْمُؤْمِنِ مُعَلَّقَةٌ بِدَيْنِهِ حَتَّى يُقْضَى عَنْهُ',
  classification: 'wajib',
  sources: [TI(1079, 'hasan'), IM(2413, 'hasan')],
  verification: ver(PENDING, '"before the inheritance is divided" is based on the order in Qur\'an 4:11–12 (not yet cited/checked). Add the verse reference after review.'),
});

// ================= GHUSL =================
step({
  id: 'ghusl.ruling', category: 'ghusl', step_number: 1, gender: 'both',
  title: T('Xukunka maydhidda meydka', 'حكم غسل الميت', 'The ruling on washing the deceased'),
  description: T(
    'Maydhidda meydka muslimka ah waa waajib bulsheed (fard kifaayo) sida ay qabaan inta badan culimada: haddii qaar sameeyaan, kuwa kale dembi kama saarna. Shahiidka dagaalka ku dhinta lama maydho.',
    'غسل الميت المسلم فرض كفاية عند جمهور العلماء، إذا قام به بعضهم سقط الإثم عن الباقين. والشهيد في المعركة لا يُغسَّل.',
    'Washing a deceased Muslim is a communal obligation (fard kifayah) according to the majority of scholars: if some fulfil it, the rest are free of sin. A martyr killed in battle is not washed.'),
  classification: 'fard_kifayah',
  sources: [B(1253), B(1343)],
  differences: {
    summary: T(
      'Culimadu waxay isku raacsan yihiin in la maydho meydka, laakiin xukunkiisa way ku kala duwan yihiin.',
      'اتفق العلماء على مشروعية غسل الميت، واختلفوا في حكمه.',
      'Scholars agree that washing the deceased is prescribed, but differ on its exact ruling.'),
    opinions: [
      op('majority', 'Fard kifaayo (waajib bulsheed).', 'فرض كفاية.', 'A communal obligation (fard kifayah).'),
      op('maliki', 'Waxaa jira aragti caan ah oo leh waa sunno kifaayo; aragtida kale waa fard kifaayo.', 'في المذهب قول مشهور بأنه سنة على الكفاية، وقول بأنه فرض كفاية.', 'A well-known view holds it is a communal sunnah; another view holds it is a communal obligation.'),
    ],
    sources: [BIDAYAT, DORAR(1924)],
  },
  verification: ver(PENDING, 'Martyr exception: Bukhari 1343 (not washed, not prayed over). Prayer over martyrs is disputed — see janazah notes.'),
});
step({
  id: 'ghusl.who_washes.male', category: 'ghusl', step_number: 2, gender: 'male',
  title: T('Yaa maydha ninka?', 'من يغسّل الرجل؟', 'Who washes a man?'),
  description: T(
    'Ninka waxaa maydha rag. Xaaskiisu way maydhi kartaa ninkeeda.',
    'يغسّل الرجلَ الرجالُ، ويجوز للزوجة أن تغسّل زوجها.',
    'A man is washed by men. A wife may wash her husband.'),
  classification: 'mubah',
  sources: [AD(3141, 'hasan'), IM(1464, 'hasan')],
  differences: {
    summary: T('In xaasku maydho ninkeeda waa la isku raacsan yahay.', 'تغسيل الزوجة زوجها جائز باتفاق.', 'A wife washing her husband is agreed upon.'),
    opinions: [],
    sources: [BIDAYAT],
  },
  verification: ver('draft', 'Original Arabic wording intentionally omitted until copied verbatim from abudawud:3141 (only number, grade and meaning were checked).'),
});
step({
  id: 'ghusl.who_washes.female', category: 'ghusl', step_number: 2, gender: 'female',
  title: T('Yaa maydha haweeneyda?', 'من يغسّل المرأة؟', 'Who washes a woman?'),
  description: T(
    'Haweeneyda waxaa maydha dumar. Nebigu (scw) wuxuu dumarka u sheegay sida loo maydho gabadhiisa. In ninku maydho xaaskiisa culimadu way ku kala duwan yihiin.',
    'تغسّل المرأةَ النساءُ، وقد علّم النبي ﷺ النساء كيف يغسّلن ابنته. واختلف العلماء في تغسيل الزوج زوجته.',
    'A woman is washed by women; the Prophet ﷺ instructed women how to wash his daughter. Scholars differ on whether a husband may wash his wife.'),
  classification: 'mubah',
  sources: [B(1253)],
  differences: {
    summary: T('Ninku ma maydhi karaa xaaskiisa?', 'هل يغسّل الزوج زوجته؟', 'May a husband wash his wife?'),
    opinions: [
      op('majority', 'Waa bannaan yahay.', 'يجوز.', 'Permitted.'),
      op('hanafi', 'Abuu Xaniifa: lama oggola, waayo geeridu waxay la mid tahay furriin.', 'قال أبو حنيفة: لا يجوز، لأن الموت عنده كالفرقة.', 'Abu Hanifa: not permitted, since death ends the marriage bond in his view.'),
    ],
    sources: [BIDAYAT, IM(1465, 'daif')],
  },
  verification: ver(PENDING, 'Ibn Majah 1465 (husband washing wife) is graded da\'if by Darussalam — listed only under differences, not as proof.'),
});
step({
  id: 'ghusl.privacy', category: 'ghusl', step_number: 3, gender: 'both',
  title: T('Asturnaanta iyo naxariista', 'الستر والرفق بالميت', 'Privacy and gentleness'),
  description: T(
    'Cawrada meydka waa la asturaa inta lagu jiro maydhidda, waxaana la maamulaa si tartiib ah oo xushmad leh. Lafta meydka in la jebiyo waxay la mid tahay in la jebiyo isagoo nool.',
    'تُستر عورة الميت أثناء الغسل، ويُعامَل برفق واحترام، فإن كسر عظم الميت ككسره حيًّا.',
    'The deceased\'s private parts are kept covered during washing, and the body is handled gently and respectfully: breaking the bone of a dead person is like breaking it while alive.'),
  original_text: 'كَسْرُ عَظْمِ الْمَيِّتِ كَكَسْرِهِ حَيًّا',
  classification: 'wajib',
  sources: [AD(3207, 'sahih'), IM(1616, 'hasan')],
  verification: ver('draft', 'Covering the awrah: no checked source yet. Abu Dawud 3140 (Ali, thigh) is graded da\'if jiddan and must NOT be used as proof. Needs a fiqh reference. Classification "wajib" applies to covering the awrah — confirm.'),
});
step({
  id: 'ghusl.start_right_wudu', category: 'ghusl', step_number: 4, gender: 'both',
  title: T('Ka bilow dhinaca midig iyo xubnaha weysada', 'البدء بالميامن ومواضع الوضوء', 'Begin with the right side and the places of wudu'),
  description: T(
    'Maydhidda waxaa laga bilaabaa dhinaca midig iyo xubnaha weysada.',
    'يُبدأ في الغسل بالميامن ومواضع الوضوء.',
    'Begin the washing with the right side and the parts washed in wudu.'),
  original_text: 'ابْدَأْنَ بِمَيَامِنِهَا وَمَوَاضِعِ الْوُضُوءِ مِنْهَا',
  classification: 'sunnah',
  sources: [B(1255), B(167)],
  differences: {
    summary: T('Weysada meydka culimadu way ku kala duwan yihiin.', 'اختلفت النقول في توضئة الميت.', 'Reports differ on performing wudu for the deceased.'),
    opinions: [
      op('majority', 'Waa la jecel yahay (mustaxab).', 'مستحب.', 'Recommended.'),
      op('other', 'Ibnu Rushd wuxuu Abuu Xaniifa ka soo weriyay "meydka weyso lama siiyo", Maalikna "haddii la weyseeyo waa wanaag".', 'نقل ابن رشد عن أبي حنيفة: «لا يوضأ الميت»، وعن مالك: «إن وضئ فحسن».', 'Ibn Rushd reports Abu Hanifa: "the deceased is not given wudu", and Malik: "if given wudu, it is good".'),
    ],
    sources: [BIDAYAT, IQA(155043)],
  },
  verification: ver(PENDING, 'Conflicting reports on the Hanafi position (al-Kasani: sunnah vs. Ibn Rushd\'s report). Scholar to resolve.'),
});
step({
  id: 'ghusl.odd_washes', category: 'ghusl', step_number: 5, gender: 'both',
  title: T('Maydh tiro kisi ah, biyo iyo sidir', 'الغسل وترًا بماء وسدر', 'Wash an odd number of times with water and sidr'),
  description: T(
    'Hal maydhid oo jidhka oo dhan gaarta ayaa waajib ah. Waxaa la jecel yahay in la maydho saddex, shan ama in ka badan haddii loo baahdo, tiro kisi ah, biyo iyo sidir (caleen gob), maydhidda u dambeysana kaafuur lagu daro.',
    'الواجب غسلة واحدة تعمّ البدن، ويُستحب الغسل وترًا ثلاثًا أو خمسًا أو أكثر عند الحاجة، بماء وسدر، ويُجعل في الأخيرة كافور.',
    'One wash covering the whole body is obligatory. It is recommended to wash an odd number of times — three, five or more if needed — with water and sidr (lote leaves), adding camphor to the last wash.'),
  original_text: 'اغْسِلْنَهَا ثَلاَثًا أَوْ خَمْسًا أَوْ أَكْثَرَ مِنْ ذَلِكَ إِنْ رَأَيْتُنَّ ذَلِكَ بِمَاءٍ وَسِدْرٍ وَاجْعَلْنَ فِي الآخِرَةِ كَافُورًا أَوْ شَيْئًا مِنْ كَافُورٍ فَإِذَا فَرَغْتُنَّ فَآذِنَّنِي',
  classification: 'sunnah',
  sources: [M('939a'), B(1253)],
  differences: {
    summary: T('Tirada la jecel yahay madaahibtu way ku kala duwan yihiin.', 'اختلفت المذاهب في العدد المستحب.', 'The schools differ on the recommended number.'),
    opinions: [
      op('shafii', 'Ugu yaraan saddex.', 'ثلاث على الأقل.', 'At least three.'),
      op('hanafi', 'Saddex.', 'ثلاث.', 'Three.'),
      op('hanbali', 'Kama badna toddobo.', 'لا يزاد على سبع.', 'No more than seven.'),
      op('maliki', 'Kisi, tiro go\'an ma leh.', 'وترًا من غير تحديد.', 'Odd, with no fixed number.'),
    ],
    sources: [BIDAYAT],
  },
  verification: ver(PENDING),
});
step({
  id: 'ghusl.female_hair', category: 'ghusl', step_number: 6, gender: 'female',
  title: T('Timaha haweeneyda', 'ضفر شعر المرأة', 'Braiding a woman\'s hair'),
  description: T(
    'Timaha haweeneyda waxaa loo tidcaa saddex tidcood, waxaana la dhigaa gadaasheeda.',
    'يُضفر شعر المرأة ثلاثة قرون ويُلقى خلفها.',
    'A woman\'s hair is braided into three braids and placed behind her.'),
  original_text: 'فَضَفَرْنَا شَعَرَهَا ثَلاَثَةَ قُرُونٍ وَأَلْقَيْنَاهَا خَلْفَهَا',
  classification: 'mustahabb',
  sources: [B(1263)],
  verification: ver(PENDING),
});
step({
  id: 'ghusl.special_cases', category: 'ghusl', step_number: 7, gender: 'both',
  title: T('Xaalado gaar ah: muxrim iyo shahiid', 'حالات خاصة: المحرم والشهيد', 'Special cases: pilgrim in ihram and martyr'),
  description: T(
    'Qofka ku dhinta ihraam waxaa lagu maydhaa biyo iyo sidir, lama barfuuneeyo, madaxana lama daboolo. Shahiidka dagaalka lama maydho, waxaana lagu aasaa dhiigiisa.',
    'المحرم إذا مات يُغسَّل بماء وسدر، ولا يُطيَّب ولا يُغطّى رأسه. وشهيد المعركة لا يُغسَّل ويُدفن بدمائه.',
    'A person who dies in ihram is washed with water and sidr, is not perfumed, and the head is not covered. A martyr killed in battle is not washed and is buried in his blood.'),
  original_text: 'اغْسِلُوهُ بِمَاءٍ وَسِدْرٍ، وَكَفِّنُوهُ فِي ثَوْبَيْنِ، وَلاَ تُحَنِّطُوهُ وَلاَ تُخَمِّرُوا رَأْسَهُ، فَإِنَّهُ يُبْعَثُ يَوْمَ الْقِيَامَةِ مُلَبِّيًا',
  sources: [B(1265), M('1206a'), B(1343)],
  verification: ver(PENDING, 'No single classification: these are exceptions. Martyr definition and edge cases need scholar input.'),
});

// ================= KAFAN =================
step({
  id: 'kafan.minimum', category: 'kafan', step_number: 1, gender: 'both',
  title: T('Xukunka iyo inta ugu yar ee kafanka', 'حكم الكفن وأقله', 'The ruling and the minimum shroud'),
  description: T(
    'Kafan-gelintu waa fard kifaayo. Ugu yaraan waa maro hal ah oo jidhka oo dhan qarisa. Kafanka si wanaagsan ha loo sameeyo. Haddii marada ay gaaban tahay, madaxa ayaa la daboolaa, cagahana waxaa la saaraa caws (idhkhir).',
    'تكفين الميت فرض كفاية، وأقله ثوب واحد يستر جميع البدن، ويُحسَّن الكفن. فإن ضاق الثوب غُطّي الرأس وجُعل على الرجلين إذخر.',
    'Shrouding is a communal obligation. The minimum is one garment covering the whole body, and the shroud should be made good. If the cloth is too short, cover the head and place grass (idhkhir) over the feet.'),
  original_text: 'إِذَا كَفَّنَ أَحَدُكُمْ أَخَاهُ فَلْيُحَسِّنْ كَفَنَهُ',
  classification: 'fard_kifayah',
  sources: [M(943), B(1276), M('940a')],
  differences: {
    summary: T('Inta ugu yar: hal maro oo jidhka oo dhan qarisa (fuqahada ayaa ku heshiiyay sida Daarul-Iftaa\'du sheegtay). Waxaa jirta aragti ah in qarinta cawrada ay ku filan tahay.', 'أقله ثوب يستر جميع البدن (نقلت دار الإفتاء اتفاق الفقهاء)، وفي قول عند بعض الشافعية والمالكية يكفي ستر العورة.', 'The minimum is one garment covering the whole body (Dar al-Ifta reports agreement); a view among some Shafi\'is and Malikis holds that covering the awrah suffices.'),
    opinions: [],
    sources: [IFTA(16290), DORAR(1937)],
  },
  verification: ver(PENDING),
});
step({
  id: 'kafan.white', category: 'kafan', step_number: 2, gender: 'both',
  title: T('Maro cad oo nadiif ah', 'الكفن الأبيض', 'White, clean cloth'),
  description: T(
    'Waxaa la jecel yahay in kafanku noqdo maro cad oo nadiif ah.',
    'يُستحب أن يكون الكفن أبيض نظيفًا.',
    'It is recommended that the shroud be white and clean.'),
  original_text: 'الْبَسُوا مِنْ ثِيَابِكُمُ الْبَيَاضَ فَإِنَّهَا مِنْ خَيْرِ ثِيَابِكُمْ وَكَفِّنُوا فِيهَا مَوْتَاكُمْ',
  classification: 'mustahabb',
  sources: [TI(994, 'hasan'), AD(3878, 'sahih'), IM(1472, 'hasan')],
  verification: ver(PENDING, 'original_text is the Tirmidhi 994 wording (Tirmidhi: hasan sahih).'),
});
step({
  id: 'kafan.male', category: 'kafan', step_number: 3, gender: 'male',
  title: T('Kafanka ninka: saddex maro', 'كفن الرجل: ثلاث لفائف', 'A man\'s shroud: three sheets'),
  description: T(
    'Nebiga (scw) waxaa lagu kafanay saddex maro oo cad, oo aan qamiis iyo cimaamad lahayn. Ninka waxaa lagu duudduubaa saddex maro.',
    'كُفّن النبي ﷺ في ثلاثة أثواب بيض ليس فيها قميص ولا عمامة، فيُلفّ الرجل في ثلاث لفائف.',
    'The Prophet ﷺ was shrouded in three white garments with no shirt or turban; a man is wrapped in three sheets.'),
  original_text: 'كُفِّنَ فِي ثَلاَثَةِ أَثْوَابٍ يَمَانِيَةٍ بِيضٍ سَحُولِيَّةٍ مِنْ كُرْسُفٍ، لَيْسَ فِيهِنَّ قَمِيصٌ وَلاَ عِمَامَةٌ',
  classification: 'sunnah',
  sources: [B(1264), M('941a')],
  differences: {
    summary: T('Tirada marooyinka madaahibtu way ku kala duwan yihiin.', 'اختلفت المذاهب في عدد الأثواب.', 'The schools differ on the number of pieces.'),
    opinions: [
      op('shafii', 'Saddex maro waa sunno.', 'السنة ثلاثة أثواب.', 'Three pieces are sunnah.'),
      op('hanbali', 'Saddex maro waa sunno.', 'السنة ثلاثة أثواب.', 'Three pieces are sunnah.'),
      op('hanafi', 'Ugu yaraan laba, sunnaduna waa saddex.', 'أقله ثوبان والسنة ثلاثة.', 'Minimum two; the sunnah is three.'),
      op('maliki', 'Tiro go\'an ma leh, kisi ayaa la jecel yahay.', 'لا حدّ فيه، ويُستحب الوتر.', 'No fixed number; odd numbers are preferred.'),
    ],
    sources: [BIDAYAT, IQA(98189), IFTA(16290)],
  },
  verification: ver(PENDING),
});
step({
  id: 'kafan.female', category: 'kafan', step_number: 3, gender: 'female',
  title: T('Kafanka haweeneyda: shan maro', 'كفن المرأة: خمسة أثواب', 'A woman\'s shroud: five pieces'),
  description: T(
    'Inta badan culimadu waxay jecel yihiin in haweeneyda lagu kafano shan maro: maro hoose (izaar), khimaar, qamiis iyo laba maro oo lagu duudduubo. Xadiiska arrintan ku saabsan waa daciif.',
    'استحب جمهور العلماء تكفين المرأة في خمسة أثواب: إزار وخمار وقميص ولفافتين. والحديث الوارد في ذلك ضعيف.',
    'Most scholars recommend shrouding a woman in five pieces: a lower wrap (izar), a head covering (khimar), a shirt (qamis) and two wrapping sheets. The hadith on this is graded weak.'),
  classification: 'mustahabb',
  sources: [AD(3157, 'daif')],
  differences: {
    summary: T('Madaahibtu way ku kala duwan yihiin.', 'اختلفت المذاهب.', 'The schools differ.'),
    opinions: [
      op('shafii', 'Shan maro.', 'خمسة أثواب.', 'Five pieces.'),
      op('hanbali', 'Shan maro.', 'خمسة أثواب.', 'Five pieces.'),
      op('hanafi', 'Ugu yaraan saddex, sunnaduna waa shan.', 'أقله ثلاثة والسنة خمسة.', 'Minimum three; the sunnah is five.'),
      op('maliki', 'Tiro go\'an ma leh, kisi ayaa la jecel yahay.', 'لا حدّ فيه، ويُستحب الوتر.', 'No fixed number; odd numbers are preferred.'),
    ],
    sources: [BIDAYAT, IQA(98189), IFTA(16290)],
  },
  verification: ver('draft', 'Abu Dawud 3157 (Layla bint Qanif) is graded da\'if by al-Albani. The recommendation rests on the scholars\' positions; scholar must confirm how to present this.'),
});
step({
  id: 'kafan.perfume', category: 'kafan', step_number: 4, gender: 'both',
  title: T('Barfuunka meydka', 'تطييب الميت', 'Perfuming the deceased'),
  description: T(
    'Kaafuur ayaa lagu daraa maydhidda u dambeysa, meydkana waa la barfuuneeyaa, marka laga reebo qofka ku dhintay ihraam.',
    'يُجعل الكافور في الغسلة الأخيرة ويُطيَّب الميت، إلا المحرم فلا يُطيَّب.',
    'Camphor is added to the last wash and the deceased is perfumed, except a person who died in ihram, who is not perfumed.'),
  classification: 'mustahabb',
  sources: [B(1253), B(1265)],
  verification: ver(PENDING, 'General perfuming (hanut) is inferred from the ihram exception in Bukhari 1265; confirm with scholar.'),
});

// ================= JANAZAH =================
step({
  id: 'janazah.ruling', category: 'janazah', step_number: 1, gender: 'both',
  title: T('Xukunka iyo fadliga salaadda', 'حكم صلاة الجنازة وفضلها', 'Ruling and virtue of the prayer'),
  description: T(
    'Salaadda janaasadu waa fard kifaayo. Qofka ka qayb gala ilaa lagu tukado wuxuu helaa hal qiiraad, qofka sii joogana ilaa la aaso wuxuu helaa laba qiiraad.',
    'صلاة الجنازة فرض كفاية. ومن شهدها حتى يُصلّى عليها فله قيراط، ومن شهدها حتى تُدفن فله قيراطان.',
    'The funeral prayer is a communal obligation. Whoever attends until the prayer receives one qirat of reward, and whoever stays until the burial receives two.'),
  classification: 'fard_kifayah',
  sources: [B(1325), M('945a')],
  differences: {
    summary: T('Shahiidka dagaalka ma lagu tukadaa?', 'هل يُصلّى على شهيد المعركة؟', 'Is the funeral prayer offered for a battlefield martyr?'),
    opinions: [
      op('hanafi', 'Haa, waa lagu tukadaa.', 'يُصلّى عليه.', 'Yes, he is prayed over.'),
      op('maliki', 'Maya.', 'لا يُصلّى عليه.', 'No.'),
      op('shafii', 'Maya.', 'لا يُصلّى عليه.', 'No.'),
      op('hanbali', 'Laba riwaayo; tan saxda ah waa in aan lagu tukan.', 'روايتان، أصحهما لا يُصلّى عليه.', 'Two reports; the sounder is that he is not prayed over.'),
    ],
    sources: [BIDAYAT, IQA(14012), B(1343)],
  },
  verification: ver(PENDING),
});
step({
  id: 'janazah.position.male', category: 'janazah', step_number: 2, gender: 'male',
  title: T('Meesha imaamku istaagayo: nin', 'موقف الإمام من الرجل', 'Where the imam stands: a man'),
  description: T(
    'Imaamku wuxuu ka istaagaa meydka ninka meel u dhow madaxiisa.',
    'يقف الإمام عند رأس الرجل.',
    'The imam stands level with the head of a deceased man.'),
  classification: 'sunnah',
  sources: [AD(3194, 'sahih'), TI(1034, 'hasan'), IM(1494, 'hasan')],
  differences: {
    summary: T('Meesha imaamku istaagayo waa sunno, ma aha shardi; madaahibtu way ku kala duwan yihiin.', 'موقف الإمام سنة لا شرط، واختلفت فيه المذاهب.', 'The imam\'s position is a sunnah, not a condition; the schools differ.'),
    opinions: [
      op('shafii', 'Madaxa ninka.', 'عند رأس الرجل.', 'At the man\'s head.'),
      op('hanbali', 'Madaxa ninka.', 'عند رأس الرجل.', 'At the man\'s head.'),
      op('hanafi', 'Laabta (xabadka) ninka iyo haweeneyda labadaba.', 'عند الصدر للرجل والمرأة.', 'At the chest, for both man and woman.'),
      op('maliki', 'Dhexda ninka.', 'عند وسط الرجل.', 'At the man\'s middle.'),
    ],
    sources: [IFTA(15884), IQA(162565)],
  },
  verification: ver(PENDING, 'Abu Dawud 3194 grade on page: sahih except Abu Ghalib\'s report of the reason (al-Albani).'),
});
step({
  id: 'janazah.position.female', category: 'janazah', step_number: 2, gender: 'female',
  title: T('Meesha imaamku istaagayo: haweeney', 'موقف الإمام من المرأة', 'Where the imam stands: a woman'),
  description: T(
    'Imaamku wuxuu ka istaagaa meydka haweeneyda dhexdeeda.',
    'يقف الإمام عند وسط المرأة.',
    'The imam stands level with the middle of a deceased woman.'),
  original_text: 'صَلَّيْتُ وَرَاءَ النَّبِيِّ صلى الله عليه وسلم عَلَى امْرَأَةٍ مَاتَتْ فِي نِفَاسِهَا فَقَامَ عَلَيْهَا وَسَطَهَا',
  classification: 'sunnah',
  sources: [B(1332), M('964a'), AD(3194, 'sahih')],
  differences: {
    summary: T('Meesha imaamku istaagayo waa sunno, ma aha shardi; madaahibtu way ku kala duwan yihiin.', 'موقف الإمام سنة لا شرط، واختلفت فيه المذاهب.', 'The imam\'s position is a sunnah, not a condition; the schools differ.'),
    opinions: [
      op('shafii', 'Sinta (cajiizada) haweeneyda.', 'عند عجيزة المرأة.', 'At the woman\'s hips.'),
      op('hanbali', 'Dhexda haweeneyda.', 'عند وسط المرأة.', 'At the woman\'s middle.'),
      op('hanafi', 'Laabta (xabadka) ninka iyo haweeneyda labadaba.', 'عند الصدر للرجل والمرأة.', 'At the chest, for both man and woman.'),
      op('maliki', 'Garbaha haweeneyda.', 'عند منكبي المرأة.', 'At the woman\'s shoulders.'),
    ],
    sources: [IFTA(15884), IQA(162565)],
  },
  verification: ver(PENDING),
});
step({
  id: 'janazah.takbir1', category: 'janazah', step_number: 3, gender: 'both',
  title: T('Takbiirta 1aad: Faatixada', 'التكبيرة الأولى: الفاتحة', '1st takbir: al-Fatihah'),
  description: T(
    'Salaadda janaasadu waxay leedahay afar takbiir, rukuuc iyo sujuud ma leh. Takbiirta koowaad kadib waxaa si hoose loo akhriyaa Suuratul-Faatixa.',
    'صلاة الجنازة أربع تكبيرات بلا ركوع ولا سجود، ويُقرأ بعد التكبيرة الأولى بفاتحة الكتاب سرًّا.',
    'The funeral prayer has four takbirs, with no bowing or prostration. After the first takbir, al-Fatihah is recited quietly.'),
  original_text: 'السُّنَّةُ فِي الصَّلاَةِ عَلَى الْجَنَازَةِ أَنْ يَقْرَأَ فِي التَّكْبِيرَةِ الأُولَى بِأُمِّ الْقُرْآنِ مُخَافَتَةً ثُمَّ يُكَبِّرَ ثَلاَثًا وَالتَّسْلِيمُ عِنْدَ الآخِرَةِ',
  classification: 'wajib',
  sources: [NS(1989, 'sahih'), B(1335), B(1245), M('951a')],
  differences: {
    summary: T('Akhrinta Faatixada iyo kor u qaadista gacmaha madaahibtu way ku kala duwan yihiin. Afarta takbiir waa aragtida afarta madhab.', 'اختلفت المذاهب في قراءة الفاتحة ورفع اليدين، والتكبيرات الأربع قول المذاهب الأربعة.', 'The schools differ on reciting al-Fatihah and on raising the hands. Four takbirs is the position of the four schools.'),
    opinions: [
      op('shafii', 'Faatixadu waa fard. Gacmaha waa la qaadaa takbiir kasta.', 'الفاتحة فرض، وترفع اليدان مع كل تكبيرة.', 'Al-Fatihah is obligatory; hands are raised with every takbir.'),
      op('hanbali', 'Faatixadu waa fard. Gacmaha waa la qaadaa takbiir kasta.', 'الفاتحة فرض، وترفع اليدان مع كل تكبيرة.', 'Al-Fatihah is obligatory; hands are raised with every takbir.'),
      op('hanafi', 'Akhris lama qorin; haddii loo akhriyo nimad ducadeed ama ammaan waa bannaan. Gacmaha waxaa la qaadaa takbiirta koowaad oo kaliya (aragtida dhaqanka).', 'لا قراءة مقررة، ولا بأس بقراءتها بنية الدعاء أو الثناء. وترفع اليدان في الأولى فقط (ظاهر الرواية).', 'No recitation is prescribed; reciting it as supplication or praise is acceptable. Hands raised at the first takbir only (zahir al-riwayah).'),
      op('maliki', 'Imaam Maalik wuxuu yiri ma aha camalka Madiina. Gacmaha: aragtida la doorbiday waa takbiirta koowaad oo kaliya.', 'قال مالك: ليس ذلك بمعمول به بالمدينة. ورفع اليدين: الراجح في الأولى فقط.', 'Malik said it is not the practice of Madinah. Hands: the preferred view is the first takbir only.'),
    ],
    sources: [BIDAYAT, IQA(72221), IFTA(21677), DORAR(1968)],
  },
  verification: ver(PENDING, 'Classification "wajib" reflects only the Shafi\'i/Hanbali view — present with differences. Maliki "makruh" claim was NOT verified and is intentionally omitted.'),
});
step({
  id: 'janazah.takbir2', category: 'janazah', step_number: 4, gender: 'both',
  title: T('Takbiirta 2aad: salli Nebiga (scw)', 'التكبيرة الثانية: الصلاة على النبي ﷺ', '2nd takbir: blessings on the Prophet ﷺ'),
  description: T(
    'Takbiirta labaad kadib waxaa la yiraahdaa salaadda Nebiga (salawaadka Ibraahiimiyada).',
    'يُصلّى على النبي ﷺ بعد التكبيرة الثانية (الصلاة الإبراهيمية).',
    'After the second takbir, send blessings on the Prophet ﷺ (the Ibrahimiyyah wording).'),
  original_text: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ، وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
  classification: 'sunnah',
  sources: [B(3370)],
  verification: ver('draft', 'Bukhari 3370 gives the wording of the salah upon the Prophet in general, not specifically in the funeral prayer. A checked source for placing it after the 2nd takbir is still needed (e.g. a fuller Abu Umamah narration outside the six books). Classification not verified.'),
});
step({
  id: 'janazah.takbir3', category: 'janazah', step_number: 5, gender: 'both',
  title: T('Takbiirta 3aad: u duceey meydka', 'التكبيرة الثالثة: الدعاء للميت', '3rd takbir: pray for the deceased'),
  description: T(
    'Takbiirta saddexaad kadib waxaa loo duceeyaa meydka, si daacad ah. Ducooyinka Nebiga (scw) laga soo weriyay waxaa laga helayaa qaybta Ducooyinka.',
    'يُدعى للميت بعد التكبيرة الثالثة بإخلاص، والأدعية المأثورة في قسم الأدعية.',
    'After the third takbir, pray sincerely for the deceased. The supplications reported from the Prophet ﷺ are in the Duas section.'),
  classification: 'wajib',
  sources: [M('963a'), AD(3201, 'sahih'), IM(1498, 'hasan')],
  verification: ver('draft', 'The hadiths give the wording of the dua; its placement after the 3rd takbir and its classification as wajib (rukn per Shafi\'i/Hanbali) need a checked fiqh source.'),
});
step({
  id: 'janazah.takbir4', category: 'janazah', step_number: 6, gender: 'both',
  title: T('Takbiirta 4aad iyo salaanta', 'التكبيرة الرابعة والتسليم', '4th takbir and the taslim'),
  description: T(
    'Takbiirta afraad kadib waa la salaamaa. Hal salaan oo midig ah waa ansax sida ay culimadu isku raaceen.',
    'بعد التكبيرة الرابعة يُسلَّم، والتسليمة الواحدة تجزئ بالإجماع.',
    'After the fourth takbir, give the taslim. One taslim to the right is valid by consensus.'),
  classification: 'wajib',
  sources: [NS(1989, 'sahih')],
  differences: {
    summary: T('Hal salaan mise laba?', 'تسليمة أم تسليمتان؟', 'One taslim or two?'),
    opinions: [
      op('hanafi', 'Laba salaan.', 'تسليمتان.', 'Two.'),
      op('shafii', 'Tan koowaad waa waajib; laba ayaa ah aragtida saxsan.', 'الأولى واجبة، والأصح تسليمتان.', 'The first is obligatory; two is the sounder view.'),
      op('hanbali', 'Hal salaan ayaa sunno ah.', 'السنة تسليمة واحدة.', 'One taslim is the sunnah.'),
      op('maliki', 'Hal salaan (aragtida inta badan).', 'تسليمة واحدة على المشهور.', 'One (the prevailing view).'),
    ],
    sources: [BIDAYAT, IQA(245030), IFTA(12565)],
  },
  verification: ver(PENDING, 'Consensus that one taslim suffices is reported from Ibn al-Mundhir (via the research sources) — confirm.'),
});
step({
  id: 'janazah.child', category: 'janazah', step_number: 7, gender: 'both',
  title: T('Salaadda ilmaha yar', 'الصلاة على الطفل', 'Praying over a child'),
  description: T(
    'Ilmaha yar sidoo kale waa lagu tukadaa. Al-Xasan al-Basri wuxuu yiri: waxaa lagu akhriyaa Faatixada, waxaana la yiraahdaa ducada qaybta Ducooyinka ku jirta.',
    'يُصلّى على الطفل كذلك. قال الحسن البصري: يُقرأ عليه بفاتحة الكتاب ويُدعى بالدعاء المذكور في قسم الأدعية.',
    'A child is also prayed over. Al-Hasan al-Basri said: recite al-Fatihah over the child and say the supplication given in the Duas section.'),
  original_text: 'وَقَالَ الْحَسَنُ يَقْرَأُ عَلَى الطِّفْلِ بِفَاتِحَةِ الْكِتَابِ وَيَقُولُ اللَّهُمَّ اجْعَلْهُ لَنَا فَرَطًا وَسَلَفًا وَأَجْرًا',
  classification: 'mustahabb',
  sources: [{ source_id: 'bukhari', reference: "Kitab al-Jana'iz, bab 65 (mu'allaq)", url: 'https://sunnah.com/bukhari/23', authenticity: 'athar', grader: 'statement of al-Hasan al-Basri', checked_online: true }],
  verification: ver('draft', 'This is a saying of al-Hasan al-Basri (athar), quoted without chain in Bukhari — not a hadith of the Prophet. Rulings for miscarried/stillborn infants are not covered and need scholar input.'),
});

// ================= BURIAL =================
step({
  id: 'burial.follow', category: 'burial', step_number: 1, gender: 'both',
  title: T('Raacidda janaasada', 'اتباع الجنازة', 'Following the funeral'),
  description: T(
    'Ragga waxaa loo jecel yahay inay raacaan janaasada ilaa la aaso. Dumarka waa laga reebay raacidda janaasada, laakiin lagama adkayn; culimadu way ku kala duwan yihiin xukunkeeda.',
    'يُستحب للرجال اتباع الجنازة حتى تُدفن. ونُهيت النساء عن اتباع الجنائز ولم يُعزم عليهن، واختلف العلماء في حكمه.',
    'Men are encouraged to follow the funeral until the burial. Women were forbidden from following funerals, but it was not made strict on them; scholars differ on the ruling.'),
  original_text: 'نُهِينَا عَنِ اتِّبَاعِ الْجَنَائِزِ، وَلَمْ يُعْزَمْ عَلَيْنَا',
  classification: 'mustahabb',
  sources: [B(1325), B(1278), M('938a')],
  differences: {
    summary: T('Dumarka raacidda janaasada:', 'اتباع النساء للجنائز:', 'Women following the funeral:'),
    opinions: [
      op('shafii', 'Waa makruuh, ma aha xaaraan.', 'مكروه غير محرم.', 'Disliked, not forbidden.'),
      op('hanbali', 'Waa makruuh.', 'مكروه.', 'Disliked.'),
      op('hanafi', 'Waa karaahiyo tahriim (mamnuuc).', 'مكروه تحريمًا.', 'Prohibitively disliked.'),
      op('maliki', 'Haweeney waayeel ah waa u bannaan tahay; gabar da\'yar waa u bannaan tahay haddii fitno laga baqayn, gaar ahaan qaraabada dhow; waa xaaraan haddii fitno laga baqo.', 'تجوز للمتجالّة مطلقًا، وللشابة إن لم تُخش الفتنة لا سيما في القريب، وتحرم إن خيفت الفتنة.', 'Permitted for an elderly woman; for a young woman where no fitnah is feared, especially for close relatives; forbidden where fitnah is feared.'),
    ],
    sources: [IFTA(13809), DORAR(1986)],
  },
  verification: ver(PENDING),
});
step({
  id: 'burial.grave', category: 'burial', step_number: 2, gender: 'both',
  title: T('Qodista qabriga iyo lalaxda', 'حفر القبر واللحد', 'Digging the grave and the lahd'),
  description: T(
    'Qabriga waa la qotomiyaa, waa la ballaariyaa, si wanaagsanna waa loo qodaa. Lalaxda (god dhinaca qibladda laga qodo) ayaa ka fiican shaqqa (god dhexda laga qodo) haddii carradu oggolaato.',
    'يُحفر القبر ويُعمَّق ويُوسَّع ويُحسَّن، واللحد أفضل من الشق إذا كانت الأرض صلبة.',
    'The grave is dug deep, wide and well. A lahd (a niche dug into the qiblah side) is better than a shaqq (a trench in the middle) where the soil allows.'),
  original_text: 'الْحَدُوا لِي لَحْدًا وَانْصِبُوا عَلَىَّ اللَّبِنَ نَصْبًا كَمَا صُنِعَ بِرَسُولِ اللَّهِ صلى الله عليه وسلم',
  classification: 'sunnah',
  sources: [M(966), NS(2010, 'sahih'), AD(3215, 'sahih'), AD(3208, 'sahih')],
  differences: {
    summary: T('Lalaxdu guud ahaan way ka fiican tahay, sida la isku raacsan yahay; shaqqa waa la oggol yahay carro jilicsan ama baahi.', 'اللحد أفضل من حيث الجملة باتفاق، ويجوز الشق في الأرض الرخوة أو للحاجة.', 'The lahd is better in general by agreement; the shaqq is acceptable in soft soil or when needed.'),
    opinions: [],
    sources: [DORAR(2017)],
  },
  verification: ver(PENDING, '"The lahd is for us…": only Abu Dawud 3208 is graded sahih (al-Albani); Tirmidhi 1045, Nasa\'i 2009 and Ibn Majah 1554 are graded da\'if. "Deep" (Nasa\'i 2010) and "wide" (Abu Dawud 3215) are from different narrations.'),
});
step({
  id: 'burial.lowering.male', category: 'burial', step_number: 3, gender: 'male',
  title: T('Dejinta meydka qabriga', 'إدخال الميت القبر', 'Lowering the deceased into the grave'),
  description: T(
    'Meydka waxaa qabriga la geliyaa dhinaca lugaha qabriga, waxaana dejiya rag.',
    'يُدخل الميت القبر من جهة رجلي القبر، ويتولى ذلك الرجال.',
    'The deceased is brought into the grave from the foot end, and men carry this out.'),
  classification: 'sunnah',
  sources: [AD(3211, 'sahih')],
  verification: ver(PENDING, '"men carry this out" needs a checked source for men; Bukhari 1285 concerns a woman.'),
});
step({
  id: 'burial.lowering.female', category: 'burial', step_number: 3, gender: 'female',
  title: T('Dejinta haweeneyda qabriga', 'إدخال المرأة القبر', 'Lowering a woman into the grave'),
  description: T(
    'Haweeneyda waxaa qabriga dejiya rag. Gabadha Nebiga (scw) waxaa qabriga u degay Abuu Dalxa ka dib markii Nebigu weydiiyay cid aan xalay galmo samayn. Waxaa la jecel yahay in qabriga maro lagu daboolo marka haweeneyda la dejinayo.',
    'يُدخل المرأةَ قبرَها الرجالُ، وقد نزل أبو طلحة في قبر ابنة النبي ﷺ بعد أن سأل: هل فيكم من أحد لم يقارف الليلة؟ ويُستحب ستر القبر بثوب عند إدخال المرأة.',
    'Men lower a woman into the grave. Abu Talhah went down into the grave of the Prophet\'s daughter after the Prophet ﷺ asked who had not had relations the previous night. It is recommended to screen the grave with a cloth while a woman is lowered.'),
  classification: 'mustahabb',
  sources: [B(1285), B(1342), AD(3211, 'sahih')],
  differences: {
    summary: T('Daboolidda qabriga haweeneyda waa la jecel yahay iyadoo aan khilaaf la ogeyn. Ninka:', 'ستر قبر المرأة مستحب بلا خلاف يُعلم. وأما الرجل:', 'Screening a woman\'s grave is recommended with no known disagreement. For a man:'),
    opinions: [
      op('shafii', 'Ninka iyo haweeneyda labadaba waa la jecel yahay.', 'يُستحب للرجل والمرأة.', 'Recommended for both men and women.'),
      op('majority', 'Abuu Xaniifa, Maalik iyo Axmed: haweeneyda oo kaliya.', 'أبو حنيفة ومالك وأحمد: للمرأة فقط.', 'Abu Hanifa, Malik and Ahmad: for women only.'),
    ],
    sources: [IQA(105817), IFTA(12419)],
  },
  verification: ver(PENDING, 'Preference for a mahram/husband to lower a woman is not yet sourced — scholar question.'),
});
step({
  id: 'burial.placing', category: 'burial', step_number: 4, gender: 'both',
  title: T('Dhigista meydka iyo waxa la yiraahdo', 'وضع الميت في لحده وما يقال', 'Placing the deceased and what to say'),
  description: T(
    'Marka meydka la dhigayo waxaa la yiraahdaa: "Bismillaahi wa calaa sunnati rasuulillaah". Meydka waxaa la dhigaa dhinaciisa midig isagoo qibladda u jeeda, kadibna lalaxda waxaa lagu xiraa leben.',
    'يقول من يضع الميت: «بسم الله وعلى سنة رسول الله»، ويوضع على جنبه الأيمن مستقبل القبلة، ثم يُنصب عليه اللبن.',
    'When placing the deceased, say "Bismillahi wa \'ala sunnati rasulillah". The deceased is laid on the right side facing the qiblah, then the lahd is closed with unbaked bricks.'),
  original_text: 'بِسْمِ اللَّهِ وَعَلَى سُنَّةِ رَسُولِ اللَّهِ صلى الله عليه وسلم',
  classification: 'sunnah',
  sources: [AD(3213, 'sahih'), TI(1046, 'sahih'), IM(1550, 'sahih'), M(966)],
  differences: {
    summary: T('U jeedinta qibladda iyo dhinaca midig:', 'استقبال القبلة والجنب الأيمن:', 'Facing the qiblah and lying on the right side:'),
    opinions: [
      op('shafii', 'U jeedinta qibladda waa waajib.', 'استقبال القبلة واجب.', 'Facing the qiblah is obligatory.'),
      op('hanbali', 'U jeedinta qibladda waa waajib (aragtida saxda).', 'واجب على الصحيح.', 'Obligatory (the sound view).'),
      op('hanafi', 'Waa waajib sida al-Xaskafi sheegay; qaar kale waxay yiraahdeen waa sunno.', 'واجب عند الحصكفي، وفي التحفة سنة.', 'Obligatory per al-Haskafi; another text calls it sunnah.'),
      op('maliki', 'Waa la jecel yahay.', 'مستحب.', 'Recommended.'),
      op('other', 'Dhinaca midig ku dhigiddu waa la jecel yahay afarta madhab.', 'وضعه على جنبه الأيمن مستحب عند المذاهب الأربعة.', 'Laying on the right side is recommended in all four schools.'),
    ],
    sources: [IFTA(16699)],
  },
  verification: ver(PENDING, 'Wording differs between narrations: Tirmidhi adds «وَبِاللَّهِ» and gives «مِلَّةِ»; Ibn Majah has «مِلَّةِ» and a variant with «وَفِي سَبِيلِ اللَّهِ».'),
});
step({
  id: 'burial.soil', category: 'burial', step_number: 5, gender: 'both',
  title: T('Saddex sacab oo carro ah', 'حثو التراب ثلاثًا', 'Three handfuls of soil'),
  description: T(
    'Waxaa la jecel yahay in qabriga lagu shubo saddex sacab oo carro ah, dhinaca madaxa.',
    'يُستحب أن يُحثى على القبر ثلاث حثيات من قِبَل الرأس.',
    'It is recommended to scatter three handfuls of soil into the grave from the head side.'),
  classification: 'mustahabb',
  sources: [IM(1565, 'hasan')],
  verification: ver(PENDING),
});
step({
  id: 'burial.grave_shape', category: 'burial', step_number: 6, gender: 'both',
  title: T('Qaabka qabriga', 'صفة القبر بعد الدفن', 'The shape of the grave'),
  description: T(
    'Qabriga waxaa laga kor qaadaa dhulka qiyaas taako (shibir), lama dhiso, lama sibideeyo, lagumana fadhiisto. Qabriyada aadka u sarreeya waa la siman jiray.',
    'يُرفع القبر عن الأرض قدر شبر، ولا يُبنى عليه ولا يُجصَّص ولا يُقعد عليه، وكانت القبور المشرفة تُسوّى.',
    'The grave is raised about a hand-span above the ground. It is not built over, plastered or sat on; graves raised high were levelled.'),
  original_text: 'نَهَى رَسُولُ اللَّهِ صلى الله عليه وسلم أَنْ يُجَصَّصَ الْقَبْرُ وَأَنْ يُقْعَدَ عَلَيْهِ وَأَنْ يُبْنَى عَلَيْهِ',
  classification: 'haram',
  sources: [M('970a'), M('969a'), B('1390b'), { source_id: 'bulugh', reference: '578', url: 'https://sunnah.com/bulugh:578', authenticity: 'sahih', grader: 'Ibn Hibban (as cited)', checked_online: true }],
  differences: {
    summary: T('Kor u qaadista qiyaas taako waa la isku raacsan yahay afarta madhab. Qaabka:', 'رفع القبر قدر شبر متفق عليه في المذاهب الأربعة. وأما صفته:', 'Raising the grave about a hand-span is agreed by the four schools. As for its shape:'),
    opinions: [
      op('majority', 'Xanafi, Maaliki iyo Xanbali: qaab kuus ah (musannam) ayaa ka fiican.', 'الحنفية والمالكية والحنابلة: التسنيم أفضل.', 'Hanafi, Maliki and Hanbali: a humped (musannam) shape is better.'),
      op('shafii', 'Aragtida la isku halleeyo: siman (musaddax).', 'المعتمد: التسطيح.', 'Relied-upon view: flat.'),
    ],
    sources: [DORAR(2013), IQA(83133)],
  },
  verification: ver(PENDING, 'Classification "haram" applies to building over/plastering per the prohibition wording; some schools say makruh — scholar to confirm. Bulugh 578 cites al-Bayhaqi; sahih per Ibn Hibban as stated on the page.'),
});
step({
  id: 'burial.after', category: 'burial', step_number: 7, gender: 'both',
  title: T('Aaska kadib: u duceey', 'بعد الدفن: الدعاء للميت', 'After burial: pray for the deceased'),
  description: T(
    'Marka la dhammeeyo aaska, qabriga agtiisa ha la istaago, waxaana loo duceeyaa meydka denbi dhaaf iyo in Alle sugo (tathbiit), waayo hadda ayaa la weydiinayaa.',
    'إذا فُرغ من الدفن وُقف على القبر ودُعي للميت بالمغفرة والتثبيت، فإنه الآن يُسأل.',
    'When the burial is complete, stand by the grave and ask Allah to forgive the deceased and keep them firm, for they are now being questioned.'),
  original_text: 'اسْتَغْفِرُوا لأَخِيكُمْ وَسَلُوا لَهُ التَّثْبِيتَ فَإِنَّهُ الآنَ يُسْأَلُ',
  classification: 'mustahabb',
  sources: [AD(3221, 'sahih')],
  differences: {
    summary: T('Talqiinta meydka aaska kadib waa arrin lagu kala duwan yahay.', 'تلقين الميت بعد الدفن مسألة خلافية.', 'Prompting (talqin) the deceased after burial is disputed.'),
    opinions: [
      op('shafii', 'Shaaficiyada dambe waa jecel yihiin; an-Nawawi wuxuu sheegay xadiiskeedu inuu daciif yahay.', 'استحبه متأخرو الشافعية، وذكر النووي ضعف حديثه.', 'Later Shafi\'is recommend it; al-Nawawi notes its hadith is weak.'),
      op('hanbali', 'Inta badan waa jecel yihiin; Ibnu Taymiyah wuxuu u arkay bannaan oo kaliya.', 'استحبه أكثرهم، ورآه ابن تيمية مباحًا.', 'Most recommend it; Ibn Taymiyyah held it merely permissible.'),
      op('maliki', 'Maalik waxaa laga weriyay inuu karhay; qaar kale waa jeclaadeen.', 'نُقل عن مالك كراهته، واستحبه آخرون.', 'Malik is reported to have disliked it; others recommended it.'),
      op('other', 'Culimo casri ah qaarkood waxay u arkaan bidco.', 'يرى بعض المعاصرين أنه بدعة.', 'Some contemporary scholars consider it an innovation (bid\'ah).'),
    ],
    sources: [IFTA(12664), { source_id: 'binbaz', reference: 'Fatwa 4911', url: 'https://binbaz.org.sa/fatwas/4911', checked_online: true }],
  },
  verification: ver(PENDING, 'Hanafi position on talqin after burial was NOT verified and is omitted.'),
});
step({
  id: 'burial.family_food', category: 'burial', step_number: 8, gender: 'both',
  title: T('U diyaari cunto qoyska', 'صنع الطعام لأهل الميت', 'Prepare food for the family'),
  description: T(
    'Waxaa la jecel yahay in qaraabada iyo deriskuba cunto u diyaariyaan qoyska geerida ku dhacday, waayo waxaa haya wax ka mashquuliya.',
    'يُستحب أن يصنع الأقارب والجيران طعامًا لأهل الميت، فقد أتاهم ما يشغلهم.',
    'Relatives and neighbours are encouraged to prepare food for the bereaved family, as something has befallen them that keeps them occupied.'),
  classification: 'mustahabb',
  sources: [AD(3132, 'hasan'), TI(998, 'hasan'), IM(1610, 'hasan')],
  verification: ver('draft', 'Original Arabic wording intentionally omitted until copied verbatim from abudawud:3132 (only number, grade and meaning were checked).'),
});

// ================= DUAS =================
const duas = [];
const dua = (o) => duas.push({ content_version: 1, last_updated: DATE, gender: 'both', ...o });

dua({
  id: 'dua.istirja', context: 'at_death',
  title: T('Ducada musiibada', 'دعاء المصيبة', 'Supplication at a loss'),
  arabic_text: 'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ اللَّهُمَّ أْجُرْنِي فِي مُصِيبَتِي وَأَخْلِفْ لِي خَيْرًا مِنْهَا',
  translation: T(
    'Annagu Alle ayaan leenahay, xaggiisa ayaanna u noqonaynaa. Alloow igu ajar sii musiibadayda, iguna beddel wax ka khayr badan.',
    'إنا لله وإنا إليه راجعون، اللهم أجرني في مصيبتي وأخلف لي خيرًا منها.',
    'We belong to Allah and to Him we return. O Allah, reward me in my affliction and replace it for me with something better.'),
  classification: 'mustahabb',
  sources: [M('918a'), Q('2:156')],
  verification: ver(PENDING, 'Somali and English are translations of meaning by the app team — need review.'),
});
dua({
  id: 'dua.abu_salamah', context: 'at_death',
  title: T('Ducada marka indhaha la isku qabto', 'الدعاء عند إغماض الميت', 'Supplication when closing the eyes'),
  arabic_text: 'اللَّهُمَّ اغْفِرْ لأَبِي سَلَمَةَ وَارْفَعْ دَرَجَتَهُ فِي الْمَهْدِيِّينَ وَاخْلُفْهُ فِي عَقِبِهِ فِي الْغَابِرِينَ وَاغْفِرْ لَنَا وَلَهُ يَا رَبَّ الْعَالَمِينَ وَافْسَحْ لَهُ فِي قَبْرِهِ . وَنَوِّرْ لَهُ فِيهِ',
  translation: T(
    'Alloow u denbi dhaaf Abuu Salama, darajadiisana kor ugu qaad kuwa hanuunsan, ubadkiisa uga dambee kuwa haray, annaga iyo isagaba noo denbi dhaaf, Rabbiga caalamiintoow, qabrigiisana u ballaari una nuuree.',
    'اللهم اغفر لأبي سلمة وارفع درجته في المهديين، واخلفه في عقبه في الغابرين، واغفر لنا وله يا رب العالمين، وافسح له في قبره ونوّر له فيه.',
    'O Allah, forgive Abu Salamah, raise his rank among the rightly guided, be his successor for those he left behind, forgive us and him, O Lord of the worlds, widen his grave and give him light in it.'),
  classification: 'sunnah',
  sources: [M('920a')],
  note: T(
    'Nebigu (scw) wuxuu ugu duceeyay Abuu Salama magaciisa. In magaca meydka lagu beddelo culimo ha laga hubiyo.',
    'دعا النبي ﷺ لأبي سلمة باسمه، ويُراجَع أهل العلم في إبدال الاسم باسم الميت.',
    'The Prophet ﷺ prayed for Abu Salamah by name. Ask a scholar about substituting the deceased\'s name.'),
  verification: ver(PENDING),
});
dua({
  id: 'dua.janazah_awf', context: 'janazah_prayer',
  title: T('Ducada salaadda janaasada (1)', 'دعاء صلاة الجنازة (١)', 'Funeral prayer supplication (1)'),
  arabic_text: 'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ وَعَافِهِ وَاعْفُ عَنْهُ وَأَكْرِمْ نُزُلَهُ وَوَسِّعْ مُدْخَلَهُ وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ وَنَقِّهِ مِنَ الْخَطَايَا كَمَا نَقَّيْتَ الثَّوْبَ الأَبْيَضَ مِنَ الدَّنَسِ وَأَبْدِلْهُ دَارًا خَيْرًا مِنْ دَارِهِ وَأَهْلاً خَيْرًا مِنْ أَهْلِهِ وَزَوْجًا خَيْرًا مِنْ زَوْجِهِ وَأَدْخِلْهُ الْجَنَّةَ وَأَعِذْهُ مِنْ عَذَابِ الْقَبْرِ أَوْ مِنْ عَذَابِ النَّارِ',
  translation: T(
    'Alloow u denbi dhaaf, u naxariiso, caafimaad sii, cafi; sharaf u yeel martiqaadkiisa, ballaari meesha uu galayo; ku maydh biyo, baraf iyo roob-dhagax; denbiyada uga nadiifi sida maro cad wasakhda looga nadiifiyo; ugu beddel guri ka khayr badan gurigiisii, qoys ka khayr badan qoyskiisii iyo xaas ka khayr badan xaaskiisii; Jannada geli, kana magangeli cadaabka qabriga ama cadaabka naarta.',
    'اللهم اغفر له وارحمه وعافه واعف عنه، وأكرم نزله ووسّع مدخله، واغسله بالماء والثلج والبرد، ونقّه من الخطايا كما نقّيت الثوب الأبيض من الدنس، وأبدله دارًا خيرًا من داره وأهلًا خيرًا من أهله وزوجًا خيرًا من زوجه، وأدخله الجنة وأعذه من عذاب القبر أو من عذاب النار.',
    'O Allah, forgive him, have mercy on him, keep him safe and pardon him; honour his reception and widen his entry; wash him with water, snow and hail; cleanse him of sins as a white garment is cleansed of dirt; give him a home better than his home, a family better than his family and a spouse better than his spouse; admit him to Paradise and protect him from the punishment of the grave — or from the punishment of the Fire.'),
  classification: 'sunnah',
  sources: [M('963a')],
  note: T(
    'Erayada xadiisku waa lab (lahu). Haweeneyda: culimo ha laga hubiyo in loo beddelo dhedig (lahaa).',
    'ألفاظ الحديث بصيغة المذكر (له). وللمرأة: يُراجَع أهل العلم في تأنيث الضمائر (لها).',
    'The hadith wording is masculine (lahu). For a woman, ask a scholar about using the feminine forms (laha).'),
  verification: ver(PENDING),
});
dua({
  id: 'dua.janazah_general', context: 'janazah_prayer',
  title: T('Ducada salaadda janaasada (2)', 'دعاء صلاة الجنازة (٢)', 'Funeral prayer supplication (2)'),
  arabic_text: 'اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَشَاهِدِنَا وَغَائِبِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا اللَّهُمَّ مَنْ أَحْيَيْتَهُ مِنَّا فَأَحْيِهِ عَلَى الإِسْلاَمِ وَمَنْ تَوَفَّيْتَهُ مِنَّا فَتَوَفَّهُ عَلَى الإِيمَانِ اللَّهُمَّ لاَ تَحْرِمْنَا أَجْرَهُ وَلاَ تُضِلَّنَا بَعْدَهُ',
  translation: T(
    'Alloow u denbi dhaaf kuweenna nool iyo kuweenna dhintay, kuweenna jooga iyo kuweenna maqan, yaraheenna iyo waaweyneenna, raggeenna iyo dumarkeenna. Alloow qofkii aad nooleyso Islaam ku nooleey, qofkii aad oofsatana iimaan ku oofso. Alloow ha naga reebin ajarkiisa, hana na lumin isaga kadib.',
    'اللهم اغفر لحيّنا وميّتنا وشاهدنا وغائبنا وصغيرنا وكبيرنا وذكرنا وأنثانا، اللهم من أحييته منا فأحيه على الإسلام ومن توفيته منا فتوفه على الإيمان، اللهم لا تحرمنا أجره ولا تضلنا بعده.',
    'O Allah, forgive our living and our dead, those present and those absent, our young and our old, our males and our females. O Allah, whoever of us You keep alive, keep alive upon Islam, and whoever of us You take, take upon faith. O Allah, do not deprive us of his reward and do not let us go astray after him.'),
  classification: 'sunnah',
  sources: [IM(1498, 'hasan'), AD(3201, 'sahih'), TI(1024, 'sahih')],
  note: T(
    'Qoraalkan waa erayada Ibnu Maajah. Abuu Daawuud wuxuu leeyahay "iimaan" nolosha iyo "Islaam" geerida; at-Tirmidhi ma laha jumladda u dambeysa.',
    'هذا لفظ ابن ماجه. وعند أبي داود: «فأحيه على الإيمان… فتوفه على الإسلام»، وليس عند الترمذي الجملة الأخيرة.',
    'This is the wording of Ibn Majah. Abu Dawud has "faith" for life and "Islam" for death; al-Tirmidhi lacks the final sentence.'),
  verification: ver(PENDING),
});
dua({
  id: 'dua.child', context: 'janazah_prayer',
  title: T('Ducada ilmaha yar', 'الدعاء للطفل', 'Supplication for a child'),
  arabic_text: 'اللَّهُمَّ اجْعَلْهُ لَنَا فَرَطًا وَسَلَفًا وَأَجْرًا',
  translation: T(
    'Alloow ka dhig mid noo hor maray (oo noo diyaariya khayr), mid na horreeyay, iyo ajar.',
    'اللهم اجعله لنا فرطًا وسلفًا وأجرًا.',
    'O Allah, make him for us one who goes ahead, a forerunner, and a reward.'),
  classification: 'mustahabb',
  sources: [{ source_id: 'bukhari', reference: "Kitab al-Jana'iz, bab 65 (mu'allaq)", url: 'https://sunnah.com/bukhari/23', authenticity: 'athar', grader: 'statement of al-Hasan al-Basri', checked_online: true }],
  note: T(
    'Tani waa qowlka al-Xasan al-Basri, ma aha xadiis Nebiga laga soo weriyay.',
    'هذا من قول الحسن البصري، وليس حديثًا مرفوعًا.',
    'This is a saying of al-Hasan al-Basri, not a hadith of the Prophet.'),
  verification: ver('draft', 'Athar; English/Somali rendering of "farat" needs review.'),
});
dua({
  id: 'dua.burial_placing', context: 'burial',
  title: T('Marka meydka qabriga la dhigayo', 'عند وضع الميت في القبر', 'When placing the deceased in the grave'),
  arabic_text: 'بِسْمِ اللَّهِ وَعَلَى سُنَّةِ رَسُولِ اللَّهِ صلى الله عليه وسلم',
  translation: T(
    'Magaca Alle iyo sunnada Rasuulka Alle (scw) ayaan ku dhigaynaa.',
    'بسم الله وعلى سنة رسول الله ﷺ.',
    'In the name of Allah and according to the Sunnah of the Messenger of Allah ﷺ.'),
  classification: 'sunnah',
  sources: [AD(3213, 'sahih'), TI(1046, 'sahih'), IM(1550, 'sahih')],
  verification: ver(PENDING),
});
dua({
  id: 'dua.visiting_graves', context: 'visiting_graves',
  title: T('Salaanta qabuuraha', 'السلام على أهل القبور', 'Greeting the people of the graves'),
  arabic_text: 'السَّلاَمُ عَلَيْكُمْ أَهْلَ الدِّيَارِ مِنَ الْمُؤْمِنِينَ وَالْمُسْلِمِينَ وَإِنَّا إِنْ شَاءَ اللَّهُ لَلَاحِقُونَ أَسْأَلُ اللَّهَ لَنَا وَلَكُمْ الْعَافِيَةَ',
  translation: T(
    'Nabadgelyo korkiinna ha ahaato, dadka guryahan deggan ee mu\'miniinta iyo muslimiinta ah. Annaguna, haddii Alle idmo, waan idin soo raaci doonnaa. Alle ayaan u weydiinayaa annaga iyo idinkaba caafimaad.',
    'السلام عليكم أهل الديار من المؤمنين والمسلمين، وإنا إن شاء الله للاحقون، أسأل الله لنا ولكم العافية.',
    'Peace be upon you, O dwellers of these abodes among the believers and the Muslims. We will, if Allah wills, join you. I ask Allah for well-being for us and for you.'),
  classification: 'sunnah',
  sources: [M(975)],
  note: T(
    'Erayga "bikum" kuma jiro riwaayadda Muslim 975.',
    'لفظ «بكم» ليس في رواية مسلم ٩٧٥.',
    'The word "bikum" is not in the narration of Muslim 975.'),
  verification: ver(PENDING),
});
dua({
  id: 'dua.condolence', context: 'condolence',
  title: T('Tacsida', 'التعزية', 'Condolence'),
  arabic_text: 'إِنَّ لِلَّهِ مَا أَخَذَ وَلَهُ مَا أَعْطَى وَكُلٌّ عِنْدَهُ بِأَجَلٍ مُسَمًّى، فَلْتَصْبِرْ وَلْتَحْتَسِبْ',
  translation: T(
    'Alle ayaa leh wuxuu qaatay, isaga ayaana leh wuxuu bixiyay, wax walbana xaggiisa waqti cayiman ayay ku leeyihiin. Ha samirto oo ajar ha ka filato.',
    'إن لله ما أخذ وله ما أعطى، وكلٌّ عنده بأجل مسمّى، فلتصبر ولتحتسب.',
    'To Allah belongs what He took and to Him belongs what He gave, and everything has an appointed term with Him; so let her be patient and seek reward.'),
  classification: 'mustahabb',
  sources: [B(1284), M('923a')],
  note: T(
    'Nebigu (scw) wuxuu fariintan u diray gabadhiisa; "ha samirto" waxay ku socotaa iyada.',
    'أرسل النبي ﷺ بهذا إلى ابنته، فقوله «فلتصبر» خطاب لها.',
    'The Prophet ﷺ sent this message to his daughter; "let her be patient" refers to her.'),
  verification: ver(PENDING),
});

// ================= SOURCES =================
const sources = [
  { id: 'quran', type: 'quran', title: T('Qur\'aanka Kariimka', 'القرآن الكريم', 'The Holy Qur\'an'), url: 'https://quran.com' },
  { id: 'bukhari', type: 'hadith', title: T('Saxiix al-Bukhaari', 'صحيح البخاري', 'Sahih al-Bukhari'), author: 'Muhammad ibn Isma\'il al-Bukhari', url: 'https://sunnah.com/bukhari' },
  { id: 'muslim', type: 'hadith', title: T('Saxiix Muslim', 'صحيح مسلم', 'Sahih Muslim'), author: 'Muslim ibn al-Hajjaj', url: 'https://sunnah.com/muslim' },
  { id: 'abudawud', type: 'hadith', title: T('Sunan Abii Daawuud', 'سنن أبي داود', 'Sunan Abi Dawud'), author: 'Abu Dawud al-Sijistani', url: 'https://sunnah.com/abudawud' },
  { id: 'tirmidhi', type: 'hadith', title: T('Jaamic at-Tirmidhi', 'جامع الترمذي', 'Jami\' al-Tirmidhi'), author: 'Abu \'Isa al-Tirmidhi', url: 'https://sunnah.com/tirmidhi' },
  { id: 'nasai', type: 'hadith', title: T('Sunan an-Nasaa\'i', 'سنن النسائي', 'Sunan al-Nasa\'i'), author: 'Ahmad ibn Shu\'ayb al-Nasa\'i', url: 'https://sunnah.com/nasai' },
  { id: 'ibnmajah', type: 'hadith', title: T('Sunan Ibnu Maajah', 'سنن ابن ماجه', 'Sunan Ibn Majah'), author: 'Ibn Majah al-Qazwini', url: 'https://sunnah.com/ibnmajah' },
  { id: 'bulugh', type: 'hadith', title: T('Buluugh al-Maraam', 'بلوغ المرام', 'Bulugh al-Maram'), author: 'Ibn Hajar al-\'Asqalani', url: 'https://sunnah.com/bulugh' },
  { id: 'bidayat', type: 'fiqh', title: T('Bidaayat al-Mujtahid', 'بداية المجتهد ونهاية المقتصد', 'Bidayat al-Mujtahid'), author: 'Ibn Rushd', url: 'https://ar.wikisource.org' },
  { id: 'daralifta', type: 'fiqh', title: T('Daarul-Iftaa\' ee Masar (fataawo)', 'دار الإفتاء المصرية (فتاوى)', 'Dar al-Ifta al-Misriyyah (fatwas)'), url: 'https://www.dar-alifta.org' },
  { id: 'islamqa', type: 'fiqh', title: T('IslamQA (jawaabo)', 'الإسلام سؤال وجواب', 'IslamQA (answers)'), url: 'https://islamqa.info' },
  { id: 'dorar', type: 'fiqh', title: T('Al-Mawsuuca al-Fiqhiyya (ad-Durar as-Saniyya)', 'الموسوعة الفقهية (الدرر السنية)', 'Fiqh Encyclopedia (al-Durar al-Saniyyah)'), url: 'https://dorar.net/feqhia' },
  { id: 'binbaz', type: 'fiqh', title: T('Fataawaha Ibnu Baaz', 'فتاوى ابن باز', 'Fatwas of Ibn Baz'), author: 'Abd al-Aziz ibn Baz', url: 'https://binbaz.org.sa' },
];

const manifest = {
  schema_version: 2,
  content_version: VERSION,
  last_updated: DATE,
  note: 'All items are AI-researched drafts or pending scholar verification. None is verified or approved.',
};

fs.mkdirSync(OUT, { recursive: true });
const w = (f, o) => fs.writeFileSync(path.join(OUT, f), JSON.stringify(o, null, 2) + '\n');
w('manifest.json', manifest);
w('steps.json', { steps });
w('duas.json', { duas });
w('sources.json', { sources });
console.log(`steps=${steps.length} duas=${duas.length} sources=${sources.length}`);
