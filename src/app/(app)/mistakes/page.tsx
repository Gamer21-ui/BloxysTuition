import type { Metadata } from "next";
import Link from "next/link";
import { BookOpen, Check, RefreshCcw, X } from "lucide-react";
import { requireApproved } from "@/lib/auth";
import { createClient } from "@/lib/supabase/server";
import { Card, Empty } from "@/components/ui";
import { cn, fmtDate } from "@/lib/utils";

export const metadata: Metadata = { title: "My mistakes" };
export const dynamic = "force-dynamic";

type Mistake = {
  question_id: string; course_id: string; chapter_id: string | null; source: string; prompt: string; options: string[];
  explanation: string | null; guide: string | null; choice: number | null; order_given: number[] | null; correct: number | null;
  order_key: number[] | null; times_wrong: number; last_at: string; played_in: string; fixed: boolean;
};
type Course = { id: string; slug: string; title: string; color: string; sort: number };
type Chapter = { id: string; course_id: string; number: string; title: string; sort: number };

/** Every question the student got wrong in a battle or the Roblox game, grouped by chapter, with the right answer and the theory. */
export default async function Mistakes({ searchParams }: { searchParams: Promise<{ show?: string }> }) {
  const me = await requireApproved();
  const showAll = (await searchParams).show === "all";
  const sb = await createClient();
  const { data, error } = await sb.rpc("my_mistakes");
  const all = (data as Mistake[] | null) || [];
  const list = showAll ? all : all.filter((m) => !m.fixed);
  const courseIds = [...new Set(all.map((m) => m.course_id))];
  const [{ data: cs }, { data: chs }, { data: rq }, { data: deck }] = await Promise.all([
    sb.from("courses").select("id, slug, title, color, sort").in("id", courseIds.length ? courseIds : ["00000000-0000-0000-0000-000000000000"]),
    sb.from("chapters").select("id, course_id, number, title, sort").in("course_id", courseIds.length ? courseIds : ["00000000-0000-0000-0000-000000000000"]),
    sb.from("quizzes").select("id, course_id").eq("kind", "review"),
    sb.from("review_items").select("course_id, due_at").eq("user_id", me.id),
  ]);
  const courses = ((cs as Course[]) || []).sort((a, b) => a.sort - b.sort);
  const chapters = (chs as Chapter[]) || [];
  const now = Date.now();
  const fixedCount = all.filter((m) => m.fixed).length;

  return (
    <div className="mx-auto max-w-4xl">
      <h1 className="page-title">My mistakes</h1>
      <p className="-mt-1 mb-4 text-muted">
        Every question you got wrong in a battle or the Roblox game, grouped by chapter. Read the right answer, then go back over the theory.
        They&apos;re also in your <Link href="/practice" className="font-bold underline">Fix my mistakes</Link> deck, so they come back as practice.
      </p>
      {error && <Empty>{/does not exist|Could not find/i.test(error.message) ? "This page needs the latest database update. Ask your tutor." : "Couldn't load your mistakes. Try again in a minute."}</Empty>}

      {!error && all.length > 0 && (
        <div className="mb-4 flex flex-wrap items-center gap-2 text-sm">
          <Link href="/mistakes" className={cn("btn btn-sm", !showAll ? "btn-primary" : "btn-ghost")}>To fix ({all.length - fixedCount})</Link>
          <Link href="/mistakes?show=all" className={cn("btn btn-sm", showAll ? "btn-primary" : "btn-ghost")}>All ({all.length})</Link>
          {fixedCount > 0 && <span className="text-muted">[OK] {fixedCount} fixed: you got {fixedCount === 1 ? "it" : "them"} right in a later battle</span>}
        </div>
      )}
      {!error && !all.length && <Empty>No battle mistakes yet. When you get a question wrong in a battle or the Roblox game, it shows up here with the right answer.</Empty>}
      {!error && all.length > 0 && !list.length && <Empty>Nothing left to fix. Nice work. <Link href="/mistakes?show=all" className="underline">See them all</Link></Empty>}

      <div className="space-y-6">
        {courses.map((c) => {
          const mine = list.filter((m) => m.course_id === c.id);
          if (!mine.length) return null;
          const review = (rq || []).find((q) => q.course_id === c.id);
          const due = (deck || []).filter((d) => d.course_id === c.id && +new Date(d.due_at) <= now).length;
          const groups = [...chapters.filter((ch) => ch.course_id === c.id).sort((a, b) => a.sort - b.sort), null]
            .map((ch) => ({ ch, items: mine.filter((m) => (ch ? m.chapter_id === ch.id : !chapters.some((x) => x.id === m.chapter_id))) }))
            .filter((g) => g.items.length);
          return (
            <section key={c.id}>
              <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
                <h2 className="text-xl" style={{ color: c.color }}>{c.title.replace(/^(O|AS|A) Level /, "")}</h2>
                {review && due > 0 && <Link href={`/quiz/${review.id}`} className="btn btn-primary btn-sm"><RefreshCcw size={14} aria-hidden="true" /> Practise {Math.min(due, 10)} now</Link>}
              </div>
              <div className="space-y-3">
                {groups.map(({ ch, items }) => (
                  <Card key={ch?.id ?? "none"}>
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div className="min-w-0 font-bold">{ch ? `${ch.number}. ${ch.title}` : "Other questions"} <span className="chip ml-1 text-bad">{items.length} to review</span></div>
                      {ch && <Link href={`/courses/${c.slug}/${ch.number}`} className="btn btn-ghost btn-sm"><BookOpen size={14} aria-hidden="true" /> Read the theory</Link>}
                    </div>
                    <div className="mt-3 divide-y-2 divide-line">
                      {items.map((m) => <MistakeRow key={m.question_id} m={m} />)}
                    </div>
                  </Card>
                ))}
              </div>
            </section>
          );
        })}
      </div>
    </div>
  );
}

