"use client";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";
import { Tappable, type SceneProps } from "./scenes";
import { MASLOW, PAY, PERKS, STYLES, motivate, type MotivScene, type Pay, type Perk, type Style } from "@/lib/viz/motivation";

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
  const games = s.division === "games";
  const item = games ? "[game]" : "[car]";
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
          <Blocky role="employee" division={s.division} mood={r.mood} speed={r.speed} working size={88} />
          <div className="font-mono text-[10px] text-muted">{label || (games ? "Kai, tester" : "Washer")}</div>
        </div>
        <div className="relative h-16 flex-1 overflow-hidden rounded-lg border-2 border-dashed border-line bg-surface2">
          <div className="absolute inset-x-0 bottom-3 h-1 bg-line" />
          {[0, 1, 2].map((i) => (
            <motion.span key={`${r.speed}-${i}`} className="absolute bottom-4 font-mono text-xs font-bold"
              initial={{ left: "-15%" }} animate={{ left: "105%" }}
              transition={{ duration: 6 / Math.max(r.speed, 0.2), repeat: Infinity, ease: "linear", delay: (i * 6) / Math.max(r.speed, 0.2) / 3 }}>{item}</motion.span>
          ))}
          <span className="absolute right-1 top-1 font-mono text-[10px] text-muted">{r.unitsPerHour} {games ? "builds" : "cars"}/hr</span>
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
type Node = { id: string; name: string; role: "manager" | "employee"; division?: "cars" | "games"; kids?: Node[] };
const emp = (id: string, name: string, division: "cars" | "games"): Node => ({ id, name, role: "employee", division });
function chart(tall: boolean): Node {
  const washers = [emp("w1", "Washer", "cars"), emp("w2", "Washer", "cars")];
  const sellers = [emp("s1", "Seller", "cars"), emp("s2", "Seller", "cars")];
  const devs = [emp("kai", "Kai", "games"), emp("d2", "Dev", "games"), emp("d3", "Artist", "games"), emp("d4", "Tester", "games")];
  return {
    id: "ceo", name: "CEO Bloxy", role: "manager", kids: [
      { id: "carsMgr", name: "Cars Mgr", role: "manager", division: "cars",
        kids: tall ? [{ id: "washLead", name: "Wash Lead", role: "manager", kids: washers }, { id: "salesLead", name: "Sales Lead", role: "manager", kids: sellers }] : [...washers, ...sellers] },
      { id: "gamesMgr", name: "Studio Mgr", role: "manager", division: "games",
        kids: tall ? [{ id: "devLead", name: "Dev Lead", role: "manager", kids: devs }] : devs },
    ],
  };
}
function OrgNode({ n, s, tap, depth, boss }: { n: Node; s: MotivScene; tap?: SceneProps<unknown>["tap"]; depth: number; boss: number }) {
  const division = n.division || (n.id === "ceo" ? "cars" : (s.division ?? "cars"));
  const mine = motivate({ ...s, division, pay: n.role === "manager" ? "salary" : s.pay, perks: n.role === "manager" ? ["enrichment", "promotion"] : s.perks, delegate: s.delegate && n.id === "kai", style: n.role === "manager" ? undefined : s.style });
  // orders come from above: a manager's low bar slows everyone below (never faster than boss + 25)
  const bar = Math.min(mine.bar, boss + 25);
  const mood = bar >= 65 ? "happy" : bar >= 40 ? "meh" : "angry";
  const hi = new Set(s.hi || []);
  const kids = n.kids || [];
  return (
    <div className="flex flex-col items-center">
      <Tappable id={n.id} tap={tap} className={cn("w-[74px] rounded-lg border-2 bg-surface p-1 text-center", hi.has(n.id) ? "border-accent bg-accent/10" : "border-line")}>
        <Bar value={bar} thin />
        <div className="flex justify-center"><Blocky role={n.role} division={n.division || division} mood={mood} size={44} /></div>
        <div className="truncate text-[10px] font-bold leading-tight">{n.name}</div>
        {kids.length > 0 && <div className="font-mono text-[9px] text-muted">span {kids.length}</div>}
      </Tappable>
      {kids.length > 0 && (
        <>
          <div className="h-3 w-0.5 bg-line" />
          <div className="flex gap-1 border-t-2 border-line pt-2">
            {kids.map((k) => <OrgNode key={k.id} n={k} s={s} tap={tap} depth={depth + 1} boss={bar} />)}
          </div>
        </>
      )}
    </div>
  );
}

