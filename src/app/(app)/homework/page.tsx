import type { Metadata } from "next";
import { requireApproved } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { Card, Empty, SectionTitle } from "@/components/ui";
import { fmtDate } from "@/lib/utils";
import { SubmitBox } from "./submit-box";
import { LevelTabs } from "@/components/level-tabs";
import { inLevel, pickLevel } from "@/lib/levels";
import { takes } from "@/lib/subjects";
import { ExtendButton } from "./extend-button";


export const metadata: Metadata = { title: "Homework" };
export const dynamic = "force-dynamic";

type A = {
  id: string; title: string; kind: string; instructions: string | null; file_path: string | null; due_at: string | null;
  max_score: number; xp_reward: number; answers_released: boolean; solution_path: string | null; mark_scheme_path: string | null;
  solution_video_url: string | null; course: { title: string; color: string; tier: string; slug: string } | null;
};
type S = { assignment_id: string; file_paths: string[]; text_answer: string | null; submitted_at: string; score: number | null; feedback: string | null; graded_at: string | null };

/** One Homework Extension every 30 days (must match use_extension): counted in Mauritius days from the last use. */
const EXTENSION_EVERY_DAYS = 30;
/** Midnight UTC of the Mauritius date of a moment (Mauritius is UTC+4 all year). */
const muDay = (t: number) => { const d = new Date(t + 4 * 3600_000); return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()); };
/** "31 Dec" if the last extension was used under 30 days ago (the next one works from that date), else null. */
function nextExtension(lastUsed: string | null | undefined) {
  if (!lastUsed) return null;
  const next = muDay(+new Date(lastUsed)) + EXTENSION_EVERY_DAYS * 86400_000;
  return muDay(Date.now()) < next ? new Date(next).toLocaleDateString("en-GB", { day: "numeric", month: "short", timeZone: "UTC" }) : null;
}

const f = (bucket: string, path: string) => `/api/files?bucket=${bucket}&path=${encodeURIComponent(path)}`;

