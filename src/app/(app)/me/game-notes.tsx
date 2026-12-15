"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export type BookNote = { id: string; topic: string | null; body: string; from_tutor: boolean; course: string | null; shared: boolean; created_at: string };

const nice = (m: string) => m.charAt(0).toUpperCase() + m.slice(1) + (/[.!?]$/.test(m) ? "" : ".");
/** "O Level Computer Science" -> "Computer Science" */
const short = (course: string | null) => course?.replace(/^(AS \+ A|O|AS|A) Level /, "") ?? null;

/** Short study notes for the Book of Knowledge in the Roblox game: the student's own, plus their tutor's. */
export function GameNotes({ notes }: { notes: BookNote[] }) {
  const router = useRouter();
  const [text, setText] = useState("");
  const [topic, setTopic] = useState("");
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const mine = notes.filter((n) => !n.from_tutor);
  const tutor = notes.filter((n) => n.from_tutor);

  async function add(e: React.FormEvent) {
    e.preventDefault();
    setBusy(true); setMsg(null);
    const { error } = await createClient().rpc("note_add", { p_body: text, p_topic: topic.trim() || null });
    setBusy(false);
    if (error) { setMsg({ text: /fetch|network/i.test(error.message) ? "Couldn't reach the server. Try again." : nice(error.message), bad: true }); return; }
    setText(""); setTopic(""); setMsg({ text: "[OK] Added to your book." });
    router.refresh();
  }
  async function remove(id: string) {
    setBusy(true); setMsg(null);
    const { error } = await createClient().rpc("note_delete", { p_id: id });
    setBusy(false);
    if (error) setMsg({ text: nice(error.message), bad: true }); else router.refresh();
  }

  return (
    <div className="card mt-4 space-y-3">
      <div>
        <h2 className="text-lg">📖 Notes for the game&apos;s book</h2>
        <p className="text-sm text-muted">The Book of Knowledge in the Roblox game flips through these. Short facts work best. No names or links.</p>
      </div>
      <form onSubmit={add} className="space-y-2">
        <textarea className="input w-full" rows={2} maxLength={140} required value={text} onChange={(e) => setText(e.target.value)}
          placeholder="e.g. Speed = distance ÷ time" aria-label="Note" />
        <div className="flex flex-wrap items-center gap-2">
          <input className="input min-w-0 flex-1" maxLength={40} value={topic} onChange={(e) => setTopic(e.target.value)} placeholder="Topic (optional)" aria-label="Topic" />
          <span className="text-xs tabular-nums text-muted">{text.length}/140</span>
          <button className="btn btn-primary btn-sm" disabled={busy || !text.trim()}>Add note</button>
        </div>
      </form>
      {msg && <p className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</p>}
      {notes.length === 0 ? <p className="text-sm text-muted">No notes yet.</p> : (
        <div className="space-y-3">
          {mine.length > 0 && (
            <ul className="divide-y divide-line rounded border-2 border-line">
              {mine.map((n) => (
                <li key={n.id} className="flex items-start justify-between gap-2 px-3 py-2 text-sm">
                  <span className="min-w-0 break-words">{n.topic && <b>{n.topic}: </b>}{n.body}</span>
                  <button className="btn btn-ghost btn-sm shrink-0" onClick={() => remove(n.id)} disabled={busy} aria-label={`Delete note: ${n.body}`}>Delete</button>
                </li>
              ))}
            </ul>
          )}
          {tutor.length > 0 && (
            <div>
              <div className="mb-1 text-xs font-bold uppercase tracking-wide text-muted">From your tutor</div>
              <ul className="divide-y divide-line rounded border-2 border-line bg-surface2">
                {tutor.map((n) => (
                  <li key={n.id} className="px-3 py-2 text-sm break-words">{(n.topic || short(n.course)) && <b>{n.topic || short(n.course)}: </b>}{n.body}</li>
                ))}
              </ul>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