const chip = (on: boolean) => cn("rounded-lg border-2 px-2 py-1 text-xs font-bold transition", on ? "border-accent bg-accent/15" : "border-line bg-surface hover:border-accent/50");

export function MotivView({ scene, shared, setShared, sandbox, tap }: SceneProps<MotivScene>) {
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
        <div className="overflow-x-auto pb-1"><div className="mx-auto w-max"><OrgNode n={chart(s.structure === "tall")} s={s} tap={tap} depth={0} boss={75} /></div></div>
        <p className="font-mono text-[11px] text-muted">&gt; orders flow down the chain of command. A manager&apos;s bar caps the team below them (boss + 25).</p>
      </div>
    );
  }

  // floor + sandbox
  return (
    <div className="space-y-3">
      <div className="grid gap-3 md:grid-cols-[110px_1fr]">
        <div className="hidden text-center md:block">
          <Blocky role="manager" mood={motivate(s).bar >= 40 ? "happy" : "meh"} size={96} />
          <div className="font-mono text-[10px] text-muted">{s.division === "games" ? "Studio Mgr" : "Dealership Mgr"}</div>
          {s.style && <div className="font-mono text-[10px]">{STYLES[s.style].name}</div>}
        </div>
        <Station s={s} tap={tap} />
      </div>
      {sandbox && (
        <div className="space-y-2 rounded-xl border-2 border-line bg-surface2 p-3">
          {!setShared && <div className="text-xs font-bold text-muted">[locked] Your tutor controls this</div>}
          <fieldset disabled={!setShared} className="space-y-2">
            <Row label="Division">{(["cars", "games"] as const).map((d) => <button key={d} className={chip(s.division === d)} onClick={() => set({ division: d })}>{d === "cars" ? "Car wash" : "Game studio"}</button>)}</Row>
            <Row label="Pay">{(Object.keys(PAY) as Pay[]).map((p) => <button key={p} className={chip(s.pay === p)} onClick={() => set({ pay: p })}>{PAY[p].name}</button>)}</Row>
            <Row label="Extras">{(Object.keys(PERKS) as Perk[]).map((p) => {
              const on = !!s.perks?.includes(p);
              return <button key={p} className={chip(on)} onClick={() => set({ perks: on ? s.perks!.filter((x) => x !== p) : [...(s.perks || []), p] })}>{on ? "[x] " : "[ ] "}{PERKS[p].name}</button>;
            })}</Row>
            <Row label="Leader">{(Object.keys(STYLES) as Style[]).map((st) => <button key={st} className={chip(s.style === st)} onClick={() => set({ style: st })}>{STYLES[st].name}</button>)}
              <button className={chip(!!s.delegate)} onClick={() => set({ delegate: !s.delegate })}>{s.delegate ? "[x]" : "[ ]"} Delegate a task</button></Row>
            <Row label="Hygiene"><button className={chip(s.hygiene !== false)} onClick={() => set({ hygiene: s.hygiene === false })}>{s.hygiene === false ? "[x] Bad pay and conditions" : "[OK] Fair pay and conditions"}</button></Row>
            <Row label={`Shift: ${s.hours ?? 1}h`}>
              <input type="range" min={1} max={8} step={0.5} value={s.hours ?? 1} onChange={(e) => set({ hours: Number(e.target.value) })} className="w-full accent-[rgb(var(--accent))]" aria-label="Hours into shift" />
            </Row>
          </fieldset>
          <p className="font-mono text-[11px] text-muted">&gt; challenge: reach 8 hours on the car wash with the bar above 65% and cost under R$20/hr.</p>
        </div>
      )}
    </div>
  );
}

function Row({ label, children }: { label: string; children: React.ReactNode }) {
  return <div className="flex flex-wrap items-center gap-1.5"><span className="w-20 shrink-0 font-mono text-[11px] font-bold uppercase text-muted">{label}</span>{children}</div>;
}
