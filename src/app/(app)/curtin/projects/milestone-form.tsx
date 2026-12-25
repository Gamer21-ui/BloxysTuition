"use client";
import { useState, useTransition } from "react";
import { completeMilestone } from "../actions";
import { Confetti } from "@/components/confetti";

/** hand in a milestone: a link to your proof and a note. A finished milestone is a real win, so: confetti. */
export function MilestoneForm({ milestoneKey }: { milestoneKey: string }) {
  const [url, setUrl] = useState("");
  const [note, setNote] = useState("");
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [party, setParty] = useState(false);
  const [pending, start] = useTransition();
  return (
    <form className="mt-2 space-y-2" onSubmit={(e) => { e.preventDefault(); start(async () => {
      setMsg(null);
      const r = await completeMilestone(milestoneKey, url, note);
      if (!r.ok) { setMsg({ text: r.error, bad: true }); return; }
      setMsg({ text: r.already ? "Already done." : `Milestone done! +${r.xp} XP` });
      if (!r.already) setParty(true);
    }); }}>
      {party && <Confetti />}
      <input className="input w-full" type="url" inputMode="url" value={url} onChange={(e) => setUrl(e.target.value)} maxLength={300}
        placeholder="https://github.com/you/repo/commit/..." aria-label="Link to your proof" />
      <textarea className="input min-h-20 w-full" value={note} onChange={(e) => setNote(e.target.value)} maxLength={2000}
        placeholder="What you did and what you learned (30+ characters)" aria-label="What you did" />
      <div className="flex flex-wrap items-center gap-2">
        <button className="btn btn-primary btn-sm" disabled={pending || !url.startsWith("https://") || note.trim().length < 30}>Hand in milestone</button>
        <span className="text-xs text-muted">{note.trim().length}/30</span>
        {msg && <span className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</span>}
      </div>
    </form>
  );
}
