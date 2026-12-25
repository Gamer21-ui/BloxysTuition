import Link from "next/link";
import { Bar, Card } from "@/components/ui";
import { courseMap, curtinStats, practiceProgress } from "@/lib/curtin/data";
import { EXAMS, unitsWithExams } from "@/lib/curtin/practice";
import { SetupNeeded } from "../setup-needed";
import { PracticeSetupNeeded } from "../practice-setup";

export default async function ExamsPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const [{ units, states }, prog] = await Promise.all([courseMap(), practiceProgress()]);
  const order = (c: string) => { const s = states.find((x) => x.code === c); return s ? s.year * 10 + s.sem : 99; };
  const codes = unitsWithExams().sort((a, b) => order(a) - order(b));
  return (
    <div className="space-y-4">
      <Card className="space-y-1">
        <h1 className="text-2xl">Exam prep</h1>
        <p className="text-sm text-muted">
          Exam-style questions with marks, for timing practice (about 1.5 minutes a mark). Calculations are checked for
          you. Written answers: type your attempt first, then open the model answer and mark yourself honestly. Opening a
          model answer before you've solved a calculation gives up its XP. 150 exam XP a day at most.
        </p>
      </Card>
      {!prog.ok && <PracticeSetupNeeded />}
      <div className="grid gap-3 sm:grid-cols-2">
        {codes.map((c) => {
          const qs = EXAMS.filter((q) => q.unit === c);
          const done = qs.filter((q) => prog.rows.some((r) => r.practice_key === q.key && r.solved)).length;
          const marks = qs.reduce((n, q) => n + q.marks, 0);
          return (
            <Link key={c} href={`/curtin/exams/${c}`} className="card block space-y-2 transition hover:-translate-y-0.5">
              <div className="flex items-baseline justify-between gap-2">
                <span className="font-display leading-tight">{units.find((u) => u.code === c)?.title ?? c}</span>
                <span className="shrink-0 text-xs text-muted">{c}</span>
              </div>
              <Bar pct={qs.length ? (done / qs.length) * 100 : 0} />
              <div className="text-xs text-muted">{done}/{qs.length} done · {marks} marks · about {Math.round(marks * 1.5)} min</div>
            </Link>
          );
        })}
      </div>
    </div>
  );
}
