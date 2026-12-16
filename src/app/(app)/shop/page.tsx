import type { Metadata } from "next";
import { requireApproved } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { levelFromXp } from "@/lib/xp";
import { ShopGrid, type Item } from "./shop-grid";
import { SecretDoor, ShopTitle } from "./secret-door";
import { unlockLevel } from "@/lib/prestige";
import { TokenWallet, type Rules, type Wallet } from "./token-wallet";
import { ShopVote, type VoteState } from "./shop-vote";
import { DoomsdayPack } from "./doomsday-pack";

export const metadata: Metadata = { title: "Shop" };
export const dynamic = "force-dynamic";

export default async function Shop() {
  const me = await requireApproved();
  const sb = await createClient();
  const [{ data: items }, { data: mine }, { data: pu }, wallet, { data: rules }, { data: sale }] = await Promise.all([
    // season rewards are hidden until you own them (the database only returns owned ones).
    // If the seasons database update hasn't been run yet, fall back to the older columns so the shop still loads.
    sb.from("shop_items").select("id, code, kind, name, description, price, rarity, min_level, data, sort, tutor_only, active, reward_only").order("sort")
      .then(async (r) => (r.error ? await sb.from("shop_items").select("id, code, kind, name, description, price, rarity, min_level, data, sort, tutor_only, active").eq("active", true).order("sort") as unknown as typeof r : r)),
    sb.from("user_items").select("item_id").eq("user_id", me.id),
    sb.from("user_powerups").select("code, qty").eq("user_id", me.id),
    // tokens (0037): if that database update hasn't been run yet, the wallet just doesn't show
    sb.rpc("my_tokens"),
    sb.from("economy_rules").select("key, value"),
    // limited-time items (data.limited) stop selling at this one date; null until the limited-Warden update is run
    sb.from("site_settings").select("limited_ends_at").maybeSingle(),
  ]);
  const endsAt = (sale as { limited_ends_at?: string | null } | null)?.limited_ends_at ?? null;
  const limited = endsAt ? { endsAt, ended: Date.now() >= Date.parse(endsAt) } : null;
  // monthly vote (phase 9): release last month's winner, then this month's vote. Hidden until that update is run.
  await sb.rpc("shop_vote_tick");
  const vote = await sb.rpc("shop_vote_state");
  const ownedIds = new Set((mine || []).map((m) => m.item_id));
  const level = unlockLevel(me.xp, me.prestige ?? 0);
  return (
    <div className="mx-auto max-w-5xl">
      <ShopTitle />
      <p className="text-muted">Spend coins on cosmetics and a few study power-ups (Streak Freeze, Homework Extension). Cosmetics never give an advantage: they just look cool. Earn coins from quizzes, battles, homework, classes and quests, or by converting study tokens.</p>
      {/* featured: the Doomsday Heroes pack (shows once the heroes database update is in) */}
      <DoomsdayPack items={((items as Item[]) || []).filter((i) => i.active && i.data?.pack === "doomsday")} owned={(mine || []).map((m) => m.item_id)}
        me={{ coins: me.coins, level, blocky: me.blocky }} limited={limited} />
      {!wallet.error && wallet.data && <TokenWallet w={wallet.data as Wallet} r={Object.fromEntries((rules || []).map((x) => [x.key, Number(x.value)])) as Rules} />}
      {!vote.error && vote.data && <ShopVote s={vote.data as VoteState} canVote={me.role === "student"} />}
      <ShopGrid
        items={((items as Item[]) || []).filter((i) => (i.reward_only ? ownedIds.has(i.id) : i.active || (i.tutor_only && me.role === "tutor")))}
        owned={(mine || []).map((m) => m.item_id)}
        powerups={Object.fromEntries((pu || []).map((p) => [p.code, p.qty]))}
        limited={limited}
        me={{
          id: me.id, name: me.display_name, coins: me.coins, level, title: me.title, nameStyle: me.name_style,
          frame: me.frame, blocky: me.blocky, avatarMode: me.avatar_mode, discordUrl: me.discord_avatar_url, robloxUrl: me.roblox_headshot_url,
          freezes: me.streak_freezes, streak: me.streak,
        }}
      />
      <SecretDoor />
    </div>
  );
}