export default async function Homework({ searchParams }: { searchParams: Promise<{ level?: string }> }) {
  const me = await requireApproved();
  const level = pickLevel((await searchParams).level, me.tier);
  const sb = await createClient();
  const [{ data: as }, { data: subs }, { data: ovs }, { data: pu }, usedNow] = await Promise.all([
    sb.from("assignments").select("id, title, kind, instructions, file_path, due_at, max_score, xp_reward, answers_released, solution_path, mark_scheme_path, solution_video_url, course:courses(title, color, tier, slug)").order("due_at", { ascending: true, nullsFirst: false }),
    sb.from("submissions").select("assignment_id, file_paths, text_answer, submitted_at, score, feedback, graded_at").eq("user_id", me.id),
    sb.from("assignment_overrides").select("assignment_id, extra_hours, exempt").eq("user_id", me.id),
    sb.from("user_powerups").select("qty").eq("user_id", me.id).eq("code", "extension").maybeSingle(),
    // extended_at arrives with the shop update (0038); before that this query fails and the button works as before
    sb.from("assignment_overrides").select("extended_at").eq("user_id", me.id).not("extended_at", "is", null)
      .order("extended_at", { ascending: false }).limit(1),
  ]);
  const nextExt = usedNow.error ? null : nextExtension((usedNow.data?.[0] as { extended_at?: string } | undefined)?.extended_at);
  const ov = new Map((ovs || []).map((o) => [o.assignment_id, o]));
  const extensions = pu?.qty ?? 0;
  /** your due date, with any extension */
  const dueOf = (a: A) => (a.due_at ? new Date(+new Date(a.due_at) + (ov.get(a.id)?.extra_hours || 0) * 3600_000).toISOString() : null);
  const skipped = (a: A) => !!ov.get(a.id)?.exempt;
  const byA = new Map((subs as S[] | null || []).map((s) => [s.assignment_id, s]));
  const all = ((as as unknown as A[]) || []).filter((a) => !a.course || takes(me, a.course.slug));
  const list = all.filter((a) => inLevel(a.course?.tier || "O", level));
  const count = (l: "O" | "A") => all.filter((a) => inLevel(a.course?.tier || "O", l) && !byA.has(a.id) && !skipped(a)).length;
  const todo = list.filter((a) => !byA.has(a.id) && !skipped(a));
  const done = list.filter((a) => byA.has(a.id) || skipped(a));

  const Item = ({ a }: { a: A }) => {
    const s = byA.get(a.id);
    const due = dueOf(a);
    const late = due && new Date(due) < new Date() && !s && !skipped(a);
    const extended = (ov.get(a.id)?.extra_hours || 0) > 0;
    return (
      <Card className="space-y-3" id={a.id}>
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div>
            <div className="text-xs font-bold uppercase" style={{ color: a.course?.color }}>{a.course?.title} · {a.kind}</div>
            <h3 className="text-xl">{a.title}</h3>
            <div className="mt-2 flex flex-wrap items-center gap-2 font-body text-sm font-bold">
              <span className={`inline-flex items-center gap-1.5 rounded-lg border-2 px-2.5 py-1 ${late ? "border-bad bg-bad/10 text-bad" : "border-line bg-surface2 text-ink"}`}>
                📅 {due ? <>Due {fmtDate(due, { weekday: "short", day: "numeric", month: "short", year: "numeric" })}, {new Date(due).toLocaleTimeString("en-GB", { timeZone: "Indian/Mauritius", hour: "2-digit", minute: "2-digit" })}</> : "No deadline"}
              </span>
              {due && !s && !skipped(a) && (() => {
                const ms = +new Date(due) - Date.now(), days = Math.ceil(Math.abs(ms) / 86_400_000), hrs = Math.ceil(Math.abs(ms) / 3_600_000);
                const txt = ms < 0 ? `Overdue by ${days} day${days === 1 ? "" : "s"}` : ms < 86_400_000 ? `${hrs} hour${hrs === 1 ? "" : "s"} left!` : `${days} day${days === 1 ? "" : "s"} left`;
                const tone = ms < 0 ? "border-bad bg-bad/10 text-bad" : ms < 3 * 86_400_000 ? "border-warn bg-warn/15 text-warn" : "border-good/60 bg-good/10 text-good";
                return <span className={`inline-flex items-center gap-1.5 rounded-lg border-2 px-2.5 py-1 ${tone}`}>⏳ {txt}</span>;
              })()}
              {extended && <span className="inline-flex items-center gap-1.5 rounded-lg border-2 border-accent bg-accent/10 px-2.5 py-1 text-accent">⏰ Extended</span>}
              <span className="inline-flex items-center gap-1.5 rounded-lg border-2 border-xp bg-xp/15 px-2.5 py-1 text-ink">🏆 Up to {a.xp_reward + 20} XP</span>
            </div>
          </div>
          {skipped(a) && !s ? <span className="chip">🕶️ skipped</span> : s?.graded_at ? <span className="chip text-good">{s.score} / {a.max_score}</span> : s ? <span className="chip text-accent">handed in</span> : late ? <span className="chip text-bad">overdue</span> : <span className="chip text-warn">to do</span>}
        </div>
        {a.instructions && <p className="whitespace-pre-wrap text-sm">{a.instructions}</p>}
        {!s && !skipped(a) && a.due_at && !extended && Date.now() < +new Date(a.due_at) + 24 * 3600_000 && <ExtendButton id={a.id} have={extensions} nextFrom={nextExt} />}
        {a.file_path && <a className="btn btn-ghost btn-sm" href={f("resources", a.file_path)} target="_blank" rel="noopener">📄 Download the questions</a>}
        {s?.feedback && <div className="rounded border-2 border-line bg-surface2 p-3 text-sm"><b>Feedback:</b> <span className="whitespace-pre-wrap">{s.feedback}</span></div>}
        {s && s.file_paths.length > 0 && (
          <div className="flex flex-wrap gap-2 text-sm">
            {s.file_paths.map((p) => <a key={p} className="chip hover:underline" href={f("submissions", p)} target="_blank" rel="noopener">{p.split("/").pop()?.replace(/^\d+-/, "")}</a>)}
          </div>
        )}
        {a.answers_released && (
          <div className="flex flex-wrap gap-2">
            {a.solution_path && <a className="btn btn-accent btn-sm" href={f("solutions", a.solution_path)} target="_blank" rel="noopener">✅ Worked solutions</a>}
            {a.mark_scheme_path && <a className="btn btn-accent btn-sm" href={f("solutions", a.mark_scheme_path)} target="_blank" rel="noopener">📝 Mark scheme</a>}
            {a.solution_video_url && <a className="btn btn-accent btn-sm" href={a.solution_video_url} target="_blank" rel="noopener">▶️ Walkthrough video</a>}
          </div>
        )}
        {!s?.graded_at && <SubmitBox assignmentId={a.id} resubmit={!!s} />}
      </Card>
    );
  };

  return (
    <div className="mx-auto max-w-3xl">
      <h1 className="page-title">Homework</h1>
      <p className="text-muted">Hand in before the deadline to count for the “on time” quests. Photos of written work are fine.</p>
      <LevelTabs current={level} base="/homework" counts={{ O: count("O"), A: count("A") }} />
      <SectionTitle>To do ({todo.length})</SectionTitle>
      {todo.length ? <div className="space-y-4">{todo.map((a) => <Item key={a.id} a={a} />)}</div> : <Empty>All caught up 🎉</Empty>}
      <SectionTitle>Handed in ({done.length})</SectionTitle>
      {done.length ? <div className="space-y-4">{done.map((a) => <Item key={a.id} a={a} />)}</div> : <Empty>Nothing handed in yet.</Empty>}
    </div>
  );
}
