"use client";
import { useState, useTransition } from "react";
import { CheckCircle2, Eye } from "lucide-react";
import { examAttempt, examCheck, examReveal, examSelfMark } from "../../actions";
import { renderMarkdown } from "@/lib/markdown";
import { cn } from "@/lib/utils";
import type { ExamQuestion } from "@/lib/curtin/practice/types";

type State = { solved: boolean; xp: number; attempt: string; revealed: boolean; selfMark: "full" | "part" | "none" | null; model: string | null };

/**
 * One exam question. The model answer isn't in the page until you open it: the server records the reveal in the
 * database first, then sends it. A written attempt is locked once the model answer is open.
 */
export function ExamCard({ n, q, state, disabled }: { n: number; q: ExamQuestion; state: State; disabled?: boolean }) {
  const [s, setS] = useState(state);
  const [answer, setAnswer] = useState("");
  const [attempt, setAttempt] = useState(state.attempt);
  const [showHint, setShowHint] = useState(false);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [pending, run] = useTransition();
  const saidOk = (text: string) => setMsg({ text });
  const saidBad = (text: string) => setMsg({ text, bad: true });

  const reveal = () => run(async () => {
    setMsg(null);
    if (q.kind === "written" && !s.revealed) {
      const a = await examAttempt(q.key, attempt);
      if (!a.ok) { saidBad(a.error); return; }
    }
    const r = await examReveal(q.key);
    if (!r.ok) { saidBad(r.error); return; }
    setS((x) => ({ ...x, revealed: true, model: r.text ?? "", attempt: q.kind === "written" ? attempt : x.attempt }));
  });

  return (
    <div className={cn("card space-y-3", s.solved && "border-good/60")}>
      <div className="flex items-start justify-between gap-3">
        <div className="text-xs font-bold uppercase tracking-wider text-muted">Question {n} · {q.marks} mark{q.marks > 1 ? "s" : ""}{q.kind === "written" ? " · written" : ""}</div>
        <span className={cn("chip shrink-0", s.solved ? "text-good" : "text-xp")}>{s.solved ? <><CheckCircle2 size={14} aria-hidden="true" /> {s.xp} XP</> : `${q.xp} XP`}</span>
      </div>
      <div className="prose-notes text-sm" dangerouslySetInnerHTML={{ __html: renderMarkdown(q.question) }} />
      {showHint ? <p className="rounded bg-surface2 px-3 py-2 text-sm"><b>Method.</b> {q.hint}</p>
        : <button type="button" className="text-sm font-bold text-accent hover:underline" onClick={() => setShowHint(true)}>Show the method (free)</button>}

      {q.kind === "check" && !s.solved && (
        <form className="flex gap-2" onSubmit={(e) => { e.preventDefault(); run(async () => {
          setMsg(null);
          const r = await examCheck(q.key, answer);
          if (!r.ok) { saidBad(r.error); return; }
          if (r.correct) { setS((x) => ({ ...x, solved: true, xp: r.xp ?? 0 })); saidOk(r.xp ? `Correct! +${r.xp} XP` : "Correct (no XP: the model answer was already open)."); }
          else saidBad(`Not quite. ${r.triesLeft ?? 0} tries left today.`);
        }); }}>
          <input className="input min-w-0 flex-1" value={answer} onChange={(e) => setAnswer(e.target.value)} maxLength={120} disabled={disabled}
            placeholder={q.format || "Your answer"} aria-label={`Answer to question ${n}`} autoComplete="off" />
          <button className="btn btn-primary" disabled={pending || disabled || !answer.trim()}>Check</button>
        </form>
      )}

      {q.kind === "written" && (
        <textarea className="input min-h-24 w-full" value={attempt} onChange={(e) => setAttempt(e.target.value)} maxLength={4000}
          readOnly={s.revealed} disabled={disabled} aria-label={`Your answer to question ${n}`}
          placeholder="Write your answer as you would in the exam (30+ characters), then compare it with the model answer." />
      )}

      {!s.revealed && (
        <button type="button" className="btn btn-ghost btn-sm" onClick={reveal}
          disabled={pending || disabled || (q.kind === "written" && attempt.trim().length < 30)}>
          <Eye size={14} aria-hidden="true" /> {q.kind === "written" ? "Lock my answer and show the model answer" : s.solved ? "Show the model answer" : "Show the model answer (gives up the XP)"}
        </button>
      )}

      {s.revealed && s.model !== null && (
        <div className="rounded border-2 border-line p-3">
          <div className="mb-1 text-xs font-bold uppercase tracking-wider text-muted">Model answer</div>
          <div className="prose-notes text-sm" dangerouslySetInnerHTML={{ __html: renderMarkdown(s.model) }} />
        </div>
      )}

      {q.kind === "written" && s.revealed && !s.selfMark && (
        <div className="flex flex-wrap items-center gap-2 text-sm">
          <span className="font-bold">Mark yourself:</span>
          {([["full", `Full (${q.xp} XP)`], ["part", `Part (${Math.floor(q.xp / 2)})`], ["none", "Missed it (0)"]] as const).map(([m, label]) => (
            <button key={m} type="button" className="btn btn-ghost btn-sm" disabled={pending || disabled} onClick={() => run(async () => {
              const r = await examSelfMark(q.key, m);
              if (!r.ok) { saidBad(r.error); return; }
              setS((x) => ({ ...x, selfMark: m, solved: true, xp: r.xp ?? 0 }));
              saidOk(r.xp ? `+${r.xp} XP` : "Marked. Come back to this one in a few days.");
            })}>{label}</button>
          ))}
        </div>
      )}
      {q.kind === "written" && s.selfMark && <p className="text-xs text-muted">You marked this: {s.selfMark}.</p>}
      {msg && <p className={cn("text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</p>}
    </div>
  );
}
