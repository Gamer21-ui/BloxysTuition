"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import { Card } from "@/components/ui";

/** Tutor HQ card: the most XP the Roblox game can send back to each student per day. Game wins pay study tokens
 *  (mini-game pots, economy_rules), never coins, so the old coin cap is kept as it is and no longer shown. */
export function GameControl({ xpCap, coinCap }: { xpCap: number | null; coinCap: number | null }) {
  const router = useRouter();
  const [xp, setXp] = useState(String(xpCap ?? 400));
  const coins = coinCap ?? 0;
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  async function save(e: React.FormEvent) {
    e.preventDefault(); setMsg(null);
    const { error } = await createClient().rpc("tutor_set_game_caps", { p_xp: Number(xp), p_coins: Number(coins) });
    if (error) { setMsg({ text: /tutor_set_game_caps/.test(error.message) ? "Run the Roblox game SQL update first." : error.message, bad: true }); return; }
    setMsg({ text: "Saved." }); router.refresh();
  }
  return (
    <Card className="space-y-3">
      <div>
        <h2 className="text-lg">🎮 Roblox game rewards</h2>
        <p className="text-sm text-muted">The most XP each student can earn from the game per day, so it never outpaces studying. Prestige boosts still apply inside the cap.</p>
        <p className="mt-1 text-sm text-muted">Game wins pay study tokens, never coins: a 5-token entry, winners share the pot (at most 10 a 1v1, 15 a team game, 20 a free-for-all, 30 a day). The numbers are in the economy rules.</p>
      </div>
      {xpCap === null ? <p className="text-sm font-bold text-bad">Run the Roblox game SQL update first.</p> : (
        <form onSubmit={save} className="flex flex-wrap items-end gap-2">
          <label className="text-sm"><span className="label">XP a day</span><input className="input w-28" type="number" min={0} max={5000} value={xp} onChange={(e) => setXp(e.target.value)} /></label>
          <button className="btn btn-primary">Save</button>
        </form>
      )}
      {msg && <p className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</p>}
    </Card>
  );
}
