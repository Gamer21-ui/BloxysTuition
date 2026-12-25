"use client";
import { memo, useEffect, useState } from "react";
import { PartyPopper, Snowflake, Sparkles, X, Zap } from "lucide-react";
import { countdown, doubleXpName, holidayAt, type Holiday } from "@/lib/holiday";
import { cn } from "@/lib/utils";

const SNOW_OFF = "holiday-snow-off";                                   // localStorage "1": this browser turned the snow off
const hideKey = (h: Holiday) => `holiday-hide:${h.year}:${h.phase}`;   // localStorage "1": strip hidden for this part

/**
 * The strip at the top of every page over the holidays (24 Dec - 2 Jan, Mauritius time): Merry Christmas, a countdown
 * to the New Year, then Happy New Year, with light snow (never with "reduce motion"; it can be turned off, or the strip
 * hidden until the next part of the holidays). It also says when the tutor's double XP switch is on, all year.
 * The first render is the server's answer; then it follows the browser's clock, so an open page moves on at midnight.
 */
export function HolidayBanner({ initial, doubleXp }: { initial: Holiday | null; doubleXp: boolean }) {
  const [now, setNow] = useState<number | null>(null);
  const [hidden, setHidden] = useState(false);
  const [snow, setSnow] = useState(false);       // no snow until the browser says it's welcome
  const [calm, setCalm] = useState(false);       // "reduce motion" is on: no snow, no snow button
  const h = now === null ? initial : holidayAt(now);
  const counting = h?.phase === "newyear";
  const key = h ? hideKey(h) : null;

  // every second while counting down to the New Year, else every minute (enough to notice midnight)
  useEffect(() => {
    setNow(Date.now());
    const t = setInterval(() => setNow(Date.now()), counting ? 1000 : 60_000);
    return () => clearInterval(t);
  }, [counting]);
  // this browser's choices, read again for each part of the holidays
  useEffect(() => {
    if (!key) return;
    let off = false, gone = false;
    try { off = localStorage.getItem(SNOW_OFF) === "1"; gone = localStorage.getItem(key) === "1"; } catch { /* private mode */ }
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    setHidden(gone); setCalm(reduce); setSnow(!off && !reduce);
  }, [key]);

  if (!h && !doubleXp) return null;
  const greet = !!h && !hidden;
  const save = (k: string, on: boolean) => { try { if (on) localStorage.setItem(k, "1"); else localStorage.removeItem(k); } catch { /* private mode */ } };
  const toggleSnow = () => { save(SNOW_OFF, snow); setSnow(!snow); };
  const hide = () => { if (key) save(key, true); setHidden(true); };
  const Icon = h?.phase === "christmas" ? Snowflake : h?.phase === "newyear" ? Sparkles : PartyPopper;
  const left = h && now !== null ? Math.max(0, h.newYearAt - now) : null;
  const text = !h ? "" : h.phase === "christmas" ? "Merry Christmas! Thanks for learning with us this year."
    : h.phase === "happy" ? `Happy New Year! Welcome to ${h.year}.`
    : `Countdown to ${h.year}` + (left === null ? "" : `: ${countdown(left)}`);

  return (
    <>
      {(greet || doubleXp) && (
        <div className="card mb-4 space-y-2 px-3 py-2 text-sm font-bold">
          {greet && (
            // phones: the buttons move under a long greeting
            <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
              <span className="flex min-w-0 items-center gap-2 py-0.5">
                <Icon size={18} className={cn("shrink-0", h?.phase === "christmas" ? "text-accent" : "text-warn")} aria-hidden="true" />
                <span className="tabular-nums">{text}</span>
              </span>
              {now !== null && (
                <span className="ml-auto flex shrink-0 items-center gap-1">
                  {!calm && (
                    <button type="button" onClick={toggleSnow} aria-pressed={snow} className={cn("chip", snow ? "text-accent" : "text-muted")}>
                      <Snowflake size={12} aria-hidden="true" /> Snow {snow ? "on" : "off"}
                    </button>
                  )}
                  <button type="button" onClick={hide} aria-label="Hide the holiday banner" title={h?.phase === "christmas" ? "Hide: it comes back for the New Year" : "Hide"}
                    className="grid h-7 w-7 place-items-center rounded-full text-muted hover:bg-surface2 hover:text-ink">
                    <X size={16} aria-hidden="true" />
                  </button>
                </span>
              )}
            </div>
          )}
          {doubleXp && (
            <div className="flex items-start gap-2 rounded-[calc(var(--radius)*0.6)] bg-xp/15 px-2 py-1.5">
              <Zap size={16} className="mt-0.5 shrink-0 text-coin" fill="currentColor" aria-hidden="true" />
              <span>{doubleXpName(h)} is on! <span className="font-semibold text-muted">2x XP for quizzes, homework, classes, games, battles and the Roblox game.</span></span>
            </div>
          )}
        </div>
      )}
      {greet && snow && <Snowfall />}
    </>
  );
}

/** light snow over the page content (under the header and menus); clicks go straight through it */
const Snowfall = memo(function Snowfall() {
  const [flakes] = useState(() => Array.from({ length: 40 }, (_, i) => ({
    left: Math.random() * 100, size: 3 + Math.random() * 4, fall: 10 + Math.random() * 10, delay: -Math.random() * 20,
    sway: 2.5 + Math.random() * 3, alpha: 0.45 + Math.random() * 0.5, phone: i % 2 === 0,   // half of them on phones
  })));
  return (
    <div className="snow pointer-events-none fixed inset-0 z-20 overflow-hidden" aria-hidden="true">
      {flakes.map((f, i) => (
        <span key={i} className={cn("snowflake", !f.phone && "max-sm:hidden")} style={{ left: `${f.left}%`, animationDuration: `${f.fall}s`, animationDelay: `${f.delay}s` }}>
          <i style={{ width: f.size, height: f.size, opacity: f.alpha, animationDuration: `${f.sway}s` }} />
        </span>
      ))}
    </div>
  );
});
