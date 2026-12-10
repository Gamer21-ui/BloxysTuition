// Turn a migration into a paste-able Supabase update, split into parts if big, and prove it re-runs on "up2".
// Usage: node scripts/dev/update.mjs <migration.sql> <slug> [--check "<sql that returns true when installed>"]
//   → supabase/updates/<today>-<slug>.sql (or a folder of parts), applied twice to up2, check saved for check-query.mjs
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
const args = process.argv.slice(2);
const ci = args.indexOf("--check"); const check = ci >= 0 ? args.splice(ci, 2)[1] : null;
const [mig, slug] = args;
if (!mig || !slug) { console.log("usage: node scripts/dev/update.mjs <migration.sql> <slug> [--check \"sql\"]"); process.exit(1); }
const MAX = 18000;
const sql = readFileSync(mig, "utf8");
const today = new Date(Date.now() + 4 * 3600e3).toISOString().slice(0, 10); // Mauritius date
const name = `${today}-${slug}`;
const head = `-- ${slug} (${today}). Paste into Supabase > SQL Editor > Run. Safe to run more than once.`;

// split into whole statements: respects 'strings', $tag$ bodies, -- and /* */ comments
function statements(s) {
  const out = []; let start = 0, i = 0;
  while (i < s.length) {
    const c = s[i], n = s[i + 1];
    if (c === "-" && n === "-") { i = s.indexOf("\n", i); if (i < 0) break; continue; }
    if (c === "/" && n === "*") { i = s.indexOf("*/", i) + 2; continue; }
    if (c === "'") { i++; while (i < s.length && !(s[i] === "'" && s[i + 1] !== "'")) i += s[i] === "'" ? 2 : 1; i++; continue; }
    if (c === "$") { const m = /^\$[A-Za-z_]*\$/.exec(s.slice(i)); if (m) { i = s.indexOf(m[0], i + m[0].length) + m[0].length; continue; } }
    if (c === ";") { out.push(s.slice(start, i + 1).trim()); start = i + 1; }
    i++;
  }
  const rest = s.slice(start).trim(); if (rest && !/^(--[^\n]*\n?\s*)*$/.test(rest)) out.push(rest);
  return out.filter(Boolean);
}
const files = [];
if (Buffer.byteLength(sql) + head.length < MAX) {
  files.push([`supabase/updates/${name}.sql`, `${head}\n${sql}`]);
} else {
  // a transaction can't span separate pastes, so drop bare begin/commit when splitting
  const st = statements(sql).filter((x) => !/^(begin|commit);$/i.test(x.replace(/^(--[^\n]*\n\s*)*/, ""))); const chunks = []; let cur = [], size = 0;
  for (const s of st) { const b = Buffer.byteLength(s) + 2; if (size + b > MAX && cur.length) { chunks.push(cur); cur = []; size = 0; } cur.push(s); size += b; }
  if (cur.length) chunks.push(cur);
  mkdirSync(`supabase/updates/${name}`, { recursive: true });
  chunks.forEach((c, k) => files.push([`supabase/updates/${name}/part-${k + 1}-of-${chunks.length}.sql`,
    `${head}\n-- Part ${k + 1} of ${chunks.length}: run the parts in order.\n\n${c.join("\n\n")}\n`]));
}
for (const [f, body] of files) writeFileSync(f, body);
execFileSync("bash", ["scripts/dev/pg.sh"], { stdio: "ignore" });
const env = { ...process.env, PGHOST: "/tmp/pgt", PGPORT: "54329", PGUSER: "postgres" };
for (const run of [1, 2]) for (const [f] of files)
  try { execFileSync("psql", ["-q", "-v", "ON_ERROR_STOP=1", "-d", "up2", "-f", f], { env, stdio: ["ignore", "ignore", "pipe"] }); }
  catch (e) { console.log(`FAILED on run ${run}: ${f}\n` + String(e.stderr).split("\n").filter((l) => !/NOTICE/.test(l)).join("\n").slice(0, 800)); process.exit(1); }
if (check) {
  const p = "supabase/updates/checks.json"; const all = existsSync(p) ? JSON.parse(readFileSync(p, "utf8")) : {};
  all[name] = check; writeFileSync(p, JSON.stringify(all, null, 2) + "\n");
  const ok = execFileSync("psql", ["-tAc", `select (${check})`, "-d", "up2"], { env }).toString().trim();
  if (ok !== "t") { console.log(`check returned ${ok} on up2, fix the --check sql`); process.exit(1); }
}
for (const [f, body] of files) console.log(`${f}  ${(Buffer.byteLength(body) / 1024).toFixed(1)} KB`);
console.log(`applied twice to up2: ok${check ? ", check: true" : ""}`);
