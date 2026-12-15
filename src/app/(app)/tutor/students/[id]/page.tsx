import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { requireTutor } from "@/lib/auth";
import { createAdminClient } from "@/lib/supabase/admin";
import { Avatar } from "@/components/avatar";
import { Card, SectionTitle, StatusChip } from "@/components/ui";
import { levelFromXp, rankName } from "@/lib/xp";
import { fmtDate, timeAgo } from "@/lib/utils";
import type { Profile } from "@/lib/types";
import { addBookNote, addNote, addRevision, awardBonus, createReport, deleteBookNote, deleteNote, deleteRevision, setSpecial, updateStudent } from "../../actions";
import { subjectOf } from "@/lib/subjects";
import { TopicEditor } from "./topic-editor";
import { StatusButtons } from "../status-buttons";

export const metadata: Metadata = { title: "Student" };
export const dynamic = "force-dynamic";

export default async function Student({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  await requireTutor();
  const admin = createAdminClient();
  const { data: s } = await admin.from("profiles").select("*").eq("id", id).maybeSingle();
  if (!s) notFound();
  const p = s as Profile;
  const [{ data: notes }, { data: topics }, { data: chapters }, { data: attempts }, { data: att }, { data: subs }, { data: reports }] = await Promise.all([
    admin.from("tutor_notes").select("id, body, created_at").eq("student_id", id).order("created_at", { ascending: false }),
    admin.from("student_topics").select("chapter_id, label").eq("student_id", id),
    admin.from("chapters").select("id, number, title, sort, course:courses(id, title, code, color, sort, tier)").order("sort"),
    admin.from("quiz_attempts").select("score, total, flagged, finished_at, xp_awarded, quiz:quizzes(title)").eq("user_id", id).not("finished_at", "is", null).order("finished_at", { ascending: false }).limit(12),
    admin.from("attendance").select("status").eq("user_id", id),
    admin.from("submissions").select("score, graded_at, assignment:assignments(title, max_score)").eq("user_id", id).order("submitted_at", { ascending: false }).limit(8),
    admin.from("reports").select("id, period_label, created_at, shared_with_student").eq("student_id", id).order("created_at", { ascending: false }),
  ]);
  const { count: deckSize } = await admin.from("review_items").select("question_id", { count: "exact", head: true }).eq("user_id", id);
  const { data: allAttempts } = await admin.from("quiz_attempts").select("score, total, quiz:quizzes!inner(kind, chapter_id)")
    .eq("user_id", id).eq("quiz.kind", "quiz").not("finished_at", "is", null);
  // Phase 8b: what they just learnt, and the tutor's revision questions for the Roblox game
  const [{ data: classes }, { data: revs }, { data: courseRows }] = await Promise.all([
    admin.from("class_sessions").select("id, title, held_on, course_id, attendance!inner(user_id, status)")
      .eq("attendance.user_id", id).in("attendance.status", ["present", "late"]).order("held_on", { ascending: false }).limit(5),
    admin.from("revision_questions").select("id, prompt, options, correct, choice, is_right, answered_at, course:courses(title), session:class_sessions(title)")
      .eq("student_id", id).order("created_at", { ascending: false }).limit(20),
    admin.from("courses").select("id, slug, title, code, tier").eq("active", true).order("sort"),
  ]);
  const examCourses = (courseRows || []).filter((c) => /^[0-9]{4}$/.test(c.code ?? ""));   // O/AS/A only, never Microsoft Office
  const mine = examCourses.filter((c) => c.tier === p.tier && (!p.subjects?.length || p.subjects.includes(subjectOf(c.slug))));
  const revCourses = mine.length ? mine : examCourses;
  // notes for the game's book (an error until database update 0045 has been run: the section stays hidden)
  const { data: bookRows, error: bookErr } = await admin.rpc("notes_for", { p_user: id });
  const book = (bookRows || []) as { id: string; topic: string | null; body: string; from_tutor: boolean; course: string | null; shared: boolean; created_at: string }[];
  const bookCourses = (courseRows || []).filter((c) => c.tier === p.tier && (!p.subjects?.length || p.subjects.includes(subjectOf(c.slug))));
  const lastClass = classes?.[0];
  const letter = (i: number | null) => (i === null ? "-" : "ABCD"[i]);
  const topicOf = new Map((topics || []).map((t) => [t.chapter_id, t.label]));
  const perChapter = new Map<string, { s: number; t: number; n: number }>();
  for (const at of allAttempts || []) {
    const cid = (at.quiz as unknown as { chapter_id: string | null })?.chapter_id;
    if (!cid) continue;
    const v = perChapter.get(cid) || { s: 0, t: 0, n: 0 };
    v.s += at.score ?? 0; v.t += at.total ?? 0; v.n++;
    perChapter.set(cid, v);
  }
  type ChRow = { id: string; number: string; title: string; sort: number; course: { id: string; title: string; code: string; color: string; sort: number; tier: string } };
  const topicCourses: { id: string; title: string; code: string; color: string; sort: number; tier: string; chapters: { id: string; number: string; title: string; label: "weak" | "average" | "strong" | "none"; quizPct: number | null; tries: number }[] }[] = [];
  for (const c of ((chapters || []) as unknown as ChRow[])) {
    let g = topicCourses.find((x) => x.id === c.course.id);
    if (!g) { g = { ...c.course, chapters: [] }; topicCourses.push(g); }
    const v = perChapter.get(c.id);
    g.chapters.push({ id: c.id, number: c.number, title: c.title, label: (topicOf.get(c.id) as "weak" | "average" | "strong") || "none", quizPct: v?.t ? Math.round((100 * v.s) / v.t) : null, tries: v?.n || 0 });
  }
  topicCourses.sort((x, y) => x.sort - y.sort);
  const a = att || [];
  const pres = a.filter((x) => x.status === "present" || x.status === "late").length;
  const counted = a.filter((x) => x.status !== "excused").length; // excused doesn't count against them
  const lvl = levelFromXp(p.xp);

  return (
    <div className="mx-auto max-w-5xl">
      <Link href="/tutor/students" className="text-sm text-muted hover:underline">← Students</Link>
      <div className="mt-2 flex flex-wrap items-center gap-4">
        <Avatar name={p.display_name} mode={p.avatar_mode} discordUrl={p.discord_avatar_url} robloxUrl={p.roblox_headshot_url} blocky={p.blocky} size={72} />
        <div className="flex-1">
          <h1 className="page-title mb-0">{p.display_name}</h1>
          <div className="text-muted">@{p.discord_username} · Lv {lvl} {rankName(lvl)} · {p.xp} XP · 🪙 {p.coins} · 🔥 {p.streak} (best {p.best_streak})</div>
        </div>
        <StatusChip status={p.status} />
        <StatusButtons id={p.id} status={p.status} tier={p.tier} />
      </div>

      {p.special !== undefined && (
        <form action={setSpecial} className={`mt-4 flex flex-wrap items-center gap-3 rounded-lg border-2 p-3 ${p.special ? "border-xp bg-xp/10" : "border-line bg-surface2"}`}>
          <input type="hidden" name="id" value={p.id} />
          <input type="hidden" name="on" value={p.special ? "0" : "1"} />
          <div className="flex-1 text-sm">
            <b>🌟 Special Training {p.special ? "is ON" : "is off"}</b>
            <div className="text-muted">Exclusive exam guides, the pseudocode → VB.NET programming ladder and Trace Master Pro. Only this student (and you) can see it.</div>
          </div>
          <button className={`btn ${p.special ? "btn-ghost" : "btn-primary"}`}>{p.special ? "Turn off" : "🌟 Turn on"}</button>
        </form>
      )}

      <div className="mt-6 grid gap-4 lg:grid-cols-2">
        <Card>
          <h2 className="mb-3 text-lg">Details</h2>
          <form action={updateStudent} className="grid gap-3 sm:grid-cols-2">
            <input type="hidden" name="id" value={p.id} />
            <div><label className="label">Display name</label><input name="display_name" className="input" defaultValue={p.display_name} /></div>
            <div><label className="label">Studying at</label>
              <select name="tier" className="input" defaultValue={p.tier}><option value="O">O Level</option><option value="AS">AS Level</option><option value="A">A Level</option></select></div>
            <div><label className="label">Student contact</label><input name="contact" className="input" defaultValue={p.contact || ""} /></div>
            <div><label className="label">Title on profile</label><input name="title" className="input" defaultValue={p.title || ""} placeholder="e.g. Ledger Legend" /></div>
            <div><label className="label">Parent / guardian name</label><input name="parent_name" className="input" defaultValue={p.parent_name || ""} /></div>
            <div><label className="label">Parent contact</label><input name="parent_contact" className="input" defaultValue={p.parent_contact || ""} /></div>
            <button className="btn btn-primary btn-sm sm:col-span-2">Save details</button>
          </form>
        </Card>
        <Card>
          <h2 className="mb-3 text-lg">Bonus XP / coins</h2>
          <form action={awardBonus} className="grid gap-3 sm:grid-cols-3">
            <input type="hidden" name="id" value={p.id} />
            <div><label className="label">XP</label><input name="xp" type="number" min={0} max={2000} defaultValue={50} className="input" /></div>
            <div><label className="label">Coins</label><input name="coins" type="number" min={0} max={500} defaultValue={0} className="input" /></div>
            <div className="sm:col-span-3"><label className="label">Reason (they see this)</label><input name="reason" required className="input" placeholder="Extra past paper done 💪" /></div>
            <button className="btn btn-accent btn-sm sm:col-span-3">Award</button>
          </form>
          <div className="mt-4 grid grid-cols-2 gap-2 text-center text-sm sm:grid-cols-4">
            <div className="card p-2"><div className="font-display text-xl">{counted ? Math.round((100 * pres) / counted) : "–"}{counted ? "%" : ""}</div>attendance</div>
            <div className="card p-2"><div className="font-display text-xl">{attempts?.length || 0}</div>recent quizzes</div>
            <div className="card p-2"><div className="font-display text-xl">{subs?.filter((x) => x.graded_at).length || 0}</div>marked HW</div>
            <div className="card p-2"><div className="font-display text-xl">{deckSize || 0}</div>mistakes to fix</div>
          </div>
        </Card>
      </div>

      <SectionTitle>🔒 Private notes <span className="text-sm font-normal text-muted">(only you can see these)</span></SectionTitle>
      <Card className="space-y-3">
        <form action={addNote} className="flex gap-2">
          <input type="hidden" name="id" value={p.id} />
          <textarea name="body" required className="input min-h-[60px]" placeholder="Struggles with depreciation methods; prefers worked examples…" />
          <button className="btn btn-primary btn-sm self-end">Add</button>
        </form>
        {(notes || []).map((n) => (
          <div key={n.id} className="flex items-start gap-3 rounded border-2 border-line p-3">
            <p className="flex-1 whitespace-pre-wrap text-sm">{n.body}</p>
            <span className="text-xs text-muted">{fmtDate(n.created_at)}</span>
            <form action={deleteNote}><input type="hidden" name="id" value={n.id} /><input type="hidden" name="student" value={p.id} /><button className="text-xs text-bad hover:underline">delete</button></form>
          </div>
        ))}
      </Card>

      <SectionTitle>Topic ratings <span className="text-sm font-normal text-muted">(used in the parent report)</span></SectionTitle>
      <TopicEditor studentId={p.id} courses={topicCourses} />

      <SectionTitle>Revision questions for the game <span className="text-sm font-normal text-muted">(asked first when they speed up a build in Roblox)</span></SectionTitle>
      <Card className="space-y-3 text-sm">
        <p className="text-muted">
          {classes?.length ? `Just learnt: ${classes.slice(0, 3).map((c) => `${c.title} (${fmtDate(c.held_on)})`).join(" · ")}` : "No classes attended yet."}
        </p>
        {revCourses.length === 0 ? <p className="text-muted">No O Level, AS or A Level course yet.</p> : (
          <form action={addRevision} className="grid gap-2">
            <input type="hidden" name="student" value={p.id} />
            <div className="grid gap-2 sm:grid-cols-2">
              <select name="course" className="input" defaultValue={revCourses.find((c) => c.id === lastClass?.course_id)?.id ?? revCourses[0].id}>
                {revCourses.map((c) => <option key={c.id} value={c.id}>{c.title}</option>)}
              </select>
              <select name="session" className="input" defaultValue={lastClass?.id ?? ""}>
                <option value="">Not about one class</option>
                {(classes || []).map((c) => <option key={c.id} value={c.id}>{c.title} · {fmtDate(c.held_on)}</option>)}
              </select>
            </div>
            <textarea name="prompt" className="input" required minLength={3} maxLength={500} rows={2} placeholder="Question" />
            <div className="grid gap-2 sm:grid-cols-2">
              {["A", "B", "C", "D"].map((l, i) => <input key={l} name={`o${i}`} className="input" required={i < 2} maxLength={200} placeholder={`Answer ${l}${i > 1 ? " (optional)" : ""}`} />)}
            </div>
            <input name="explanation" className="input" maxLength={500} placeholder="Why (optional, shown after they answer)" />
            <div className="flex flex-wrap items-center justify-between gap-2">
              <label className="flex items-center gap-2">Right answer
                <select name="correct" className="input w-auto">{["A", "B", "C", "D"].map((l, i) => <option key={l} value={i}>{l}</option>)}</select>
              </label>
              <button className="btn btn-primary btn-sm">Add question</button>
            </div>
          </form>
        )}
        {revs?.length ? (
          <div className="divide-y divide-line">
            {revs.map((r) => {
              const course = (r.course as unknown as { title: string } | null)?.title;
              const lesson = (r.session as unknown as { title: string } | null)?.title;
              return (
                <div key={r.id} className="flex items-start justify-between gap-3 py-2">
                  <div className="min-w-0">
                    <div>{r.prompt}</div>
                    <div className="text-xs text-muted">{course}{lesson ? ` · ${lesson}` : ""} · answer {letter(r.correct)}: {(r.options as string[])[r.correct]}</div>
                  </div>
                  {r.answered_at ? (
                    <span className={`chip shrink-0 ${r.is_right ? "text-good" : "text-bad"}`}>{r.is_right ? "[OK] right" : `[x] chose ${letter(r.choice)}`}</span>
                  ) : (
                    <form action={deleteRevision} className="flex shrink-0 items-center gap-2">
                      <span className="chip text-muted">waiting</span>
                      <input type="hidden" name="id" value={r.id} />
                      <input type="hidden" name="student" value={p.id} />
                      <button className="text-xs text-bad hover:underline">delete</button>
                    </form>
                  )}
                </div>
              );
            })}
          </div>
        ) : null}
      </Card>

      {!bookErr && (
        <>
          <SectionTitle>Notes for the game&apos;s book <span className="text-sm font-normal text-muted">(the Book of Knowledge in Roblox flips through them)</span></SectionTitle>
          <Card className="space-y-3 text-sm">
            <form action={addBookNote} className="grid gap-2">
              <input type="hidden" name="student" value={p.id} />
              <textarea name="body" className="input" required maxLength={140} rows={2} placeholder="A short fact: 140 characters, no names or links" />
              <div className="grid gap-2 sm:grid-cols-2">
                <input name="topic" className="input" maxLength={40} placeholder="Topic (optional)" />
                <select name="to" className="input" defaultValue="me">
                  <option value="me">Only {p.display_name}</option>
                  {bookCourses.map((c) => <option key={c.id} value={c.id}>Everyone taking {c.title}</option>)}
                </select>
              </div>
              <div className="flex justify-end"><button className="btn btn-primary btn-sm">Add note</button></div>
            </form>
            {book.length ? (
              <div className="divide-y divide-line">
                {book.map((n) => (
                  <div key={n.id} className="flex items-start justify-between gap-3 py-2">
                    <div className="min-w-0">
                      <div className="break-words">{n.topic && <b>{n.topic}: </b>}{n.body}</div>
                      <div className="text-xs text-muted">{n.from_tutor ? (n.shared ? `Yours, for everyone taking ${n.course}` : "Yours, for them") : "Their own note"} · {timeAgo(n.created_at)}</div>
                    </div>
                    <form action={deleteBookNote} className="shrink-0">
                      <input type="hidden" name="id" value={n.id} />
                      <input type="hidden" name="student" value={p.id} />
                      <button className="text-xs text-bad hover:underline">delete</button>
                    </form>
                  </div>
                ))}
              </div>
            ) : <p className="text-muted">No notes yet. Their own notes show here too.</p>}
          </Card>
        </>
      )}

      <div className="grid gap-4 lg:grid-cols-2">
        <div>
          <SectionTitle>Recent quizzes</SectionTitle>
          <Card className="divide-y divide-line p-0 text-sm">
            {(attempts || []).map((q, i) => (
              <div key={i} className="flex justify-between px-4 py-2">
                <span>{(q.quiz as unknown as { title: string })?.title} {q.flagged && <span className="chip text-warn">fast</span>}</span>
                <span className="text-muted">{q.score}/{q.total} · +{q.xp_awarded} XP · {timeAgo(q.finished_at!)}</span>
              </div>
            ))}
            {!attempts?.length && <p className="p-4 text-muted">None yet.</p>}
          </Card>
        </div>
        <div>
          <SectionTitle>Homework</SectionTitle>
          <Card className="divide-y divide-line p-0 text-sm">
            {(subs || []).map((h, i) => {
              const as = h.assignment as unknown as { title: string; max_score: number };
              return <div key={i} className="flex justify-between px-4 py-2"><span>{as?.title}</span><span className="text-muted">{h.graded_at ? `${h.score}/${as?.max_score}` : "to mark"}</span></div>;
            })}
            {!subs?.length && <p className="p-4 text-muted">None yet.</p>}
          </Card>
        </div>
      </div>

      <SectionTitle>Parent progress report</SectionTitle>
      <Card>
        <form action={createReport} className="grid gap-3 sm:grid-cols-3">
          <input type="hidden" name="id" value={p.id} />
          <div><label className="label">Period</label><input name="period" required className="input" placeholder="November 2026" /></div>
          <div><label className="label">Covering the last</label>
            <select name="days" className="input" defaultValue="30"><option value="14">2 weeks</option><option value="30">month</option><option value="90">3 months</option><option value="180">6 months</option></select></div>
          <div><label className="label">Parent name</label><input name="parent_name" className="input" defaultValue={p.parent_name || ""} /></div>
          <div className="sm:col-span-3"><label className="label">Your comment</label><textarea name="comment" required className="input min-h-[110px]" placeholder="Written for the parent: progress this period, what is going well, what to work on next, and how they can help at home." /></div>
          <label className="flex items-center gap-2 text-sm sm:col-span-2"><input type="checkbox" name="share" /> Let {p.display_name} see it too</label>
          <button className="btn btn-primary btn-sm">Create report</button>
        </form>
        {!!reports?.length && (
          <div className="mt-4 flex flex-wrap gap-2">
            {reports.map((r) => <Link key={r.id} href={`/reports/${r.id}`} className="chip hover:underline">📄 {r.period_label} {r.shared_with_student && "· shared"}</Link>)}
          </div>
        )}
      </Card>
    </div>
  );
}
