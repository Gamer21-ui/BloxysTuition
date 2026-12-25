"use client";
import { useState, useTransition } from "react";
import { startAssignment, submitAssignment } from "../../actions";
import { Card } from "@/components/ui";
import { Confetti } from "@/components/confetti";
import { cn } from "@/lib/utils";

type State = { startedAt: string | null; submittedAt: string | null; bestPct: number; xp: number; attempts: number; url: string | null } | null;
type A = { key: string; xp: number; minHours: number; criteria: { name: string; weight: number }[] };

const when = (iso: string) => new Date(iso).toLocaleString("en-GB", { timeZone: "Indian/Mauritius", day: "numeric", month: "short", hour: "2-digit", minute: "2-digit" });

/**
 * Start, then hand in. The page shows the XP your marks would give, but the database works it out again from the
 * rubric weights it holds, checks the timers and limits, and pays only what's new.
 */
export function AssignmentPanel({ a, state }: { a: A; state: State }) {
  const [s, setS] = useState(state);
  const [url, setUrl] = useState(state?.url ?? "");
  const [reflection, setReflection] = useState("");
  const [scores, setScores] = useState<number[]>(a.criteria.map(() => -1));
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [party, setParty] = useState(false);
  const [pending, run] = useTransition();
  const pct = scores.every((x) => x >= 0) ? Math.round(a.criteria.reduce((n, c, i) => n + (c.weight * scores[i]) / 4, 0)) : null;
  const earliest = s?.startedAt ? new Date(new Date(s.startedAt).getTime() + a.minHours * 3600_000) : null;
  const resubmitAt = s?.submittedAt ? new Date(new Date(s.submittedAt).getTime() + 24 * 3600_000) : null;

  if (!s?.startedAt) {
    return (
      <Card className="space-y-2">
        <h2 className="text-lg">Ready?</h2>
        <p className="text-sm text-muted">Start when you actually begin. You can hand in {a.minHours} hours after that at the earliest.</p>
        <button className="btn btn-primary" disabled={pending} onClick={() => run(async () => {
          const r = await startAssignment(a.key);
          if (!r.ok) setMsg({ text: r.error, bad: true });
          else setS({ startedAt: r.startedAt ?? new Date().toISOString(), submittedAt: null, bestPct: 0, xp: 0, attempts: 0, url: null });
        })}>Start assignment</button>
        {msg && <p className="text-sm font-bold text-bad" role="status">{msg.text}</p>}
      </Card>
    );
  }

  return (
    <Card className="space-y-3">
      {party && <Confetti />}
      <h2 className="text-lg">{s.submittedAt ? "Your submission" : "Hand it in"}</h2>
      <p className="text-sm text-muted">
        Started {when(s.startedAt)}.{earliest && ` Earliest hand-in ${when(earliest.toISOString())}.`}
        {s.submittedAt && ` Best so far ${s.bestPct}% (${s.xp} of ${a.xp} XP). ${resubmitAt && resubmitAt > new Date() ? `You can resubmit from ${when(resubmitAt.toISOString())}.` : "You can resubmit now."}`}
      </p>
      <form className="space-y-3" onSubmit={(e) => { e.preventDefault(); run(async () => {
        setMsg(null);
        const r = await submitAssignment(a.key, url, reflection, scores);
        if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
        setMsg({ text: r.xp ? `Handed in: ${r.pct}%. +${r.xp} XP` : `Handed in: ${r.pct}%. No new XP (your best is still higher or equal).` });
        setS((x) => x && ({ ...x, submittedAt: new Date().toISOString(), bestPct: Math.max(x.bestPct, r.pct ?? 0), xp: x.xp + (r.xp ?? 0), attempts: x.attempts + 1 }));
        if ((r.pct ?? 0) >= 85 && r.xp) setParty(true);
      }); }}>
        <label className="block space-y-1 text-sm"><span className="font-bold">Link to your work</span>
          <input className="input w-full" type="url" value={url} onChange={(e) => setUrl(e.target.value)} placeholder="https://github.com/you/repo" maxLength={300} /></label>
        <div className="space-y-2">
          <span className="block text-sm font-bold">Mark yourself against the rubric</span>
          {a.criteria.map((c, i) => (
            <div key={c.name} className="flex flex-wrap items-center justify-between gap-2 text-sm">
              <span className="min-w-0 flex-1">{c.name} <span className="text-muted">({c.weight}%)</span></span>
              <div className="flex gap-1" role="radiogroup" aria-label={c.name}>
                {[0, 1, 2, 3, 4].map((n) => (
                  <button key={n} type="button" role="radio" aria-checked={scores[i] === n}
                    className={cn("btn btn-sm w-9 justify-center px-0", scores[i] === n ? "btn-primary" : "btn-ghost")}
                    onClick={() => setScores((x) => x.map((v, j) => (j === i ? n : v)))}>{n}</button>
                ))}
              </div>
            </div>
          ))}
        </div>
        <label className="block space-y-1 text-sm"><span className="font-bold">Reflection</span>
          <textarea className="input min-h-28 w-full" value={reflection} onChange={(e) => setReflection(e.target.value)} maxLength={4000}
            placeholder="What you built, what went wrong and how you fixed it, what you'd do differently (150+ characters)" /></label>
        <div className="flex flex-wrap items-center gap-2">
          <button className="btn btn-primary" disabled={pending || pct === null || reflection.trim().length < 150 || !url.startsWith("https://")}>
            {s.submittedAt ? "Resubmit" : "Hand in"}
          </button>
          <span className="text-xs text-muted">{reflection.trim().length}/150{pct !== null && ` · your marks give ${pct}% = ${Math.round((a.xp * pct) / 100)} XP`}</span>
        </div>
        {msg && <p className={cn("text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</p>}
      </form>
    </Card>
  );
}
