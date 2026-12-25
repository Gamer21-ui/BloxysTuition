"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import { Card } from "@/components/ui";
import { useEnded } from "@/components/ends-in";
import { cn } from "@/lib/utils";

type Quiz = { at: string; endsAt: string; ended: boolean };
export type TutorEvents = { doubleXp: boolean; quiz: Quiz | null; quizMinutes: number };

// "11:20", Mauritius time
const hm = (iso: string) => new Intl.DateTimeFormat("en-GB", { timeZone: "Indian/Mauritius", hour: "2-digit", minute: "2-digit" }).format(new Date(iso));

/**
 * Tutor HQ card: the double XP switch and the live quiz button. The Roblox game reads both through the
 * API action "events" ({double_xp, live_quiz_at}); the website does the doubling itself (award_xp, 0048).
 */
export function EventsControl({ events }: { events: TutorEvents | null }) {
  const router = useRouter();
  const [on, setOn] = useState(events?.doubleXp ?? false);
  const [quiz, setQuiz] = useState<Quiz | null>(events?.quiz ?? null);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const over = useEnded(quiz);
  if (!events) {
    return (
      <Card className="space-y-2">
        <h2 className="text-lg">Double XP and live quiz</h2>
        <p className="text-sm font-bold text-bad">Run the tutor events SQL update first.</p>
      </Card>
    );
  }
  const minutes = events.quizMinutes;
  const running = !!quiz && !over;

  async function call<T>(fn: string, args: Record<string, unknown>, done: (v: T) => string) {
    setBusy(true); setMsg(null);
    const { data, error } = await createClient().rpc(fn, args);
    setBusy(false);
    if (error) { setMsg({ text: error.message.includes(fn) ? "Run the tutor events SQL update first." : error.message, bad: true }); return; }
    setMsg({ text: done(data as T) }); router.refresh();
  }
  const toggle = () => call<boolean>("tutor_set_double_xp", { p_on: !on }, (v) => {
    setOn(v);
    return v ? "Double XP is on, on the website and in the game." : "Double XP is off.";
  });
  const start = () => call<string | null>("tutor_live_quiz", { p_start: true }, (at) => {
    if (at) setQuiz({ at, endsAt: new Date(Date.parse(at) + minutes * 60_000).toISOString(), ended: false });
    return "Live quiz started. Game servers pick it up at their next check.";
  });
  const stop = () => call<null>("tutor_live_quiz", { p_start: false }, () => { setQuiz(null); return "Live quiz stopped."; });

  return (
    <Card className="space-y-3">
      <div>
        <h2 className="text-lg">Double XP and live quiz</h2>
        <p className="text-sm text-muted">Both go to the Roblox game as well, for its hub.</p>
      </div>
      <div className="flex items-start gap-3">
        <div className="min-w-0 flex-1">
          <div className="font-bold">Double XP <span className={on ? "text-good" : "text-muted"}>· {on ? "on" : "off"}</span></div>
          <p className="text-sm text-muted">2x XP for studying on the website (quizzes, homework, attendance, games, battles, live lessons) and for XP from the game, on top of tycoon and pet boosts. The daily game XP limit still applies. Coins, tokens, bonuses and achievements stay the same. While it's on, students see a banner on every page (it says Christmas or New Year double XP over the holidays).</p>
        </div>
        <button type="button" role="switch" aria-checked={on} aria-label="Double XP" disabled={busy} onClick={toggle}
          className={cn("relative mt-1 h-8 w-14 shrink-0 rounded-full border-2 transition-colors disabled:opacity-50", on ? "border-good bg-good" : "border-line bg-surface2")}>
          <span className={cn("absolute top-1/2 h-5 w-5 -translate-y-1/2 rounded-full bg-white shadow transition-all", on ? "left-7" : "left-1")} />
        </button>
      </div>
      <div className="flex flex-wrap items-center gap-3 border-t-2 border-line pt-3">
        <div className="min-w-0 flex-1">
          <div className="font-bold">Live quiz {running && <span className="text-good">· running</span>}</div>
          <p className="text-sm text-muted">
            {running && quiz
              ? `Started at ${hm(quiz.at)}. Game servers can start or join it until ${hm(quiz.endsAt)} (Mauritius time).`
              : `Starts a quiz in the game's hub now. Game servers can start or join it for ${minutes} minutes.`}
          </p>
        </div>
        {running
          ? <button type="button" className="btn btn-ghost" disabled={busy} onClick={stop}>Stop</button>
          : <button type="button" className="btn btn-primary" disabled={busy} onClick={start}>Start live quiz</button>}
      </div>
      {msg && <p className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</p>}
    </Card>
  );
}
