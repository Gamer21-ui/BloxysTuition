import Link from "next/link";
import { notFound } from "next/navigation";
import { Card } from "@/components/ui";
import { courseMap, curtinStats, practiceProgress } from "@/lib/curtin/data";
import { examsForUnit } from "@/lib/curtin/practice";
import { modelAnswer } from "@/lib/curtin/practice/keys";
import { SetupNeeded } from "../../setup-needed";
import { PracticeSetupNeeded } from "../../practice-setup";
import { ExamCard } from "./exam-card";

export default async function ExamUnitPage({ params }: { params: Promise<{ code: string }> }) {
  const { code } = await params;
  const qs = examsForUnit(code);
  if (!qs.length) notFound();
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const [{ units }, prog] = await Promise.all([courseMap(), practiceProgress()]);
  const marks = qs.reduce((n, q) => n + q.marks, 0);
  return (
    <div className="space-y-4">
      <Card className="space-y-1">
        <Link href={`/curtin/units/${code}`} className="text-xs text-accent hover:underline">{code}</Link>
        <h1 className="font-display text-2xl leading-tight">{units.find((u) => u.code === code)?.title ?? code}: exam questions</h1>
        <p className="text-sm text-muted">{qs.length} questions, {marks} marks. As a timed paper, give yourself {Math.round(marks * 1.5)} minutes.</p>
      </Card>
      {!prog.ok && <PracticeSetupNeeded />}
      {qs.map((q, i) => {
        const r = prog.rows.find((x) => x.practice_key === q.key);
        return (
          <ExamCard key={q.key} n={i + 1} q={q} disabled={!prog.ok}
            state={{ solved: !!r?.solved, xp: r?.xp ?? 0, attempt: r?.attempt ?? "", revealed: !!r?.revealed_at, selfMark: r?.self_mark ?? null,
              model: r?.revealed_at ? modelAnswer(q.key) : null }} />
        );
      })}
    </div>
  );
}
