"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { Check, Coins, Shirt, Sparkles, Timer } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { BlockyAvatar } from "@/components/blocky-avatar";
import { EndsIn, lastDay, useEnded, type Limited } from "@/components/ends-in";
import { HEROES, HERO_TIER_LABEL, type Hero, type HeroTier } from "@/components/hero-items";
import type { BlockyConfig } from "@/lib/types";
import { cn } from "@/lib/utils";
import type { Item } from "./shop-grid";

type Me = { coins: number; level: number; blocky: BlockyConfig };
const SLOT: Record<string, string> = { face_acc: "Face", suit: "Suit", back: "Back" };
const SLOT_ORDER = ["face_acc", "suit", "back"];
// neutral body for the small item icons and the banner, so each piece reads on its own
const BLOCKY_SKIN: BlockyConfig = { skin: "#e0ac69", shirt: "#94a3b8", pants: "#475569", face: "smile", hat: "none", pattern: "none" };
const TIER_CHIP: Record<HeroTier, string> = {
  doomsday: "bg-[#f97316] text-white",
  legendary: "bg-[#fbbf24] text-[#422006]",
  hero: "bg-accent text-white",
};

/**
 * The featured Doomsday Heroes pack at the top of the shop: one card per hero, buy or wear each piece.
 * Limited-time pieces (the Warden's) show a countdown and stop selling at the end; owners keep them.
 */
