// Curtin check (run by scripts/dev/test.sh after the database tests). Keeps the text in src/lib/curtin and the
// database seed in 0051_curtin.sql in step, and compiles every C example in the notes the way Curtin does.
// Prints "ok: ..." per check; exits 1 on the first failure.
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { PROBLEMS } from "../../src/lib/curtin/problems";
import { ALL_SESSIONS, XP_MAIN, XP_MATHS } from "../../src/lib/curtin/plan";
import { PROJECTS } from "../../src/lib/curtin/projects";
import { UNITS } from "../../src/lib/curtin/units";
import { NOTES } from "../../src/lib/curtin/notes.generated";
import { HINTS } from "../../src/lib/curtin/hints";
import { ASSIGNMENTS, EXAMS, LABS } from "../../src/lib/curtin/practice";
import { EXAM_KEYS } from "../../src/lib/curtin/practice/keys";

const DB = process.env.CURTIN_DB || "funnybloxy_test";
const env = { ...process.env, PGHOST: process.env.PGHOST || "/tmp/pgt", PGPORT: process.env.PGPORT || "54329", PGUSER: process.env.PGUSER || "postgres" };
const rows = (sql: string) => execFileSync("psql", ["-X", "-q", "-At", "-F", "|", "-d", DB, "-c", sql], { env }).toString().trim().split("\n").filter(Boolean).map((l) => l.split("|"));
let n = 0;
function check(ok: unknown, msg: string, detail?: unknown) {
  if (!ok) { console.log(`FAIL: ${msg}`, detail === undefined ? "" : JSON.stringify(detail)); process.exit(1); }
  console.log(`ok: curtin ${msg}`); n++;
}
const same = (a: string[], b: string[]) => a.length === b.length && [...a].sort().every((x, i) => x === [...b].sort()[i]);

// problems
const dbP = rows("select key, unit_code, kind, xp, hints from curtin_problems");
check(same(dbP.map((r) => r[0]), PROBLEMS.map((p) => p.key)), "problem keys match the database", dbP.map((r) => r[0]).filter((k) => !PROBLEMS.some((p) => p.key === k)));
for (const p of PROBLEMS) {
  const r = dbP.find((x) => x[0] === p.key)!;
  if (r[1] !== p.unit || r[2] !== p.kind || Number(r[3]) !== p.xp || Number(r[4]) !== p.hints) check(false, `problem ${p.key} unit/kind/xp/hints match`, r);
  if ((HINTS[p.key] || []).length !== p.hints) check(false, `problem ${p.key} has ${p.hints} hints written`);
}
check(true, `${PROBLEMS.length} problems: unit, kind, XP and hints match, every hint written`);
const keyed = rows("select problem_key from curtin_problem_keys").map((r) => r[0]);
check(PROBLEMS.filter((p) => p.kind === "answer").every((p) => keyed.includes(p.key)), "every answer problem has an answer key");

// plan
const dbS = rows("select key, unit_code, xp_main, xp_maths from curtin_plan_sessions");
check(same(dbS.map((r) => r[0]), ALL_SESSIONS.map((s) => s.key)), "plan session keys match the database");
for (const s of ALL_SESSIONS) {
  const r = dbS.find((x) => x[0] === s.key)!;
  if (r[1] !== s.unit || Number(r[2]) !== XP_MAIN || Number(r[3]) !== XP_MATHS) check(false, `session ${s.key} unit/xp match`, r);
  for (const k of s.problems || []) if (!PROBLEMS.some((p) => p.key === k)) check(false, `session ${s.key} links a real problem (${k})`);
}
check(true, `${ALL_SESSIONS.length} sessions: unit and XP match, linked problems exist`);

// projects
const dbM = rows("select key, project_key, sort, unit_code, xp from curtin_milestones");
const ms = PROJECTS.flatMap((p) => p.milestones.map((m, i) => ({ ...m, project: p.key, sort: i + 1 })));
check(same(dbM.map((r) => r[0]), ms.map((m) => m.key)), "milestone keys match the database");
for (const m of ms) {
  const r = dbM.find((x) => x[0] === m.key)!;
  if (r[1] !== m.project || Number(r[2]) !== m.sort || r[3] !== m.unit || Number(r[4]) !== m.xp) check(false, `milestone ${m.key} matches`, r);
}
check(true, `${ms.length} milestones: project, order, unit and XP match`);

