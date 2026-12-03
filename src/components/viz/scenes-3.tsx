"use client";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";
import { Tappable, type SceneProps } from "./scenes";
import { useState } from "react";
import { JOBS, MASLOW, MGR_ISSUES, PAY, PERKS, STYLES, jobOf, manager, motivate, teamAfterManager, type Job, type MgrIssue, type MotivScene, type Pay, type Perk, type Style } from "@/lib/viz/motivation";

/* ------------------------------------------------------------------ Business: motivation */
const SUIT = { body: "#2b2f3a", legs: "#1d2028", tag: "#f5b301" };
const UNIFORM = { cars: { body: "#1f7ae0", legs: "#183b66" }, games: { body: "#7c3aed", legs: "#2e1b5c" } };

/** Roblox-style blocky person. Manager = suit, gold tag, clipboard. Employee = division uniform, blue tag. */
function Blocky({ role, division = "cars", mood, speed = 1, size = 64, working }: { role: "manager" | "employee"; division?: "cars" | "games"; mood: "happy" | "meh" | "angry"; speed?: number; size?: number; working?: boolean }) {
  const c = role === "manager" ? SUIT : { ...UNIFORM[division], tag: "#38bdf8" };
  const swing = working ? { rotate: [0, -35, 0] } : { rotate: 0 };
  const dur = Math.max(0.25, 0.9 / Math.max(speed, 0.2));
  return (
    <svg viewBox="0 0 40 64" width={size * 0.625} height={size} aria-hidden>
      <rect x="12" y="3" width="16" height="16" rx="2" fill="#f6d34a" stroke="#0003" />
      <rect x="16" y="8" width="2" height="3" fill="#222" /><rect x="22" y="8" width="2" height="3" fill="#222" />
      {mood === "angry" && <><path d="M15 7 l4 2" stroke="#222" strokeWidth="1.2" /><path d="M25 7 l-4 2" stroke="#222" strokeWidth="1.2" /></>}
      {mood === "happy" && <path d="M16 14 q4 3.5 8 0" stroke="#222" strokeWidth="1.4" fill="none" />}
      {mood === "meh" && <path d="M16.5 15 h7" stroke="#222" strokeWidth="1.4" />}
      {mood === "angry" && <path d="M16 16 q4 -3 8 0" stroke="#222" strokeWidth="1.4" fill="none" />}
      <rect x="9" y="20" width="22" height="22" rx="1" fill={c.body} />
      {role === "manager" && <><path d="M17 20 l3 6 l3 -6z" fill="#fff" /><path d="M20 23 l-1.2 9 l1.2 2 l1.2 -2z" fill="#c0262d" /></>}
      <rect x="11" y="24" width="5" height="3" rx="0.5" fill={c.tag} />
      <motion.g style={{ originX: "6px", originY: "21px" }} animate={swing} transition={{ duration: dur, repeat: working ? Infinity : 0 }}>
        <rect x="3" y="20" width="6" height="20" rx="1" fill={c.body} /><rect x="3" y="38" width="6" height="4" fill="#f6d34a" />
      </motion.g>
      <rect x="31" y="20" width="6" height="20" rx="1" fill={c.body} /><rect x="31" y="38" width="6" height="4" fill="#f6d34a" />
      {role === "manager" && <><rect x="33" y="32" width="7" height="9" fill="#8b5a2b" /><rect x="34" y="34" width="5" height="1" fill="#fff" /><rect x="34" y="36.5" width="5" height="1" fill="#fff" /></>}
      <rect x="10" y="42" width="9.5" height="19" fill={c.legs} /><rect x="20.5" y="42" width="9.5" height="19" fill={c.legs} />
    </svg>
  );
}