function MistakeRow({ m }: { m: Mistake }) {
  const order = m.source === "order";
  return (
    <details className="group py-2">
      <summary className="flex cursor-pointer list-none items-start gap-2">
        <X size={18} className={cn("mt-0.5 shrink-0", m.fixed ? "text-muted" : "text-bad")} aria-hidden="true" />
        <span className="min-w-0 flex-1">
          <span className="block font-bold break-words">{m.prompt}</span>
          <span className="mt-1 flex flex-wrap gap-1.5 text-xs">
            <span className="chip">{playedIn(m.played_in)} · {fmtDate(m.last_at)}</span>
            {m.times_wrong > 1 && <span className="chip text-bad">wrong {m.times_wrong} times</span>}
            {m.fixed && <span className="chip text-good">fixed</span>}
          </span>
        </span>
        <span className="shrink-0 text-xs font-bold text-accent group-open:hidden">Show</span>
      </summary>
      <div className="mt-2 space-y-2 pl-7 text-sm">
        {order ? (
          <div className="grid gap-3 sm:grid-cols-2">
            <OrderList title="Your order" ids={m.order_given} options={m.options} key_={m.order_key} />
            <OrderList title="Right order" ids={m.order_key} options={m.options} />
          </div>
        ) : (
          <ul className="space-y-1">
            {m.options.map((o, i) => {
              const right = i === m.correct, picked = i === m.choice;
              return (
                <li key={i} className={cn("flex items-start gap-2 rounded border-2 px-2 py-1", right ? "border-good bg-good/10" : picked ? "border-bad bg-bad/10" : "border-transparent")}>
                  {right ? <Check size={16} className="mt-0.5 shrink-0 text-good" aria-hidden="true" /> : picked ? <X size={16} className="mt-0.5 shrink-0 text-bad" aria-hidden="true" /> : <span className="w-4 shrink-0" />}
                  <span className="min-w-0 break-words">{o}{picked && !right && <b className="text-bad"> (your answer)</b>}{right && <b className="text-good"> (right answer)</b>}</span>
                </li>
              );
            })}
          </ul>
        )}
        {m.explanation && <p className="rounded bg-surface2 p-2"><b>Why:</b> {m.explanation}</p>}
        {m.guide && <p className="rounded bg-surface2 p-2"><b>How to score it in the exam:</b> {m.guide}</p>}
      </div>
    </details>
  );
}

/** "Roblox: pvp-1v1" -> "Roblox PvP 1v1", "Roblox: quiz-duel" -> "Roblox Quiz duel" */
function playedIn(s: string) {
  if (!s.startsWith("Roblox: ")) return s;
  const mode = s.slice(8).replace(/^pvp\b/i, "PvP").replace(/-/g, " ");
  return "Roblox " + mode.charAt(0).toUpperCase() + mode.slice(1);
}

function OrderList({ title, ids, options, key_ }: { title: string; ids: number[] | null; options: string[]; key_?: number[] | null }) {
  return (
    <div>
      <div className="mb-1 font-bold">{title}</div>
      {ids?.length ? (
        <ol className="list-decimal space-y-0.5 pl-5">
          {ids.map((id, i) => <li key={i} className={cn(key_ && (key_[i] === id ? "text-good" : "text-bad"))}>{options[id]}</li>)}
        </ol>
      ) : <span className="text-muted">-</span>}
    </div>
  );
}
