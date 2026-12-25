import { Card } from "@/components/ui";
import { curtinStats, practiceProgress } from "@/lib/curtin/data";
import { LABS } from "@/lib/curtin/practice";
import { RHCSA_CHECKED, RHCSA_SOURCE } from "@/lib/curtin/practice/labs";
import { renderMarkdown } from "@/lib/markdown";
import { SetupNeeded } from "../setup-needed";
import { PracticeSetupNeeded } from "../practice-setup";
import { LabForm } from "./lab-form";

export default async function RhcsaPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const prog = await practiceProgress();
  const done = LABS.filter((l) => prog.rows.some((r) => r.practice_key === l.key && r.solved)).length;
  return (
    <div className="space-y-4">
      <Card className="space-y-2">
        <h1 className="text-2xl">Red Hat practice track (RHCSA-style)</h1>
        <p className="text-sm text-muted">
          Optional hands-on Linux admin labs, done in a virtual machine. {done} of {LABS.length} done. Each one ends with
          self-check commands: paste their output and a line on what you did. It also fits your home server plans and the
          Server Hardening elective.
        </p>
        <p className="text-xs font-bold text-warn">
          [!] The areas follow Red Hat&apos;s public EX200 objectives as read on {RHCSA_CHECKED} (exam based on RHEL 10).
          Red Hat changes them, so check the <a className="underline" href={RHCSA_SOURCE} target="_blank" rel="noopener noreferrer">current objectives</a> before
          you book. These are original practice tasks, not real exam content.
        </p>
      </Card>
      {!prog.ok && <PracticeSetupNeeded />}
      {LABS.map((l, i) => {
        const r = prog.rows.find((x) => x.practice_key === l.key);
        return (
          <details key={l.key} id={l.key} className="card scroll-mt-20" open={!r?.solved && i === LABS.findIndex((x) => !prog.rows.some((y) => y.practice_key === x.key && y.solved))}>
            <summary className="flex cursor-pointer list-none items-start gap-3">
              <span className="min-w-0 flex-1">
                <span className="block text-xs text-muted">{l.area}</span>
                <span className="block font-display text-lg leading-tight">{i + 1}. {l.title}</span>
              </span>
              <span className={r?.solved ? "chip shrink-0 text-good" : "chip shrink-0 text-xp"}>{r?.solved ? `done · ${r.xp} XP` : `+${l.xp}`}</span>
            </summary>
            <div className="prose-notes mt-2 text-sm" dangerouslySetInnerHTML={{ __html: renderMarkdown(l.tasks) }} />
            <div className="mt-2 text-sm"><b>Self-check:</b>
              <pre className="mt-1 overflow-x-auto rounded border-2 border-line bg-surface2 p-2 text-xs">{l.check.join("\n")}</pre>
            </div>
            {r?.solved ? <p className="mt-2 text-xs text-muted">Handed in. Restore your snapshot and do it again from memory before the exam.</p>
              : prog.ok && <LabForm labKey={l.key} />}
          </details>
        );
      })}
    </div>
  );
}