const barColor = (b: number) => (b >= 65 ? "bg-good" : b >= 40 ? "bg-warn" : "bg-bad");
function Bar({ value, thin }: { value: number; thin?: boolean }) {
  return (
    <div className={cn("w-full overflow-hidden rounded-full border border-line bg-surface2", thin ? "h-1.5" : "h-3")}>
      <motion.div className={cn("h-full", barColor(value))} initial={false} animate={{ width: `${value}%` }} transition={{ type: "spring", stiffness: 120, damping: 18 }} />
    </div>
  );
}
const MOOD_TXT = { happy: "motivated", meh: "okay", angry: "fed up" };

/** One worker at a station: bar on top, mood, and a conveyor that runs at their speed. */
function Station({ s, tap, label }: { s: MotivScene; tap?: SceneProps<unknown>["tap"]; label?: string }) {
  const r = motivate(s);
  const job = JOBS[jobOf(s)];
  const games = job.division === "games";
  const item = job.item;
  const hi = new Set(s.hi || []);
  return (
    <div className="rounded-xl border-2 border-line bg-surface p-3">
      <div className={cn("rounded-lg p-1", hi.has("bar") && "ring-2 ring-accent")}>
        <div className="flex items-center justify-between font-mono text-[11px] font-bold">
          <span>MOTIVATION {r.bar}%</span><span>{MOOD_TXT[r.mood]} · speed x{r.speed}</span>
        </div>
        <Bar value={r.bar} />
      </div>
      <div className="mt-2 flex items-end gap-3">
        <div className="text-center">
          <Blocky role="employee" division={job.division} mood={r.mood} speed={r.speed} working size={88} />
          <div className="font-mono text-[10px] text-muted">{label || job.name}</div>
        </div>
        <div className="relative h-16 flex-1 overflow-hidden rounded-lg border-2 border-dashed border-line bg-surface2">
          <div className="absolute inset-x-0 bottom-3 h-1 bg-line" />
          {[0, 1, 2].map((i) => (
            <motion.span key={`${r.speed}-${i}`} className="absolute bottom-4 font-mono text-xs font-bold"
              initial={{ left: "-15%" }} animate={{ left: "105%" }}
              transition={{ duration: 6 / Math.max(r.speed, 0.2), repeat: Infinity, ease: "linear", delay: (i * 6) / Math.max(r.speed, 0.2) / 3 }}>{item}</motion.span>
          ))}
          <span className="absolute right-1 top-1 font-mono text-[10px] text-muted">{r.unitsPerHour} {job.unit}/hr</span>
        </div>
      </div>
      <div className="mt-2 flex flex-wrap gap-1 text-[11px]">
        <Tappable id={s.pay || "time"} tap={tap} className="rounded border border-line bg-surface2 px-2 py-0.5 font-bold">{PAY[s.pay || "time"].name}</Tappable>
        {(s.perks || []).map((p) => <span key={p} className={cn("rounded border px-2 py-0.5 font-bold", hi.has(p) ? "border-accent bg-accent/10" : "border-line bg-surface2")}>{PERKS[p].name}</span>)}
        {s.hours ? <span className="rounded border border-line px-2 py-0.5 font-mono">{s.hours}h into shift</span> : null}
        <span className="ml-auto rounded border border-line px-2 py-0.5 font-mono">cost R${r.costPerHour}/hr</span>
      </div>
      {r.why.length > 0 && (
        <ul className="mt-2 space-y-0.5 font-mono text-[11px] text-muted">{r.why.map((w) => <li key={w}>&gt; {w}</li>)}</ul>
      )}
    </div>
  );
}

