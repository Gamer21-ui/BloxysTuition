import Link from "next/link";
import { Flame, Trophy } from "lucide-react";
import { Bar, Card, SectionTitle } from "@/components/ui";
import { curtinStats, courseMap, sessionsDone, milestonesDone } from "@/lib/curtin/data";
import { levelProgress, mastery } from "@/lib/curtin/levels";
import { ALL_SESSIONS, WEEKS, XP_MAIN, XP_MATHS, niceDate, sessionDate } from "@/lib/curtin/plan";
import { problemByKey } from "@/lib/curtin/problems";
import { PROJECTS } from "@/lib/curtin/projects";
import { rankName } from "@/lib/xp";
import { SessionTick } from "./session-tick";
import { SetupNeeded } from "./setup-needed";

export default async function CurtinHome() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const [{ units, states }, done, ms] = await Promise.all([courseMap(), sessionsDone(), milestonesDone()]);
  const lp = levelProgress(stats.xp);
  const isDone = (k: string, part: "main" | "maths") => done.some((d) => d.session_key === k && d.part === part);

  // today's session, or the first unfinished one before today (catch-up), or the next one coming
  const dated = ALL_SESSIONS.map((s) => ({ s, date: sessionDate(stats.plan_start, s) }));
  const todays = dated.find((x) => x.date === stats.today);
  const behind = dated.filter((x) => x.date < stats.today && !(isDone(x.s.key, "main") && isDone(x.s.key, "maths")));
  const next = dated.find((x) => x.date > stats.today);
  const focus = todays ?? behind[0] ?? next;
  const finished = done.filter((d) => d.part === "main").length;

  const y2s1 = states.filter((s) => s.year === 2 && s.sem === 1).map((s) => units.find((u) => u.code === s.code)).filter(Boolean);
  const nextMilestones = PROJECTS.map((p) => ({ p, m: p.milestones.find((m) => !ms.some((d) => d.milestone_key === m.key)) })).filter((x) => x.m);
  const passed = states.filter((s) => s.status === "passed").length;

  return (
    <div className="space-y-4">
      <Card className="flex flex-wrap items-center gap-4">
        <div className="min-w-0 flex-1">
          <h1 className="font-display text-2xl">Curtin BSc IT</h1>
          <div className="text-sm text-muted">Lv {lp.level} {rankName(lp.level)} · {stats.xp.toLocaleString()} XP · {passed} of {states.length} units passed</div>
          <div className="mt-2" title={`${lp.into} / ${lp.needed} XP to the next level`}><Bar pct={lp.pct} color="rgb(var(--xp))" /></div>
        </div>
        <div className="flex gap-2">
          <span className="chip text-warn" title="Study days in a row (a resting Sunday doesn't break it)"><Flame size={14} aria-hidden="true" /> {stats.streak}</span>
          <span className="chip text-coin" title="Best streak"><Trophy size={14} aria-hidden="true" /> {stats.best_streak}</span>
          <span className="chip text-good">+{stats.today_xp} today</span>
        </div>
      </Card>

      {focus && (
        <Card className="space-y-3">
          <div className="flex flex-wrap items-baseline justify-between gap-2">
            <div className="text-xs font-bold uppercase tracking-wider text-muted">
              {focus === todays ? "Today" : focus.date < stats.today ? `Catch up · ${niceDate(focus.date)}` : `Next · ${niceDate(focus.date)}`}
              {" · "}Week {focus.s.week}, day {focus.s.day}
            </div>
            <Link href={`/curtin/plan#w${focus.s.week}`} className="text-sm font-bold text-accent hover:underline">Whole plan</Link>
          </div>
          <h2 className="text-xl">{focus.s.title}</h2>
          <ul className="list-disc space-y-1 pl-5 text-sm">{focus.s.tasks.map((t) => <li key={t}>{t}</li>)}</ul>
          <p className="text-sm"><b>Maths:</b> {focus.s.maths}</p>
          {!!focus.s.problems?.length && (
            <p className="text-sm">
              <b>Problems:</b>{" "}
              {focus.s.problems.map((k, i) => {
                const p = problemByKey(k);
                return p ? <span key={k}>{i > 0 && ", "}<Link className="text-accent hover:underline" href={`/curtin/units/${p.unit}#${p.key}`}>{p.title}</Link></span> : null;
              })}
            </p>
          )}
          <SessionTick sessionKey={focus.s.key} main={isDone(focus.s.key, "main")} maths={isDone(focus.s.key, "maths")}
            locked={focus.date > stats.today} xpMain={XP_MAIN} xpMaths={XP_MATHS} />
          {behind.length > (todays ? 0 : 1) && (
            <p className="text-xs text-muted">{behind.length} earlier session{behind.length === 1 ? " isn't" : "s aren't"} fully ticked. Up to 2 days late pays full XP, after that half.</p>
          )}
        </Card>
      )}
      <div className="text-xs text-muted">Break plan: {finished} of {ALL_SESSIONS.length} sessions done · {WEEKS.length} weeks from {niceDate(stats.plan_start)}</div>

      <SectionTitle action={<Link href="/curtin/map" className="text-sm font-bold text-accent hover:underline">Course map</Link>}>Year 2, Semester 1</SectionTitle>
      <div className="grid gap-3 sm:grid-cols-2">
        {y2s1.map((u) => {
          const m = mastery(stats.unit_xp[u!.code] || 0, stats.unit_max[u!.code] || 0);
          return (
            <Link key={u!.code} href={`/curtin/units/${u!.code}`} className="card block space-y-2 transition hover:-translate-y-0.5">
              <div className="flex items-baseline justify-between gap-2">
                <span className="font-display text-lg leading-tight">{u!.title}</span>
                <span className="shrink-0 text-xs text-muted">{u!.code}</span>
              </div>
              <Bar pct={m.pct} />
              <div className="flex justify-between text-xs text-muted"><span>{m.label}</span><span>{stats.unit_xp[u!.code] || 0} / {stats.unit_max[u!.code] || 0} XP</span></div>
            </Link>
          );
        })}
      </div>

      {nextMilestones.length > 0 && (
        <>
          <SectionTitle action={<Link href="/curtin/projects" className="text-sm font-bold text-accent hover:underline">All projects</Link>}>Project next steps</SectionTitle>
          <div className="grid gap-3 sm:grid-cols-2">
            {nextMilestones.map(({ p, m }) => (
              <Link key={p.key} href={`/curtin/projects#${m!.key}`} className="card flex items-center gap-3 transition hover:-translate-y-0.5">
                <span className="text-3xl" aria-hidden="true">{p.emoji}</span>
                <span className="min-w-0">
                  <span className="block truncate text-xs text-muted">{p.title}</span>
                  <span className="block font-display leading-tight">{m!.title}</span>
                </span>
                <span className="chip ml-auto shrink-0 text-xp">+{m!.xp}</span>
              </Link>
            ))}
          </div>
        </>
      )}
    </div>
  );
}
