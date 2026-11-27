// Builds a publishable content pack for online updates (Phase 5).
//
//   node tool/publish/build_pack.js [--min-app 1.0.0] [--out dist/content]
//
// Reads assets/content/*.json and assets/illustrations/** and writes:
//   <out>/manifest.json                       (latest; upload LAST)
//   <out>/<version>/steps.json duas.json sources.json illustrations.json
//   <out>/<version>/assets/illustrations/...  (every illustration file)
//
// SAFETY: refuses to build unless EVERY step, dua and illustration is
// `approved` with a reviewer whose role contains "scholar", and every
// reference is checked. The app re-checks all of this before activating.
// Upload the <version>/ folder first and manifest.json last, so clients
// never see a manifest that points at missing files.
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const ROOT = path.resolve(__dirname, '..', '..');
const arg = (name, def) => {
  const i = process.argv.indexOf(name);
  return i > 0 ? process.argv[i + 1] : def;
};
const OUT = path.resolve(ROOT, arg('--out', 'dist/content'));
const MIN_APP = arg('--min-app', '1.0.0');

const read = (p) => fs.readFileSync(path.join(ROOT, p));
const json = (p) => JSON.parse(read(p).toString('utf8'));
const sha = (buf) => crypto.createHash('sha256').update(buf).digest('hex');

const manifest = json('assets/content/manifest.json');
const steps = json('assets/content/steps.json').steps;
const duas = json('assets/content/duas.json').duas;
const ills = json('assets/illustrations/illustrations.json').illustrations;

// ---- approval gate --------------------------------------------------------
const problems = [];
const checkItem = (kind, id, verification, refs = []) => {
  if (verification.status !== 'approved') problems.push(`${kind} ${id}: status ${verification.status}`);
  else if (!(verification.reviewers || []).some((r) => /scholar/i.test(r.role))) problems.push(`${kind} ${id}: no scholar reviewer`);
  for (const r of refs) if (!r.checked_online) problems.push(`${kind} ${id}: unchecked reference ${r.source_id} ${r.reference}`);
};
for (const s of steps) checkItem('step', s.id, s.verification, [...(s.sources || []), ...((s.differences || {}).sources || [])]);
for (const d of duas) checkItem('dua', d.id, d.verification, d.sources || []);
for (const i of ills) if (i.status !== 'approved') problems.push(`illustration ${i.id}: status ${i.status}`);

if (problems.length) {
  console.error(`REFUSED: ${problems.length} item(s) are not publishable. First ${Math.min(10, problems.length)}:`);
  for (const p of problems.slice(0, 10)) console.error('  - ' + p);
  console.error('Only scholar-approved content may be published (see CONTENT_VERIFICATION_REPORT.md).');
  process.exit(1);
}

// ---- write pack -----------------------------------------------------------
const version = manifest.content_version;
const vdir = path.join(OUT, version);
fs.mkdirSync(vdir, { recursive: true });

const files = {};
const put = (localName, buf) => {
  const dest = path.join(vdir, localName);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.writeFileSync(dest, buf);
  return { url_path: `${version}/${localName}`, sha256: sha(buf), size: buf.length };
};
files['steps.json'] = put('steps.json', read('assets/content/steps.json'));
files['duas.json'] = put('duas.json', read('assets/content/duas.json'));
files['sources.json'] = put('sources.json', read('assets/content/sources.json'));
files['illustrations.json'] = put('illustrations.json', read('assets/illustrations/illustrations.json'));

const assets = ills.map((i) => ({ path: i.file, ...put(i.file, read(i.file)) }));

const remote = {
  schema_version: manifest.schema_version,
  content_version: version,
  last_updated: manifest.last_updated,
  min_app_version: MIN_APP,
  published: true,
  published_at: new Date().toISOString(),
  files,
  assets,
};
fs.writeFileSync(path.join(OUT, 'manifest.json'), JSON.stringify(remote, null, 2) + '\n');
console.log(`Built pack ${version}: ${Object.keys(files).length} files, ${assets.length} assets → ${OUT}`);
