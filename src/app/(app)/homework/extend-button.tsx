"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

/** "Use extension (+48h)" on one piece of homework. One use every 30 days; nextFrom = the date the next one can be used. */
export function ExtendButton({ id, have, nextFrom = null }: { id: string; have: number; nextFrom?: string | null }) {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState<string | null>(null);
  if (have <= 0) return null;
  if (nextFrom) return <p className="text-xs text-muted">⏳ You have {have} extension{have === 1 ? "" : "s"}, but you can only use one every 30 days. You can use your next one on {nextFrom}.</p>;
  return (
    <div className="flex flex-wrap items-center gap-2">
      <button className="btn btn-ghost btn-sm" disabled={busy} onClick={async () => {
        setBusy(true); setErr(null);
        const { error } = await createClient().rpc("use_extension", { p_assignment: id });
        setBusy(false);
        if (error) setErr(error.message); else router.refresh();
      }}>⏳ Use extension (+48h, no on-time bonus) · you have {have}</button>
      {err && <span className="text-xs font-bold text-bad">{err}</span>}
    </div>
  );
}
