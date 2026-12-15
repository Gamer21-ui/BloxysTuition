"use client";
import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import { fmtDate } from "@/lib/utils";

/** Link the Roblox game: the website makes a short code, the student types it in the game (proves the Roblox account is theirs). */
export function GameLink({ linkedAt }: { linkedAt: string | null }) {
  const router = useRouter();
  const [code, setCode] = useState<{ code: string; until: number } | null>(null);
  const [left, setLeft] = useState(0);
  const [msg, setMsg] = useState<{ text: string; bad?: boolean } | null>(null);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (!code) return;
    const tick = () => {
      const s = Math.max(0, Math.round((code.until - Date.now()) / 1000));
      setLeft(s);
      if (s === 0) setCode(null);
    };
    tick();
    const t = setInterval(tick, 1000);
    // once they've typed it in-game, show the linked state without a reload
    const poll = setInterval(() => router.refresh(), 5000);
    return () => { clearInterval(t); clearInterval(poll); };
  }, [code, router]);
  useEffect(() => { if (linkedAt) setCode(null); }, [linkedAt]);

  async function makeCode() {
    setBusy(true); setMsg(null);
    const { data, error } = await createClient().rpc("game_link_code");
    setBusy(false);
    if (error) { setMsg({ text: /game_link_code/.test(error.message) ? "The game link needs the latest database update. Ask your tutor." : /fetch|network/i.test(error.message) ? "Couldn't reach the server. Check your connection and try again." : error.message, bad: true }); return; }
    setCode({ code: data.code, until: Date.now() + 10 * 60_000 });
  }
  async function unlink() {
    if (!confirm("Unlink the Roblox game? You'll stop earning website XP and coins in the game until you link again.")) return;
    setBusy(true);
    const { error } = await createClient().rpc("game_unlink");
    setBusy(false);
    if (error) setMsg({ text: error.message, bad: true }); else { setMsg({ text: "Unlinked." }); router.refresh(); }
  }

  return (
    <div id="game-link" className="card mt-4 scroll-mt-24 space-y-2">
      <h2 className="text-lg">🎮 Roblox game</h2>
      {linkedAt ? (
        <>
          <p className="text-sm">[OK] Linked since {fmtDate(linkedAt, { day: "numeric", month: "short", year: "numeric" })}. Your level, prestige and cosmetics count in the game, and what you win there comes back here.</p>
          <button className="btn btn-ghost btn-sm" onClick={unlink} disabled={busy}>Unlink</button>
        </>
      ) : code ? (
        <>
          <p className="text-sm">In the Roblox game, press <b>Link account</b> and type this code:</p>
          <div className="select-all font-mono text-4xl font-bold tracking-[0.3em] text-primary" aria-label={`Link code ${code.code.split("").join(" ")}`}>{code.code}</div>
          <p className="text-xs text-muted">Works once, for {Math.floor(left / 60)}:{String(left % 60).padStart(2, "0")} more. Never share it: whoever types it gets your rewards.</p>
        </>
      ) : (
        <>
          <p className="text-sm text-muted">Link the game so your website level, prestige and cosmetics count there, and your wins earn XP and coins here.</p>
          <button className="btn btn-primary btn-sm" onClick={makeCode} disabled={busy}>Get a link code</button>
        </>
      )}
      {msg && <p className={msg.bad ? "text-sm font-bold text-bad" : "text-sm font-bold text-good"} role="status">{msg.text}</p>}
    </div>
  );
}
