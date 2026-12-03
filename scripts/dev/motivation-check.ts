import { motivate, manager, teamAfterManager, MOTIVATION_VIZ, type MotivScene, PAY, PERKS, JOBS, MGR_ISSUES, STYLES } from "../../src/lib/viz/motivation";
let fails = 0; const ok = (c: boolean, m: string) => { if (!c) { fails++; console.log("FAIL", m); } };
const b = (s: Partial<MotivScene>) => motivate({ mode: "sandbox", ...s } as MotivScene).bar;
// 1. every combination stays in range, never NaN
const pays = Object.keys(PAY), perks = Object.keys(PERKS), jobs = Object.keys(JOBS), issues = Object.keys(MGR_ISSUES), styles = [undefined, ...Object.keys(STYLES)];
let n = 0;
for (const job of jobs) for (const pay of pays) for (const st of styles) for (const h of [0, 1, 3, 6, 8]) for (let pm = 0; pm < 1 << perks.length; pm += 7) for (let im = 0; im < 16; im++) for (const hy of [true, false]) {
  const s: any = { job, pay, style: st, hours: h, hygiene: hy, perks: perks.filter((_, i) => pm >> i & 1), mgrIssues: issues.filter((_, i) => im >> i & 1) };
  const r = motivate({ mode: "sandbox", ...s }); n++;
  ok(r.bar >= 5 && r.bar <= 100 && Number.isFinite(r.speed) && r.costPerHour > 0, `range ${JSON.stringify(s)} -> ${r.bar}`);
}
// 2. manager problems never RAISE the team; no problems = no change; more hours = never higher
for (const job of jobs) for (const h of [1, 3, 6, 8]) {
  const base = b({ job: job as any, hours: h });
  ok(b({ job: job as any, hours: h, mgrIssues: ["mistake"] }) <= base, `drain raises ${job} ${h}`);
  ok(b({ job: job as any, hours: h, mgrIssues: ["mistake", "notHeard"] }) <= b({ job: job as any, hours: h, mgrIssues: ["mistake"] }), `more issues not worse ${job}`);
  ok(b({ job: job as any, hours: h + 1, mgrIssues: ["mistake"] }) <= b({ job: job as any, hours: h, mgrIssues: ["mistake"] }) || job === "washer", `hours monotone ${job}`);
}
// 3. Fun's floor: team never below manager-gap because of the manager; teamAfterManager never raises
for (let t = 5; t <= 100; t += 5) for (let mb = 10; mb <= 70; mb += 5) {
  const r = teamAfterManager(t, { bar: mb, lost: 70 - mb, draining: mb < 70 });
  ok(r.bar <= t, `raise ${t} ${mb}`);
  if (t > r.floor) ok(r.bar >= r.floor, `below floor ${t} ${mb}`);
  ok(r.gap === 0 || (r.gap >= 5 && r.gap <= 15), `gap ${r.gap}`);
}
ok(manager({ mode: "org" }).bar === 70 && !manager({ mode: "org", hours: 5 }).draining, "stable manager");
// 4. theory checks the lesson teaches
ok(b({ job: "seller", pay: "commission" }) > b({ job: "seller" }), "commission motivates sellers");
ok(b({ job: "washer", pay: "commission" }) < b({ job: "washer" }), "commission is a pay cut for washers");
ok(b({ job: "dev", pay: "commission" }) < b({ job: "dev" }), "commission is a pay cut for devs");
ok(b({ job: "washer", pay: "piece" }) > b({ job: "dev", pay: "piece" }), "piece rate suits countable work");
ok(b({ job: "dev", perks: ["enrichment"], hygiene: false }) <= 30, "herzberg: motivators blocked by bad hygiene");
ok(b({ job: "dev", maslow: 1, perks: ["team"] }) <= 36, "maslow cap");
ok(b({ job: "washer", pay: "piece", hours: 4.5 }) < b({ job: "washer", pay: "piece", hours: 1 }), "boredom");
ok(b({ job: "washer", pay: "piece", hours: 4.5, perks: ["rotation"] }) > b({ job: "washer", pay: "piece", hours: 4.5 }), "rotation fixes boredom");
// 5. the new step's scene really shows a drop for washers
const st = MOTIVATION_VIZ.steps.find((x) => x.title === "When the manager stops trying")!;
const m = manager(st.scene); const w = motivate({ ...st.scene, job: "washer", mgrIssues: undefined }).bar;
console.log(`step: manager ${m.bar}%, washer ${w}% -> ${Math.max(5, teamAfterManager(w, m).bar)}%`);
ok(teamAfterManager(w, m).bar < w, "new step shows a drop");
// challenge 1 is possible
ok(b({ job: "washer", pay: "time", hours: 8, perks: ["rotation", "team", "training"], style: "democratic" }) > 65, "challenge 1 possible");
console.log(`${n} combinations checked, ${fails} failures`); process.exit(fails ? 1 : 0);
