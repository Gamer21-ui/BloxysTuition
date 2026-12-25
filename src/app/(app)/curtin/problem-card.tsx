"use client";
import { useState, useTransition } from "react";
import { CheckCircle2, Lightbulb } from "lucide-react";
import { checkAnswer, revealHint, submitBuild } from "./actions";
import { renderMarkdown } from "@/lib/markdown";
import { cn } from "@/lib/utils";
import type { Problem } from "@/lib/curtin/types";

/** what the page knows about your progress on a problem (read from the database, RLS on your own row) */
export type ProblemState = { hintsUsed: number; wrong: number; solved: boolean; xp: number; hints: string[] };

const fence = (md: string) => md.replace(/^~~~[a-z]*\s*$/gm, "```");

/**
 * One practice problem. Hints are fetched one at a time from the server, which asks the database to record
 * the hint first, so the hint text is never in the page until you've paid for it.
 */
export function ProblemCard({ p, state }: { p: Problem; state: ProblemState }) {
  const [s, setS] = useState(state);
  const [answer, setAnswer] = useState("");
  const [note, setNote] = useState("");
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [pending, start] = useTransition();
  // the XP you'd get now: -20% per hint, -10% per wrong try, never below 30%
  const worth = Math.max(Math.round(p.xp * 0.3), Math.round(p.xp * (1 - 0.2 * s.hintsUsed - 0.1 * (p.kind === "answer" ? s.wrong : 0))));

  const hint = () => start(async () => {
    setMsg(null);
    const r = await revealHint(p.key, s.hints.length + 1);
    if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
    setS((x) => ({ ...x, hints: r.hints || x.hints, hintsUsed: x.solved ? x.hintsUsed : Math.max(x.hintsUsed, (r.hints || []).length) }));
  });

  const send = () => start(async () => {
    setMsg(null);
    if (p.kind === "answer") {
      const r = await checkAnswer(p.key, answer);
      if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
      if (r.correct) { setS((x) => ({ ...x, solved: true, xp: r.xp ?? 0 })); setMsg({ text: r.already ? "Already solved." : `Correct! +${r.xp} XP` }); }
      else { setS((x) => ({ ...x, wrong: x.wrong + 1 })); setMsg({ text: `Not quite. ${r.triesLeft ?? 0} tries left today.`, bad: true }); }
    } else {
      const r = await submitBuild(p.key, note);
      if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
      setS((x) => ({ ...x, solved: true, xp: r.xp ?? 0 }));
      setMsg({ text: r.already ? "Already handed in." : `Handed in. +${r.xp} XP` });
    }
  });

  return (
    <div className={cn("card space-y-3", s.solved && "border-good/60")}>
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <div className="text-xs font-bold uppercase tracking-wider text-muted">{p.kind === "answer" ? "Work it out" : "Build it"}</div>
          <h3 className="font-display text-lg leading-tight">{p.title}</h3>
        </div>
        <span className={cn("chip shrink-0", s.solved ? "text-good" : "text-xp")}>
          {s.solved ? <><CheckCircle2 size={14} aria-hidden="true" /> {s.xp} XP</> : `${worth} XP`}
        </span>
      </div>
      <div className="prose-notes text-sm" dangerouslySetInnerHTML={{ __html: renderMarkdown(fence(p.prompt)) }} />

      {s.hints.length > 0 && (
        <ol className="space-y-1 text-sm">
          {s.hints.map((h, i) => <li key={i} className="rounded bg-surface2 px-3 py-2"><b>Hint {i + 1}.</b> {h}</li>)}
        </ol>
      )}

      {!s.solved && (
        <div className="space-y-2">
          {p.kind === "answer" ? (
            <form className="flex gap-2" onSubmit={(e) => { e.preventDefault(); send(); }}>
              <input className="input min-w-0 flex-1" value={answer} onChange={(e) => setAnswer(e.target.value)} maxLength={120}
                placeholder={p.format || "Your answer"} aria-label={`Answer for ${p.title}`} autoComplete="off" />
              <button className="btn btn-primary" disabled={pending || !answer.trim()}>Check</button>
            </form>
          ) : (
            <form className="space-y-2" onSubmit={(e) => { e.preventDefault(); send(); }}>
              <textarea className="input min-h-24 w-full" value={note} onChange={(e) => setNote(e.target.value)} maxLength={2000}
                placeholder="How you built it, how you tested it, what went wrong (40+ characters)" aria-label={`Note for ${p.title}`} />
              <div className="flex items-center justify-between gap-2">
                <span className="text-xs text-muted">{note.trim().length}/40</span>
                <button className="btn btn-primary" disabled={pending || note.trim().length < 40}>Hand in</button>
              </div>
            </form>
          )}
        </div>
      )}

      <div className="flex flex-wrap items-center gap-2">
        {s.hints.length < p.hints && (
          <button type="button" className="btn btn-ghost btn-sm" onClick={hint} disabled={pending}>
            <Lightbulb size={14} aria-hidden="true" /> {s.solved || s.hints.length < s.hintsUsed ? "Show" : "Open"} hint {s.hints.length + 1}
            {!s.solved && s.hints.length >= s.hintsUsed && <span className="text-muted">(-20%)</span>}
          </button>
        )}
        {msg && <span className={cn("text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</span>}
      </div>
    </div>
  );
}
