// Curtin XP uses the same level curve as the tuition site (src/lib/xp.ts), so a level feels the same size.
export { levelProgress } from "@/lib/xp";

/** a unit's bar: XP earned out of the XP its sessions, problems and milestones can give */
export function mastery(earned: number, max: number) {
  const pct = max > 0 ? Math.min(100, Math.round((earned / max) * 100)) : 0;
  const label = pct >= 90 ? "Mastered" : pct >= 60 ? "Solid" : pct >= 25 ? "Getting there" : pct > 0 ? "Started" : "Not started";
  return { pct, label };
}

/** status chip colours (the site's theme classes) */
export const STATUS: Record<string, { label: string; cls: string }> = {
  passed: { label: "Passed", cls: "text-good" },
  enrolled: { label: "Enrolled", cls: "text-accent" },
  planned: { label: "Planned", cls: "text-muted" },
  failed: { label: "Failed", cls: "text-bad" },
  exempt: { label: "Exempt", cls: "text-warn" },
  not_on_plan: { label: "Not on my plan", cls: "text-muted" },
};
