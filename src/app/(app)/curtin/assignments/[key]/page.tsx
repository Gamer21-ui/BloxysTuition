import Link from "next/link";
import { notFound } from "next/navigation";
import { Card } from "@/components/ui";
import { curtinStats, practiceProgress } from "@/lib/curtin/data";
import { assignmentByKey } from "@/lib/curtin/practice";
import { renderMarkdown } from "@/lib/markdown";
import { SetupNeeded } from "../../setup-needed";
import { PracticeSetupNeeded } from "../../practice-setup";
import { AssignmentPanel } from "./panel";

export default async function AssignmentPage({ params }: { params: Promise<{ key: string }> }) {
  const { key } = await params;
  const a = assignmentByKey(key);
  if (!a) notFound();
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const prog = await practiceProgress();
  const r = prog.rows.find((x) => x.practice_key === key);

  return (
    <div className="space-y-4">
      <Card className="space-y-2">
        <Link href={`/curtin/units/${a.unit}`} className="text-xs text-accent hover:underline">{a.unit}</Link>
        <h1 className="font-display text-2xl leading-tight">{a.title}</h1>
        <div className="flex flex-wrap gap-2 text-xs">
          <span className="chip">About {a.hours} hours</span>
          <span className="chip">Submit no sooner than {a.minHours} h after Start</span>
          <span className="chip text-xp">Up to {a.xp} XP</span>
        </div>
        <p className="text-xs text-muted">A practice assignment in the style of Curtin&apos;s; your real assignment specs will differ.</p>
      </Card>

      <Card><div className="prose-notes" dangerouslySetInnerHTML={{ __html: renderMarkdown(a.brief) }} /></Card>

      <div className="grid gap-4 sm:grid-cols-2">
        <Card>
          <h2 className="mb-2 text-lg">Hand in</h2>
          <ul className="list-disc space-y-1 pl-5 text-sm">{a.deliverables.map((d) => <li key={d}>{d}</li>)}</ul>
        </Card>
        <Card>
          <h2 className="mb-2 text-lg">Rules</h2>
          <ul className="list-disc space-y-1 pl-5 text-sm">{a.rules.map((d) => <li key={d}>{d}</li>)}</ul>
        </Card>
      </div>

      <Card>
        <h2 className="mb-2 text-lg">Marking rubric</h2>
        <div className="table-wrap">
          <table className="w-full text-sm">
            <thead><tr><th className="text-left">Criterion</th><th className="text-right">Weight</th><th className="text-left">What a 4 (excellent) looks like</th></tr></thead>
            <tbody>{a.rubric.map((c) => <tr key={c.name}><td className="font-bold">{c.name}</td><td className="text-right">{c.weight}%</td><td>{c.top}</td></tr>)}</tbody>
          </table>
        </div>
        <p className="mt-2 text-xs text-muted">Mark yourself 0 (missing), 1 (weak), 2 (partly there), 3 (good) or 4 (matches the description). Be strict: nobody checks but you.</p>
      </Card>

      {!prog.ok ? <PracticeSetupNeeded /> : (
        <AssignmentPanel a={{ key: a.key, xp: a.xp, minHours: a.minHours, criteria: a.rubric.map((c) => ({ name: c.name, weight: c.weight })) }}
          state={r ? { startedAt: r.started_at, submittedAt: r.submitted_at, bestPct: r.best_pct, xp: r.xp, attempts: r.attempts, url: r.url } : null} />
      )}
    </div>
  );
}
