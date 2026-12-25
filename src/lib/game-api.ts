import { timingSafeEqual } from "node:crypto";
import { z } from "zod";
import { gameTheme } from "./theme-color";

/**
 * The Roblox game server's door into the website: POST /api/game (contract: docs/ROBLOX-API.md).
 * Every call carries the shared secret in `x-game-key`; it lives only in Roblox server scripts, so players'
 * computers can never call this. roblox_id always comes from the game server (Player.UserId), never from a player.
 * The database (service role) does the real work and checks; this layer authenticates, validates and rate-limits.
 * Kept free of Next.js and Supabase imports so scripts/dev/game-api-check.ts can test it against the test database.
 */
export const GAME_API_VERSION = 8;

type RpcResult = { data: unknown; error: { message: string; code?: string } | null };
export type GameDeps = {
  /** call a database function as the service role */
  rpc: (fn: string, args: Record<string, unknown>) => PromiseLike<RpcResult>;
  /** accepted secrets: the current key and, while rotating, the next one (unset entries are ignored) */
  keys: (string | undefined)[];
  /** true = allowed (sliding window per key) */
  limit: (key: string, max: number, windowMs: number) => boolean;
};

const robloxId = z.number().int().positive().max(Number.MAX_SAFE_INTEGER);
const matchId = z.string().min(4).max(80);
/** a mini-game's name, e.g. "quiz_battle" */
const gameName = z.string().regex(/^[a-z0-9_]{1,30}$/);
/** a subject key as the website stores it, e.g. "computer-science" (a course's slug without its level) */
const subjectKey = z.string().regex(/^[a-z][a-z0-9-]{1,39}$/);
/** v7: only questions in these subjects, or in these chapters ("12", "4.2" as on the chapter), still at the student's level */
const questionScope = z.object({
  subjects: z.array(subjectKey).max(8).default([]),
  chapters: z.array(z.object({ subject: subjectKey, number: z.string().regex(/^[A-Za-z0-9.]{1,8}$/) })).max(320).default([]),
});
const body = z.discriminatedUnion("action", [
  z.object({ action: z.literal("ping") }),
  z.object({ action: z.literal("profile"), roblox_id: robloxId }),
  z.object({ action: z.literal("wallet"), roblox_id: robloxId }),
  z.object({ action: z.literal("link"), roblox_id: robloxId, code: z.string().trim().min(4).max(12) }),
  z.object({ action: z.literal("questions"), roblox_id: robloxId, count: z.number().int().min(1).max(20).default(5), scope: questionScope.nullish() }),
  z.object({
    action: z.literal("result"), roblox_id: robloxId, match_id: matchId, mode: z.string().min(1).max(30), won: z.boolean(),
    answers: z.array(z.object({ question_id: z.string().uuid(), choice: z.number().int().min(0).max(9).nullable(), ms: z.number().int().min(0).max(600000).optional() })).max(30),
  }),
  z.object({
    action: z.literal("minigame_start"), match_id: matchId, mode: z.enum(["1v1", "team", "ffa"]),
    // which mini-game (e.g. "quiz_battle"): optional, for the game's own logs; every mini-game has the same entry, payouts and caps
    game: gameName.optional(),
    players: z.array(z.object({ roblox_id: robloxId, team: z.number().int().min(1).max(8).optional() })).min(2).max(16),
  }),
  z.object({ action: z.literal("minigame_finish"), match_id: matchId, winners: z.array(robloxId).max(16) }),
  z.object({ action: z.literal("minigame_cancel"), match_id: matchId }),
  // v3: the tycoon and pets spend coins, tokens turn into coins, the tycoon and pets boost study XP
  z.object({
    action: z.literal("spend"), roblox_id: robloxId, currency: z.enum(["coins", "tokens"]).default("coins"),
    amount: z.number().int().min(1).max(1_000_000), item: z.string().min(1).max(60), request_id: z.string().min(4).max(100),
  }),
  z.object({ action: z.literal("convert"), roblox_id: robloxId, tokens: z.number().int().min(1).max(1_000_000), request_id: z.string().min(8).max(64) }),
  z.object({ action: z.literal("boost"), roblox_id: robloxId, stages: z.number().int().min(0).max(7), pet: z.string().max(32).nullish() }),
  // v4: revision questions cut tycoon build timers (at most by half)
  z.object({ action: z.literal("speedup_questions"), roblox_id: robloxId, count: z.number().int().min(1).max(10).default(3) }),
  z.object({
    action: z.literal("speedup"), roblox_id: robloxId, build_id: z.string().min(1).max(100), build_seconds: z.number().int().min(1).max(2_592_000),
    answers: z.array(z.object({ question_id: z.string().uuid(), choice: z.number().int().min(0).max(9).nullable() })).max(20).default([]),
  }),
  // v5 (phase 9): the all-time and weekly boards (the level track is in profile.track since v6)
  z.object({ action: z.literal("leaderboard"), board: z.enum(["alltime", "weekly"]), limit: z.number().int().min(1).max(50).default(10), roblox_id: robloxId.optional() }),
  // v6: question rounds, Duel Arena results, milestone rewards, notes for the book
  z.object({
    action: z.literal("quiz_answers"), roblox_id: robloxId, match_id: matchId, game: gameName.optional(),
    answers: z.array(z.object({ question_id: z.string().uuid(), choice: z.number().int().min(0).max(9).nullish(), ms: z.number().min(0).max(600000).nullish() })).max(60).default([]),
  }),
  z.object({
    action: z.literal("duel_result"), match_id: matchId,
    players: z.array(z.object({
      roblox_id: robloxId, right: z.number().min(0).max(100).default(0), health_left: z.number().min(0).max(1_000_000).nullish(), won: z.boolean().default(false),
    })).length(2),
  }),
  z.object({ action: z.literal("milestone"), roblox_id: robloxId, milestone: z.enum(["tycoon_complete", "as_one_year"]), request_id: z.string().min(4).max(100).optional() }),
  z.object({ action: z.literal("notes"), roblox_id: robloxId, count: z.number().int().min(1).max(20).default(12), subject: subjectKey.nullish() }),
  // tutor events from Tutor HQ for the whole game: exam week double XP and the live quiz (added in v6, no version bump)
  z.object({ action: z.literal("events") }),
  // v8: the study desk's homework list (what the student still has to hand in)
  z.object({ action: z.literal("homework"), roblox_id: robloxId }),
]);
type Body = z.infer<typeof body>;

