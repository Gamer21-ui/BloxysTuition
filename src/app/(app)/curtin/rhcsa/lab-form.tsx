"use client";
import { useState, useTransition } from "react";
import { submitLab } from "../actions";
import { cn } from "@/lib/utils";

/** paste the self-check output: it can't be verified from here, but it's kept as your record */
export function LabForm({ labKey }: { labKey: string }) {
  const [out, setOut] = useState("");
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [pending, run] = useTransition();
  return (
    <form className="mt-2 space-y-2" onSubmit={(e) => { e.preventDefault(); run(async () => {
      setMsg(null);
      const r = await submitLab(labKey, out);
      setMsg(r.ok ? { text: r.already ? "Already done." : `Lab done! +${r.xp} XP` } : { text: r.error, bad: true });
    }); }}>
      <textarea className="input min-h-24 w-full font-mono text-xs" value={out} onChange={(e) => setOut(e.target.value)} maxLength={4000}
        placeholder="Paste the self-check output here, plus a line on what you did (60+ characters)" aria-label="Self-check output" />
      <div className="flex flex-wrap items-center gap-2">
        <button className="btn btn-primary btn-sm" disabled={pending || out.trim().length < 60}>Hand in lab</button>
        <span className="text-xs text-muted">{out.trim().length}/60</span>
        {msg && <span className={cn("text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</span>}
      </div>
    </form>
  );
}