/* org chart */
type Node = { id: string; name: string; role: "manager" | "employee"; division?: "cars" | "games"; job?: Job; kids?: Node[] };
const emp = (id: string, name: string, job: Job): Node => ({ id, name, role: "employee", division: JOBS[job].division, job });
function chart(tall: boolean): Node {
  const washers = [emp("w1", "Washer", "washer"), emp("w2", "Washer", "washer")];
  const sellers = [emp("s1", "Seller", "seller"), emp("s2", "Seller", "seller")];
  const devs = [emp("kai", "Kai", "dev"), emp("d2", "Dev", "dev"), emp("d3", "Artist", "dev"), emp("d4", "Tester", "dev")];
  return {
    id: "ceo", name: "CEO Bloxy", role: "manager", kids: [
      { id: "carsMgr", name: "Cars Mgr", role: "manager", division: "cars",
        kids: tall ? [{ id: "washLead", name: "Wash Lead", role: "manager", kids: washers }, { id: "salesLead", name: "Sales Lead", role: "manager", kids: sellers }] : [...washers, ...sellers] },
      { id: "gamesMgr", name: "Studio Mgr", role: "manager", division: "games",
        kids: tall ? [{ id: "devLead", name: "Dev Lead", role: "manager", kids: devs }] : devs },
    ],
  };
}
type BossM = { bar: number; lost: number; draining: boolean };
function OrgNode({ n, s, tap, depth, boss }: { n: Node; s: MotivScene; tap?: SceneProps<unknown>["tap"]; depth: number; boss: BossM }) {
  const division = n.division || (s.division ?? "cars");
  let bar: number, me: BossM;
  if (n.id === "ceo") { bar = 85; me = { bar, lost: 0, draining: false }; }
  else if (n.role === "manager") {
    // managers drain hour by hour from their own problems (Fun's rule); the CEO doesn't
    const m = manager(s);
    bar = m.bar; me = m;
  } else {
    const own = motivate({ ...s, division, job: n.job, pay: s.pay, delegate: s.delegate && n.id === "kai", mgrIssues: undefined }).bar;
    bar = Math.max(5, teamAfterManager(own, boss).bar); me = { bar, lost: 0, draining: false };
  }
  const mood = bar >= 65 ? "happy" : bar >= 40 ? "meh" : "angry";
  const hi = new Set(s.hi || []);
  const kids = n.kids || [];
  return (
    <div className="flex flex-col items-center">
      <Tappable id={n.id} tap={tap} className={cn("w-[74px] rounded-lg border-2 bg-surface p-1 text-center", hi.has(n.id) ? "border-accent bg-accent/10" : "border-line")}>
        <Bar value={bar} thin /><div className="font-mono text-[9px] leading-none">{bar}%</div>
        <div className="flex justify-center"><Blocky role={n.role} division={n.division || division} mood={mood} size={44} /></div>
        <div className="truncate text-[10px] font-bold leading-tight">{n.name}</div>
        {kids.length > 0 && <div className="font-mono text-[9px] text-muted">span {kids.length}</div>}
      </Tappable>
      {kids.length > 0 && (
        <>
          <div className="h-3 w-0.5 bg-line" />
          <div className="flex gap-1 border-t-2 border-line pt-2">
            {kids.map((k) => <OrgNode key={k.id} n={k} s={s} tap={tap} depth={depth + 1} boss={me} />)}
          </div>
        </>
      )}
    </div>
  );
}

const chip = (on: boolean) => cn("rounded-lg border-2 px-2 py-1 text-xs font-bold transition", on ? "border-accent bg-accent/15" : "border-line bg-surface hover:border-accent/50");

const THEORY: { t: string; b: string; extra?: boolean }[] = [
  { t: "Why motivate?", b: "Motivated staff: higher productivity, less absence, lower labour turnover (saves recruiting and training)." },
  { t: "Taylor", b: "Money is the main motivator. Pay by results (piece rate). Weakness: ignores other needs; quality can fall; boring jobs." },
  { t: "Maslow", b: "Needs, bottom to top: physiological, safety, social, esteem, self-actualisation. A lower need must be met before the next one motivates." },
  { t: "Herzberg", b: "Hygiene factors (pay, conditions, security, supervision) stop dissatisfaction but don't motivate. Motivators (achievement, recognition, responsibility, promotion) do." },
  { t: "Financial methods", b: "Wage (time rate), salary, piece rate, commission, bonus, profit sharing, fringe benefits." },
  { t: "Non-financial methods", b: "Job rotation (swap tasks), job enlargement (more tasks, same level), job enrichment (more responsibility), team working, training, promotion chances." },
  { t: "Hierarchy", b: "Levels of authority. Chain of command = route orders travel. Span of control = direct reports. Tall: many levels, narrow spans. Flat: few levels, wide spans." },
  { t: "Delegation", b: "Passing authority for a task down. Saves the manager's time, motivates staff. The manager keeps the responsibility." },
  { t: "Leadership styles", b: "Autocratic: decides alone (fast, crises). Democratic: involves staff (ideas, motivation, slower). Laissez-faire: staff decide (skilled, self-motivated teams)." },
  { t: "Mayo", b: "Hawthorne studies: attention and good team relationships raise output.", extra: true },
];

