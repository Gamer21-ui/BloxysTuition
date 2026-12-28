"use server";
import { revalidatePath } from "next/cache";
import { z } from "zod";
import { requireTutor } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { hintsUpTo } from "@/lib/curtin/hints";

// Every Curtin action: (1) only the tutor gets past requireTutor, (2) zod checks the input's shape,
// (3) the database function re-checks everything and is the only thing that can award XP.
// The browser never sends an XP amount: it only says what it did, and the database decides what that's worth.

export type Result = { ok: true; xp?: number; already?: boolean; text?: string; hints?: string[]; correct?: boolean; triesLeft?: number }
  | { ok: false; error: string };

const key = z.string().regex(/^[a-z0-9-]{2,40}$/);
const clean = (msg: string) => {
  const m = msg.replace(/^curtin:\s*/, "");
  // a problem the site knows but the database doesn't yet: its update hasn't been run
  if (/^unknown (answer |build )?problem/.test(m)) return "This problem isn't in your database yet. Run the newest Curtin file in supabase/updates in Supabase, then try again.";
  return m;
};

async function rpc(fn: string, args: Record<string, unknown>) {
  await requireTutor();
  const sb = await createClient();
  const { data, error } = await sb.rpc(fn, args);
  if (error) return { data: null, error: clean(error.message) };
  return { data, error: null as string | null };
}
const done = () => revalidatePath("/curtin", "layout");

export async function tickSession(sessionKey: string, part: "main" | "maths"): Promise<Result> {
  const p = z.object({ k: z.string().regex(/^w\d{1,2}d\d$/), part: z.enum(["main", "maths"]) }).safeParse({ k: sessionKey, part });
  if (!p.success) return { ok: false, error: "That isn't a session." };
  const { data, error } = await rpc("curtin_complete_session", { p_key: p.data.k, p_part: p.data.part });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, already: data.already };
}

/** opens hint n (the database records it first, then the text is sent). Returns hints 1..n. */
export async function revealHint(problemKey: string, n: number): Promise<Result> {
  const p = z.object({ k: key, n: z.number().int().min(1).max(5) }).safeParse({ k: problemKey, n });
  if (!p.success) return { ok: false, error: "That isn't a hint." };
  const { data, error } = await rpc("curtin_reveal_hint", { p_problem: p.data.k, p_n: p.data.n });
  if (error) return { ok: false, error };
  done();
  return { ok: true, hints: hintsUpTo(p.data.k, Math.min(p.data.n, data as number)) };
}

export async function checkAnswer(problemKey: string, answer: string): Promise<Result> {
  const p = z.object({ k: key, a: z.string().trim().min(1).max(120) }).safeParse({ k: problemKey, a: answer });
  if (!p.success) return { ok: false, error: "Type an answer first (up to 120 characters)." };
  const { data, error } = await rpc("curtin_check_answer", { p_problem: p.data.k, p_answer: p.data.a });
  if (error) return { ok: false, error };
  if (data.correct) done();
  return { ok: true, correct: data.correct, xp: data.xp, already: data.already, triesLeft: data.tries_left };
}

export async function submitBuild(problemKey: string, note: string): Promise<Result> {
  const p = z.object({ k: key, n: z.string().trim().min(40).max(2000) }).safeParse({ k: problemKey, n: note });
  if (!p.success) return { ok: false, error: "Write at least 40 characters on how you built and tested it." };
  const { data, error } = await rpc("curtin_submit_build", { p_problem: p.data.k, p_note: p.data.n });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, already: data.already };
}

export async function completeMilestone(milestoneKey: string, url: string, note: string): Promise<Result> {
  const p = z.object({ k: key, u: z.string().trim().url().startsWith("https://").max(300), n: z.string().trim().min(30).max(2000) })
    .safeParse({ k: milestoneKey, u: url, n: note });
  if (!p.success) return { ok: false, error: "Add an https:// link to your proof and at least 30 characters on what you did." };
  const { data, error } = await rpc("curtin_complete_milestone", { p_key: p.data.k, p_url: p.data.u, p_note: p.data.n });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, already: data.already };
}

export async function setPlanStart(date: string): Promise<Result> {
  const p = z.string().regex(/^\d{4}-\d{2}-\d{2}$/).safeParse(date);
  if (!p.success) return { ok: false, error: "Pick a date." };
  const { error } = await rpc("curtin_set_start", { p_date: p.data });
  if (error) return { ok: false, error };
  done();
  return { ok: true };
}

const unitSchema = z.object({
  code: z.string().regex(/^[A-Z]{4}[0-9]{1,4}$/),
  year: z.number().int().min(1).max(4),
  sem: z.number().int().min(1).max(2),
  status: z.enum(["planned", "enrolled", "passed", "failed", "exempt", "not_on_plan"]),
  mark: z.number().int().min(0).max(100).nullable(),
  custom_title: z.string().trim().max(80).nullable(),
});

