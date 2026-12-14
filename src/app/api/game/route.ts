import { NextResponse } from "next/server";
import { timingSafeEqual } from "node:crypto";
import { z } from "zod";
import { createAdminClient } from "@/lib/supabase/admin";
import { rateLimit } from "@/lib/ratelimit";

/**
 * The Roblox game server's door into the website (see docs/ROBLOX-GAME.md).
 * Every call is a POST with header `x-game-key: <ROBLOX_GAME_KEY>` and a JSON body with an `action`.
 * The key lives only in Roblox server scripts, so players' computers can never call this.
 * roblox_id always comes from the game server (Player.UserId), which Roblox guarantees, never from a player.
 */
const robloxId = z.number().int().positive().max(Number.MAX_SAFE_INTEGER);
const body = z.discriminatedUnion("action", [
  z.object({ action: z.literal("profile"), roblox_id: robloxId }),
  z.object({ action: z.literal("link"), roblox_id: robloxId, code: z.string().trim().min(4).max(12) }),
  z.object({ action: z.literal("questions"), roblox_id: robloxId, count: z.number().int().min(1).max(20).default(5) }),
  z.object({
    action: z.literal("result"), roblox_id: robloxId,
    match_id: z.string().min(4).max(80), mode: z.string().min(1).max(30), won: z.boolean(),
    answers: z.array(z.object({ question_id: z.string().uuid(), choice: z.number().int().min(0).max(9).nullable(), ms: z.number().int().min(0).max(600000).optional() })).max(30),
  }),
]);

function keyOk(req: Request) {
  const want = process.env.ROBLOX_GAME_KEY;
  const got = req.headers.get("x-game-key");
  if (!want || want.length < 24 || !got) return false;
  const a = Buffer.from(got), b = Buffer.from(want);
  return a.length === b.length && timingSafeEqual(a, b);
}

export async function POST(req: Request) {
  if (!keyOk(req)) return NextResponse.json({ error: "Not allowed" }, { status: 401 });
  const parsed = body.safeParse(await req.json().catch(() => null));
  if (!parsed.success) return NextResponse.json({ error: "Bad request", issues: parsed.error.issues.slice(0, 3) }, { status: 400 });
  const b = parsed.data;
  // per player: link attempts are slow on purpose (codes are guessable only by brute force)
  if (b.action === "link" && !rateLimit("game-link:" + b.roblox_id, 5, 60_000)) return NextResponse.json({ ok: false, error: "Too many tries. Wait a minute." }, { status: 429 });
  if (!rateLimit("game:" + b.roblox_id, 60, 60_000)) return NextResponse.json({ error: "Slow down" }, { status: 429 });

  const admin = createAdminClient();
  const call = (fn: string, args: Record<string, unknown>) => admin.rpc(fn, args);
  const { data, error } =
    b.action === "profile" ? await call("game_profile", { p_roblox: b.roblox_id })
    : b.action === "link" ? await call("game_redeem_link", { p_code: b.code, p_roblox: b.roblox_id })
    : b.action === "questions" ? await call("game_questions", { p_roblox: b.roblox_id, p_count: b.count })
    : await call("game_record", { p_roblox: b.roblox_id, p_match: b.match_id, p_mode: b.mode, p_won: b.won, p_answers: b.answers });
  if (error) {
    const missing = /function .* does not exist|Could not find the function/i.test(error.message);
    return NextResponse.json({ error: missing ? "Run the Roblox game SQL update first" : "Database error" }, { status: missing ? 503 : 500 });
  }
  return NextResponse.json(data);
}
