// Captures real screens of the web build (phone size, Somali) with headless
// Edge over the DevTools protocol, for the app presentation PDF.
//
//   (serve build/web on http://localhost:8090 first)
//   node tool/screenshots/capture_web.js
//
// Writes tool/screenshots/out/*.png. Flutter's accessibility tree is switched
// on so buttons can be found by their visible text and tapped.
const { spawn } = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const URL = process.env.APP_URL || 'http://localhost:8090/';
const OUT = path.join(__dirname, 'out');
const PORT = 9333;
const W = 390, H = 844, DPR = 3;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function main() {
  fs.mkdirSync(OUT, { recursive: true });
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'edge-shots-'));
  const edge = spawn(EDGE, ['--headless=new', '--disable-gpu', `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
    `--window-size=${W},${H}`, 'about:blank'], { stdio: 'ignore' });
  try {
    let targets;
    for (let i = 0; i < 50 && !targets; i++) {
      try { targets = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json(); } catch { await sleep(200); }
    }
    const page = targets.find((t) => t.type === 'page');
    const ws = new WebSocket(page.webSocketDebuggerUrl);
    await new Promise((r) => ws.addEventListener('open', r, { once: true }));
    let id = 0;
    const pending = new Map();
    ws.addEventListener('message', (e) => {
      const m = JSON.parse(e.data);
      if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    });
    const send = (method, params = {}) => new Promise((resolve, reject) => {
      const n = ++id;
      pending.set(n, (m) => (m.error ? reject(new Error(`${method}: ${m.error.message}`)) : resolve(m.result)));
      ws.send(JSON.stringify({ id: n, method, params }));
    });
    const evaluate = async (expr) => (await send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true })).result.value;

    await send('Page.enable');
    await send('Emulation.setDeviceMetricsOverride', { width: W, height: H, deviceScaleFactor: DPR, mobile: true });
    // Fresh state: Somali, man, normal text size.
    await send('Page.navigate', { url: URL });
    await sleep(3000);
    await evaluate(`localStorage.clear();
      localStorage.setItem('flutter.locale', JSON.stringify('so'));
      localStorage.setItem('flutter.lastGender', JSON.stringify('male'));
      localStorage.setItem('flutter.textScale', JSON.stringify(1.0)); true`);
    await send('Page.reload');
    await sleep(8000);
    // Turn on Flutter's semantics tree (DOM nodes with labels and positions).
    await evaluate(`(() => { const p = document.querySelector('flt-semantics-placeholder'); if (p) p.click(); return !!p; })()`);
    await sleep(1500);

    const shot = async (name) => {
      await sleep(1200);
      const { data } = await send('Page.captureScreenshot', { format: 'png' });
      fs.writeFileSync(path.join(OUT, `${name}.png`), Buffer.from(data, 'base64'));
      console.log('saved', name);
    };
    const tap = async (text, nth = 0) => {
      const pos = await evaluate(`(() => {
        const all = [...document.querySelectorAll('flt-semantics, [role], [aria-label]')];
        const hits = all.filter((n) => {
          const t = (n.getAttribute('aria-label') || n.textContent || '').trim();
          const r = n.getBoundingClientRect();
          return t.includes(${JSON.stringify(text)}) && r.width > 0 && r.height > 0 && r.top < ${H} && r.bottom > 0;
        }).sort((a, b) => a.getBoundingClientRect().width * a.getBoundingClientRect().height - b.getBoundingClientRect().width * b.getBoundingClientRect().height);
        const n = hits[${nth}];
        if (!n) return null;
        const r = n.getBoundingClientRect();
        return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
      })()`);
      if (!pos) throw new Error(`not found on screen: ${text}`);
      for (const type of ['mousePressed', 'mouseReleased']) {
        await send('Input.dispatchMouseEvent', { type, x: pos.x, y: pos.y, button: 'left', clickCount: 1 });
      }
      await sleep(1500);
    };
    const scroll = async (dy) => {
      await send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: W / 2, y: H / 2, deltaX: 0, deltaY: dy });
      await sleep(1200);
    };
    const back = async () => { await evaluate('history.back(); true'); await sleep(1500); };

    await shot('01_home');
    await tap('Dhaqida meydka');
    await shot('02_stage');
    await back();
    await tap('Kafanidda meydka');
    await tap('Kafanka ninka');
    await shot('03_step');
    await back(); await back();
    await tap('Ducooyin');
    await tap('Dumar');
    await scroll(230);
    await shot('04_duas');
    await tap('Dejinta');
    await scroll(700);
    await shot('05_settings');
    ws.close();
  } finally {
    edge.kill();
  }
}
main().catch((e) => { console.error(e.message); process.exit(1); });
