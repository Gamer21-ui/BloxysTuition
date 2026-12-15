"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import { fmtDate } from "@/lib/utils";

export type VoteState = {
  month: string;
  ends_at: string;
  my_vote: string | null;
  items: { id: string; name: string; description: string | null; kind: string; rarity: string; price: number; votes: number }[];
  last_winner: { month: string; name: string; votes: number } | null;
};

/** Phase 9: students vote for next month's new shop item (one vote, changeable until the month ends) */
export function ShopVote({ s, canVote }: { s: VoteState; canVote: boolean }) {
  const router = useRouter();
  const [busy, setBusy] = useState<string | null>(null);
  const [err, setErr] = useState("");
  if (!s.items.length && !s.last_winner) return null;
  const total = s.items.reduce((n, i) => n + i.votes, 0);
  async function vote(id: string) {
    setBusy(id);
    setErr("");
    const { error } = await createClient().rpc("shop_vote", { p_item: id });
    setBusy(null);
    if (error) setErr(error.message);
    else router.refresh();
  }
  return (
    <div className="card mb-4 text-sm">
      <div className="font-bold">🗳️ Vote for next month&apos;s new item</div>
      {s.items.length ? (
        <>
          <p className="mb-2 text-muted">Voting closes on {fmtDate(s.ends_at)}. The item with the most votes goes into the shop then. You can change your vote until it closes.</p>
          <div className="grid gap-2 sm:grid-cols-2">
            {s.items.map((it) => {
              const mine = s.my_vote === it.id;
              const pct = total ? Math.round((100 * it.votes) / total) : 0;
              return (
                <div key={it.id} className={`rounded-xl border p-3 ${mine ? "border-xp" : "border-line"}`}>
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <div className="font-bold">{it.name}</div>
                      <div className="text-xs text-muted">{it.rarity} {it.kind.replace("_", " ")} · {it.price} coins</div>
                    </div>
                    {canVote && (
                      <button className={`btn btn-sm shrink-0 ${mine ? "btn-ghost" : "btn-primary"}`} disabled={mine || busy !== null} onClick={() => vote(it.id)}>
                        {mine ? "[x] Your vote" : busy === it.id ? "..." : "Vote"}
                      </button>
                    )}
                  </div>
                  {it.description && <p className="mt-1 text-xs text-muted">{it.description}</p>}
                  <div className="mt-2 h-1.5 overflow-hidden rounded-full bg-surface2"><div className="h-full bg-xp" style={{ width: `${pct}%` }} /></div>
                  <div className="mt-1 text-xs text-muted">{it.votes} vote{it.votes === 1 ? "" : "s"}</div>
                </div>
              );
            })}
          </div>
          {err && <p className="mt-2 text-warn">[!] {err}</p>}
        </>
      ) : (
        <p className="text-muted">No vote this month yet.</p>
      )}
      {s.last_winner && <p className="mt-2 text-xs text-muted">Last vote: {s.last_winner.name} won with {s.last_winner.votes} vote{s.last_winner.votes === 1 ? "" : "s"}.</p>}
    </div>
  );
}
