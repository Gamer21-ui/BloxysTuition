import Link from "next/link";
import { Card } from "@/components/ui";
import { courseMap, curtinStats, practiceProgress } from "@/lib/curtin/data";
import { ASSIGNMENTS } from "@/lib/curtin/practice";
import { cn } from "@/lib/utils";
import { SetupNeeded } from "../setup-needed";
import { PracticeSetupNeeded } from "../practice-setup";

export default async function AssignmentsPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const [{ units, states }, prog] = await Promise.all([courseMap(), practiceProgress()]);
  const order = (c: string) => { const s = states.find((x) => x.code === c); return s ? s.year * 10 + s.sem : 99; };
  const unitCodes = [...new Set(ASSIGNMENTS.map((a) => a.unit))].sort((a, b) => order(a) - order(b));
  const p = (k: string) => prog.rows.find((r) => r.practice_key === k);

  return (
    <div className="space-y-4">
      <Card className="space-y-1">
        <h1 className="text-2xl">Mock assignments</h1>
        <p className="text-sm text-muted">
          Written like real Curtin assignments: a scenario, a spec, deliverables, rules and a marking rubric. They&apos;re
          practice: your real ones will differ, but the skills are the same. Press Start when you begin (the clock is
          recorded), hand in with a link to your work, a reflection and a self-mark against the rubric. XP follows your
          rubric score, and a better resubmission (24 hours later) pays the difference.
        </p>
      </Card>
      {!prog.ok && <PracticeSetupNeeded />}
      {unitCodes.map((code) => {
        const u = units.find((x) => x.code === code);
        const s = states.find((x) => x.code === code);
        return (
          <section key={code} className="space-y-2">
            <h2 className="text-lg">{u?.title ?? code} <span className="text-sm text-muted">{code}{s ? ` · Year ${s.year} Sem ${s.sem}` : ""}</span></h2>
            <div className="grid gap-3 sm:grid-cols-2">
              {ASSIGNMENTS.filter((a) => a.unit === code).map((a) => {
                const r = p(a.key);
                const status = r?.submitted_at ? `Best ${r.best_pct}%` : r?.started_at ? "In progress" : "Not started";
                return (
                  <Link key={a.key} href={`/curtin/assignments/${a.key}`} className="card block space-y-1 transition hover:-translate-y-0.5">
                    <div className="flex items-start justify-between gap-2">
                      <span className="font-display leading-tight">{a.title}</span>
                      <span className={cn("chip shrink-0", r?.submitted_at ? "text-good" : r?.started_at ? "text-accent" : "text-muted")}>{status}</span>
                    </div>
                    <div className="text-xs text-muted">About {a.hours} h · up to {a.xp} XP{r?.xp ? ` · ${r.xp} earned` : ""}</div>
                  </Link>
                );
              })}
            </div>
          </section>
        );
      })}
    </div>
  );
}