const json = (data: unknown, status = 200) => Response.json(data, { status });
/** every refusal has the same shape: {ok:false, error:<code>, message} */
const fail = (status: number, error: string, message: string, extra: Record<string, unknown> = {}) =>
  json({ ok: false, error, message, ...extra }, status);

function keyOk(got: string | null, keys: (string | undefined)[]) {
  if (!got) return false;
  const a = Buffer.from(got);
  let ok = false;
  for (const want of keys) {
    if (!want || want.length < 24) continue;            // a short (or missing) key never works
    const b = Buffer.from(want);
    if (a.length === b.length && timingSafeEqual(a, b)) ok = true;
  }
  return ok;
}

/** rules zod can't express in a discriminated union */
function shapeProblem(b: Body): string | null {
  if (b.action === "spend" && b.currency === "tokens") return "tokens are only spent as a mini-game entry: use minigame_start";
  if (b.action === "duel_result") {
    if (b.players[0].roblox_id === b.players[1].roblox_id) return "a duel needs two different players";
    if (b.players[0].won && b.players[1].won) return "only one player can win a duel (both false = a draw)";
    return null;
  }
  if (b.action !== "minigame_start") return null;
  const ids = b.players.map((p) => p.roblox_id);
  if (new Set(ids).size !== ids.length) return "each player can be listed once";
  if (b.mode === "1v1" && ids.length !== 2) return "a 1v1 needs exactly 2 players";
  if (b.mode === "team") {
    if (b.players.some((p) => p.team === undefined)) return "in a team game every player needs a team (1-8)";
    if (new Set(b.players.map((p) => p.team)).size < 2) return "a team game needs at least two teams";
  }
  return null;
}

