"use client";
import { motion } from "framer-motion";
import { cn } from "@/lib/utils";
import { Tappable, type SceneProps } from "./scenes";
import { INT_STAGES, type SoftScene } from "@/lib/viz/software";
import type { NetScene } from "@/lib/viz/network";
import { JOURNEY, type WebScene } from "@/lib/viz/web";

const box = (on: boolean, extra?: string) => cn("rounded-xl border-2 p-3 transition", on ? "border-accent bg-accent/10 shadow-[0_0_14px_rgb(var(--accent)/0.35)]" : "border-line bg-surface", extra);

/* ------------------------------------------------------------------ Topic 4: software */
const LAYERS = [
  { id: "apps", name: "Application software", note: "word processor, browser, games: help the user do a task", icon: "📝" },
  { id: "os", name: "Operating system", note: "manages memory, files, devices, security, interrupts, the interface", icon: "🪟" },
  { id: "firmware", name: "Firmware (bootloader)", note: "stored in ROM: starts the hardware and loads the OS", icon: "🔧" },
  { id: "hardware", name: "Hardware", note: "CPU, RAM, storage, input and output devices", icon: "🖥️" },
];

export function SoftView({ scene, tap }: SceneProps<SoftScene>) {
  const hi = new Set(scene.hi || []);
  if (scene.mode === "layers") return (
    <div className="grid gap-3 md:grid-cols-[1fr_200px]">
      <div className="space-y-2">
        {LAYERS.map((l, i) => (
          <motion.div key={l.id} initial={{ opacity: 0, y: -8 }} animate={{ opacity: 1, y: 0 }} transition={{ delay: (LAYERS.length - i) * 0.12 }}>
            <Tappable id={l.id} tap={tap} className={box(hi.has(l.id), "flex w-full items-center gap-3 text-left")}>
              <span className="text-3xl">{l.icon}</span>
              <span className="min-w-0"><span className="block font-display text-lg leading-tight">{l.name}</span><span className="block text-xs text-muted">{l.note}</span></span>
              {l.id === "os" && <span className="ml-auto shrink-0 rounded bg-surface2 px-2 py-0.5 font-mono text-[10px] font-bold">SYSTEM</span>}
              {l.id === "apps" && <span className="ml-auto shrink-0 rounded bg-surface2 px-2 py-0.5 font-mono text-[10px] font-bold">APPLICATION</span>}
            </Tappable>
          </motion.div>
        ))}
      </div>
      <div className={box(hi.has("utility"), "text-sm")}>
        <div className="font-display">Utility software <span className="font-mono text-[10px]">(SYSTEM)</span></div>
        <div className="mt-1 text-xs text-muted">Looks after the computer:</div>
        <ul className="mt-1 space-y-0.5 text-xs">{["🛡️ anti-virus", "🧹 defragmentation", "💾 backup", "🗜️ compression"].map((x) => <li key={x}>{x}</li>)}</ul>
        <div className="mt-2 font-mono text-[10px] text-muted">each layer depends on the one below ▼</div>
      </div>
    </div>
  );
  if (scene.mode === "interrupt") {
    const st = scene.istage ?? 0;
    return (
      <div className="grid gap-3 md:grid-cols-[1fr_1fr]">
        <div className={box(true, "relative overflow-hidden")}>
          <div className="flex items-center justify-between"><span className="font-display text-xl">CPU</span>
            <span className={cn("rounded px-2 py-0.5 font-mono text-xs font-bold", st >= 4 && st < 5 ? "bg-warn text-white" : "bg-surface2")}>{st >= 4 && st < 5 ? "RUNNING ISR" : "RUNNING Program A"}</span></div>
          <div className="mt-3 flex items-center gap-3">
            <motion.span className="text-4xl" animate={st === 1 ? { rotate: [0, -10, 10, 0] } : {}} transition={{ repeat: st === 1 ? Infinity : 0, duration: 0.6 }}>⌨️</motion.span>
            <motion.div className="h-1 flex-1 rounded bg-warn" initial={{ scaleX: 0 }} animate={{ scaleX: st >= 1 ? 1 : 0 }} style={{ originX: 0 }} />
            <span className="rounded border-2 border-warn px-2 py-1 font-mono text-xs font-bold">INTERRUPT</span>
          </div>
          <div className="mt-3 rounded-lg border-2 border-dashed border-line p-2 font-mono text-xs">
            <div className="text-muted">STACK (saved state)</div>
            <motion.div animate={{ opacity: st >= 3 && st < 5 ? 1 : 0.25 }}>PC=0042 · ACC=17 · CIR=ADD 5</motion.div>
          </div>
        </div>
        <ol className="space-y-1.5">
          {INT_STAGES.map((s, i) => (
            <li key={s} className={cn("flex gap-2 rounded-lg border-2 px-2 py-1.5 text-sm transition", i === st ? "border-accent bg-accent/10 font-bold" : i < st ? "border-line opacity-70" : "border-line opacity-40")}>
              <span className="font-mono text-xs">{i}</span><span>{s}</span>
            </li>
          ))}
        </ol>
      </div>
    );
  }
  // translators
  const src = scene.trans === "assembler" ? ["LDA 4", "ADD 5", "STO 6", "END"] : ["x ← 5", "y ← x * 2", "OUTPUT z", "OUTPUT y"];
  const kind = scene.trans || "compiler";
  return (
    <div className="grid gap-3 md:grid-cols-[1fr_auto_1fr]">
      <div className={box(false)}>
        <div className="mb-1 text-xs font-bold uppercase tracking-wider text-muted">{kind === "assembler" ? "Assembly (low-level)" : "High-level source code"}</div>
        <ol className="space-y-1 font-mono text-sm">{src.map((l, i) => (
          <motion.li key={l} initial={{ opacity: 0.4 }} animate={{ opacity: kind === "interpreter" ? (i <= 2 ? 1 : 0.35) : 1 }} transition={{ delay: kind === "interpreter" ? i * 0.5 : 0 }}
            className={cn("rounded px-2", scene.error && i === 2 && kind !== "assembler" && "bg-bad/15 text-bad")}>{i + 1}  {l}</motion.li>))}</ol>
      </div>
      <div className="grid place-items-center">
        <div className={box(true, "text-center")}>
          <div className="text-3xl">{kind === "compiler" ? "🏭" : kind === "interpreter" ? "🗣️" : "🔩"}</div>
          <div className="font-display capitalize">{kind}</div>
          <div className="text-[11px] text-muted">{kind === "compiler" ? "whole program at once" : kind === "interpreter" ? "one line at a time" : "mnemonics → machine code"}</div>
        </div>
      </div>
      <div className={box(false)}>
        <div className="mb-1 text-xs font-bold uppercase tracking-wider text-muted">Output</div>
        {kind === "compiler" && (scene.error
          ? <div className="space-y-1 text-sm"><div className="font-bold text-bad">Error report (all at the end):</div><div className="font-mono text-xs">line 3: z is not defined</div><div className="text-xs text-muted">Fix it, compile again → <b>game.exe</b> (runs without the compiler)</div></div>
          : <div className="font-mono text-sm">📦 game.exe</div>)}
        {kind === "interpreter" && <div className="space-y-1 font-mono text-xs"><div>line 1 ✓ ran</div><div>line 2 ✓ ran</div><div className="font-bold text-bad">line 3 ✗ STOP: z is not defined</div><div className="text-muted">(no executable file)</div></div>}
        {kind === "assembler" && <div className="space-y-1 font-mono text-xs">{["0001 0100", "0010 0101", "0011 0110", "0000 0000"].map((b) => <div key={b}>{b}</div>)}<div className="text-muted">machine code (binary)</div></div>}
      </div>
    </div>
  );
}