// units and notes
const dbU = rows("select code from curtin_units").map((r) => r[0]);
check(same(dbU, Object.keys(UNITS)), "every unit in the database has content, and nothing extra");
const topics = Object.values(UNITS).flatMap((u) => (u.topics || []).map((t) => `${u.code}/${t.id}`));
check(topics.every((t) => NOTES[t]), "every topic has a note", topics.filter((t) => !NOTES[t]));
check(Object.keys(NOTES).every((k) => topics.includes(k)), "every note belongs to a topic", Object.keys(NOTES).filter((k) => !topics.includes(k)));
check(PROBLEMS.every((p) => topics.includes(`${p.unit}/${p.topic}`)), "every problem sits under a topic", PROBLEMS.filter((p) => !topics.includes(`${p.unit}/${p.topic}`)).map((p) => p.key));
try { execFileSync("node", ["scripts/curtin-notes.mjs", "--check"], { stdio: "pipe" }); check(true, "notes.generated.ts is up to date"); }
catch { check(false, "notes.generated.ts is up to date (run npm run curtin:notes)"); }

// C examples: every ~~~c block with a main() compiles with Curtin's flags, warnings as errors
const dir = mkdtempSync(join(tmpdir(), "curtin-c-"));
let compiled = 0;
for (const [k, md] of Object.entries(NOTES)) {
  const blocks = [...md.matchAll(/^~~~c\n([\s\S]*?)^~~~/gm)].map((m) => m[1]).filter((c) => /int main\s*\(/.test(c));
  blocks.forEach((code, i) => {
    const f = join(dir, `${k.replace("/", "_")}_${i}.c`);
    writeFileSync(f, code);
    try { execFileSync("gcc", ["-Wall", "-ansi", "-pedantic", "-Werror", "-pthread", "-o", f + ".out", f], { stdio: "pipe" }); compiled++; }
    catch (e) { check(false, `C example ${k} #${i + 1} compiles with -Wall -ansi -pedantic`, String((e as { stderr?: Buffer }).stderr).slice(0, 400)); }
  });
}
check(compiled > 0, `${compiled} C examples compile with gcc -Wall -ansi -pedantic -Werror`);

// practice tracks (0052): rubrics, model answers, seed in step with the text
const pkeys = [...ASSIGNMENTS.map((a) => a.key), ...EXAMS.map((e) => e.key), ...LABS.map((l) => l.key)];
check(new Set(pkeys).size === pkeys.length, `${pkeys.length} practice keys are unique`);
check(ASSIGNMENTS.every((a) => a.rubric.reduce((n, c) => n + c.weight, 0) === 100), "every assignment rubric adds up to 100", ASSIGNMENTS.filter((a) => a.rubric.reduce((n, c) => n + c.weight, 0) !== 100).map((a) => a.key));
check(ASSIGNMENTS.every((a) => a.minHours > 0 && a.minHours < a.hours), "every assignment has a minimum time below its budget");
check(EXAMS.every((e) => EXAM_KEYS[e.key]?.model), "every exam question has a model answer", EXAMS.filter((e) => !EXAM_KEYS[e.key]?.model).map((e) => e.key));
check(Object.keys(EXAM_KEYS).every((k) => EXAMS.some((e) => e.key === k)), "every model answer belongs to a question");
check([...ASSIGNMENTS, ...EXAMS].every((x) => dbU.includes(x.unit)), "practice items point at real units");
const dbPr = rows("select key from curtin_practice").map((r) => r[0]);
check(same(dbPr, pkeys), "practice keys match the database");
try { execFileSync("node", ["/tmp/curtin-practice-seed.js", "--check"], { stdio: "pipe" }); check(true, "0052 seed is up to date"); }
catch { check(false, "0052 seed is up to date (run npm run curtin:practice)"); }
console.log(`curtin: ${n} checks`);
