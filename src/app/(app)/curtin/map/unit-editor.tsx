"use client";
import { useState, useTransition } from "react";
import Link from "next/link";
import { AlertTriangle } from "lucide-react";
import { saveUnit } from "../actions";
import { STATUS, mastery } from "@/lib/curtin/levels";
import { Bar } from "@/components/ui";
import { cn } from "@/lib/utils";

export type MapUnit = {
  code: string; title: string; customTitle: string | null; deep: boolean; year: number; sem: number; status: string; mark: number | null;
  needs: string[]; missing: string[]; xp: number; max: number;
};

/** one unit on the course map; "Edit" opens a small form that saves straight to your curtin_unit_state row */
export function UnitEditor({ u, titleOf }: { u: MapUnit; titleOf: Record<string, string> }) {
  const [open, setOpen] = useState(false);
  const [f, setF] = useState({ year: u.year, sem: u.sem, status: u.status, mark: u.mark === null ? "" : String(u.mark), title: u.customTitle ?? "" });
  const [err, setErr] = useState<string | null>(null);
  const [pending, start] = useTransition();
  const st = STATUS[u.status] || STATUS.planned;
  const m = mastery(u.xp, u.max);

  const save = () => start(async () => {
    setErr(null);
    const mark = f.mark.trim() === "" ? null : Number(f.mark);
    const r = await saveUnit({ code: u.code, year: f.year, sem: f.sem, status: f.status as "planned", mark, custom_title: f.title.trim() || null });
    if (!r.ok) setErr(r.error); else setOpen(false);
  });

  return (
    <div className={cn("card space-y-2", u.status === "passed" && "opacity-90")}>
      <div className="flex items-start justify-between gap-2">
        <Link href={`/curtin/units/${u.code}`} className="min-w-0 hover:underline">
          <span className="block text-xs text-muted">{u.code}{u.deep ? " · full notes" : ""}</span>
          <span className="block font-display leading-tight">{u.customTitle || u.title}</span>
        </Link>
        <span className={cn("chip shrink-0", st.cls)}>{st.label}{u.mark !== null ? ` · ${u.mark}` : ""}</span>
      </div>
      {u.max > 0 && u.status !== "passed" && <div className="flex items-center gap-2"><Bar pct={m.pct} className="h-2" /><span className="shrink-0 text-xs text-muted">{m.pct}%</span></div>}
      {u.needs.length > 0 && <p className="text-xs text-muted">Needs: {u.needs.map((c) => `${c} ${titleOf[c] ?? ""}`).join(", ")}</p>}
      {u.missing.length > 0 && (
        <p className="flex items-start gap-1 text-xs font-bold text-warn"><AlertTriangle size={14} className="mt-px shrink-0" aria-hidden="true" /> Not met yet: {u.missing.join("; ")}. Move it later or plan the requisite first.</p>
      )}
      {!open ? (
        <button type="button" className="btn btn-ghost btn-sm" onClick={() => setOpen(true)}>Edit</button>
      ) : (
        <form className="grid grid-cols-2 gap-2 text-sm" onSubmit={(e) => { e.preventDefault(); save(); }}>
          <label className="space-y-1"><span className="block font-bold">Year</span>
            <select className="input py-1" value={f.year} onChange={(e) => setF({ ...f, year: Number(e.target.value) })}>{[1, 2, 3, 4].map((y) => <option key={y}>{y}</option>)}</select></label>
          <label className="space-y-1"><span className="block font-bold">Semester</span>
            <select className="input py-1" value={f.sem} onChange={(e) => setF({ ...f, sem: Number(e.target.value) })}>{[1, 2].map((s) => <option key={s}>{s}</option>)}</select></label>
          <label className="space-y-1"><span className="block font-bold">Status</span>
            <select className="input py-1" value={f.status} onChange={(e) => setF({ ...f, status: e.target.value })}>
              {Object.entries(STATUS).map(([k, v]) => <option key={k} value={k}>{v.label}</option>)}</select></label>
          <label className="space-y-1"><span className="block font-bold">Mark</span>
            <input className="input py-1" inputMode="numeric" value={f.mark} onChange={(e) => setF({ ...f, mark: e.target.value.replace(/[^0-9]/g, "").slice(0, 3) })} placeholder="0-100" /></label>
          {u.code.startsWith("ELEC") && (
            <label className="col-span-2 space-y-1"><span className="block font-bold">Your elective</span>
              <input className="input py-1" value={f.title} maxLength={80} onChange={(e) => setF({ ...f, title: e.target.value })} placeholder="e.g. ISEC2002 Server Hardening" /></label>
          )}
          <div className="col-span-2 flex items-center gap-2">
            <button className="btn btn-primary btn-sm" disabled={pending}>Save</button>
            <button type="button" className="btn btn-ghost btn-sm" onClick={() => setOpen(false)}>Cancel</button>
            {err && <span className="text-xs font-bold text-bad" role="status">{err}</span>}
          </div>
        </form>
      )}
    </div>
  );
}
