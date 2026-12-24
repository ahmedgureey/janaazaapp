// Facebook designs for Hage Janaazo (Somali), rendered to PNG with headless
// Edge. Uses the app's logo, colours, strings and real screenshots
// (tool/screenshots/out, made by tool/screenshots/capture_web.js).
//
//   node tool/social/build_social.js
//   → dist/social/*.png  (+ the .html each was rendered from)
const fs = require('fs');
const path = require('path');
const { spawn } = require('child_process');
const os = require('os');

const ROOT = path.resolve(__dirname, '../..');
const OUT = path.join(ROOT, 'dist/social');
const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const read = (p) => JSON.parse(fs.readFileSync(path.join(ROOT, p), 'utf8'));
const l = read('lib/l10n/app_so.arb');
const steps = read('assets/content/steps.json').steps;
const duas = read('assets/content/duas.json').duas;
const constants = fs.readFileSync(path.join(ROOT, 'lib/core/constants.dart'), 'utf8');
const phone = (constants.match(/contactPhone = '([^']+)'/) || [])[1] || '';
const url = (p) => 'file:///' + path.join(ROOT, p).split(path.sep).join('/');
const logo = url('assets/branding/app_logo.png');
const shot = (n) => url(`tool/screenshots/out/${n}.png`);
const esc = (s) => String(s ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

const BASE_CSS = `
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body { width: var(--w); height: var(--h); overflow: hidden; }
  body { font-family: 'Segoe UI', Tahoma, sans-serif; color: #fff; -webkit-font-smoothing: antialiased;
    background: radial-gradient(120% 90% at 85% 10%, #2F7A68 0%, #1E5A4C 45%, #123B32 100%); position: relative; }
  .ar { font-family: 'Traditional Arabic', 'Sakkal Majalla', serif; direction: rtl; }
  .pattern { position: absolute; inset: 0; opacity: .07;
    background-image: radial-gradient(circle at 1px 1px, #fff 1.5px, transparent 0); background-size: 34px 34px; }
  .brand { display: flex; align-items: center; gap: 18px; }
  .brand img { width: 74px; height: 74px; border-radius: 18px; box-shadow: 0 6px 18px rgba(0,0,0,.25); }
  .brand b { font-size: 34px; letter-spacing: .3px; }
  .brand span { display: block; font-size: 20px; opacity: .8; font-weight: 400; }
  .phone { border: 12px solid #0b231e; border-radius: 54px; overflow: hidden; background: #000;
    box-shadow: 0 40px 80px rgba(0,0,0,.45), 0 0 0 2px rgba(255,255,255,.08); }
  .phone img { display: block; width: 100%; }
  .chip { display: inline-flex; align-items: center; gap: 10px; background: rgba(255,255,255,.12); border: 1px solid rgba(255,255,255,.22);
    padding: 12px 20px; border-radius: 999px; font-size: 24px; font-weight: 600; }
  .chip i { width: 10px; height: 10px; border-radius: 50%; background: #E9D9B8; display: inline-block; font-style: normal; }
  .gold { color: #E9D9B8; }
  .cta { display: inline-flex; align-items: center; gap: 14px; background: #fff; color: #123B32; border-radius: 18px; padding: 16px 26px; font-size: 26px; font-weight: 700; }
  .cta small { font-weight: 500; color: #5E6A66; font-size: 20px; }
`;
const page = (w, h, body, extra = '') => `<!DOCTYPE html><html lang="so"><head><meta charset="utf-8">
<style>:root { --w: ${w}px; --h: ${h}px; } ${BASE_CSS} ${extra}</style></head><body><div class="pattern"></div>${body}</body></html>`;

const designs = [];

// 1. Square promo post.
designs.push(['01-post-hage-janaazo', 1080, 1080, page(1080, 1080, `
  <div style="position:absolute;left:72px;top:72px;right:470px">
    <div class="brand"><img src="${logo}"><div><b>${esc(l.appName)}</b><span>App af-Soomaali ah</span></div></div>
    <h1 style="font-size:70px;line-height:1.05;margin-top:70px;font-weight:800">Hagaha janaasada,<br><span class="gold">tallaabo tallaabo.</span></h1>
    <p style="font-size:27px;line-height:1.45;margin-top:28px;opacity:.9">Dhaqidda, kafanidda, salaadda iyo aaska — dhammaan hal meel, daliil iyo tixraac leh.</p>
    <div style="display:flex;flex-wrap:wrap;gap:14px;margin-top:40px">
      <span class="chip"><i></i>Bilaash</span><span class="chip"><i></i>Internet la'aan</span><span class="chip"><i></i>Rag &amp; Dumar</span>
    </div>
  </div>
  <div class="phone" style="position:absolute;right:66px;top:96px;width:372px;transform:rotate(3deg)"><img src="${shot('01_home')}"></div>
  <div style="position:absolute;left:72px;bottom:64px;display:flex;align-items:center;gap:22px">
    <div class="ar" style="font-size:44px">كُلُّ نَفْسٍ ذَائِقَةُ الْمَوْتِ</div>
    <div style="font-size:20px;opacity:.75">${esc(l.homeAyahRef)}</div>
  </div>
`)]);

// 2. Portrait "how it works" post.
const howStep = (n, t, d) => `<div style="display:flex;gap:20px;align-items:flex-start;margin-bottom:26px">
  <div style="width:56px;height:56px;border-radius:50%;background:#E9D9B8;color:#123B32;display:grid;place-items:center;font-size:28px;font-weight:800;flex:none">${n}</div>
  <div><div style="font-size:30px;font-weight:700">${t}</div><div style="font-size:23px;opacity:.85;margin-top:4px;line-height:1.4">${d}</div></div></div>`;
designs.push(['02-post-sida-uu-u-shaqeeyo', 1080, 1350, page(1080, 1350, `
  <div style="position:absolute;left:72px;top:70px;right:72px">
    <div class="brand"><img src="${logo}"><div><b>${esc(l.appName)}</b><span>${esc(l.appTagline)}</span></div></div>
    <h1 style="font-size:62px;line-height:1.08;margin-top:56px;font-weight:800">Saddex tallaabo,<br><span class="gold">hage dhammaystiran.</span></h1>
    <div style="margin-top:44px;width:520px">
      ${howStep(1, 'Dooro marxaladda', 'Marka qofku dhinto, dhaqidda, kafanidda, salaadda ama aaska.')}
      ${howStep(2, 'Dooro Rag ama Dumar', 'Tallaabooyinka iyo ducooyinka ayaa isu beddela.')}
      ${howStep(3, 'Raac tallaabooyinka', 'Sawir, sharaxaad kooban iyo daliilka aayadda ama xadiiska.')}
    </div>
  </div>
  <div class="phone" style="position:absolute;right:250px;bottom:-120px;width:330px;transform:rotate(-5deg)"><img src="${shot('02_stage')}"></div>
  <div class="phone" style="position:absolute;right:-40px;bottom:-40px;width:340px;transform:rotate(4deg)"><img src="${shot('03_step')}"></div>
  <div style="position:absolute;left:72px;bottom:70px" class="cta">${steps.length} tallaabo · ${duas.length} duco <small>· bilaash</small></div>
`)]);

// 3. Duas post (Rag | Dumar).
designs.push(['03-post-ducooyinka', 1080, 1080, page(1080, 1080, `
  <div class="phone" style="position:absolute;left:84px;top:120px;width:372px;transform:rotate(-3deg)"><img src="${shot('04_duas')}"></div>
  <div style="position:absolute;left:510px;top:150px;right:60px">
    <div class="brand"><img src="${logo}" style="width:60px;height:60px"><div><b style="font-size:28px">${esc(l.appName)}</b></div></div>
    <h1 style="font-size:52px;line-height:1.1;margin-top:54px;font-weight:800">Ducada saxda ah,<br><span class="gold">qofka saxda ah.</span></h1>
    <p style="font-size:26px;line-height:1.45;margin-top:26px;opacity:.9">Hal taabasho: <b>Rag</b> ama <b>Dumar</b> — erayada ducada ayaa isu beddela.</p>
    <div style="margin-top:34px;background:rgba(255,255,255,.1);border:1px solid rgba(255,255,255,.2);border-radius:22px;padding:22px 26px">
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:20px;opacity:.8"><span>Rag</span><span>Dumar</span></div>
      <div style="display:flex;justify-content:space-between;align-items:center;margin-top:6px">
        <span class="ar" style="font-size:46px">اغْفِرْ لَهُ</span><span style="font-size:30px" class="gold">→</span><span class="ar" style="font-size:46px">اغْفِرْ لَهَا</span>
      </div>
    </div>
    <p style="font-size:22px;opacity:.75;margin-top:24px">Carabi xarakaysan · macnaha af-Soomaali · tixraac</p>
  </div>
`)]);

// 4. Facebook page cover (keep text right of the profile-photo area).
designs.push(['04-facebook-cover', 1640, 624, page(1640, 624, `
  <div style="position:absolute;left:400px;top:120px;width:720px">
    <div class="brand"><img src="${logo}"><div><b>${esc(l.appName)}</b><span>App af-Soomaali ah</span></div></div>
    <h1 style="font-size:58px;line-height:1.08;margin-top:34px;font-weight:800">Hagaha janaasada, <span class="gold">tallaabo tallaabo.</span></h1>
    <div style="display:flex;gap:14px;margin-top:30px">
      <span class="chip"><i></i>Bilaash</span><span class="chip"><i></i>Internet la'aan</span><span class="chip"><i></i>Daliil iyo tixraac</span>
    </div>
  </div>
  <div class="phone" style="position:absolute;right:300px;top:70px;width:250px;border-width:9px;border-radius:40px;transform:rotate(-4deg)"><img src="${shot('03_step')}"></div>
  <div class="phone" style="position:absolute;right:60px;top:40px;width:270px;border-width:9px;border-radius:42px;transform:rotate(4deg)"><img src="${shot('01_home')}"></div>
`)]);

// Render each with headless Edge over the DevTools protocol (waits for the
// page and its images before capturing).
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function render() {
  fs.mkdirSync(OUT, { recursive: true });
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'edge-social-'));
  const PORT = 9334;
  const edge = spawn(EDGE, ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
    `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, 'about:blank'], { stdio: 'ignore' });
  try {
    let targets;
    for (let i = 0; i < 50 && !targets; i++) {
      try { targets = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json(); } catch { await sleep(200); }
    }
    const ws = new WebSocket(targets.find((t) => t.type === 'page').webSocketDebuggerUrl);
    await new Promise((r) => ws.addEventListener('open', r, { once: true }));
    let id = 0; const pending = new Map();
    ws.addEventListener('message', (e) => { const m = JSON.parse(e.data); if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); } });
    const send = (method, params = {}) => new Promise((res, rej) => { const n = ++id; pending.set(n, (m) => (m.error ? rej(new Error(m.error.message)) : res(m.result))); ws.send(JSON.stringify({ id: n, method, params })); });
    await send('Page.enable');
    for (const [name, w, h, html] of designs) {
      const htmlPath = path.join(OUT, `${name}.html`);
      fs.writeFileSync(htmlPath, html);
      await send('Emulation.setDeviceMetricsOverride', { width: w, height: h, deviceScaleFactor: 1, mobile: false });
      await send('Page.navigate', { url: 'file:///' + htmlPath.split(path.sep).join('/') });
      await sleep(1800);
      const { data } = await send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: w, height: h, scale: 1 } });
      fs.writeFileSync(path.join(OUT, `${name}.png`), Buffer.from(data, 'base64'));
      console.log('ok', `${name}.png (${w}x${h})`);
    }
    ws.close();
  } finally { edge.kill(); }
}
render().catch((e) => { console.error(e.message); process.exit(1); });
