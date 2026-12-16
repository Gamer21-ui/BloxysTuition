"use client";
import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { createPortal } from "react-dom";
import dynamic from "next/dynamic";
import { usePathname, useRouter } from "next/navigation";
import { Check, ChevronLeft, ExternalLink, Gamepad2, Link2, Loader2, Minus, ShoppingBag, Sparkles, Ticket, X } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { Confetti } from "@/components/confetti";
import { UPDATE_TOUR_ID, UPDATE_TOUR_STEPS } from "@/lib/update-tour";
import type { BlockyConfig } from "@/lib/types";
import { cn } from "@/lib/utils";

type Props = {
  /** student: opens by itself and saves progress. preview: the tutor's dry run (opens on "fb:update-tour", saves and pays nothing) */
  mode: "student" | "preview";
  userId?: string;
  startStep?: number;
  linked?: boolean;
  gameUrl?: string | null;
  /** the site tour is showing first: wait until it closes */
  afterTutorial?: boolean;
  /** their avatar, dressed up as Doomsday heroes on the last screen */
  blocky?: BlockyConfig | null;
};
type Wallet = { balance: number; convert_rate: number; convert_step: number; convert_max: number };

const STARTER = 14;            // shown before the claim; the claim returns what the database actually paid
const WANT = 4;                // the tour asks them to convert 4 tokens
// the tutor's preview points at the Me page's game card (the Profile page shows it to students only)
const spots = (preview: boolean): Record<number, { href: string; id: string }> =>
  ({ 3: { href: preview ? "/me#game-link" : "/profile#game-link", id: "game-link" }, 6: { href: "/shop#token-wallet", id: "token-wallet" } });
const TITLES = ["What's new", "Join the game", "Get your link code", "Link your account", "Starter tokens", "Tokens into coins"];
const newId = () => (typeof crypto !== "undefined" && "randomUUID" in crypto ? crypto.randomUUID() : `t${Date.now()}${Math.random().toString(36).slice(2)}`);
const FINAL = UPDATE_TOUR_STEPS + 1;  // after the last step: the Doomsday Heroes screen
// that screen's hero art is fetched only near the end of the tour, not with every page
const HeroLineup = dynamic(() => import("@/components/hero-lineup"), { ssr: false, loading: () => <div className="mt-4 h-[150px]" aria-hidden="true" /> });

/**
 * The update tour: once per student after the Roblox game + Doomsday Heroes update. Six steps, then a
 * Doomsday Heroes screen to celebrate. Skippable, resumes where they left off (saved in update_tours)
 * and never shows again once finished (that last screen closed) or skipped.
 */
