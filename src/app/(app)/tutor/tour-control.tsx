"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import { Card } from "@/components/ui";
import { PreviewUpdateTourButton } from "@/components/update-tour";

export type TourStats = { done: number; skipped: number; going: number; notYet: number };

/** Tutor HQ card: the Roblox game link the update tour sends students to, how far students got, and a dry run. */
export function TourControl({ gameUrl, stats }: { gameUrl: string | null; stats: TourStats | null }) {
  const router = useRouter();
  const [url, setUrl] = useState(gameUrl ?? "");
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  async function save(e: React.FormEvent) {
    e.preventDefault(); setMsg(null);
    const { error } = await createClient().rpc("tutor_set_game_url", { p_url: url });
    if (error) { setMsg({ text: /tutor_set_game_url/.test(error.message) ? "Run the heroes + tour SQL update first." : error.message, bad: true }); return; }
    setMsg({ text: url.trim() ? "Saved. Step 2 of the tour now opens this link." : "Link removed." }); router.refresh();
  }
  return (
    <Card className="space-y-3">
      <div>
        <h2 className="text-lg">Update tour</h2>
        <p className="text-sm text-muted">Each student sees it once: what&apos;s new, join the game, get a link code, link, 14 starter tokens, convert 4 into coins, then a Doomsday Heroes screen with confetti and a button to the Shop. They can skip it, and it never comes back once finished or skipped.</p>
      </div>
      {stats === null ? <p className="text-sm font-bold text-bad">Run the heroes + tour SQL update first.</p> : (<>
        <p className="text-sm"><b>{stats.done}</b> finished · <b>{stats.skipped}</b> skipped · <b>{stats.going}</b> part way · <b>{stats.notYet}</b> not opened yet</p>
        <form onSubmit={save} className="flex flex-wrap items-end gap-2">
          <label className="min-w-0 flex-1 text-sm"><span className="label">Roblox game link (step 2)</span>
            <input className="input w-full" type="url" inputMode="url" placeholder="https://www.roblox.com/games/..." value={url} onChange={(e) => setUrl(e.target.value)} maxLength={300} />
          </label>
          <button className="btn btn-primary">Save</button>
        </form>
      </>)}
      <div className="flex items-center gap-2"><PreviewUpdateTourButton /><span className="text-xs text-muted">A dry run: nothing is saved or paid.</span></div>
      {msg && <p className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</p>}
    </Card>
  );
}
