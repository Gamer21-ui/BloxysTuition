"use client";
import { useEffect, useRef, useState } from "react";
import { useRouter } from "next/navigation";
import { Coins, Ticket } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { Bar } from "@/components/ui";
import { cn } from "@/lib/utils";

/** What my_tokens() returns (migration 0037). */
export type Wallet = {
  balance: number; today: number; daily_cap: number; battle_today: number; battle_daily_cap: number;
  week_coins: number; weekly_coin_cap: number; convert_rate: number; convert_step: number; convert_max: number;
};
/** economy_rules as key -> value */
export type Rules = Record<string, number>;

const newId = () => (typeof crypto !== "undefined" && "randomUUID" in crypto ? crypto.randomUUID() : `${Date.now()}-${Math.random().toString(36).slice(2)}`);

function Limit({ label, value, max, color }: { label: string; value: number; max: number; color: string }) {
  return (
    <div>
      <div className="flex justify-between gap-2 text-xs"><span className="text-muted">{label}</span><b className="whitespace-nowrap">{value} / {max}</b></div>
      <Bar pct={max > 0 ? (100 * value) / max : 0} color={color} className="mt-1" />
    </div>
  );
}

/** Study tokens in the shop: balance, today's and this week's limits, and turning tokens into coins. */
export function TokenWallet({ w, r }: { w: Wallet; r: Rules }) {
  const router = useRouter();
  const step = Math.max(1, w.convert_step);
  const [n, setN] = useState(Math.max(step, Math.min(w.convert_max, 10 - (10 % step))));
  const rid = useRef(newId());                                   // one id per conversion, so a retry can't convert twice
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const ok = n >= step && n % step === 0 && n <= w.convert_max;
  // the update tour can suggest an amount ("convert 4 to see how it works")
  useEffect(() => {
    const suggest = (e: Event) => { const v = Number((e as CustomEvent).detail); if (v > 0) setN(v); };
    window.addEventListener("fb:wallet-amount", suggest);
    return () => window.removeEventListener("fb:wallet-amount", suggest);
  }, []);
  const v = (k: string) => r[k] ?? 0;

  async function convert() {
    setBusy(true); setMsg(null);
    const { data, error } = await createClient().rpc("convert_tokens", { p_tokens: n, p_request_id: rid.current });
    setBusy(false);
    if (error) return setMsg({ text: error.message, bad: true });
    rid.current = newId();
    setMsg({ text: `Converted ${data?.tokens ?? n} tokens into ${data?.coins ?? 0} coins.` });
    window.dispatchEvent(new CustomEvent("fb:converted", { detail: { tokens: data?.tokens ?? n, coins: data?.coins ?? 0 } }));
    router.refresh();
  }

  return (
    <section id="token-wallet" className="card mt-4 scroll-mt-24" aria-labelledby="tokens-title">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <h2 id="tokens-title" className="flex items-center gap-2 text-xl"><Ticket size={20} aria-hidden="true" /> Study tokens</h2>
        <span className="chip text-base font-bold"><Ticket size={16} aria-hidden="true" /> {w.balance.toLocaleString()}<span className="sr-only"> tokens</span></span>
      </div>
      <p className="mt-1 text-sm text-muted">
        Earned by studying: homework on time {v("tokens_homework_on_time")} (+{v("tokens_homework_70")} at {v("homework_good_percent")}%),
        class {v("tokens_class_present")}, a quiz passed for the first time {v("tokens_quiz_pass")}, your first study of the day {v("tokens_streak_day")},
        battles {v("tokens_battle_win")} for a win, {v("tokens_battle_loss")} for a loss.
      </p>
      <div className="mt-3 grid gap-3 sm:grid-cols-2">
        <Limit label="Tokens today from quizzes, streak and battles" value={w.today} max={w.daily_cap} color="rgb(var(--accent))" />
        <Limit label="Coins this week from quizzes, arcade, battles and converting" value={w.week_coins} max={w.weekly_coin_cap} color="rgb(var(--coin))" />
      </div>
      <p className="mt-1 text-xs text-muted">Homework and class tokens never count toward today&apos;s limit. The weekly coin limit resets on Monday.</p>
      {w.convert_rate <= 0 ? <p className="mt-3 text-sm text-muted">Converting tokens into coins is switched off right now.</p> : <div className="mt-3 flex flex-wrap items-center gap-2">
        <label className="flex items-center gap-2 text-sm font-bold">
          Convert
          <input type="number" className="input h-9 w-20 py-0" min={step} step={step} max={Math.max(step, w.convert_max)} value={n}
            onChange={(e) => setN(Math.max(0, Math.floor(Number(e.target.value) || 0)))} aria-describedby="convert-help" />
          tokens
        </label>
        <button className="btn btn-primary btn-sm" disabled={!ok || busy} onClick={convert}>
          <Coins size={14} aria-hidden="true" /> Get {Math.floor(n * w.convert_rate)} coins
        </button>
        <span id="convert-help" className="text-xs text-muted">
          {step} tokens = {step * w.convert_rate} coins. {w.convert_max >= step ? `You can convert up to ${w.convert_max} right now.` : w.balance < step ? `You need at least ${step} tokens.` : "This week's coin limit is used up."}
        </span>
      </div>}
      {msg && <p className={cn("mt-2 text-sm font-bold", msg.bad ? "text-bad" : "text-good")} role="status">{msg.text}</p>}
    </section>
  );
}
