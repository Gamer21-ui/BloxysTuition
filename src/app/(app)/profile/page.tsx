import type { Metadata } from "next";
import { requireApproved } from "@/lib/auth";
import { Card, SectionTitle } from "@/components/ui";
import { ThemeSwitcher } from "@/components/theme-switcher";
import { levelFromXp } from "@/lib/xp";
import { AvatarEditor } from "./avatar-editor";
import { ownedCodes } from "@/lib/shop";
import Link from "next/link";
import { subjectName } from "@/lib/subjects";
import { ReplayTutorialButton } from "@/components/tutorial";
import { PrestigeCard } from "./prestige-card";
import { unlockLevel } from "@/lib/prestige";
import { GameLink } from "../me/game-link";

export const metadata: Metadata = { title: "Profile" };

export default async function Profile() {
  const me = await requireApproved();
  const owned = await ownedCodes(me.id, me.role === "tutor");
  return (
    <div className="mx-auto max-w-3xl">
      <h1 className="page-title">Profile</h1>
      {me.role === "student" && <GameLink linkedAt={me.game_roblox_id ? me.game_linked_at ?? null : null} />}
      {me.role === "student" && me.prestige !== undefined && (<>
        <SectionTitle>Prestige</SectionTitle>
        <PrestigeCard xp={me.xp} prestige={me.prestige} lifetime={me.lifetime_xp ?? 0} />
      </>)}
      <SectionTitle>Theme</SectionTitle>
      <ThemeSwitcher userId={me.id} initial={me.theme} savedMode={me.theme_mode} />
      <SectionTitle>Avatar</SectionTitle>
      <AvatarEditor
        level={unlockLevel(me.xp, me.prestige ?? 0)}
        ownedHats={owned.filter((o) => o.kind === "hat").map((o) => o.code)}
        ownedPatterns={owned.filter((o) => o.kind === "pattern").map((o) => o.code)}
        ownedFace={owned.filter((o) => o.kind === "face_acc").map((o) => o.code)}
        ownedBack={owned.filter((o) => o.kind === "back").map((o) => o.code)}
        ownedSuit={owned.filter((o) => o.kind === "suit").map((o) => o.code)}
        frame={me.frame}
        initial={{ mode: me.avatar_mode, blocky: me.blocky, displayName: me.display_name, roblox: me.roblox_username, robloxImg: me.roblox_headshot_url, discordImg: me.discord_avatar_url }}
      />
      {me.role === "student" && (<>
        <SectionTitle>Your subjects</SectionTitle>
        <Card className="flex flex-wrap items-center gap-2">
          {(me.subjects || []).map((k) => <span key={k} className="chip">{subjectName(k)}</span>)}
          <Link href="/subjects" className="btn btn-ghost ml-auto">Change</Link>
        </Card>
      </>)}
      <SectionTitle>Site tour</SectionTitle>
      <Card className="flex flex-wrap items-center justify-between gap-3 text-sm">
        <span className="text-muted">Forgot where something is? Take the quick tour again.</span>
        <ReplayTutorialButton />
      </Card>
      <SectionTitle>Account</SectionTitle>
      <Card className="space-y-1 text-sm">
        <div><span className="text-muted">Discord:</span> {me.discord_username || "–"}</div>
        <div><span className="text-muted">Level of study:</span> {me.tier} Level <span className="text-muted">(set by your tutor; studying above it gives an XP boost)</span></div>
        <form action="/auth/signout" method="post" className="pt-3"><button className="btn btn-ghost btn-sm">Sign out</button></form>
      </Card>
    </div>
  );
}
