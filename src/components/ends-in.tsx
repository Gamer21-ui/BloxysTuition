"use client";
import { useEffect, useState } from "react";

// a limited-time sale in the shop: site_settings.limited_ends_at (one date for every item with data.limited)
export type Limited = { endsAt: string; ended: boolean };

const MAX_WAIT = 2_147_000_000;  // setTimeout can't wait longer than about 24.8 days

/**
 * Has the limited-time sale ended? Starts from the server's answer (so the first render matches)
 * and flips by itself if the end passes while the page is open.
 */
export function useEnded(limited: Limited | null | undefined) {
  const [passed, setPassed] = useState(false);
  const endsAt = limited?.endsAt, endedAtLoad = !!limited?.ended;
  useEffect(() => {
    setPassed(false);
    if (!endsAt || endedAtLoad) return;
    const wait = Date.parse(endsAt) - Date.now();
    if (wait <= 0) { setPassed(true); return; }
    if (wait > MAX_WAIT) return;
    const t = setTimeout(() => setPassed(true), wait);
    return () => clearTimeout(t);
  }, [endsAt, endedAtLoad]);
  return endedAtLoad || passed;
}

const pad = (n: number) => String(n).padStart(2, "0");
// 13d 9h · 9h 05m · 4m 09s
function timeLeft(ms: number) {
  const s = Math.floor(ms / 1000), d = Math.floor(s / 86_400), h = Math.floor(s / 3600) % 24, m = Math.floor(s / 60) % 60;
  return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${pad(m)}m` : `${m}m ${pad(s % 60)}s`;
}

/** "Ends in 13d 9h", ticking; "Ended" once it's over. Reads "Limited time" until it's running in the browser. */
export function EndsIn({ at, ended }: { at: string; ended: boolean }) {
  const [now, setNow] = useState<number | null>(null);
  useEffect(() => {
    if (ended) return;
    setNow(Date.now());
    const t = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(t);
  }, [ended]);
  if (ended) return <>Ended</>;
  if (now === null) return <>Limited time</>;
  const left = Date.parse(at) - now;
  return <>{left > 0 ? `Ends in ${timeLeft(left)}` : "Ended"}</>;
}

/** The last day to buy, in Mauritius time: a sale ending at 00:00 on 31 Dec reads "30 Dec". */
export function lastDay(at: string) {
  return new Intl.DateTimeFormat("en-GB", { timeZone: "Indian/Mauritius", day: "numeric", month: "short" }).format(new Date(Date.parse(at) - 1));
}
