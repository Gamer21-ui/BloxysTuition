"use client";
import { useState, useTransition } from "react";
import { Check, Lock } from "lucide-react";
import { tickSession } from "./actions";
import { cn } from "@/lib/utils";

/**
 * The two tick buttons of a plan session: the main block and the 20 minutes of maths.
 * "locked" is only for looks (the database refuses a future session anyway).
 */
export function SessionTick({ sessionKey, main, maths, locked, xpMain, xpMaths }: {
  sessionKey: string; main: boolean; maths: boolean; locked: boolean; xpMain: number; xpMaths: number;
}) {
  const [done, setDone] = useState({ main, maths });
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [pending, start] = useTransition();

  const tick = (part: "main" | "maths") => start(async () => {
    setMsg(null);
    const r = await tickSession(sessionKey, part);
    if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
    setDone((d) => ({ ...d, [part]: true }));
    setMsg({ text: r.already ? "Already ticked." : `+${r.xp} XP` });
  });

  const button = (part: "main" | "maths", label: string, xp: number) => {
    const isDone = done[part];
    return (
      <button type="button" disabled={isDone || locked || pending} onClick={() => tick(part)}
        className={cn("btn btn-sm", isDone ? "btn-ghost text-good" : locked ? "btn-ghost opacity-60" : part === "main" ? "btn-primary" : "btn-accent")}>
        {isDone ? <Check size={16} aria-hidden="true" /> : locked ? <Lock size={14} aria-hidden="true" /> : null}
        {label} {!isDone && !locked && <span className="opacity-80">+{xp}</span>}
      </button>
    );
  };

  return (
    <div className="flex flex-wrap items-center gap-2">
      {button("main", "Main block", xpMain)}
      {button("maths", "Maths 20 min", xpMaths)}
      {msg && <span className={cn("text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</span>}
    </div>
  );
}
