import Link from "next/link";
import { CheckCircle2 } from "lucide-react";
import { Card } from "@/components/ui";
import { curtinStats, milestonesDone } from "@/lib/curtin/data";
import { PROJECTS } from "@/lib/curtin/projects";
import { cn } from "@/lib/utils";
import { SetupNeeded } from "../setup-needed";
import { MilestoneForm } from "./milestone-form";

export default async function ProjectsPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const done = await milestonesDone();
  const doneOf = (k: string) => done.find((d) => d.milestone_key === k);

  return (
    <div className="space-y-4">
      <Card className="space-y-1">
        <h1 className="text-2xl">Projects</h1>
        <p className="text-sm text-muted">
          Real things you build, tied to your account. Each milestone needs a link to your proof (a GitHub commit, a doc,
          a screenshot) and a short note. They go in order, two a day at most.
        </p>
      </Card>
      {PROJECTS.map((p) => {
        const n = p.milestones.filter((m) => doneOf(m.key)).length;
        const nextKey = p.milestones.find((m) => !doneOf(m.key))?.key;
        return (
          <section key={p.key} id={p.key} className="card scroll-mt-20 space-y-3">
            <div className="flex items-start gap-3">
              <span className="text-4xl" aria-hidden="true">{p.emoji}</span>
              <div className="min-w-0 flex-1">
                <h2 className="font-display text-xl leading-tight">{p.title}</h2>
                <Link href={`/curtin/units/${p.unit}`} className="text-xs text-accent hover:underline">{p.unit}</Link>
                {p.level && <span className="ml-2 text-xs text-muted">{p.level}</span>}
                <p className="mt-1 text-sm text-muted">{p.why}</p>
              </div>
              <span className={cn("chip shrink-0", n === p.milestones.length ? "text-good" : "text-muted")}>{n}/{p.milestones.length}</span>
            </div>
            <ol className="space-y-2">
              {p.milestones.map((m, i) => {
                const d = doneOf(m.key);
                return (
                  <li key={m.key} id={m.key} className={cn("scroll-mt-20 rounded border-2 border-line p-3", d && "border-good/60", m.key === nextKey && "border-primary")}>
                    <div className="flex items-start justify-between gap-2">
                      <span className="font-bold">{i + 1}. {m.title}</span>
                      <span className={cn("chip shrink-0", d ? "text-good" : "text-xp")}>{d ? <><CheckCircle2 size={14} aria-hidden="true" /> done</> : `+${m.xp}`}</span>
                    </div>
                    <p className="mt-1 text-sm">{m.detail}</p>
                    {d && (
                      <p className="mt-1 break-all text-xs text-muted">
                        Proof: <a href={d.url} target="_blank" rel="noopener noreferrer" className="text-accent hover:underline">{d.url}</a> · {d.note}
                      </p>
                    )}
                    {!d && m.key === nextKey && <MilestoneForm milestoneKey={m.key} />}
                  </li>
                );
              })}
            </ol>
          </section>
        );
      })}
    </div>
  );
}