/* ------------------------------------------------------------------ Topic 2: data transmission */
const ROUTES = [["A", "B", "D"], ["A", "C", "D"], ["A", "B", "C", "D"], ["A", "C", "D"]];
const NODES: Record<string, [number, number]> = { S: [6, 50], A: [26, 50], B: [50, 22], C: [50, 78], D: [74, 50], R: [94, 50] };

export function NetView({ scene, tap }: SceneProps<NetScene>) {
  const hi = new Set(scene.hi || []);
  if (scene.mode === "packets") {
    const order = scene.sorted ? [1, 2, 3, 4] : [3, 1, 4, 2];
    return (
      <div className="space-y-3">
        <div className="grid gap-3 md:grid-cols-[1fr_1.2fr]">
          <div className={box(false)}>
            <div className="mb-2 text-xs font-bold uppercase tracking-wider text-muted">photo.jpg → 4 packets</div>
            <div className="flex overflow-hidden rounded-lg border-2 border-line font-mono text-[11px]">
              <Tappable id="header" tap={tap} className={cn("flex-[1.2] p-2", hi.has("header") ? "bg-sky-500/25" : "bg-sky-500/10")}><b>HEADER</b><br />from 10.0.0.5<br />to 82.13.4.9<br />packet 1 of 4</Tappable>
              <Tappable id="payload" tap={tap} className={cn("flex-[2] border-x-2 border-line p-2", hi.has("payload") ? "bg-emerald-500/25" : "bg-emerald-500/10")}><b>PAYLOAD</b><br />the actual data<br />(part of the photo)</Tappable>
              <Tappable id="trailer" tap={tap} className={cn("flex-1 p-2", hi.has("trailer") ? "bg-amber-500/25" : "bg-amber-500/10")}><b>TRAILER</b><br />end marker<br />error check</Tappable>
            </div>
          </div>
          <div className={box(false, "relative h-44")}>
            <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="absolute inset-0 h-full w-full">
              {[["S", "A"], ["A", "B"], ["A", "C"], ["B", "D"], ["C", "D"], ["B", "C"], ["D", "R"]].map(([a, b]) => (
                <line key={a + b} x1={NODES[a][0]} y1={NODES[a][1]} x2={NODES[b][0]} y2={NODES[b][1]} stroke="currentColor" strokeOpacity={0.25} strokeWidth={1} vectorEffect="non-scaling-stroke" />
              ))}
            </svg>
            {Object.entries(NODES).map(([k, [x, y]]) => (
              <div key={k} className="absolute -translate-x-1/2 -translate-y-1/2 text-center text-[10px] font-bold" style={{ left: `${x}%`, top: `${y}%` }}>
                <div className="text-xl">{k === "S" ? "💻" : k === "R" ? "🖥️" : "📶"}</div>{k === "S" ? "sender" : k === "R" ? "receiver" : "router"}
              </div>
            ))}
            {scene.route && ROUTES.map((r, i) => {
              const pts = ["S", ...r, "R"].map((n) => NODES[n]);
              return (
                <motion.div key={i} className="absolute grid h-5 w-5 -translate-x-1/2 -translate-y-1/2 place-items-center rounded bg-accent font-mono text-[10px] font-bold text-white shadow"
                  initial={{ left: `${pts[0][0]}%`, top: `${pts[0][1]}%` }}
                  animate={{ left: pts.map((p) => `${p[0]}%`), top: pts.map((p) => `${p[1]}%`) }}
                  transition={{ duration: 3.2 + i * 0.4, delay: i * 0.35, repeat: scene.arrived ? 0 : Infinity, repeatDelay: 0.8 }}>{i + 1}</motion.div>
              );
            })}
          </div>
        </div>
        {scene.arrived && (
          <div className={box(true, "flex flex-wrap items-center gap-2 text-sm")}>
            <span className="font-bold">Arrived:</span>
            {order.map((n) => <motion.span key={n} layout className="rounded bg-accent px-2 py-0.5 font-mono font-bold text-white">{n}</motion.span>)}
            <span className="text-xs text-muted">{scene.sorted ? "→ put back in order using the packet numbers ✓" : "out of order!"}</span>
          </div>
        )}
      </div>
    );
  }
  if (scene.mode === "parity") {
    const bits = scene.bits || [];
    const ones = bits.filter((b) => b === 1).length;
    return (
      <div className="space-y-3">
        <div className={box(true)}>
          <div className="mb-2 text-xs font-bold uppercase tracking-wider text-muted">{scene.parity} parity · the left bit is the parity bit</div>
          <div className="flex justify-center gap-1 font-mono">
            {bits.map((b, i) => (
              <span key={i} className={cn("grid h-11 w-9 place-items-center rounded border-2 text-xl font-bold",
                i === 0 ? "border-xp bg-xp/15" : "border-line bg-surface2", scene.flip === i && "!border-bad !bg-bad/20")}>{b}</span>
            ))}
          </div>
          <div className="mt-2 text-center text-sm">Count the 1s: <b>{ones}</b> · {scene.parity} parity needs an <b>{scene.parity}</b> count</div>
        </div>
        {scene.arq && (
          <div className="grid gap-2 text-center text-sm md:grid-cols-3">
            <div className={box(false)}>📤 Sender: sends data, starts a <b>timer</b></div>
            <div className={box(false)}>📥 Receiver: error found → <b>no acknowledgement</b></div>
            <div className={box(true)}>⏰ <b>Timeout</b> → the sender <b>resends</b> the data</div>
          </div>
        )}
      </div>
    );
  }
  if (scene.mode === "modes") {
    const wires = scene.tx === "parallel" ? 8 : 1;
    const dir = scene.dir;
    return (
      <div className="space-y-3">
        <div className={box(true)}>
          <div className="mb-2 text-xs font-bold uppercase tracking-wider text-muted">{scene.tx === "parallel" ? "Parallel: 8 bits at once, 8 wires" : "Serial: 1 bit at a time, 1 wire"}</div>
          <div className="space-y-1">
            {Array.from({ length: wires }).map((_, w) => (
              <div key={w} className="relative h-4 overflow-hidden rounded bg-surface2">
                {Array.from({ length: scene.tx === "parallel" ? 1 : 6 }).map((__, k) => (
                  <motion.span key={k} className="absolute top-0 grid h-4 w-4 place-items-center rounded bg-accent font-mono text-[9px] font-bold text-white"
                    initial={{ left: "-5%" }} animate={{ left: "100%" }}
                    transition={{ duration: 2.4 + (scene.tx === "parallel" ? w * 0.12 : 0), delay: k * 0.4, repeat: Infinity, ease: "linear" }}>{(w + k) % 2}</motion.span>
                ))}
              </div>
            ))}
          </div>
          {scene.tx === "parallel" && <div className="mt-1 text-xs text-muted">Notice the bits drifting apart: that's <b>skew</b>.</div>}
        </div>
        {dir && (
          <div className="grid grid-cols-3 gap-2 text-center text-xs">
            {([["simplex", "📺 → 👀", "one way only"], ["half", "📻 ⇄ 📻", "both ways, one at a time"], ["full", "📞 ⇆ 📞", "both ways at once"]] as const).map(([k, pic, note]) => (
              <div key={k} className={box(dir === k)}><div className="text-2xl">{pic}</div><div className="font-bold capitalize">{k === "half" ? "half-duplex" : k === "full" ? "full-duplex" : k}</div><div className="text-muted">{note}</div></div>
            ))}
          </div>
        )}
      </div>
    );
  }
  // encryption
  const asym = scene.crypto === "asymmetric";
  return (
    <div className="grid items-center gap-2 text-center text-sm md:grid-cols-[1fr_auto_1fr_auto_1fr]">
      <div className={box(false)}><div className="text-3xl">📝</div><b>Plaintext</b><div className="font-mono text-xs">PIN is 4821</div></div>
      <div className="text-xs">{asym ? <>🔓 encrypt with<br /><b>receiver&apos;s PUBLIC key</b></> : <>🔑 encrypt with<br /><b>the shared key</b></>}</div>
      <div className={box(true)}><div className="text-3xl">🔒</div><b>Ciphertext</b><div className="break-all font-mono text-xs">x9#Qz!m2@Lp</div><div className="text-[10px] text-muted">useless if intercepted</div></div>
      <div className="text-xs">{asym ? <>🗝️ decrypt with<br /><b>receiver&apos;s PRIVATE key</b></> : <>🔑 decrypt with<br /><b>the same shared key</b></>}</div>
      <div className={box(false)}><div className="text-3xl">📝</div><b>Plaintext</b><div className="font-mono text-xs">PIN is 4821</div></div>
    </div>
  );
}

/* ------------------------------------------------------------------ Topic 5: the internet */
export function WebView({ scene, tap }: SceneProps<WebScene>) {
  if (scene.mode === "url") return (
    <div className={box(true, "text-center")}>
      <div className="mb-3 text-xs font-bold uppercase tracking-wider text-muted">Uniform Resource Locator (URL)</div>
      <div className="flex flex-wrap items-center justify-center gap-1 font-mono text-base sm:text-xl">
        <Tappable id="protocol" tap={tap} className="rounded bg-sky-500/15 px-2 py-1">https://</Tappable>
        <Tappable id="domain" tap={tap} className="rounded bg-emerald-500/15 px-2 py-1">www.mauribank.mu</Tappable>
        <Tappable id="path" tap={tap} className="rounded bg-amber-500/15 px-2 py-1">/accounts/login.html</Tappable>
      </div>
      <div className="mt-3 grid grid-cols-3 gap-2 text-xs text-muted"><span>protocol</span><span>domain name</span><span>path / file name</span></div>
    </div>
  );
  if (scene.mode === "journey") {
    const st = scene.stage ?? 0;
    const node = (on: boolean, icon: string, name: string, sub: string) => (
      <div className={box(on, "text-center")}><div className="text-3xl">{icon}</div><div className="font-bold">{name}</div><div className="text-[11px] text-muted">{sub}</div></div>
    );
    return (
      <div className="space-y-3">
        <div className="grid items-center gap-2 md:grid-cols-[1fr_auto_1fr_auto_1fr]">
          {node(st === 0 || st === 5, "💻", "Web browser", scene.https ? "🔒 https://www.mauribank.mu" : "www.mauribank.mu")}
          <div className="text-center text-xl text-muted">⇄</div>
          {node(st === 1 || st === 2, "📖", "DNS server", st >= 2 ? "→ 82.13.4.9" : "name → IP address")}
          <div className="text-center text-xl text-muted">⇄</div>
          {node(st === 3 || st === 4, "🖥️", "Web server", st >= 4 ? "sends the HTML" : "at 82.13.4.9")}
        </div>
        <ol className="grid gap-1 text-sm md:grid-cols-2">
          {JOURNEY.map((j, i) => <li key={j} className={cn("rounded-lg border-2 px-2 py-1", i <= st ? "border-accent/60" : "border-line opacity-40", i === st && "bg-accent/10 font-bold")}>{i + 1}. {j}</li>)}
        </ol>
        {scene.cookies && (
          <div className="grid grid-cols-2 gap-2 text-center text-xs">
            <div className={box(false)}>🍪 <b>Session cookie</b><br />deleted when the browser closes (your basket)</div>
            <div className={box(true)}>🍪 <b>Persistent cookie</b><br />stays until it expires (&quot;remember me&quot;)</div>
          </div>
        )}
      </div>
    );
  }
  const t = scene.threat;
  if (t === "phishing") return (
    <div className={box(true, "space-y-1 text-sm")}>
      <div className="text-xs text-muted">From: <span className="font-mono">security@maur1bank-alerts.com</span> <span className="rounded bg-bad/15 px-1 text-bad">1 instead of i!</span></div>
      <div className="font-bold">URGENT: your account will be closed in 24 hours <span className="rounded bg-bad/15 px-1 text-xs font-normal text-bad">urgency</span></div>
      <div>Dear Customer, kindly log in below to keep you&apos;re account. <span className="rounded bg-bad/15 px-1 text-xs text-bad">generic + spelling</span></div>
      <div className="font-mono text-accent underline">http://maur1bank-verify.xyz/login <span className="rounded bg-bad/15 px-1 text-xs text-bad no-underline">fake link, no https</span></div>
    </div>
  );
  if (t === "pharming") return (
    <div className="grid items-center gap-2 text-center text-sm md:grid-cols-[1fr_auto_1fr_auto_1fr]">
      <div className={box(false)}>💻 You type the <b>correct</b> address<div className="font-mono text-xs">www.mauribank.mu</div></div>
      <div className="text-xl">→</div>
      <div className={box(true, "border-bad")}>☠️ Malicious code / poisoned DNS<div className="text-xs text-muted">swaps the real IP for a fake one</div></div>
      <div className="text-xl">→</div>
      <div className={box(false, "border-bad bg-bad/10")}>🎭 <b>Fake bank site</b><div className="text-xs text-muted">steals your login</div></div>
    </div>
  );
  if (t === "ddos") return (
    <div className={box(true, "relative h-44 overflow-hidden")}>
      <div className="absolute right-4 top-1/2 -translate-y-1/2 text-center"><motion.div className="text-5xl" animate={{ rotate: [0, -4, 4, 0] }} transition={{ repeat: Infinity, duration: 0.4 }}>🖥️</motion.div><div className="text-xs font-bold text-bad">SERVER OVERLOADED</div></div>
      {Array.from({ length: 10 }).map((_, i) => (
        <motion.span key={i} className="absolute text-lg" style={{ left: "4%", top: `${8 + i * 9}%` }} animate={{ left: ["4%", "70%"], opacity: [1, 0] }} transition={{ duration: 1.2, delay: i * 0.15, repeat: Infinity }}>🤖</motion.span>
      ))}
      <div className="absolute bottom-2 left-3 text-xs text-muted">a botnet of infected computers</div>
      <div className="absolute bottom-2 right-3 text-xs">🙋 real users: <b>can&apos;t get in</b></div>
    </div>
  );
  return (
    <div className="grid items-center gap-2 text-center text-sm md:grid-cols-[1fr_auto_1fr]">
      <div className="space-y-1">{["✅ web page request", "⛔ unknown port scan", "✅ email", "⛔ blocked IP address"].map((x) => <div key={x} className={box(false, "py-1 text-xs")}>{x}</div>)}</div>
      <div className={box(true)}><div className="text-3xl">🧱</div><b>Firewall</b><div className="text-[11px] text-muted">checks every packet in and out against its rules</div></div>
      <div className={box(false)}><div className="text-3xl">🏠</div><b>Your network</b><div className="text-[11px] text-muted">+ anti-malware, 2-step verification, updates, access levels</div></div>
    </div>
  );
}