export function MotivView(props: SceneProps<MotivScene>) {
  const [hint, setHint] = useState(false);
  return (
    <div className="space-y-2">
      <div className="flex justify-end">
        <button className={cn("btn btn-sm", hint ? "btn-accent" : "btn-ghost")} onClick={() => setHint((h) => !h)}>{hint ? "[x] Hide theory" : "[?] Theory"}</button>
      </div>
      {hint && (
        <div className="grid gap-1.5 rounded-xl border-2 border-accent/50 bg-accent/5 p-2 sm:grid-cols-2">
          {THEORY.map((x) => (
            <div key={x.t} className="rounded-lg bg-surface p-2 text-xs">
              <div className="font-bold">{x.t}{x.extra && <span className="ml-1 font-mono text-[10px] text-muted">(extra, not in your exam)</span>}</div>
              <div className="text-muted">{x.b}</div>
            </div>
          ))}
        </div>
      )}
      {MotivBody(props)}
    </div>
  );
}

function MotivBody({ scene, shared, setShared, sandbox, tap }: SceneProps<MotivScene>) {
  const s: MotivScene = sandbox ? { ...scene, ...((shared.s as Partial<MotivScene>) || {}) } : scene;
  const set = (p: Partial<MotivScene>) => setShared?.({ s: { ...((shared.s as Partial<MotivScene>) || {}), ...p } });

  if (s.mode === "maslow") {
    const r = motivate(s);
    return (
      <div className="grid gap-3 md:grid-cols-[1fr_220px]">
        <div className="flex flex-col-reverse items-center gap-1">
          {MASLOW.map((m, i) => (
            <Tappable key={m.id} id={m.id} tap={tap} className={cn("rounded-md border-2 px-2 py-1.5 text-center", i < (s.maslow ?? 0) ? "border-good bg-good/15" : "border-line bg-surface2")}>
              <div style={{ width: `${100 + (4 - i) * 50}px` }} className="max-w-full">
                <div className="text-sm font-bold">{i < (s.maslow ?? 0) ? "[OK] " : "[ ] "}{m.name}</div>
                <div className="text-[10px] text-muted">{m.eg}</div>
              </div>
            </Tappable>
          ))}
        </div>
        <Station s={{ ...s, mode: "floor" }} label="Kai, tester" />
        <p className="font-mono text-[11px] text-muted md:col-span-2">&gt; Kai has team working, but his bar can&apos;t pass {r.bar}% until the blocked need is met.</p>
      </div>
    );
  }

  if (s.mode === "herzberg") {
    const ok = s.hygiene !== false;
    return (
      <div className="grid gap-3 md:grid-cols-2">
        <div className="space-y-2">
          <div className={cn("rounded-xl border-2 p-3", ok ? "border-good bg-good/10" : "border-bad bg-bad/10")}>
            <div className="font-display">Hygiene factors {ok ? "[OK]" : "[x] BAD"}</div>
            <div className="text-xs text-muted">stop dissatisfaction, don&apos;t motivate</div>
            <ul className="mt-1 font-mono text-xs">{["pay on time", "air-con / conditions", "job security", "fair supervision"].map((x) => <li key={x}>{ok ? "[OK]" : "[x]"} {x}</li>)}</ul>
          </div>
          <div className="rounded-xl border-2 border-accent bg-accent/10 p-3">
            <div className="font-display">Motivators</div>
            <div className="text-xs text-muted">actually push the bar up</div>
            <ul className="mt-1 font-mono text-xs">{["achievement", "recognition", "responsibility (job enrichment)", "promotion"].map((x) => <li key={x}>&gt; {x}</li>)}</ul>
          </div>
        </div>
        <Station s={{ ...s, mode: "floor" }} />
      </div>
    );
  }

  if (s.mode === "board") {
    const fin = [...(Object.keys(PAY) as Pay[]), "fringe"] as string[];
    const non = (Object.keys(PERKS) as Perk[]).filter((p) => !PERKS[p].financial);
    const cell = (id: string) => {
      const x = id in PAY ? PAY[id as Pay] : PERKS[id as Perk];
      return <Tappable key={id} id={id} tap={tap} className="rounded-lg border-2 border-line bg-surface p-2 text-left"><div className="text-sm font-bold">{x.name}</div><div className="text-[10px] text-muted">{x.note}</div></Tappable>;
    };
    return (
      <div className="grid gap-3 md:grid-cols-[150px_1fr_1fr]">
        <div className="text-center"><Blocky role="employee" division="cars" mood="meh" size={96} /><div className="font-mono text-[10px] text-muted">Car salesperson</div></div>
        <div><div className="mb-1 font-display">Financial (money)</div><div className="grid gap-1.5">{fin.map(cell)}</div></div>
        <div><div className="mb-1 font-display">Non-financial</div><div className="grid gap-1.5">{non.map(cell)}</div></div>
      </div>
    );
  }

  if (s.mode === "org") {
    return (
      <div className="space-y-2">
        <div className="flex flex-wrap items-center gap-2 font-mono text-[11px]">
          <span className="rounded bg-surface2 px-2 py-0.5 font-bold">[H] HIERARCHY VIEW</span>
          <span>{s.structure === "tall" ? "TALL: 4 levels, narrow spans" : "FLAT: 3 levels, wide spans"}</span>
          {s.style && <span>· leader: {STYLES[s.style].name}</span>}
          {s.delegate && <span className="text-accent">· task delegated to Kai</span>}
          <span className="ml-auto text-muted">suit + gold tag = manager · uniform + blue tag = employee</span>
        </div>
        <div className="overflow-x-auto pb-1"><div className="mx-auto w-max"><OrgNode n={chart(s.structure === "tall")} s={s} tap={tap} depth={0} boss={{ bar: 85, lost: 0, draining: false }} /></div></div>
        {(() => { const m = manager(s); return m.draining ? (
          <div className="rounded-lg border-2 border-bad/50 bg-bad/5 p-2 font-mono text-[11px]">
            <div className="font-bold">[!] {s.hours}h into the shift: managers lose {m.perHour}%/hr, now at {m.bar}%</div>
            {m.issues.map((i) => <div key={i}>&gt; {MGR_ISSUES[i].name}: {MGR_ISSUES[i].theory}</div>)}
            <div className="text-muted">&gt; their teams drain by the same amount, down to manager - {Math.round(5 + 10 * (1 - m.bar / 100))}%</div>
          </div>
        ) : <p className="font-mono text-[11px] text-muted">&gt; orders flow down the chain of command. If a manager starts draining, their team drains with them.</p>; })()}
      </div>
    );
  }

  // floor + sandbox
  return (
    <div className="space-y-3">
      <div className="grid gap-3 md:grid-cols-[110px_1fr]">
        {(() => { const m = manager(s); const mood = m.bar >= 65 ? "happy" : m.bar >= 40 ? "meh" : "angry"; return (
          <div className="flex items-center gap-2 rounded-xl border-2 border-line bg-surface p-2 md:block md:text-center">
            <div className="w-full"><div className="font-mono text-[10px] font-bold">MANAGER {m.bar}%</div><Bar value={m.bar} thin /></div>
            <Blocky role="manager" mood={mood} size={80} />
            <div><div className="font-mono text-[10px] text-muted">{JOBS[jobOf(s)].division === "games" ? "Studio Mgr" : "Cars Mgr"}</div>
            {s.style && <div className="font-mono text-[10px]">{STYLES[s.style].name}</div>}
            {m.draining && <div className="font-mono text-[10px] text-bad">-{m.perHour}%/hr</div>}</div>
          </div>
        ); })()}
        <Station s={s} tap={tap} />
      </div>
      {sandbox && (
        <div className="space-y-2 rounded-xl border-2 border-line bg-surface2 p-3">
          {!setShared && <div className="text-xs font-bold text-muted">[locked] Your tutor controls this</div>}
          <fieldset disabled={!setShared} className="space-y-2">
            <Row label="Job">{(Object.keys(JOBS) as Job[]).map((j) => <button key={j} className={chip(jobOf(s) === j)} onClick={() => set({ job: j, division: JOBS[j].division })}>{JOBS[j].name}</button>)}</Row>
            <Row label="Pay">{(Object.keys(PAY) as Pay[]).map((p) => <button key={p} className={chip(s.pay === p)} onClick={() => set({ pay: p })}>{PAY[p].name}</button>)}</Row>
            <Row label="Extras">{(Object.keys(PERKS) as Perk[]).map((p) => {
              const on = !!s.perks?.includes(p);
              return <button key={p} className={chip(on)} onClick={() => set({ perks: on ? s.perks!.filter((x) => x !== p) : [...(s.perks || []), p] })}>{on ? "[x] " : "[ ] "}{PERKS[p].name}</button>;
            })}</Row>
            <Row label="Leader">{(Object.keys(STYLES) as Style[]).map((st) => <button key={st} className={chip(s.style === st)} onClick={() => set({ style: st })}>{STYLES[st].name}</button>)}
              <button className={chip(!!s.delegate)} onClick={() => set({ delegate: !s.delegate })}>{s.delegate ? "[x]" : "[ ]"} Delegate a task</button></Row>
            <Row label="Manager">{(Object.keys(MGR_ISSUES) as MgrIssue[]).map((i) => {
              const on = !!s.mgrIssues?.includes(i);
              return <button key={i} className={chip(on)} onClick={() => set({ mgrIssues: on ? s.mgrIssues!.filter((x) => x !== i) : [...(s.mgrIssues || []), i] })}>{on ? "[x] " : "[ ] "}{MGR_ISSUES[i].name}</button>;
            })}</Row>
            <Row label="Hygiene"><button className={chip(s.hygiene !== false)} onClick={() => set({ hygiene: s.hygiene === false })}>{s.hygiene === false ? "[x] Bad pay and conditions" : "[OK] Fair pay and conditions"}</button></Row>
            <Row label={`Shift: ${s.hours ?? 1}h`}>
              <input type="range" min={1} max={8} step={0.5} value={s.hours ?? 1} onChange={(e) => set({ hours: Number(e.target.value) })} className="w-full accent-[rgb(var(--accent))]" aria-label="Hours into shift" />
            </Row>
          </fieldset>
          <p className="font-mono text-[11px] text-muted">&gt; challenge 1: 8 hours as a washer, bar above 65%, cost under R$20/hr.<br />&gt; challenge 2: give the manager 2 problems. How much does the team lose by hour 6? Fix one problem and compare.</p>
        </div>
      )}
    </div>
  );
}

function Row({ label, children }: { label: string; children: React.ReactNode }) {
  return <div className="flex flex-wrap items-center gap-1.5"><span className="w-20 shrink-0 font-mono text-[11px] font-bold uppercase text-muted">{label}</span>{children}</div>;
}