/** which database function each action calls, with its arguments */
function dbCall(b: Body): [string, Record<string, unknown>] {
  switch (b.action) {
    case "ping": return ["game_api_version", {}];
    case "profile": return ["game_profile", { p_roblox: b.roblox_id }];
    case "wallet": return ["game_wallet", { p_roblox: b.roblox_id }];
    case "link": return ["game_redeem_link", { p_code: b.code, p_roblox: b.roblox_id }];
    // scope (v7) and subject (v8) are only sent when given, so calls without them work before and after the SQL update
    case "questions": return ["game_questions", { p_roblox: b.roblox_id, p_count: b.count, ...(b.scope ? { p_scope: b.scope } : {}) }];
    case "result": return ["game_record", { p_roblox: b.roblox_id, p_match: b.match_id, p_mode: b.mode, p_won: b.won, p_answers: b.answers }];
    case "minigame_start": return ["minigame_start", { p_match: b.match_id, p_mode: b.mode, p_players: b.players }];
    case "minigame_finish": return ["minigame_finish", { p_match: b.match_id, p_winners: b.winners }];
    case "minigame_cancel": return ["minigame_cancel", { p_match: b.match_id }];
    case "spend": return ["game_spend", { p_roblox: b.roblox_id, p_coins: b.amount, p_item: b.item, p_request_id: b.request_id }];
    case "convert": return ["game_convert", { p_roblox: b.roblox_id, p_tokens: b.tokens, p_request_id: b.request_id }];
    case "boost": return ["game_set_boost", { p_roblox: b.roblox_id, p_stages: b.stages, p_pet: b.pet ?? "" }];
    case "leaderboard": return ["game_leaderboard", { p_board: b.board, p_limit: b.limit, ...(b.roblox_id === undefined ? {} : { p_roblox: b.roblox_id }) }];
    case "quiz_answers": return ["game_quiz_answers", { p_roblox: b.roblox_id, p_match: b.match_id, p_answers: b.answers, ...(b.game === undefined ? {} : { p_game: b.game }) }];
    case "duel_result": return ["game_duel_result", { p_match: b.match_id, p_players: b.players }];
    case "milestone": return ["game_milestone", { p_roblox: b.roblox_id, p_milestone: b.milestone }];
    case "notes": return ["game_notes", { p_roblox: b.roblox_id, p_count: b.count, ...(b.subject ? { p_subject: b.subject } : {}) }];
    case "homework": return ["game_homework", { p_roblox: b.roblox_id }];
    case "events": return ["game_events", {}];
    case "speedup_questions": return ["game_speedup_questions", { p_roblox: b.roblox_id, p_count: b.count }];
    case "speedup": return ["game_speedup", { p_roblox: b.roblox_id, p_build: b.build_id, p_build_seconds: b.build_seconds, p_answers: b.answers }];
  }
}

export async function handleGame(req: Request, deps: GameDeps): Promise<Response> {
  if (!keyOk(req.headers.get("x-game-key"), deps.keys)) return fail(401, "not_allowed", "Not allowed");
  const parsed = body.safeParse(await req.json().catch(() => null));
  if (!parsed.success) return fail(400, "bad_request", "Bad request", { issues: parsed.error.issues.slice(0, 3) });
  const b = parsed.data;
  const problem = shapeProblem(b);
  if (problem) return fail(400, "bad_request", problem);

  // per player for player calls, per match for mini-game calls (the database also makes every call safe to repeat)
  if (b.action === "link" && !deps.limit("game-link:" + b.roblox_id, 5, 60_000)) return fail(429, "rate_limited", "Too many tries. Wait a minute.");
  const bucket = "roblox_id" in b && b.roblox_id !== undefined ? "game:" + b.roblox_id : "match_id" in b ? "game-match:" + b.match_id : "game-" + b.action;
  // every game server polls events, so they get more room than one server's pings
  if (!deps.limit(bucket, b.action === "ping" ? 30 : b.action === "events" ? 120 : 60, 60_000)) return fail(429, "rate_limited", "Slow down");

  const [fn, args] = dbCall(b);
  const { data, error } = await deps.rpc(fn, args);
  if (error) {
    if (error.code === "PGRST202" || error.code === "42883" || /function .* does not exist|Could not find the function/i.test(error.message)) {
      return fail(503, "sql_update_needed", "Run the Roblox game SQL update first");
    }
    // our own checks inside the database (raise exception) are the caller's mistake; anything else is ours
    if (error.code === "P0001") return fail(400, "bad_request", error.message);
    return fail(500, "database_error", "Database error");
  }
  if (b.action === "ping") return json({ ok: true, api: GAME_API_VERSION, db: data, time: new Date().toISOString() });
  // {ok, events: {double_xp, live_quiz_at}} plus the website's clock, to tell how long ago a live quiz started
  if (b.action === "events") return json({ ...(data as Record<string, unknown>), time: new Date().toISOString() });
  // a wrong or expired code: same shape as every other refusal
  if (b.action === "link" && (data as { ok?: boolean } | null)?.ok === false) {
    return json({ ok: false, error: "bad_code", message: (data as { error?: string }).error ?? "That code is wrong or has expired." });
  }
  // spend, convert, boost, speedup and milestone change things, so an unlinked player is a refusal (ok: false), not just { linked: false }
  if ((b.action === "spend" || b.action === "convert" || b.action === "boost" || b.action === "speedup" || b.action === "milestone") && (data as { linked?: boolean } | null)?.linked === false) {
    return json({ ok: false, linked: false, error: "not_linked", message: "This Roblox account isn't linked to a student on the website yet." });
  }
  // the profile's theme: the site theme's colours for the game's GUI ({name, background, surface, accent, text} or null)
  if ((b.action === "profile" || b.action === "link") && data && typeof data === "object" && "theme" in data) {
    const { theme, theme_mode, ...rest } = data as { theme?: string | null; theme_mode?: string | null };
    return json({ ...rest, theme: gameTheme(theme, theme_mode) });
  }
  return json(data);
}
