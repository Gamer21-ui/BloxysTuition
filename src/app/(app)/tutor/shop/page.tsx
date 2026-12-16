import type { Metadata } from "next";
import { requireTutor } from "@/lib/auth";
import { createAdminClient } from "@/lib/supabase/admin";
import { Card } from "@/components/ui";
import { addVoteItem, removeVoteItem, updateShopItem } from "../actions";
import { PRICE_TIER, LEGENDARY_MIN_LEVEL, priceRange, minLevelFor } from "@/lib/shop-tiers";

export const metadata: Metadata = { title: "Shop (tutor)" };
export const dynamic = "force-dynamic";

const KIND: Record<string, string> = {
  hat: "Hat", face_acc: "Face", suit: "Suit", back: "Back", pattern: "Background", frame: "Frame", name_style: "Name colour", title: "Title",
  streak_freeze: "Power-up", powerup: "Power-up",
};
const tiers = Object.entries(PRICE_TIER).map(([r, [lo, hi]]) => `${r} ${lo.toLocaleString()}-${hi.toLocaleString()}`).join(", ");

export default async function TutorShop() {
  await requireTutor();
  const admin = createAdminClient();
  const [{ data: items }, { data: owned }, { data: spend }] = await Promise.all([
    admin.from("shop_items").select("*").order("sort"),
    admin.from("user_items").select("item_id"),
    admin.from("xp_events").select("coins").eq("reason", "shop"),
  ]);
  // phase 9: this month's vote (empty until that database update is run)
  const { data: month } = await admin.rpc("month_local");
  const [{ data: up }, { data: votes }] = await Promise.all([
    admin.from("shop_vote_items").select("item_id").eq("month", month ?? "1970-01-01"),
    admin.from("shop_votes").select("item_id").eq("month", month ?? "1970-01-01"),
  ]);
  const upIds = new Set((up || []).map((u) => u.item_id));
  const votable = (items || []).filter((it) => !it.active && !it.reward_only && !it.tutor_only && !upIds.has(it.id));
  const sold = (id: string) => (owned || []).filter((o) => o.item_id === id).length;
  const totalSpent = -(spend || []).reduce((s, e) => s + e.coins, 0);
  return (
    <div className="mx-auto max-w-4xl">
      <h1 className="page-title">Shop</h1>
      <p className="text-muted">Change prices, level locks, or switch items off. Students have spent <b>{totalSpent.toLocaleString()}</b> coins so far. Prices you set here are never overwritten by updates.</p>
      <p className="mt-1 text-sm text-muted">Cosmetics only: nothing sold here gives a boost. Prices stay inside their rarity tier ({tiers}); legendary items need level {LEGENDARY_MIN_LEVEL}+. Owner exclusives, rewards and power-ups have no tier.</p>
      {month && (
        <Card className="mt-4 space-y-2 text-sm">
          <div className="font-bold">Vote for next month&apos;s new item</div>
          <p className="text-muted">Put a few items that aren&apos;t in the shop yet up for this month&apos;s vote. When the month ends, the one with the most votes goes into the shop by itself.</p>
          {(items || []).filter((it) => upIds.has(it.id)).map((it) => (
            <form key={it.id} action={removeVoteItem} className="flex items-center justify-between gap-2">
              <input type="hidden" name="item" value={it.id} />
              <span>{it.name} <span className="text-muted">· {it.rarity} {it.kind} · {(votes || []).filter((v) => v.item_id === it.id).length} votes</span></span>
              <button className="text-xs text-bad hover:underline">remove</button>
            </form>
          ))}
          {votable.length ? (
            <form action={addVoteItem} className="flex flex-wrap items-center gap-2">
              <select name="item" className="input w-auto min-w-0 flex-1">{votable.map((it) => <option key={it.id} value={it.id}>{it.name} ({it.rarity} {it.kind})</option>)}</select>
              <button className="btn btn-primary btn-sm">Put up for the vote</button>
            </form>
          ) : <p className="text-muted">Every item is in the shop already: switch one off below to put it up for a vote.</p>}
        </Card>
      )}
      <Card className="mt-4 divide-y divide-line p-0">
        {(items || []).map((it) => {
          const range = priceRange(it);
          return (
          <form key={it.id} action={updateShopItem} className={`flex flex-wrap items-center gap-3 px-4 py-2.5 text-sm ${it.active ? "" : "opacity-50"}`}>
            <input type="hidden" name="id" value={it.id} />
            <span className="chip w-24 justify-center">{KIND[it.kind]}</span>
            <span className="min-w-[160px] flex-1"><b>{it.name}</b> <span className="text-xs text-muted">{it.rarity} · {it.kind === "streak_freeze" || it.kind === "powerup" ? "consumable" : `${sold(it.id)} owned`}{range && ` · ${range[0].toLocaleString()}-${range[1].toLocaleString()}`}{it.data?.limited && " · limited time"}</span></span>
            <label className="flex items-center gap-1">🪙 <input name="price" type="number" min={range?.[0] ?? 0} max={range?.[1]} defaultValue={it.price} className="input h-8 w-20 py-0" aria-label="Price" /></label>
            <label className="flex items-center gap-1">Lv <input name="min_level" type="number" min={minLevelFor(it)} defaultValue={it.min_level} className="input h-8 w-14 py-0" aria-label="Minimum level" /></label>
            <label className="flex items-center gap-1"><input type="checkbox" name="active" defaultChecked={it.active} /> on sale</label>
            <button className="btn btn-ghost btn-sm">Save</button>
          </form>
          );
        })}
      </Card>
    </div>
  );
}
