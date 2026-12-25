import Link from "next/link";
import { Card } from "@/components/ui";
import { curtinStats, sessionsDone } from "@/lib/curtin/data";
import { WEEKS, XP_MAIN, XP_MATHS, niceDate, sessionDate } from "@/lib/curtin/plan";
import { problemByKey } from "@/lib/curtin/problems";
import { ALL_MILESTONES } from "@/lib/curtin/projects";
import { cn } from "@/lib/utils";
import { SessionTick } from "../session-tick";
import { SetupNeeded } from "../setup-needed";
import { StartDate } from "./start-date";

export default async function PlanPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const done = await sessionsDone();
  const isDone = (k: string, part: "main" | "maths") => done.some((d) => d.session_key === k && d.part === part);
  const thisWeek = WEEKS.find((w) => w.sessions.some((s) => sessionDate(stats.plan_start, s) >= stats.today)) ?? WEEKS[WEEKS.length - 1];

  return (
    <div className="space-y-4">
      <Card className="space-y-2">
        <h1 className="text-2xl">Break plan</h1>
        <p className="text-sm text-muted">
          8 weeks, 6 days a week, about 2 hours a day: a main block of about 1h40 and 20 minutes of maths. Sunday is rest
          and never breaks your streak. Weeks 1-3 C deep dive, 4-6 Operating Systems, 7-8 networking basics and an HCI preview.
        </p>
        <StartDate start={stats.plan_start} locked={stats.start_locked} />
      </Card>

      {WEEKS.map((w) => {
        const count = w.sessions.filter((s) => isDone(s.key, "main")).length;
        return (
          <details key={w.week} id={`w${w.week}`} open={w.week === thisWeek.week} className="card group">
            <summary className="flex cursor-pointer list-none items-center gap-3">
              <span className="font-display text-xl">Week {w.week}</span>
              <span className="min-w-0 flex-1 truncate text-sm text-muted">{w.theme}</span>
              <span className={cn("chip shrink-0", count === 6 ? "text-good" : "text-muted")}>{count}/6</span>
            </summary>
            <p className="mt-3 text-sm"><b>Goal:</b> {w.goal} <span className="text-muted">Maths this week: {w.maths}.</span></p>
            <div className="mt-3 space-y-3">
              {w.sessions.map((s) => {
                const date = sessionDate(stats.plan_start, s);
                const ms = s.milestone ? ALL_MILESTONES.find((m) => m.key === s.milestone) : null;
                return (
                  <div key={s.key} className={cn("rounded border-2 border-line p-3", date === stats.today && "border-primary")}>
                    <div className="flex flex-wrap items-baseline justify-between gap-2">
                      <span className="font-bold">{s.title}</span>
                      <span className="text-xs text-muted">{niceDate(date)}{date === stats.today ? " · today" : ""}</span>
                    </div>
                    <ul className="mt-1 list-disc pl-5 text-sm">{s.tasks.map((t) => <li key={t}>{t}</li>)}</ul>
                    <p className="mt-1 text-sm"><b>Maths:</b> {s.maths}</p>
                    {(!!s.problems?.length || ms) && (
                      <p className="mt-1 text-sm">
                        {s.problems?.map((k, i) => {
                          const p = problemByKey(k);
                          return p ? <span key={k}>{i > 0 && " · "}<Link className="text-accent hover:underline" href={`/curtin/units/${p.unit}#${p.key}`}>{p.title}</Link></span> : null;
                        })}
                        {ms && <>{s.problems?.length ? " · " : ""}<Link className="text-accent hover:underline" href={`/curtin/projects#${ms.key}`}>Milestone: {ms.title}</Link></>}
                      </p>
                    )}
                    <div className="mt-2">
                      <SessionTick sessionKey={s.key} main={isDone(s.key, "main")} maths={isDone(s.key, "maths")}
                        locked={date > stats.today} xpMain={XP_MAIN} xpMaths={XP_MATHS} />
                    </div>
                  </div>
                );
              })}
            </div>
          </details>
        );
      })}
    </div>
  );
}