/** course map edit: a plain UPDATE, allowed by RLS on your own row and a column grant (no XP involved) */
export async function saveUnit(input: z.infer<typeof unitSchema>): Promise<Result> {
  const p = unitSchema.safeParse(input);
  if (!p.success) return { ok: false, error: "Check the year, semester, status and mark (0 to 100)." };
  const me = await requireTutor();
  const sb = await createClient();
  const { code, ...fields } = p.data;
  const { error } = await sb.from("curtin_unit_state")
    .update({ ...fields, custom_title: fields.custom_title || null, updated_at: new Date().toISOString() })
    .eq("user_id", me.id).eq("code", code);
  if (error) return { ok: false, error: clean(error.message) };
  done();
  return { ok: true };
}

// ---------------------------------------------------------------- practice tracks (0052)
// Same pattern: the browser says what it did; the database checks the timers, limits and answers and decides the XP.

export async function startAssignment(assignmentKey: string): Promise<Result & { startedAt?: string }> {
  const p = key.safeParse(assignmentKey);
  if (!p.success) return { ok: false, error: "That isn't an assignment." };
  const { data, error } = await rpc("curtin_assignment_start", { p_key: p.data });
  if (error) return { ok: false, error };
  done();
  return { ok: true, startedAt: data as string };
}

export async function submitAssignment(assignmentKey: string, url: string, reflection: string, scores: number[]): Promise<Result & { pct?: number }> {
  const p = z.object({
    k: key, u: z.string().trim().url().startsWith("https://").max(300), r: z.string().trim().min(150).max(4000),
    s: z.array(z.number().int().min(0).max(4)).min(1).max(10),
  }).safeParse({ k: assignmentKey, u: url, r: reflection, s: scores });
  if (!p.success) return { ok: false, error: "Add an https:// link, at least 150 characters of reflection, and a mark for every criterion." };
  const { data, error } = await rpc("curtin_assignment_submit", { p_key: p.data.k, p_url: p.data.u, p_reflection: p.data.r, p_scores: p.data.s });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, pct: data.pct };
}

export async function examCheck(questionKey: string, answer: string): Promise<Result> {
  const p = z.object({ k: key, a: z.string().trim().min(1).max(120) }).safeParse({ k: questionKey, a: answer });
  if (!p.success) return { ok: false, error: "Type an answer first." };
  const { data, error } = await rpc("curtin_exam_check", { p_key: p.data.k, p_answer: p.data.a });
  if (error) return { ok: false, error };
  if (data.correct) done();
  return { ok: true, correct: data.correct, xp: data.xp, already: data.already, triesLeft: data.tries_left };
}

export async function examAttempt(questionKey: string, attempt: string): Promise<Result> {
  const p = z.object({ k: key, a: z.string().trim().min(30).max(4000) }).safeParse({ k: questionKey, a: attempt });
  if (!p.success) return { ok: false, error: "Write at least 30 characters before you look." };
  const { error } = await rpc("curtin_exam_attempt", { p_key: p.data.k, p_attempt: p.data.a });
  if (error) return { ok: false, error };
  return { ok: true };
}

/** records the reveal in the database first, then sends the model answer */
export async function examReveal(questionKey: string): Promise<Result> {
  const p = key.safeParse(questionKey);
  if (!p.success) return { ok: false, error: "That isn't a question." };
  const { error } = await rpc("curtin_exam_reveal", { p_key: p.data });
  if (error) return { ok: false, error };
  const { modelAnswer } = await import("@/lib/curtin/practice/keys");
  done();
  return { ok: true, text: modelAnswer(p.data) };
}

export async function examSelfMark(questionKey: string, mark: "full" | "part" | "none"): Promise<Result> {
  const p = z.object({ k: key, m: z.enum(["full", "part", "none"]) }).safeParse({ k: questionKey, m: mark });
  if (!p.success) return { ok: false, error: "Pick full, part or none." };
  const { data, error } = await rpc("curtin_exam_selfmark", { p_key: p.data.k, p_mark: p.data.m });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, already: data.already };
}

export async function submitLab(labKey: string, output: string): Promise<Result> {
  const p = z.object({ k: key, o: z.string().trim().min(60).max(4000) }).safeParse({ k: labKey, o: output });
  if (!p.success) return { ok: false, error: "Paste the self-check output and a line on what you did (60+ characters)." };
  const { data, error } = await rpc("curtin_lab_submit", { p_key: p.data.k, p_output: p.data.o });
  if (error) return { ok: false, error };
  done();
  return { ok: true, xp: data.xp, already: data.already };
}
