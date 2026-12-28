import { Card } from "@/components/ui";
import { courseMap, curtinStats } from "@/lib/curtin/data";
import { SetupNeeded } from "../setup-needed";
import { UnitEditor, type MapUnit } from "./unit-editor";

const SEMS = [[1, 1], [1, 2], [2, 1], [2, 2], [3, 1], [3, 2], [4, 1], [4, 2]] as const;
const order = (y: number, s: number) => y * 2 + s;

export default async function MapPage() {
  const stats = await curtinStats();
  if (!stats) return <SetupNeeded />;
  const { units, states, reqs } = await courseMap();
  const state = (c: string) => states.find((s) => s.code === c);
  const title = (c: string) => state(c)?.custom_title || units.find((u) => u.code === c)?.title || c;

  // a requisite group is met when one of its units is passed/exempt, or planned in an earlier semester
  function missing(code: string) {
    const me = state(code);
    if (!me || me.status === "passed" || me.status === "exempt") return [];
    const groups = new Map<number, string[]>();
    reqs.filter((r) => r.unit_code === code).forEach((r) => groups.set(r.grp, [...(groups.get(r.grp) || []), r.needs_code]));
    const out: string[] = [];
    for (const opts of groups.values()) {
      const ok = opts.some((c) => {
        const s = state(c);
        return s && s.status !== "not_on_plan" && (s.status === "passed" || s.status === "exempt" || (s.status !== "failed" && order(s.year, s.sem) < order(me.year, me.sem)));
      });
      if (!ok) out.push(opts.join(" or "));
    }
    return out;
  }

  const rows: MapUnit[] = units.map((u) => {
    const s = state(u.code);
    return {
      code: u.code, title: u.title, customTitle: s?.custom_title ?? null, deep: u.depth === "deep",
      year: s?.year ?? 1, sem: s?.sem ?? 1, status: s?.status ?? "planned", mark: s?.mark ?? null,
      needs: reqs.filter((r) => r.unit_code === u.code).map((r) => r.needs_code),
      missing: missing(u.code), xp: stats.unit_xp[u.code] || 0, max: stats.unit_max[u.code] || 0,
    };
  });
  const off = rows.filter((r) => r.status === "not_on_plan");
  const onPlan = rows.filter((r) => r.status !== "not_on_plan");
  const used = SEMS.filter(([y, s]) => y <= 3 || onPlan.some((r) => r.year === y && r.sem === s));
  const passed = rows.filter((r) => r.status === "passed");
  const marked = passed.filter((r) => r.mark !== null);
  const avg = marked.length ? Math.round(marked.reduce((n, r) => n + (r.mark || 0), 0) / marked.length) : null;

  return (
    <div className="space-y-4">
      <Card className="space-y-1">
        <h1 className="text-2xl">Course map</h1>
        <p className="text-sm text-muted">
          All {onPlan.length} units on your BSc IT study plan (the registrar&apos;s plan from December 2026). {passed.length} passed{avg !== null ? `, average mark ${avg} over the ${marked.length} with a mark` : ""}.
          Tap a unit to move it, change its status or add your mark. Requisites come from Curtin&apos;s 2020 archive handbook,
          so confirm them with student services before you enrol.
        </p>
      </Card>
      {used.map(([y, s]) => {
        const here = onPlan.filter((r) => r.year === y && r.sem === s);
        return (
          <section key={`${y}-${s}`} aria-label={`Year ${y} semester ${s}`}>
            <h2 className="mb-2 text-lg">Year {y} · Semester {s} <span className="text-sm text-muted">({here.length} unit{here.length === 1 ? "" : "s"})</span></h2>
            {here.length === 0 ? <p className="text-sm text-muted">Nothing here.</p> : (
              <div className="grid gap-3 sm:grid-cols-2">
                {here.map((r) => <UnitEditor key={r.code} u={r} titleOf={Object.fromEntries(r.needs.map((c) => [c, title(c)]))} />)}
              </div>
            )}
          </section>
        );
      })}
      {off.length > 0 && (
        <section aria-label="Not on your plan">
          <h2 className="mb-2 text-lg">Not on your plan <span className="text-sm text-muted">(kept for reference)</span></h2>
          <div className="grid gap-3 sm:grid-cols-2">
            {off.map((r) => <UnitEditor key={r.code} u={r} titleOf={Object.fromEntries(r.needs.map((c) => [c, title(c)]))} />)}
          </div>
        </section>
      )}
    </div>
  );
}
