"use client";
import { useState, useTransition } from "react";
import { setPlanStart } from "../actions";

/** move the plan's first day. The database locks it after the first tick, so it can't unlock days early. */
export function StartDate({ start, locked }: { start: string; locked: boolean }) {
  const [value, setValue] = useState(start);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [pending, run] = useTransition();
  if (locked) return <p className="text-xs text-muted">Started {start}. The start date is locked now that you've ticked a session.</p>;
  return (
    <form className="flex flex-wrap items-center gap-2 text-sm" onSubmit={(e) => { e.preventDefault(); run(async () => {
      const r = await setPlanStart(value);
      setMsg(r.ok ? { text: "Saved." } : { text: r.error, bad: true });
    }); }}>
      <label htmlFor="plan-start" className="font-bold">Week 1 starts</label>
      <input id="plan-start" type="date" className="input w-auto py-1" value={value} min="2026-12-14" max="2027-03-31" onChange={(e) => setValue(e.target.value)} />
      <button className="btn btn-ghost btn-sm" disabled={pending || value === start}>Save</button>
      {msg && <span className={msg.bad ? "font-bold text-bad" : "font-bold text-good"} role="status">{msg.text}</span>}
      <span className="w-full text-xs text-muted">You can change this until you tick your first session (pick a Monday).</span>
    </form>
  );
}
