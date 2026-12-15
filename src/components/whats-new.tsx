"use client";
import { useEffect, useState } from "react";
import { AnimatePresence, motion } from "framer-motion";

/**
 * "What's new" note shown once per update when someone opens the app again.
 * Bump UPDATE_ID and edit CHANGES for the next one. Seen-state is kept on the device.
 */
const UPDATE_ID = "2026-12-01-season-1";
const CHANGES: { title: string; text: string }[] = [
  { title: "Season 1 is live", text: "Runs until 30 December, 23:59. Every bit of XP you earn from now counts on the Season XP leaderboard." },
  { title: "Ranked starts fresh", text: "Everyone is back to 1000. Climb the Ranked ladder before the season ends." },
  { title: "Rewards", text: "Top 10 on Season XP and on Ranked: #1 gets 1000 coins, a Champion title and the Season Champion name style. Top 3 get the Season Frame. Top 10 get 150+ coins and a Season 1 title." },
  { title: "Bounty claimed", text: "End a Wanted player's streak and you get the full BOUNTY CLAIMED moment. Stay Wanted and keep winning for a daily survivor bonus." },
  { title: "Vote to skip", text: "In Past-paper Duels and Order Races, skip the answer screen once everyone is ready. Duels also have their own chill revision music now." },
];

export function WhatsNew({ skip = false, hold = false }: { skip?: boolean; hold?: boolean }) {
  const [open, setOpen] = useState(false);
  const key = `fb_seen_update_${UPDATE_ID}`;
  useEffect(() => {
    try {
      if (localStorage.getItem(key)) return;
      if (skip) { localStorage.setItem(key, "1"); return; }   // brand-new students get the site tour instead
      if (hold) return;                                        // the update tour is showing: open on a later visit
      const t = setTimeout(() => setOpen(true), 900);
      return () => clearTimeout(t);
    } catch { /* storage blocked: just don't show it */ }
  }, [key, skip, hold]);
  const close = () => { setOpen(false); try { localStorage.setItem(key, "1"); } catch { /* ignore */ } };

  return (
    <AnimatePresence>
      {open && (
        <motion.div className="fixed inset-0 z-[70] grid place-items-center bg-black/60 p-4" initial={{ opacity: 0 }} animate={{ opacity: 1 }} exit={{ opacity: 0 }}
          onClick={close} role="dialog" aria-modal="true" aria-labelledby="whats-new-title">
          <motion.div className="card max-h-[85dvh] w-full max-w-lg overflow-y-auto p-5" initial={{ y: 24, scale: 0.96 }} animate={{ y: 0, scale: 1 }} exit={{ y: 24, opacity: 0 }}
            onClick={(e) => e.stopPropagation()}>
            <div className="font-mono text-xs font-bold uppercase tracking-[0.25em] text-muted">[ season 1 · 1 Dec ]</div>
            <h2 id="whats-new-title" className="mt-1 font-display text-2xl">Season 1 starts now</h2>
            <p className="mt-2 text-sm leading-relaxed">
              Thank you for showing up through the holidays. This month every quiz, battle and homework counts towards Season 1.
              Small steps every day beat one big cram. I&apos;ll keep doing my part to help you succeed.
            </p>
            <div className="mt-4 font-mono text-xs font-bold uppercase tracking-wider text-muted">What&apos;s new</div>
            <ul className="mt-2 space-y-2">
              {CHANGES.map((c) => (
                <li key={c.title} className="flex gap-2 text-sm">
                  <span className="font-mono font-bold text-accent">&gt;</span>
                  <span><b>{c.title}.</b> <span className="text-muted">{c.text}</span></span>
                </li>
              ))}
            </ul>
            <p className="mt-4 text-sm">Keep going. See you in class.<br /><span className="font-bold">FunnyBloxy, your tutor</span></p>
            <button className="btn btn-primary mt-4 w-full" onClick={close}>Let&apos;s go</button>
          </motion.div>
        </motion.div>
      )}
    </AnimatePresence>
  );
}