export function UpdateTour({ mode, userId, startStep = 1, linked: linkedAtStart = false, gameUrl, afterTutorial = false, blocky }: Props) {
  const preview = mode === "preview";
  const router = useRouter();
  const path = usePathname();
  const sb = useMemo(() => createClient(), []);
  const [mounted, setMounted] = useState(false);
  const [open, setOpen] = useState(!preview && !afterTutorial);
  const [min, setMin] = useState(false);
  const [step, setStep] = useState(Math.min(Math.max(1, startStep), FINAL));
  const [linked, setLinked] = useState(linkedAtStart);
  const [claim, setClaim] = useState<{ tokens: number; balance: number; already: boolean } | null>(null);
  const [wallet, setWallet] = useState<Wallet | null>(null);
  const [conv, setConv] = useState<{ tokens: number; coins: number } | null>(null);
  const [err, setErr] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [askSkip, setAskSkip] = useState(false);
  const rid = useRef(newId());
  const scrollTo = useRef<string | null>(null);
  const over = useRef(false);                 // finished or skipped on this page: never reopen
  const SPOT = spots(preview);
  useEffect(() => setMounted(true), []);

  const save = useCallback((s: number, done = false, skipped = false) => {
    if (preview) return;
    sb.rpc("tour_save", { p_tour: UPDATE_TOUR_ID, p_step: s, p_done: done, p_skipped: skipped }).then(() => {});
  }, [preview, sb]);
  const go = (s: number) => { setErr(null); setAskSkip(false); setStep(s); save(s); };

  // the tutor's preview, and starting after the site tour
  useEffect(() => {
    const start = () => { setStep(1); setLinked(false); setClaim(null); setConv(null); setWallet(null); setErr(null); setMin(false); setOpen(true); };
    const afterSiteTour = () => setTimeout(() => { if (!over.current) setOpen(true); }, 500);
    if (preview) window.addEventListener("fb:update-tour", start);
    else if (afterTutorial) window.addEventListener("fb:tutorial-done", afterSiteTour);
    return () => { window.removeEventListener("fb:update-tour", start); window.removeEventListener("fb:tutorial-done", afterSiteTour); };
  }, [preview, afterTutorial]);

  // step 3 and 6 point at a card on another page: spotlight it once it's on screen
  useEffect(() => {
    const spot = SPOT[step];
    if (!open || min || !spot) return;
    let el: HTMLElement | null = null, tries = 0;
    const t = setInterval(() => {
      el = document.getElementById(spot.id);
      if (el || ++tries > 25) clearInterval(t);
      if (!el) return;
      el.classList.add("fb-tour-spot");
      if (scrollTo.current === spot.id) { el.scrollIntoView({ behavior: "smooth", block: "center" }); scrollTo.current = null; }
      if (step === 6) window.dispatchEvent(new CustomEvent("fb:wallet-amount", { detail: amount(wallet) }));
    }, 300);
    return () => { clearInterval(t); document.getElementById(spot.id)?.classList.remove("fb-tour-spot"); };
  }, [open, min, step, path, wallet]); // eslint-disable-line react-hooks/exhaustive-deps

  // step 4: wait for the game to link the account
  useEffect(() => {
    if (!open || step !== 4 || linked || preview || !userId) return;
    const t = setInterval(async () => {
      const { data } = await sb.from("profiles").select("game_roblox_id").eq("id", userId).maybeSingle();
      if (data?.game_roblox_id) { setLinked(true); router.refresh(); }
    }, 4000);
    return () => clearInterval(t);
  }, [open, step, linked, preview, userId, sb, router]);

  // step 6: the wallet (balance, rate, this week's room), and conversions made in the shop's wallet
  useEffect(() => {
    if (!open || step !== 6) return;
    if (preview) { setWallet({ balance: STARTER, convert_rate: 2.5, convert_step: 2, convert_max: STARTER }); return; }
    sb.rpc("my_tokens").then(({ data }) => data && setWallet(data as Wallet));
    const done = (e: Event) => setConv((e as CustomEvent).detail);
    window.addEventListener("fb:converted", done);
    return () => window.removeEventListener("fb:converted", done);
  }, [open, step, preview, sb]);

  // on the last step, fetch the Doomsday Heroes screen's art so it's ready when they finish
  useEffect(() => { if (open && step >= UPDATE_TOUR_STEPS) void import("@/components/hero-lineup"); }, [open, step]);

  function amount(w: Wallet | null) {
    const s = Math.max(1, w?.convert_step || 1);
    return Math.ceil(WANT / s) * s;          // 4, or the nearest amount the convert step allows
  }

  function show(id: string, href: string) {
    scrollTo.current = id;
    if (path === href.split("#")[0]) document.getElementById(id)?.scrollIntoView({ behavior: "smooth", block: "center" });
    else router.push(href);
  }

  async function claimTokens() {
    setErr(null);
    if (preview) { setClaim({ tokens: STARTER, balance: STARTER, already: false }); return; }
    setBusy(true);
    const { data, error } = await sb.rpc("claim_starter_tokens");
    setBusy(false);
    if (error) return setErr(error.message);
    setClaim(data as { tokens: number; balance: number; already: boolean });
    router.refresh();
  }

  async function convert() {
    setErr(null);
    const n = amount(wallet);
    if (preview) { setConv({ tokens: n, coins: Math.floor(n * (wallet?.convert_rate ?? 2.5)) }); return; }
    setBusy(true);
    const { data, error } = await sb.rpc("convert_tokens", { p_tokens: n, p_request_id: rid.current });
    setBusy(false);
    if (error) return setErr(error.message);
    rid.current = newId();
    setConv({ tokens: data?.tokens ?? n, coins: data?.coins ?? 0 });
    router.refresh();
  }

  // Finish opens the Doomsday Heroes screen; the tour counts as done once that's closed (or they open the Shop)
  function finish() { go(FINAL); }
  function close() { save(FINAL, true); over.current = !preview; setOpen(false); }
  function skip() { save(step, false, true); over.current = !preview; setOpen(false); }
  function openShop() {
    close();
    if (path === "/shop") document.getElementById("doomsday-heroes")?.scrollIntoView({ behavior: "smooth", block: "start" });
    else router.push("/shop#doomsday-heroes");
  }

  if (!mounted || !open) return null;

  // ---------------------------------------------------------------- step bodies (plain functions, not components)
  const n = amount(wallet);
  const coinsFor = (k: number) => Math.floor(k * (wallet?.convert_rate ?? 2.5));
  const body = () => {
    switch (step) {
      case 2: return (<>
        <p>Open the Roblox game and join. Keep this site open in another tab: the next steps happen here.</p>
        {gameUrl
          ? <a href={gameUrl} target="_blank" rel="noopener noreferrer" className="btn btn-primary btn-sm mt-3 w-full"><Gamepad2 size={16} aria-hidden="true" /> Open the game <ExternalLink size={14} aria-hidden="true" /></a>
          : <p className="mt-2 rounded-lg bg-surface2 p-2 text-xs">Your tutor shares the game link. Find the game, join it, then come back here.</p>}
        <div className="mt-3 flex gap-2">{back()}<button className="btn btn-accent btn-sm ml-auto" onClick={() => go(3)}>I&apos;m in the game &gt;&gt;</button></div>
      </>);
      case 3: return linked ? (<>
        <p className="font-bold text-good">[OK] Your account is already linked. Nothing to do here.</p>
        <div className="mt-3 flex gap-2">{back()}<button className="btn btn-accent btn-sm ml-auto" onClick={() => go(5)}>Next &gt;&gt;</button></div>
      </>) : (<>
        <ol className="list-decimal space-y-1 pl-5">
          <li>On your <b>Profile</b>, press <b>Get a link code</b> in the Roblox game box.</li>
          <li>In the game, press <b>Link account</b> and type the 6-character code.</li>
        </ol>
        <p className="mt-2 text-xs text-muted">A code works once and lasts 10 minutes. Never share it: whoever types it gets your rewards.</p>
        <div className="mt-3 flex flex-wrap gap-2">
          {back()}
          <button className="btn btn-primary btn-sm" onClick={() => show("game-link", SPOT[3].href)}><Link2 size={15} aria-hidden="true" /> Show me</button>
          <button className="btn btn-accent btn-sm ml-auto" onClick={() => go(4)}>I typed it &gt;&gt;</button>
        </div>
      </>);
      case 4: return linked ? (<>
        <p className="font-bold text-good">[OK] Linked! Your level, prestige and cosmetics now count in the game, and your wins there earn XP and coins here.</p>
        <div className="mt-3 flex"><button className="btn btn-accent btn-sm ml-auto" onClick={() => go(5)}>Next &gt;&gt;</button></div>
      </>) : (<>
        <p className="flex items-center gap-2"><Loader2 size={16} className="animate-spin" aria-hidden="true" /> Waiting for the game&hellip;</p>
        <p className="mt-1 text-xs text-muted">Type your code in the game&apos;s <b>Link account</b> box. This step finishes by itself as soon as it links.</p>
        <div className="mt-3 flex flex-wrap gap-2">
          <button className="btn btn-ghost btn-sm" onClick={() => go(3)}><ChevronLeft size={15} aria-hidden="true" /> Get a code</button>
          {preview && <button className="btn btn-ghost btn-sm" onClick={() => setLinked(true)}>Pretend it linked</button>}
          <button className="btn btn-ghost btn-sm ml-auto" onClick={() => setMin(true)}>Later</button>
        </div>
      </>);
      case 5: return (<>
        <p>Tokens come from studying, and they turn into coins. Here are <b>{STARTER} starter tokens</b> for linking the game.</p>
        {claim ? (
          <p className="mt-2 font-bold text-good">[OK] {claim.already ? "Already claimed" : `+${claim.tokens} tokens`}. You have {claim.balance} tokens.</p>
        ) : (
          <button className="btn btn-primary btn-sm mt-3 w-full" disabled={busy} onClick={claimTokens}><Ticket size={16} aria-hidden="true" /> Claim {STARTER} tokens</button>
        )}
        <div className="mt-3 flex gap-2">{!claim && !linked && <button className="btn btn-ghost btn-sm" onClick={() => go(3)}><ChevronLeft size={15} aria-hidden="true" /> Link first</button>}
          {claim && <button className="btn btn-accent btn-sm ml-auto" onClick={() => go(6)}>Next &gt;&gt;</button>}</div>
      </>);
      case 6: return (<>
        <p>Turn tokens into coins in the <b>Study tokens</b> box in the Shop{wallet ? <>: {wallet.convert_step} tokens = {coinsFor(wallet.convert_step)} coins</> : null}. Convert {n} now to see how it works.</p>
        {conv ? (
          <p className="mt-2 font-bold text-good">[OK] {conv.tokens} tokens became {conv.coins} coins. Spend them in the Shop, maybe on a Doomsday hero.</p>
        ) : (
          <div className="mt-3 grid grid-cols-2 gap-2">
            <button className="btn btn-ghost btn-sm" onClick={() => show("token-wallet", SPOT[6].href)}>Show me</button>
            <button className="btn btn-primary btn-sm" disabled={busy || !wallet} onClick={convert}>Convert {n} &gt;&gt; {coinsFor(n)} coins</button>
          </div>
        )}
        <div className="mt-3 flex gap-2">{!conv && back()}<button className={cn("btn btn-sm ml-auto", conv || err ? "btn-accent" : "btn-ghost")} onClick={finish}>{conv ? "Finish" : "Finish without converting"}</button></div>
      </>);
      default: return null;
    }
  };
  const back = () => <button className="btn btn-ghost btn-sm" aria-label="Back" onClick={() => go(Math.max(1, step - 1 === 4 && linked ? 3 : step - 1))}><ChevronLeft size={15} aria-hidden="true" /></button>;
  const dots = () => (
    <div className="flex gap-1" aria-hidden="true">{TITLES.map((_, k) => <i key={k} className={cn("h-1.5 rounded-full", k + 1 === step ? "w-5 bg-primary" : k + 1 < step ? "w-1.5 bg-primary/60" : "w-1.5 bg-line")} />)}</div>
  );
  const skipBox = () => askSkip && (
    <div className="mt-3 rounded-lg border-2 border-bad/40 bg-bad/10 p-2 text-xs" role="alert">
      <p>Skip the tour? It won&apos;t come back{!claim ? <>, and the {STARTER} starter tokens are only given here</> : null}.</p>
      <div className="mt-2 flex gap-2"><button className="btn btn-danger btn-sm" onClick={skip}>Skip tour</button><button className="btn btn-ghost btn-sm" onClick={() => setAskSkip(false)}>Keep going</button></div>
    </div>
  );

  // ---------------------------------------------------------------- the end: the Doomsday Heroes pack, with confetti
  if (step === FINAL) {
    const calm = window.matchMedia?.("(prefers-reduced-motion: reduce)").matches;
    return createPortal(
      <div className="fixed inset-0 z-[65] grid place-items-center bg-black/70 p-4" role="dialog" aria-modal="true" aria-labelledby="tour-end-title">
        <div className="relative max-h-[88dvh] w-full max-w-md overflow-y-auto rounded-2xl border-2 border-[#431407] p-5 text-white shadow-2xl"
          style={{ background: "radial-gradient(120% 90% at 50% 0%, #9a3412 0%, #431407 50%, #1c1917 92%)" }}>
          <button className="absolute right-3 top-3 p-1 text-[#fdba74] hover:text-white" aria-label="Close" onClick={close}><X size={20} /></button>
          <div className="pr-8 font-mono text-xs font-bold uppercase tracking-[0.2em] text-[#fdba74]">[ update · tour complete{preview && " · preview"} ]</div>
          <p className="mt-1 font-bold">Nice work, you&apos;re all set. Now the fun part:</p>
          <span className="mt-3 inline-flex items-center gap-1 rounded-full bg-[#f97316] px-2.5 py-0.5 text-xs font-bold uppercase tracking-wider"><Sparkles size={12} aria-hidden="true" /> New in the Shop</span>
          <h2 id="tour-end-title" className="mt-2 font-display text-4xl leading-none">Doomsday Heroes</h2>
          <HeroLineup blocky={blocky} />
          <p className="mt-4 text-sm leading-relaxed text-[#fed7aa]">Eight original heroes, each with a mask and a suit for your avatar, and capes for the strongest four. The Doomsday Warden leads the pack.</p>
          <div className="mt-5 flex items-center gap-2">
            <button className="btn btn-sm border-white/25 bg-white/10 text-white hover:bg-white/20" onClick={close}>Close</button>
            <button className="btn btn-primary ml-auto" onClick={openShop}><ShoppingBag size={16} aria-hidden="true" /> Open the Shop &gt;&gt;</button>
          </div>
        </div>
        {!calm && <Confetti count={80} />}
      </div>,
      document.body,
    );
  }

  // ---------------------------------------------------------------- step 1: what's new (a proper pop-up)
  if (step === 1 && !min) {
    return createPortal(
      <div className="fixed inset-0 z-[65] grid place-items-center bg-black/60 p-4" role="dialog" aria-modal="true" aria-labelledby="tour-new-title">
        <div className="card relative max-h-[88dvh] w-full max-w-md overflow-y-auto p-5">
          <button className="absolute right-3 top-3 p-1 text-muted hover:text-ink" aria-label="Skip the tour" onClick={() => setAskSkip(true)}><X size={20} /></button>
          <div className="font-mono text-xs font-bold uppercase tracking-[0.2em] text-muted">[ update · step 1 of {UPDATE_TOUR_STEPS}{preview && " · preview"} ]</div>
          <h2 id="tour-new-title" className="mt-1 font-display text-2xl">The game is live</h2>
          <ul className="mt-3 space-y-2.5 text-sm leading-relaxed">
            <li><b>&gt;&gt; Roblox game.</b> Build your own school, play mini-games like the Obby of Knowledge, duel classmates in the Duel Arena and collect pets.</li>
            <li><b>&gt;&gt; Linked to this site.</b> Your level, prestige and cosmetics count in the game, and what you win there earns XP and coins here.</li>
            <li><b>&gt;&gt; Doomsday Heroes.</b> Eight original hero sets in the Shop: masks, suits and capes for your avatar.</li>
            <li><b>&gt;&gt; Tokens into coins.</b> Study tokens turn into coins in the Shop, or with Convert in the game.</li>
          </ul>
          <p className="mt-3 rounded-lg bg-surface2 p-2 text-sm"><Sparkles size={14} className="mr-1 inline text-xp" aria-hidden="true" />Five quick steps to link the game, then <b>{STARTER} free tokens</b> to try converting.</p>
          {skipBox()}
          <div className="mt-4 flex items-center gap-2">
            {dots()}
            <button className="btn btn-primary btn-sm ml-auto" onClick={() => go(2)}>Show me &gt;&gt;</button>
          </div>
        </div>
      </div>,
      document.body,
    );
  }

  // ---------------------------------------------------------------- steps 2-6: a small panel that stays while they use the site
  if (min) {
    return createPortal(
      <button onClick={() => setMin(false)} className="fixed bottom-[calc(5.5rem+env(safe-area-inset-bottom))] right-3 z-[65] flex items-center gap-2 rounded-full border-2 border-primary bg-surface px-3 py-2 text-sm font-bold shadow-chunky lg:bottom-6 lg:right-6">
        <Gamepad2 size={16} className="text-primary" aria-hidden="true" /> Update tour · {step}/{UPDATE_TOUR_STEPS}
      </button>,
      document.body,
    );
  }
  return createPortal(
    <section className="fixed inset-x-2 bottom-[calc(5.5rem+env(safe-area-inset-bottom))] z-[65] mx-auto max-w-md rounded-2xl border-2 border-primary bg-surface p-4 text-sm shadow-2xl lg:inset-x-auto lg:bottom-6 lg:right-6 lg:w-[380px]"
      role="dialog" aria-modal="false" aria-labelledby="tour-step-title">
      <div className="flex items-center gap-2">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-muted">Step {step} of {UPDATE_TOUR_STEPS}{preview && " · preview"}</span>
        <span className="ml-auto" />
        <button className="p-1 text-muted hover:text-ink" aria-label="Minimise the tour" onClick={() => setMin(true)}><Minus size={18} /></button>
        <button className="p-1 text-muted hover:text-ink" aria-label="Skip the tour" onClick={() => setAskSkip(true)}><X size={18} /></button>
      </div>
      <h2 id="tour-step-title" className="mt-0.5 flex items-center gap-2 font-display text-xl">
        {(step === 3 || step === 4) && linked ? <Check size={20} className="text-good" aria-hidden="true" /> : null}{TITLES[step - 1]}
      </h2>
      <div className="mt-2 leading-relaxed">{body()}</div>
      {err && <p className="mt-2 text-xs font-bold text-bad" role="status">[!] {err}</p>}
      {skipBox()}
      <div className="mt-3">{dots()}</div>
    </section>,
    document.body,
  );
}

/** Tutor HQ: open the tour as a dry run (nothing is saved or paid). */
export function PreviewUpdateTourButton() {
  return <button type="button" className="btn btn-ghost btn-sm" onClick={() => window.dispatchEvent(new Event("fb:update-tour"))}>Preview the tour</button>;
}
