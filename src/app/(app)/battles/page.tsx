import type { Metadata } from "next";
import Link from "next/link";
import { requireApproved } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { Card, Empty, SectionTitle } from "@/components/ui";
import { timeAgo } from "@/lib/utils";
import { BattleLobbyForms } from "./lobby-forms";
import { MessagesSquare, Users } from "lucide-react";
import { LEVELS, pickLevel, inLevel } from "@/lib/levels";
import { battleLabel, chapterSuffix } from "@/lib/subjects";
import { nextRank, rankOf, STYLES, type Style } from "@/lib/ranks";
import { MostWanted, type WantedRow } from "@/components/most-wanted";
import { CLAIM_RULE_KEYS, claimRules } from "@/lib/bounty";

export const metadata: Metadata = { title: "Battles" };
export const dynamic = "force-dynamic";

export default async function Battles({ searchParams }: { searchParams: Promise<{ level?: string }> }) {
  const me = await requireApproved();
  const sp = (await searchParams).level;
  const level = sp === "O" || sp === "A" ? pickLevel(sp) : null;
  const sb = await createClient();
  await sb.rpc("season_tick"); // a new season resets ranked ratings
  const since = new Date(Date.now() - 3 * 3600_000).toISOString();
  const [{ data: courses }, { data: open }, { data: mine }] = await Promise.all([
    sb.from("courses").select("id, slug, title, code, tier, chapters(id, number, title, sort, status)").eq("active", true).order("sort"),
    sb.from("battles").select("id, code, mode, status, tier, subject, both_levels, style, created_at, round_count, course:courses(title), chapter:chapters(number, title), players:battle_players(user_id, team)")
      .in("status", ["lobby", "live"]).gte("created_at", since).order("created_at", { ascending: false }).limit(20)
      .then(async (r) => (r.error ? await sb.from("battles").select("id, code, mode, status, tier, created_at, round_count, course:courses(title), players:battle_players(user_id, team)").in("status", ["lobby", "live"]).gte("created_at", since).order("created_at", { ascending: false }).limit(20) as unknown as typeof r : r)),
    sb.from("battle_players").select("score, team, battle:battles!inner(code, mode, status, winner_team, created_at, course:courses(title))")
      .eq("user_id", me.id).eq("battle.status", "finished").order("joined_at", { ascending: false }).limit(10),
  ]);

  // Roblox Duel Arena results (empty until database update 0045 has been run), mixed in with the site's battles
  const { data: duels } = await sb.from("game_duel_players").select("result, right_answers, created_at").eq("user_id", me.id)
    .order("created_at", { ascending: false }).limit(10);
  type Recent = { at: string; res: "Win" | "Loss" | "Draw"; text: string; side: string; href?: string };
  const recent: Recent[] = [
    ...(mine || []).map((m) => {
      const b = m.battle as unknown as { code: string; mode: string; winner_team: number; created_at: string; course: { title: string } | null };
      const res: Recent["res"] = b.winner_team === 0 ? "Draw" : b.winner_team === m.team ? "Win" : "Loss";
      return { at: b.created_at, res, text: `${b.mode} · ${b.course?.title || "All subjects"}`, side: `${m.score} pts`, href: `/battles/${b.code}` };
    }),
    ...((duels as { result: string; right_answers: number; created_at: string }[] | null) || []).map((d) => ({
      at: d.created_at, res: (d.result === "win" ? "Win" : d.result === "loss" ? "Loss" : "Draw") as Recent["res"],
      text: "Roblox Duel Arena", side: `${d.right_answers} right`,
    })),
  ].sort((x, y) => new Date(y.at).getTime() - new Date(x.at).getTime()).slice(0, 10);

  // 🎯 bounties (empty until the bounty database update has been run)
  const { data: wanted, error: wantedErr } = await sb.rpc("most_wanted", { p_limit: 6 });
  const myStreak = (me as { win_streak?: number }).win_streak ?? 0;
  // claim rules and my claim pauses (both empty until database update 0040 has been run)
  const [{ data: ruleRows }, { data: pauses }] = await Promise.all([
    sb.from("economy_rules").select("key, value").in("key", [...CLAIM_RULE_KEYS]),
    sb.from("bounty_claim_limits").select("owner_id, paused_until").eq("claimer_id", me.id).gt("paused_until", new Date().toISOString()),
  ]);
  const claimFrom = Object.fromEntries(((pauses as { owner_id: string; paused_until: string }[] | null) || []).map((p) => [p.owner_id, p.paused_until]));

  return (
    <div className="mx-auto max-w-4xl">
      <h1 className="page-title">⚔️ Quiz Battles</h1>
      <p className="text-muted">1v1 or 2v2. Same question for everyone, 20 seconds a round. Right answers score 100, plus up to 100 more for speed. Highest team total wins.</p>
      <div className="mt-3 flex flex-wrap gap-2">
        <Link href="/friends" className="btn btn-ghost btn-sm"><Users size={14} aria-hidden="true" /> Party up with friends</Link>
        <Link href="/chat" className="btn btn-ghost btn-sm"><MessagesSquare size={14} aria-hidden="true" /> Find players in chat</Link>
      </div>
      {me.role === "student" && typeof me.rating === "number" && (() => {
        const r = rankOf(me.rating); const nx = nextRank(me.rating);
        return (
          <Card className="mt-4 flex flex-wrap items-center gap-4">
            <div className="grid h-14 w-14 place-items-center rounded-2xl text-3xl" style={{ background: r.color + "33" }}>{r.emoji}</div>
            <div className="min-w-0 flex-1">
              <div className="text-xs font-bold uppercase tracking-wider text-muted">Your rank</div>
              <div className="font-display text-2xl" style={{ color: r.color }}>{r.name} · {me.rating}</div>
              <div className="text-sm text-muted">
                {me.ranked_played ? `${me.ranked_wins ?? 0} wins from ${me.ranked_played} ranked battles` : "Play a 🏆 Ranked battle to get placed"}
                {nx && ` · ${nx.need} to ${nx.emoji} ${nx.name}`}
                <span className="block text-xs">Ratings reset at the start of each season. <Link href="/leaderboard" className="underline">See the season</Link></span>
              </div>
            </div>
            <Link href="/leaderboard?kind=ranked" className="btn btn-ghost btn-sm">Ranked leaderboard</Link>
          </Card>
        );
      })()}
      {!wantedErr && <MostWanted rows={(wanted as WantedRow[]) || []} meId={me.id} myStreak={myStreak} rules={claimRules(ruleRows)} claimFrom={claimFrom} />}
      <BattleLobbyForms courses={courses || []} myTier={me.tier} />

      <SectionTitle action={
        <div className="flex gap-1">
          <Link href="/battles" className={`chip ${!level ? "bg-primary text-primary-ink" : ""}`}>All</Link>
          {LEVELS.map((l) => <Link key={l.id} href={`/battles?level=${l.id}`} className={`chip ${level === l.id ? "bg-primary text-primary-ink" : ""}`}>{l.label}</Link>)}
        </div>
      }>Open lobbies</SectionTitle>
      {!open?.filter((b) => !level || !b.tier || inLevel(b.tier, level)).length ? <Empty>No one is waiting right now. Create a battle and share the code in Discord!</Empty> : (
        <div className="grid gap-3 sm:grid-cols-2">
          {open.filter((b) => !level || !b.tier || inLevel(b.tier, level)).map((b) => {
            const players = (b.players as { user_id: string; team: number }[]) || [];
            const cap = b.mode === "1v1" ? 2 : 4;
            const inIt = players.some((p) => p.user_id === me.id);
            return (
              <Card key={b.id} className="flex items-center justify-between gap-3">
                <div>
                  <div className="font-display text-xl tracking-wider">{b.code} <span className="chip ml-1">{b.mode}</span>{b.style && b.style !== "classic" && <span className="chip ml-1">{STYLES[b.style as Style]?.emoji} {STYLES[b.style as Style]?.label}</span>}{b.tier && <span className="chip ml-1">{b.both_levels ? "AS + A" : b.tier} Level</span>}</div>
                  <div className="text-sm text-muted">{battleLabel({ tier: b.tier, subject: b.subject, both_levels: b.both_levels, courseTitle: (b.course as { title?: string } | null)?.title })}{chapterSuffix(b.chapter)} · {b.round_count} rounds · {timeAgo(b.created_at)}</div>
                  <div className="text-sm">{players.length}/{cap} players {b.status === "live" && <span className="text-warn">· in progress</span>}</div>
                </div>
                <Link className={`btn btn-sm ${inIt ? "btn-accent" : "btn-primary"}`} href={`/battles/${b.code}`}>
                  {inIt ? "Rejoin" : b.status === "live" ? "Watch" : "Join"}
                </Link>
              </Card>
            );
          })}
        </div>
      )}

      <SectionTitle>Your recent battles</SectionTitle>
      {!recent.length ? <Empty>No battles finished yet.</Empty> : (
        <Card className="divide-y divide-line p-0">
          {recent.map((r, i) => {
            const row = (
              <>
                <span><b className={r.res === "Win" ? "text-good" : r.res === "Loss" ? "text-bad" : "text-warn"}>{r.res}</b> · {r.text}</span>
                <span className="text-sm text-muted">{r.side} · {timeAgo(r.at)}</span>
              </>
            );
            return r.href
              ? <Link key={i} href={r.href} className="flex items-center justify-between px-4 py-3 hover:bg-surface2">{row}</Link>
              : <div key={i} className="flex items-center justify-between px-4 py-3">{row}</div>;
          })}
        </Card>
      )}
    </div>
  );
}