export function DoomsdayPack({ items, owned, me, limited }: { items: Item[]; owned: string[]; me: Me; limited?: Limited | null }) {
  const router = useRouter();
  const [busy, setBusy] = useState<string | null>(null);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const ended = useEnded(limited);
  const heroes = HEROES.map((h) => ({ h, its: items.filter((i) => i.data?.hero === h.id).sort((a, b) => SLOT_ORDER.indexOf(a.kind) - SLOT_ORDER.indexOf(b.kind)) }))
    .filter((x) => x.its.length > 0);
  if (heroes.length === 0) return null;
  const has = (it: Item) => owned.includes(it.id);
  const wearing = (it: Item) => (me.blocky as Record<string, string | undefined>)?.[it.kind] === it.code;

  async function call(id: string, steps: { fn: "buy_item" | "equip_item"; args: Record<string, unknown> }[], ok: string) {
    setBusy(id); setMsg(null);
    const sb = createClient();
    for (const s of steps) {
      const { error } = await sb.rpc(s.fn, s.args);
      if (error) { setBusy(null); setMsg({ text: error.message, bad: true }); router.refresh(); return; }
    }
    setBusy(null); setMsg({ text: ok });
    router.refresh();
  }

  // the hero's set on the student's own avatar (their skin and face, no hat so the mask shows)
  const asHero = (h: Hero): BlockyConfig => ({ ...me.blocky, hat: "none", pattern: "none", bg: h.bg, ...h.set } as BlockyConfig);
  const warden = HEROES[0];

  return (
    <section id="doomsday-heroes" className="mt-5 scroll-mt-24" aria-labelledby="doomsday-title">
      <div className="relative overflow-hidden rounded-2xl border-2 border-[#431407] p-4 text-white shadow-chunky sm:p-5"
        style={{ background: "radial-gradient(120% 140% at 85% 20%, #9a3412 0%, #431407 38%, #1c1917 75%)" }}>
        <div className="flex items-center gap-4">
          <div className="min-w-0 flex-1">
            <span className="inline-flex items-center gap-1 rounded-full bg-[#f97316] px-2.5 py-0.5 text-xs font-bold uppercase tracking-wider"><Sparkles size={12} aria-hidden="true" /> New pack</span>
            <h2 id="doomsday-title" className="mt-2 font-display text-3xl leading-none sm:text-4xl">Doomsday Heroes</h2>
            <p className="mt-2 max-w-xl text-sm text-[#fed7aa]">
              {heroes.length} original heroes with masks and suits for your blocky avatar, and capes for the strongest four. Stronger hero, higher price: the Doomsday Warden leads the pack.
            </p>
          </div>
          <div className="shrink-0 rounded-xl p-1" style={{ boxShadow: "0 0 32px 4px rgb(249 115 22 / 0.55)" }}>
            <BlockyAvatar config={{ ...BLOCKY_SKIN, ...warden.set, bg: "#7c2d12" } as BlockyConfig} size={104} className="rounded-lg" />
          </div>
        </div>
      </div>

      {msg && <p className={cn("mt-3 text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</p>}

      <div className="-mx-4 mt-3 flex snap-x snap-mandatory gap-3 overflow-x-auto px-4 pb-2 sm:mx-0 sm:grid sm:grid-cols-2 sm:overflow-visible sm:px-0 lg:grid-cols-4">
        {heroes.map(({ h, its }) => {
          const total = its.reduce((n, i) => n + i.price, 0);
          const ownsAll = its.every(has);
          const wearsAll = its.every(wearing);
          const lim = !!limited && its.some((i) => i.data?.limited);
          return (
            <article key={h.id} className={cn("card flex w-[78%] min-w-[250px] shrink-0 snap-center flex-col gap-2 p-3 sm:w-auto sm:min-w-0", h.tier === "doomsday" && "ring-2 ring-[#f97316]")}>
              <div className="relative grid place-items-center rounded-xl py-2" style={{ background: h.bg }}>
                <span className={cn("absolute left-2 top-2 rounded-full px-2 py-0.5 text-[10px] font-bold uppercase tracking-wider", TIER_CHIP[h.tier])}>{HERO_TIER_LABEL[h.tier]}</span>
                <BlockyAvatar config={asHero(h)} size={112} />
              </div>
              {lim && limited && (
                <div className={cn("flex items-center justify-between gap-2 rounded-lg px-2 py-1 text-xs font-bold", ended ? "bg-surface2 text-muted" : "bg-[#991b1b] text-white")}>
                  <span className="flex items-center gap-1 tabular-nums"><Timer size={13} aria-hidden="true" /> {ended ? "Sale ended" : <EndsIn at={limited.endsAt} ended={ended} />}</span>
                  <span className="text-[10px] font-semibold opacity-85">{ended ? "Owners keep it" : `Last day ${lastDay(limited.endsAt)}`}</span>
                </div>
              )}
              <div>
                <h3 className="font-display text-xl leading-tight">{h.name}</h3>
                <div className="text-xs font-bold" style={{ color: h.glow }}>{h.power}</div>
                <p className="mt-1 text-xs text-muted">{h.blurb}</p>
              </div>
              <ul className="mt-auto space-y-1.5">
                {its.map((it) => {
                  const own = has(it), on = wearing(it);
                  const poor = me.coins < it.price, locked = me.level < it.min_level;
                  const gone = !!limited && !!it.data?.limited && ended && !own;
                  return (
                    <li key={it.id} className="flex items-center gap-2">
                      <BlockyAvatar config={{ ...BLOCKY_SKIN, bg: h.bg, [it.kind]: it.code } as BlockyConfig} size={34} className="shrink-0 rounded" />
                      <div className="min-w-0 flex-1 leading-tight">
                        {/* inside the hero's card "Warden Helm" reads as "Helm" */}
                        <div className="truncate text-sm font-bold" title={it.name}>{it.name.replace(new RegExp(`^${h.id}\\s+`, "i"), "")}</div>
                        <div className="text-[11px] text-muted">{SLOT[it.kind] ?? it.kind}</div>
                      </div>
                      {gone ? (
                        <button className="btn btn-ghost btn-sm shrink-0 px-2.5" disabled aria-label={`${it.name} is no longer sold`}>Ended</button>
                      ) : !own ? (
                        <button className="btn btn-primary btn-sm shrink-0 px-2.5" disabled={busy !== null || poor || locked} aria-label={`Buy ${it.name} for ${it.price} coins`}
                          title={locked ? `Reach level ${it.min_level}` : poor ? "Not enough coins yet" : undefined}
                          onClick={() => call(it.id, [{ fn: "buy_item", args: { p_item: it.id } }], `Bought ${it.name}! Press Wear to put it on.`)}>
                          <Coins size={13} aria-hidden="true" /> {it.price}
                        </button>
                      ) : on ? (
                        <button className="btn btn-ghost btn-sm shrink-0 px-2.5" disabled={busy !== null} aria-label={`Take off ${it.name}`}
                          onClick={() => call(it.id, [{ fn: "equip_item", args: { p_kind: it.kind, p_code: null } }], `${it.name} taken off`)}>
                          <Check size={14} aria-hidden="true" /> On
                        </button>
                      ) : (
                        <button className="btn btn-accent btn-sm shrink-0 px-2.5" disabled={busy !== null} onClick={() => call(it.id, [{ fn: "equip_item", args: { p_kind: it.kind, p_code: it.code } }], `${it.name} on`)}>Wear</button>
                      )}
                    </li>
                  );
                })}
              </ul>
              <div className="flex items-center justify-between gap-2 border-t-2 border-line pt-2 text-xs">
                {lim && ended && !ownsAll
                  ? <span className="text-muted">No longer sold</span>
                  : <span className="text-muted">Full set <b className="text-coin">{total.toLocaleString()}</b> coins</span>}
                {ownsAll && !wearsAll && (
                  <button className="btn btn-accent btn-sm px-2.5" disabled={busy !== null}
                    onClick={() => call(h.id, its.map((it) => ({ fn: "equip_item" as const, args: { p_kind: it.kind, p_code: it.code } })), `You're ${h.name} now`)}>
                    <Shirt size={14} aria-hidden="true" /> Wear set
                  </button>
                )}
                {wearsAll && <span className="font-bold text-good">Wearing the set</span>}
              </div>
            </article>
          );
        })}
      </div>
    </section>
  );
}
