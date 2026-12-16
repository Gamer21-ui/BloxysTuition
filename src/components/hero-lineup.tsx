"use client";
import { BlockyAvatar } from "@/components/blocky-avatar";
import { HEROES, type Hero } from "@/components/hero-items";
import type { BlockyConfig } from "@/lib/types";

// a plain body when there's no avatar to dress up
const BASE: BlockyConfig = { skin: "#e0ac69", shirt: "#94a3b8", pants: "#475569", face: "smile", hat: "none", pattern: "none" };
const LINEUP = ["anvilstar", "warden", "riftwalker"];

/**
 * The update tour's last screen: the student's own avatar in three Doomsday hero sets, the Warden in the middle.
 * Loaded only when the tour gets to its last step, so the avatar art isn't in every page's bundle.
 */
export default function HeroLineup({ blocky }: { blocky?: BlockyConfig | null }) {
  const dress = (h: Hero) => ({ ...(blocky || BASE), hat: "none", pattern: "none", bg: h.bg, ...h.set } as BlockyConfig);
  const heroes = LINEUP.map((id) => HEROES.find((h) => h.id === id)).filter((h): h is Hero => !!h);
  return (
    <div className="mt-4 flex items-end justify-center gap-3">
      {heroes.map((h) => {
        const lead = h.tier === "doomsday";
        return (
          <figure key={h.id} className={lead ? "flex w-[124px] flex-col items-center gap-1.5" : "flex w-[84px] flex-col items-center gap-1.5"}>
            <div className="rounded-xl p-1" style={lead ? { boxShadow: `0 0 30px 6px ${h.glow}` } : undefined}>
              <BlockyAvatar config={dress(h)} size={lead ? 112 : 76} className="rounded-lg" />
            </div>
            <figcaption className="text-center text-[11px] font-bold leading-tight" style={{ color: h.glow }}>{h.name}</figcaption>
          </figure>
        );
      })}
    </div>
  );
}
