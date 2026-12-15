"use server";
import { revalidatePath } from "next/cache";
import { z } from "zod";
import { requireApproved } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/admin";
import { postToDiscord, siteUrl } from "@/lib/discord";
import { levelFromXp, rankName } from "@/lib/xp";
import { BACK_ITEMS, FACE_ITEMS, HAT_UNLOCKS, SUIT_ITEMS } from "@/components/blocky-avatar";
import { ownedCodes } from "@/lib/shop";
import { unlockLevel } from "@/lib/prestige";

/** Posts a level-up to Discord once per level. The level is read from the database, never trusted from the browser. */
export async function announceLevelUp() {
  const me = await requireApproved();
  const admin = createAdminClient();
  const { data: p } = await admin.from("profiles").select("xp, announced_level, display_name").eq("id", me.id).single();
  if (!p) return;
  const level = levelFromXp(p.xp);
  if (level <= p.announced_level) return;
  await admin.from("profiles").update({ announced_level: level }).eq("id", me.id);
  await postToDiscord("", [{
    title: `⬆️ ${p.display_name} reached Level ${level}!${me.prestige ? ` (Prestige ${me.prestige})` : ""}`,
    description: `New rank: **${rankName(level)}** · ${p.xp.toLocaleString()} XP total`,
    color: 0x58cc02,
    url: siteUrl() + "/leaderboard",
  }]);
}

/** Mark one of MY notifications as read (RLS keeps it to the user's own rows). */
export async function markRead(id: number) {
  await requireApproved();
  const sb = await createClient();
  await sb.from("notifications").update({ read_at: new Date().toISOString() }).eq("id", Math.trunc(Number(id))).is("read_at", null);
}

export async function markAllRead() {
  await requireApproved();
  const sb = await createClient();
  await sb.from("notifications").update({ read_at: new Date().toISOString() }).is("read_at", null);
  revalidatePath("/", "layout");
}

const slotCodes = (items: Record<string, unknown>) => z.enum(["none", ...Object.keys(items)] as [string, ...string[]]);
const blockySchema = z.object({
  skin: z.string().regex(/^#[0-9a-f]{6}$/i),
  shirt: z.string().regex(/^#[0-9a-f]{6}$/i),
  pants: z.string().regex(/^#[0-9a-f]{6}$/i),
  bg: z.string().regex(/^#[0-9a-f]{6}$/i),
  face: z.enum(["smile", "cool", "wink", "grin", "focused"]),
  hat: z.enum(["none", "cap", "crown", "tophat", "headphones", "halo", "viking", "wizard", "cowboy", "beanie", "party", "chef", "ninja", "owner_crown", "fedora", "horns", "frost_crown", "neon_phones", "bunny", "mushroom", "tricorn", "kabuto", "astronaut"]),
  // every face, back and suit item the avatar can draw (shop items, including the Doomsday Heroes pack)
  face_acc: slotCodes(FACE_ITEMS).default("none"),
  back: slotCodes(BACK_ITEMS).default("none"),
  suit: slotCodes(SUIT_ITEMS).default("none"),
  pattern: z.enum(["none", "stars", "checker", "stripes", "grass", "galaxy", "owner"]).default("none"),
});

export async function saveAvatar(input: { mode: string; blocky: unknown; displayName: string }) {
  const me = await requireApproved();
  const blocky = blockySchema.parse(input.blocky);
  const mode = z.enum(["discord", "roblox", "blocky", "both"]).parse(input.mode);
  const displayName = z.string().trim().min(2).max(32).parse(input.displayName);
  const owned = await ownedCodes(me.id, me.role === "tutor");
  const levelHat = HAT_UNLOCKS[blocky.hat];
  if (levelHat !== undefined ? unlockLevel(me.xp, me.prestige ?? 0) < levelHat : !owned.some((o) => o.kind === "hat" && o.code === blocky.hat)) {
    throw new Error("That hat is still locked");
  }
  if (blocky.pattern !== "none" && !owned.some((o) => o.kind === "pattern" && o.code === blocky.pattern)) throw new Error("You don't own that background");
  if (blocky.face_acc !== "none" && !owned.some((o) => o.kind === "face_acc" && o.code === blocky.face_acc)) throw new Error("You don't own that face item");
  if (blocky.back !== "none" && !owned.some((o) => o.kind === "back" && o.code === blocky.back)) throw new Error("You don't own that back item");
  if (blocky.suit !== "none" && !owned.some((o) => o.kind === "suit" && o.code === blocky.suit)) throw new Error("You don't own that suit");
  // students can't write the avatar columns directly, so the server saves them after the checks above
  const { error } = await createAdminClient().from("profiles").update({ blocky, avatar_mode: mode, display_name: displayName }).eq("id", me.id);
  if (error) throw new Error(error.message);
  revalidatePath("/", "layout");
}
