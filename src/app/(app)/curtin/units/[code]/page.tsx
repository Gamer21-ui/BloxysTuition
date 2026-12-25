import Link from "next/link";
import { notFound } from "next/navigation";
import { Bar, Card, SectionTitle } from "@/components/ui";
import { courseMap, curtinStats, problemProgress } from "@/lib/curtin/data";
import { hintsUpTo } from "@/lib/curtin/hints";
import { STATUS, mastery } from "@/lib/curtin/levels";
import { PROBLEMS } from "@/lib/curtin/problems";
import { PROJECTS } from "@/lib/curtin/projects";
import { UNITS, fences, problemsForTopic, topicBody } from "@/lib/curtin/units";
import { assignmentsForUnit, examsForUnit } from "@/lib/curtin/practice";
import { renderMarkdown } from "@/lib/markdown";
import { cn } from "@/lib/utils";
import { ProblemCard, type ProblemState } from "../../problem-card";
import { SetupNeeded } from "../../setup-needed";

export default async function UnitPage({ params }: { params: Promise<{ code: string }> }) {
  const { code } = await params;
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const [{ units, states, reqs }, progress] = await Promise.all([courseMap(), problemProgress()]);
  const unit = units.find((u) => u.code === code);
  if (!unit) notFound();
  const c = UNITS[code];
  const st = states.find((s) => s.code === code);
  const status = STATUS[st?.status || "planned"];
  const m = mastery(stats.unit_xp[code] || 0, stats.unit_max[code] || 0);
  const needs = reqs.filter((r) => r.unit_code === code);
  const project = PROJECTS.filter((p) => p.unit === code || p.key === c?.project);
  const leftover = PROBLEMS.filter((p) => p.unit === code && !(c?.topics || []).some((t) => t.id === p.topic));

  const stateOf = (key: string): ProblemState => {
    const pr = progress.find((x) => x.problem_key === key);
    return { hintsUsed: pr?.hints_used ?? 0, wrong: pr?.wrong ?? 0, solved: !!pr?.solved_at, xp: pr?.xp ?? 0, hints: pr?.solved_at ? [] : hintsUpTo(key, pr?.hints_used ?? 0) };
  };
  const solvedCount = PROBLEMS.filter((p) => p.unit === code && progress.some((x) => x.problem_key === p.key && x.solved_at)).length;
  const total = PROBLEMS.filter((p) => p.unit === code).length;

  return (
    <div className="space-y-4">
      <Card className="space-y-2">
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div className="min-w-0">
            <div className="text-xs text-muted">{code} · Year {st?.year} Semester {st?.sem}</div>
            <h1 className="font-display text-2xl leading-tight">{st?.custom_title || unit.title}</h1>
          </div>
          <span className={cn("chip", status.cls)}>{status.label}{st?.mark != null ? ` · ${st.mark}` : ""}</span>
        </div>
        {c && <p className="text-sm">{c.summary}</p>}
        {c?.uncertain && <p className="text-xs font-bold text-warn">[!] {c.uncertain}</p>}
        {needs.length > 0 && <p className="text-xs text-muted">Needs: {needs.map((r) => r.needs_code).join(", ")} (2020 handbook; confirm with student services)</p>}
        {(stats.unit_max[code] || 0) > 0 && (
          <div className="space-y-1 pt-1">
            <Bar pct={m.pct} />
            <div className="flex justify-between text-xs text-muted"><span>{m.label}{total ? ` · ${solvedCount}/${total} problems` : ""}</span><span>{stats.unit_xp[code] || 0} / {stats.unit_max[code]} XP</span></div>
          </div>
        )}
      </Card>

      {(assignmentsForUnit(code).length > 0 || examsForUnit(code).length > 0) && (
        <div className="flex flex-wrap gap-2">
          {assignmentsForUnit(code).map((a) => <Link key={a.key} href={`/curtin/assignments/${a.key}`} className="btn btn-ghost btn-sm">Assignment: {a.title}</Link>)}
          {examsForUnit(code).length > 0 && <Link href={`/curtin/exams/${code}`} className="btn btn-accent btn-sm">Exam questions ({examsForUnit(code).length})</Link>}
        </div>
      )}

      {!!c?.expect?.length && (
        <Card>
          <h2 className="mb-2 text-lg">What to expect</h2>
          <ul className="list-disc space-y-1 pl-5 text-sm">{c.expect.map((e) => <li key={e}>{e}</li>)}</ul>
        </Card>
      )}

      {!!c?.topics?.length && (
        <>
          <SectionTitle>Notes</SectionTitle>
          <nav aria-label="Topics" className="flex flex-wrap gap-2">
            {c.topics.map((t, i) => <a key={t.id} href={`#${t.id}`} className="chip hover:underline">{i + 1}. {t.title}</a>)}
          </nav>
          {c.topics.map((t, i) => {
            const probs = problemsForTopic(code, t.id);
            return (
              <section key={t.id} id={t.id} className="scroll-mt-20 space-y-3">
                <details className="card" open={i === 0}>
                  <summary className="cursor-pointer list-none font-display text-xl">{i + 1}. {t.title}{probs.length > 0 && <span className="ml-2 text-sm text-muted">{probs.length} problem{probs.length > 1 ? "s" : ""}</span>}</summary>
                  <div className="prose-notes mt-2" dangerouslySetInnerHTML={{ __html: renderMarkdown(fences(topicBody(code, t.id))) }} />
                </details>
                {probs.map((p) => <div key={p.key} id={p.key} className="scroll-mt-20"><ProblemCard p={p} state={stateOf(p.key)} /></div>)}
              </section>
            );
          })}
        </>
      )}
      {leftover.length > 0 && (
        <>
          <SectionTitle>More problems</SectionTitle>
          {leftover.map((p) => <div key={p.key} id={p.key} className="scroll-mt-20"><ProblemCard p={p} state={stateOf(p.key)} /></div>)}
        </>
      )}

      {project.length > 0 && (
        <>
          <SectionTitle>Projects</SectionTitle>
          {project.map((p) => (
            <Link key={p.key} href={`/curtin/projects#${p.key}`} className="card flex items-center gap-3 transition hover:-translate-y-0.5">
              <span className="text-3xl" aria-hidden="true">{p.emoji}</span>
              <span className="min-w-0"><span className="block font-display leading-tight">{p.title}</span><span className="block text-xs text-muted">{p.why}</span></span>
            </Link>
          ))}
        </>
      )}
    </div>
  );
}
