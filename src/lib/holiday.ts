// Christmas and New Year on the site, by Mauritius dates (UTC+4 all year, no daylight saving). Every year:
//   24-26 Dec  "christmas"  Merry Christmas
//   27-31 Dec  "newyear"    a countdown to 1 Jan 00:00
//   1-2 Jan    "happy"      Happy New Year
// and nothing the rest of the year. Shown by src/components/holiday-banner.tsx (with light snow).

export type HolidayPhase = "christmas" | "newyear" | "happy";
/** year: the year that starts (2027 over Christmas 2026); newYearAt: 1 Jan 00:00 Mauritius time, in ms */
export type Holiday = { phase: HolidayPhase; year: number; newYearAt: number };

const MU = 4 * 3600_000;

/** the holiday at a moment (ms), or null */
export function holidayAt(t: number): Holiday | null {
  const d = new Date(t + MU);                          // read with getUTC* = the Mauritius date
  const y = d.getUTCFullYear(), m = d.getUTCMonth(), day = d.getUTCDate();
  if (m === 11 && day >= 24) return { phase: day <= 26 ? "christmas" : "newyear", year: y + 1, newYearAt: Date.UTC(y + 1, 0, 1) - MU };
  if (m === 0 && day <= 2) return { phase: "happy", year: y, newYearAt: Date.UTC(y, 0, 1) - MU };
  return null;
}

/** what the tutor's double XP switch is called on the banner */
export function doubleXpName(h: Holiday | null) {
  return !h ? "Double XP" : h.phase === "christmas" ? "Christmas double XP" : "New Year double XP";
}

const pad = (n: number) => String(n).padStart(2, "0");
/** 6d 4h · 4h 05m · 3m 09s (like the shop's limited-time countdown) */
export function countdown(ms: number) {
  const s = Math.max(0, Math.floor(ms / 1000)), d = Math.floor(s / 86_400), h = Math.floor(s / 3600) % 24, m = Math.floor(s / 60) % 60;
  return d > 0 ? `${d}d ${h}h` : h > 0 ? `${h}h ${pad(m)}m` : `${m}m ${pad(s % 60)}s`;
}
