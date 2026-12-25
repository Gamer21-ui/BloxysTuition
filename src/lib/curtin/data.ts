import "server-only";
import { createClient } from "@/lib/supabase/server";

// Reads for the Curtin pages, as the signed-in user (RLS applies: only the tutor's own rows come back).

export type Stats = {
  xp: number; today_xp: number; streak: number; best_streak: number; studied_today: boolean; today: string;
  plan_start: string; start_locked: boolean; unit_xp: Record<string, number>; unit_max: Record<string, number>;
};
export type UnitRow = { code: string; title: string; credits: number; depth: "deep" | "overview"; sort: number };
export type UnitState = { code: string; year: number; sem: number; status: string; mark: number | null; custom_title: string | null };
export type Req = { unit_code: string; needs_code: string; grp: number };
export type Progress = { problem_key: string; hints_used: number; wrong: number; solved_at: string | null; xp: number; note: string | null };

/** null when the database update (0051_curtin.sql) hasn't been run yet */
export async function curtinStats(): Promise<Stats | null> {
  const sb = await createClient();
  const { data, error } = await sb.rpc("curtin_stats");
  if (error) return null;
  return data as Stats;
}

export async function courseMap() {
  const sb = await createClient();
  const [u, s, r] = await Promise.all([
    sb.from("curtin_units").select("code, title, credits, depth, sort").order("sort"),
    sb.from("curtin_unit_state").select("code, year, sem, status, mark, custom_title"),
    sb.from("curtin_requisites").select("unit_code, needs_code, grp"),
  ]);
  return { units: (u.data || []) as UnitRow[], states: (s.data || []) as UnitState[], reqs: (r.data || []) as Req[] };
}

export async function sessionsDone() {
  const sb = await createClient();
  const { data } = await sb.from("curtin_session_done").select("session_key, part, days_late");
  return (data || []) as { session_key: string; part: "main" | "maths"; days_late: number }[];
}

export async function problemProgress() {
  const sb = await createClient();
  const { data } = await sb.from("curtin_problem_progress").select("problem_key, hints_used, wrong, solved_at, xp, note");
  return (data || []) as Progress[];
}

export async function milestonesDone() {
  const sb = await createClient();
  const { data } = await sb.from("curtin_milestone_done").select("milestone_key, url, note, done_at");
  return (data || []) as { milestone_key: string; url: string; note: string; done_at: string }[];
}

export type PracticeProgress = {
  practice_key: string; started_at: string | null; submitted_at: string | null; attempts: number; best_pct: number;
  scores: number[] | null; url: string | null; attempt: string | null; revealed_at: string | null;
  self_mark: "full" | "part" | "none" | null; solved: boolean; xp: number;
};

/** [] when the practice update (0052) hasn't been run yet; ok tells the page which */
export async function practiceProgress(): Promise<{ ok: boolean; rows: PracticeProgress[] }> {
  const sb = await createClient();
  const { data, error } = await sb.from("curtin_practice_progress")
    .select("practice_key, started_at, submitted_at, attempts, best_pct, scores, url, attempt, revealed_at, self_mark, solved, xp");
  return { ok: !error, rows: (data || []) as PracticeProgress[] };
}
