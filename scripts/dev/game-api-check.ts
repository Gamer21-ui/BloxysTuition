// Game API check (run by scripts/dev/test.sh after the database tests): sends real requests through
// src/lib/game-api.ts, with the database calls going to the local test database as the service role,
// so the route, its validation and the SQL functions' parameter names are tested together.
// Prints "ok: ..." per check; exits 1 on the first failure.
import { execFileSync } from "node:child_process";
import { handleGame, type GameDeps } from "../../src/lib/game-api";

const DB = process.env.GAME_API_DB || "funnybloxy_test";
const env = { ...process.env, PGHOST: process.env.PGHOST || "/tmp/pgt", PGPORT: process.env.PGPORT || "54329", PGUSER: process.env.PGUSER || "postgres" };
const psql = (sql: string) => execFileSync("psql", ["-X", "-q", "-At", "-v", "ON_ERROR_STOP=1", "-d", DB, "-c", sql], { env, stdio: ["ignore", "pipe", "pipe"] }).toString().trim();
const lit = (v: unknown) => "'" + (typeof v === "string" ? v : JSON.stringify(v)).replace(/'/g, "''") + "'";

/** like supabase-js admin.rpc: named arguments, the function's jsonb result, or {message, code} */
async function rpc(fn: string, args: Record<string, unknown>) {
  const call = `${fn}(${Object.entries(args).map(([k, v]) => `${k} => ${lit(v)}`).join(", ")})`;
  try {
    const out = psql(`set role service_role; select to_jsonb(${call});`);
    return { data: JSON.parse(out.split("\n").pop() || "null"), error: null };
  } catch (e) {
    const msg = String((e as { stderr?: Buffer }).stderr || e).match(/ERROR:\s+(.*)/)?.[1] || "unknown";
    return { data: null, error: { message: msg, code: /does not exist/.test(msg) ? "42883" : /permission denied/.test(msg) ? "42501" : "P0001" } };
  }
}

const KEY = "test-key-".padEnd(40, "x");
const NEXT = "next-key-".padEnd(40, "y");
const deps: GameDeps = { rpc, keys: [KEY, undefined], limit: () => true };
async function call(body: unknown, opts: { key?: string | null; deps?: Partial<GameDeps>; raw?: string } = {}) {
  const headers: Record<string, string> = { "content-type": "application/json" };
  const key = opts.key === undefined ? KEY : opts.key;
  if (key) headers["x-game-key"] = key;
  const res = await handleGame(new Request("http://local/api/game", { method: "POST", headers, body: opts.raw ?? JSON.stringify(body) }), { ...deps, ...opts.deps });
  return { status: res.status, body: (await res.json()) as any }; // eslint-disable-line @typescript-eslint/no-explicit-any
}
let n = 0;
function check(ok: unknown, msg: string, detail?: unknown) {
  if (!ok) { console.log(`FAIL: ${msg}`, detail === undefined ? "" : JSON.stringify(detail)); process.exit(1); }
  console.log(`ok: api ${msg}`); n++;
}

async function main() {
  // two fresh linked students with 50 tokens each (roblox 7171, 7172); 7199 is not linked
  psql(`
    insert into auth.users values ('00000000-0000-0000-0000-000000000071', '{"full_name":"Api One","provider_id":"71"}'),
                                  ('00000000-0000-0000-0000-000000000072', '{"full_name":"Api Two","provider_id":"72"}') on conflict do nothing;
    update profiles set status = 'approved', game_roblox_id = 7100 + right(id::text, 2)::int
      where id in ('00000000-0000-0000-0000-000000000071', '00000000-0000-0000-0000-000000000072');
    insert into token_ledger(user_id, request_id, source, amount)
      select id, 'api-test:start', 'tutor_grant', 50 from profiles
      where id in ('00000000-0000-0000-0000-000000000071', '00000000-0000-0000-0000-000000000072') on conflict do nothing;`);

  // ---------------------------------------------------------------- the secret
  let r = await call({ action: "ping" }, { key: null });
  check(r.status === 401 && r.body.error === "not_allowed", "no key: 401");
  r = await call({ action: "ping" }, { key: KEY.slice(0, -1) + "z" });
  check(r.status === 401, "wrong key: 401");
  r = await call({ action: "ping" }, { key: "short", deps: { keys: ["short"] } });
  check(r.status === 401, "a configured key under 24 characters never works");
  r = await call({ action: "ping" }, { key: NEXT, deps: { keys: [KEY, NEXT] } });
  check(r.status === 200, "the next key works while rotating");
  r = await call({ action: "ping" });
  check(r.status === 200 && r.body.ok === true && r.body.api === 8 && r.body.db === 8, "ping: api 8, database ready", r.body);

  // ---------------------------------------------------------------- validation
  r = await call(null, { raw: "{not json" });
  check(r.status === 400 && r.body.error === "bad_request", "broken JSON: 400");
  r = await call({ action: "sell_tokens", roblox_id: 7171 });
  check(r.status === 400, "unknown action: 400");
  r = await call({ action: "profile", roblox_id: -5 });
  check(r.status === 400, "bad roblox_id: 400");
  r = await call({ action: "minigame_start", match_id: "api-bad-1", mode: "team", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }] });
  check(r.status === 400 && /team/.test(r.body.message), "team game without teams: 400", r.body);
  r = await call({ action: "minigame_start", match_id: "api-bad-2", mode: "1v1", players: [{ roblox_id: 7171 }, { roblox_id: 7171 }] });
  check(r.status === 400 && /once/.test(r.body.message), "the same player twice: 400", r.body);
  r = await call({ action: "minigame_start", match_id: "api-bad-3", mode: "1v1", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }, { roblox_id: 7199 }] });
  check(r.status === 400, "1v1 with three players: 400");

  // ---------------------------------------------------------------- profile, wallet, link, questions
  r = await call({ action: "profile", roblox_id: 7171 });
  check(r.status === 200 && r.body.linked === true && r.body.name === "Api One" && r.body.tokens === 50 && r.body.weeks_enrolled === 0, "profile: linked, tokens, weeks enrolled", r.body);
  r = await call({ action: "profile", roblox_id: 7199 });
  check(r.status === 200 && r.body.linked === false, "profile: not linked");
  r = await call({ action: "wallet", roblox_id: 7171 });
  check(r.body.tokens === 50 && r.body.minigames?.entry === 5 && r.body.minigames?.daily_cap === 30 && r.body.week?.cap === 175, "wallet", r.body);
  r = await call({ action: "link", roblox_id: 7199, code: "NOPE99" });
  check(r.status === 200 && r.body.ok === false && r.body.error === "bad_code" && r.body.message, "link with a wrong code: bad_code", r.body);
  r = await call({ action: "questions", roblox_id: 7171, count: 3 });
  check(r.status === 200 && Array.isArray(r.body) && r.body.length === 3 && "correct" in r.body[0], "questions (with the answer, for the server only)");
  const q = r.body[0] as { id: string; correct: number };
  // v7: a scope of subjects and chapters, only sent on when given
  type Q = { course: string; number: string };
  r = await call({ action: "questions", roblox_id: 7171, count: 5, scope: { subjects: ["business"] } });
  check(r.status === 200 && r.body.length === 5 && (r.body as Q[]).every((x) => x.course === "O Level Business"), "questions: one subject", r.body);
  r = await call({ action: "questions", roblox_id: 7171, count: 20, scope: { chapters: [{ subject: "computer-science", number: "3" }] } });
  check(r.status === 200 && r.body.length === 15 && (r.body as Q[]).every((x) => x.course === "O Level Computer Science" && x.number === "3"),
    "questions: one chapter (all 15 of its questions)", r.body.length);
  r = await call({ action: "questions", roblox_id: 7171, count: 5, scope: { subjects: ["biology"] } });
  check(r.status === 200 && Array.isArray(r.body) && r.body.length === 0, "questions: nothing fits the scope: []", r.body);
  for (const scope of [{ subjects: ["Computer Science"] }, { chapters: [{ subject: "business", number: "1 2" }] }, { subjects: Array(9).fill("business") },
                       { chapters: [{ subject: "business" }] }]) {
    r = await call({ action: "questions", roblox_id: 7171, scope });
    check(r.status === 400, `questions: a bad scope is refused (${JSON.stringify(scope).slice(0, 40)})`);
  }
  let sent: Record<string, unknown> = {};
  const spy = { rpc: async (_fn: string, args: Record<string, unknown>) => { sent = args; return { data: [], error: null }; } };
  await call({ action: "questions", roblox_id: 7171, count: 3, scope: null }, { deps: spy });
  check(!("p_scope" in sent) && sent.p_count === 3, "questions: no scope (or null) is not sent on", sent);
  await call({ action: "questions", roblox_id: 7171, scope: { subjects: ["economics"] } }, { deps: spy });
  check(JSON.stringify(sent.p_scope) === '{"subjects":["economics"],"chapters":[]}', "questions: a scope is sent on with both lists", sent);

  // ---------------------------------------------------------------- a match result pays XP, no coins
  r = await call({ action: "result", roblox_id: 7171, match_id: "api-match-0001", mode: "pvp-1v1", won: true, answers: [{ question_id: q.id, choice: q.correct, ms: 1500 }] });
  check(r.status === 200 && r.body.right === 1 && r.body.xp > 0 && r.body.coins === 0, "result: XP for the right answer, no coins", r.body);
  r = await call({ action: "result", roblox_id: 7171, match_id: "api-match-0001", mode: "pvp-1v1", won: true, answers: [] });
  check(r.body.duplicate === true, "result: the same match pays once");

  // ---------------------------------------------------------------- a mini-game, start to finish
  r = await call({ action: "minigame_start", match_id: "api-mg-0001", mode: "1v1", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }] });
  check(r.status === 200 && r.body.ok && r.body.pot === 10 && r.body.players.every((p: { paid: number }) => p.paid === 5), "minigame_start: both pay 5", r.body);
  r = await call({ action: "minigame_start", match_id: "api-mg-0001", mode: "1v1", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }] });
  check(r.body.duplicate === true && r.body.pot === 10, "minigame_start again: no second charge");
  r = await call({ action: "minigame_finish", match_id: "api-mg-0001", winners: [7172] });
  const two = r.body.players?.find((p: { roblox_id: number }) => p.roblox_id === 7172);
  check(r.status === 200 && r.body.status === "finished" && two?.payout === 10 && two?.tokens === 55, "minigame_finish: the winner takes the pot", r.body);
  r = await call({ action: "minigame_finish", match_id: "api-mg-0001", winners: [7171] });
  check(r.body.duplicate === true, "minigame_finish again: nothing changes");
  r = await call({ action: "minigame_start", match_id: "api-mg-0002", mode: "ffa", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }, { roblox_id: 7199 }] });
  check(r.body.pot === 10 && r.body.players.find((p: { roblox_id: number }) => p.roblox_id === 7199)?.reason === "not_linked", "free-for-all with an unlinked player", r.body);
  r = await call({ action: "minigame_cancel", match_id: "api-mg-0002" });
  check(r.body.ok && r.body.status === "cancelled" && r.body.players.every((p: { paid: number; refund: number }) => p.refund === p.paid), "minigame_cancel refunds", r.body);
  r = await call({ action: "minigame_finish", match_id: "api-mg-9999", winners: [] });
  check(r.status === 200 && r.body.ok === false && r.body.error === "unknown_match", "unknown match");
  r = await call({ action: "wallet", roblox_id: 7172 });
  check(r.body.tokens === 55 && r.body.minigames.won_today === 10, "wallet after the game", r.body);

  // ---------------------------------------------------------------- v3: boost, convert, spend
  psql(`update profiles set coins = 300 where id = '00000000-0000-0000-0000-000000000071'`);
  r = await call({ action: "boost", roblox_id: 7171, stages: 7, pet: "dragon" });
  check(r.status === 200 && r.body.linked === true && r.body.xp_mult === 2.75 && r.body.coin_mult === 1.4375, "boost: complete tycoon + dragon = 2.75x XP, 1.4375x coins", r.body);
  r = await call({ action: "boost", roblox_id: 7171, stages: 2 });
  check(r.status === 200 && r.body.xp_mult === 1.25 && r.body.pet === null, "boost: no pet", r.body);
  r = await call({ action: "boost", roblox_id: 7171, stages: 9, pet: "" });
  check(r.status === 400 && r.body.error === "bad_request", "boost: stages 0-7");
  r = await call({ action: "boost", roblox_id: 7171, stages: 1, pet: "unicorn" });
  check(r.status === 400 && /unknown pet/.test(r.body.message), "boost: unknown pet", r.body);
  r = await call({ action: "boost", roblox_id: 7199, stages: 1, pet: "" });
  check(r.status === 200 && r.body.ok === false && r.body.linked === false && r.body.error === "not_linked" && r.body.message, "boost: not linked", r.body);

  r = await call({ action: "wallet", roblox_id: 7171 });
  const step = r.body.convert?.step;
  check(step > 0 && r.body.convert.rate > 0 && r.body.convert.max >= step, "wallet: what can be converted", r.body);
  r = await call({ action: "convert", roblox_id: 7171, tokens: step, request_id: "cv-api-00000001" });
  check(r.status === 200 && r.body.ok === true && r.body.duplicate === false && r.body.converted?.tokens === step
    && r.body.coins === 300 + r.body.converted.coins && r.body.tokens === 45 - step && r.body.convert?.step === step, "convert: tokens to coins, with both balances", r.body);
  const coins = r.body.coins;
  r = await call({ action: "convert", roblox_id: 7171, tokens: step, request_id: "cv-api-00000001" });
  check(r.body.ok === true && r.body.duplicate === true && r.body.coins === coins, "convert: the same request id converts once", r.body);
  r = await call({ action: "convert", roblox_id: 7171, tokens: step + 1, request_id: "cv-api-00000002" });
  check(r.status === 400 && r.body.error === "bad_request" && /steps of/.test(r.body.message), "convert: steps only", r.body);
  r = await call({ action: "convert", roblox_id: 7199, tokens: step, request_id: "cv-api-00000003" });
  check(r.body.ok === false && r.body.error === "not_linked", "convert: not linked");

  r = await call({ action: "spend", roblox_id: 7171, currency: "coins", amount: 100, item: "pet:owl", request_id: "pet-7171-owl" });
  check(r.status === 200 && r.body.ok === true && r.body.duplicate === false && r.body.coins === coins - 100
    && r.body.spent?.coins === 100 && r.body.spent?.item === "pet:owl", "spend: 100 coins on a pet", r.body);
  r = await call({ action: "spend", roblox_id: 7171, amount: 100, item: "pet:owl", request_id: "pet-7171-owl" });
  check(r.body.ok === true && r.body.duplicate === true && r.body.coins === coins - 100, "spend: the same request id charges once (currency defaults to coins)", r.body);
  r = await call({ action: "spend", roblox_id: 7171, currency: "coins", amount: 4999, item: "tycoon:dome", request_id: "ty-7171-dome" });
  check(r.status === 400 && /not enough coins/.test(r.body.message), "spend: not enough coins", r.body);
  r = await call({ action: "spend", roblox_id: 7171, currency: "tokens", amount: 5, item: "minigame:x", request_id: "mge-x-7171" });
  check(r.status === 400 && r.body.error === "bad_request" && /minigame_start/.test(r.body.message), "spend: tokens only through minigame_start", r.body);
  r = await call({ action: "spend", roblox_id: 7199, amount: 5, item: "pet:owl", request_id: "pet-7199-owl" });
  check(r.body.ok === false && r.body.error === "not_linked", "spend: not linked");

  // ---------------------------------------------------------------- v4: revision speed-ups
  r = await call({ action: "speedup_questions", roblox_id: 7171, count: 3 });
  check(r.status === 200 && r.body.linked === true && r.body.questions?.length === 3
    && r.body.questions.every((x: { kind: string; correct: number; prompt: string }) => x.kind === "bank" && typeof x.correct === "number" && x.prompt), "speedup_questions: 3 questions with answers", r.body);
  const qs = r.body.questions as { id: string; correct: number }[];
  r = await call({ action: "speedup", roblox_id: 7171, build_id: "ty-7171-study_desk", build_seconds: 7200, answers: qs.map((x) => ({ question_id: x.id, choice: x.correct })) });
  check(r.status === 200 && r.body.ok === true && r.body.right === 3 && r.body.cut_seconds === 2160 && r.body.max_cut_seconds === 3600, "speedup: 3 right on a 2-hour build cut 36 minutes", r.body);
  r = await call({ action: "speedup", roblox_id: 7171, build_id: "ty-7171-study_desk", build_seconds: 7200 });
  check(r.status === 200 && r.body.right === 0 && r.body.cut_seconds === 2160, "speedup with no answers: the cut so far", r.body);
  r = await call({ action: "speedup", roblox_id: 7171, build_id: "ty-7171-x", build_seconds: 0 });
  check(r.status === 400 && r.body.error === "bad_request", "speedup: build_seconds 1 or more");
  r = await call({ action: "speedup", roblox_id: 7199, build_id: "ty-7199-x", build_seconds: 60 });
  check(r.body.ok === false && r.body.error === "not_linked", "speedup: not linked");
  r = await call({ action: "speedup_questions", roblox_id: 7199 });
  check(r.status === 200 && r.body.linked === false, "speedup_questions: not linked");

  // ---------------------------------------------------------------- v5: Quiz Battle and the boards
  r = await call({ action: "minigame_start", match_id: "api-qb-0001", mode: "1v1", game: "quiz_battle", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }] });
  check(r.status === 200 && r.body.pot === 10 && r.body.players.every((p: { paid: number }) => p.paid === 5), "Quiz Battle: same 5-token entry", r.body);
  r = await call({ action: "minigame_finish", match_id: "api-qb-0001", winners: [7172] });
  check(r.status === 200 && r.body.players.find((p: { roblox_id: number }) => p.roblox_id === 7172)?.payout === 10, "Quiz Battle: same payout (the pot, under the caps)", r.body);
  r = await call({ action: "minigame_start", match_id: "api-qb-0002", mode: "1v1", game: "Quiz Battle!", players: [{ roblox_id: 7171 }, { roblox_id: 7172 }] });
  check(r.status === 400, "mini-game names are simple ids");
  r = await call({ action: "leaderboard", board: "weekly" });
  check(r.status === 200 && Array.isArray(r.body.rows) && r.body.me === null && r.body.resets_at, "leaderboard: weekly board", r.body);
  r = await call({ action: "leaderboard", board: "alltime", limit: 5, roblox_id: 7171 });
  check(r.status === 200 && r.body.rows.length <= 5 && r.body.me?.on_board === true && typeof r.body.rows[0]?.level === "number"
    && r.body.rows.every((x: object) => "roblox_id" in x && !("name" in x)), "leaderboard: all-time with my place, never a website name", r.body);
  r = await call({ action: "leaderboard", board: "monthly" });
  check(r.status === 400, "leaderboard: alltime or weekly only");
  r = await call({ action: "track", roblox_id: 7171 });
  check(r.status === 400, "track is gone in v6 (profile.track)");
  r = await call({ action: "tycoon_complete", roblox_id: 7171 });
  check(r.status === 400, "tycoon_complete is gone in v6 (milestone)");

  // ---------------------------------------------------------------- v6: profile fields and theme
  const hex = /^#[0-9A-F]{6}$/;
  psql(`update profiles set theme = 'retro', theme_mode = 'dark', tier = 'O' where id = '00000000-0000-0000-0000-000000000071'`);
  r = await call({ action: "profile", roblox_id: 7171 });
  check(r.body.theme?.name === "Retro (dark)" && ["background", "surface", "accent", "text"].every((k) => hex.test(r.body.theme[k])) && !("theme_mode" in r.body),
    "profile: the site theme as #RRGGBB colours", r.body);
  check(typeof r.body.week_xp === "number" && typeof r.body.alltime_xp === "number" && r.body.days_enrolled === 0 && r.body.week_resets_at
    && r.body.track?.name === "standard" && r.body.track.on_leaderboards === true && Array.isArray(r.body.milestones), "profile: week_xp, track and milestones", r.body);
  psql(`update profiles set theme = 'gamer', theme_mode = 'dark' where id = '00000000-0000-0000-0000-000000000071'`);
  r = await call({ action: "profile", roblox_id: 7171 });
  check(r.body.theme?.name === "Dark Gamer" && r.body.theme.background === "#090911" && r.body.theme.accent === "#FF4655", "profile: Dark Gamer theme", r.body);
  psql(`update profiles set theme = 'bloxy', theme_mode = 'light' where id = '00000000-0000-0000-0000-000000000071'`);

  // ---------------------------------------------------------------- v6: milestones
  r = await call({ action: "milestone", roblox_id: 7171, milestone: "tycoon_complete", request_id: "ms-7171-tycoon_complete" });
  check(r.status === 200 && r.body.ok === true && r.body.duplicate === false && r.body.xp === 250 && r.body.coins === 50
    && r.body.title === "Academy Architect" && r.body.items?.length === 3, "milestone: tycoon complete pays 250 XP and 50 coins, with the title and cosmetics", r.body);
  r = await call({ action: "milestone", roblox_id: 7171, milestone: "tycoon_complete", request_id: "ms-7171-tycoon_complete" });
  check(r.body.ok === true && r.body.duplicate === true && r.body.xp === 250, "milestone again: duplicate, pays nothing more", r.body);
  r = await call({ action: "milestone", roblox_id: 7171, milestone: "as_one_year", request_id: "ms-7171-as_one_year" });
  check(r.status === 200 && r.body.ok === false && r.body.error === "not_eligible" && r.body.message, "milestone: as_one_year only for AS students", r.body);
  r = await call({ action: "milestone", roblox_id: 7171, milestone: "headmaster" });
  check(r.status === 400, "milestone: unknown name");
  r = await call({ action: "milestone", roblox_id: 7199, milestone: "tycoon_complete" });
  check(r.body.ok === false && r.body.error === "not_linked", "milestone: not linked");
  r = await call({ action: "profile", roblox_id: 7171 });
  check(r.body.milestones?.[0]?.key === "tycoon_complete" && r.body.title === "Academy Architect", "profile: the milestone is listed and its title worn", r.body);

  // ---------------------------------------------------------------- v6: quiz answers
  const qa = { action: "quiz_answers", roblox_id: 7172, match_id: "api-qa-0001", game: "obby",
    answers: [{ question_id: qs[0].id, choice: qs[0].correct, ms: 2100 }, { question_id: qs[1].id, choice: (qs[1].correct + 1) % 2, ms: 900 }] };
  r = await call(qa);
  check(r.status === 200 && r.body.linked === true && r.body.right === 1 && r.body.wrong === 1 && r.body.xp === 5 && r.body.duplicate === false,
    "quiz_answers: 5 XP for the right one, the wrong one to Fix my mistakes", r.body);
  r = await call(qa);
  check(r.body.duplicate === true && r.body.xp === 0, "quiz_answers: a retry pays nothing", r.body);
  r = await call({ action: "quiz_answers", roblox_id: 7199, match_id: "api-qa-0002", answers: [] });
  check(r.status === 200 && r.body.linked === false, "quiz_answers: not linked");
  r = await call({ action: "quiz_answers", roblox_id: 7172, match_id: "api-qa-0003", answers: Array.from({ length: 61 }, () => ({ question_id: qs[0].id, choice: 0 })) });
  check(r.status === 400, "quiz_answers: at most 60 answers");

  // ---------------------------------------------------------------- v6: Duel Arena
  const duel = { action: "duel_result", match_id: "api-duel-0001", players: [{ roblox_id: 7171, right: 5, health_left: 80, won: true }, { roblox_id: 7172, right: 3, health_left: 0, won: false }] };
  r = await call(duel);
  check(r.status === 200 && r.body.ok === true && r.body.duplicate === false && r.body.players[0].result === "win" && r.body.players[0].xp === 20
    && r.body.players[1].result === "loss" && r.body.players[1].xp === 0, "duel_result: 20 XP for the win, nothing for the loss", r.body);
  r = await call(duel);
  check(r.body.ok === true && r.body.duplicate === true && r.body.players[0].xp === 20, "duel_result: the same match counts once", r.body);
  r = await call({ action: "duel_result", match_id: "api-duel-0002", players: [{ roblox_id: 7171 }, { roblox_id: 7171 }] });
  check(r.status === 400 && /two different/.test(r.body.message), "duel_result: two different players", r.body);
  r = await call({ action: "duel_result", match_id: "api-duel-0002", players: [{ roblox_id: 7171, won: true }, { roblox_id: 7172, won: true }] });
  check(r.status === 400 && /only one/.test(r.body.message), "duel_result: one winner at most", r.body);
  r = await call({ action: "duel_result", match_id: "api-duel-0002", players: [{ roblox_id: 7171 }] });
  check(r.status === 400, "duel_result: exactly two players");
  r = await call({ action: "duel_result", match_id: "api-duel-0003", players: [{ roblox_id: 7171 }, { roblox_id: 7199 }] });
  check(r.body.ok === true && r.body.players[0].result === "draw" && r.body.players[0].xp === 10 && r.body.players[1].linked === false,
    "duel_result: a draw against a player who isn't linked", r.body);

  // ---------------------------------------------------------------- v6: notes for the book
  psql(`insert into study_notes(student_id, topic, body, from_tutor) values ('00000000-0000-0000-0000-000000000071', 'Physics', 'Speed = distance / time', false)`);
  r = await call({ action: "notes", roblox_id: 7171, count: 5 });
  type Note = { id: string; topic: string | null; text: string; from_tutor: boolean };
  const mine = (r.body.notes as Note[] | undefined)?.find((x) => x.text === "Speed = distance / time");
  check(r.status === 200 && r.body.linked === true && mine?.topic === "Physics" && mine.from_tutor === false
    && (r.body.notes as Note[]).every((x) => x.id && x.text.length <= 140 && typeof x.from_tutor === "boolean" && "subject" in x && Object.keys(x).length === 5),
    "notes: the student's own and the tutor's shared ones, id/topic/text/from_tutor/subject only", r.body);
  r = await call({ action: "notes", roblox_id: 7171, count: 25 });
  check(r.status === 400, "notes: count 1-20");
  r = await call({ action: "notes", roblox_id: 7199 });
  check(r.status === 200 && r.body.linked === false, "notes: not linked");
  // v8: each note says its subject, and a subject keeps only its notes
  psql(`insert into study_notes(student_id, course_id, body, from_tutor) select '00000000-0000-0000-0000-000000000071', id, 'Profit = revenue - costs', false from courses where slug = 'o-business'`);
  r = await call({ action: "notes", roblox_id: 7171, count: 20, subject: "business" });
  check(r.status === 200 && r.body.notes?.length === 1 && r.body.notes[0].subject === "business" && r.body.notes[0].topic === "Business",
    "notes: one subject's notes, with the subject", r.body);
  r = await call({ action: "notes", roblox_id: 7171, count: 20 });
  check(mine && (r.body.notes as (Note & { subject: string | null })[]).find((x) => x.text === "Speed = distance / time")?.subject === null,
    "notes: a note with no course has subject null", r.body);
  r = await call({ action: "notes", roblox_id: 7171, subject: "Business" });
  check(r.status === 400, "notes: a bad subject key: 400");
  await call({ action: "notes", roblox_id: 7171 }, { deps: spy });
  check(!("p_subject" in sent), "notes: no subject is not sent on", sent);

  // ---------------------------------------------------------------- v8: the study desk's homework list
  psql(`insert into assignments(id, course_id, title, kind, due_at, xp_reward) select '00000000-0000-0000-0000-00000000a771', id, 'Api homework', 'worksheet', now() - interval '20 days', 90
          from courses where slug = 'o-business' on conflict do nothing`);
  r = await call({ action: "homework", roblox_id: 7171 });
  type Hw = { id: string; title: string; kind: string; subject: string; course: string; due_at: string | null; xp: number };
  const hw = r.body.homework as Hw[] | undefined;
  const dues = (hw || []).map((x) => (x.due_at ? Date.parse(x.due_at) : Infinity));
  check(r.status === 200 && r.body.linked === true && hw && hw.length >= 1 && hw.length <= 20
    && hw.every((x) => Object.keys(x).sort().join() === "course,due_at,id,kind,subject,title,xp") && dues.every((d, i) => i === 0 || dues[i - 1] <= d)
    && hw[0].title === "Api homework" && hw[0].kind === "worksheet" && hw[0].subject === "business" && hw[0].course === "O Level Business" && hw[0].xp === 90,
    "homework: still to hand in, soonest first, at most 20, these fields only", r.body);
  psql(`insert into submissions(assignment_id, user_id, text_answer) values ('00000000-0000-0000-0000-00000000a771', '00000000-0000-0000-0000-000000000071', 'done')`);
  r = await call({ action: "homework", roblox_id: 7171 });
  check(r.status === 200 && !(r.body.homework as Hw[]).some((x) => x.title === "Api homework"), "homework: handed in drops off the list", r.body);
  r = await call({ action: "homework", roblox_id: 7199 });
  check(r.status === 200 && r.body.linked === false, "homework: not linked");
  r = await call({ action: "homework" });
  check(r.status === 400, "homework: needs roblox_id");

  // ---------------------------------------------------------------- tutor events (0048): exam week double XP, the live quiz
  psql(`update site_settings set double_xp = false, live_quiz_at = null where id = 1`);
  r = await call({ action: "events" });
  check(r.status === 200 && r.body.ok === true && r.body.events?.double_xp === false && r.body.events?.live_quiz_at === null
    && Object.keys(r.body.events).length === 2 && !Number.isNaN(Date.parse(r.body.time)), "events: both off, with the website's clock", r.body);
  psql(`update site_settings set double_xp = true, live_quiz_at = date_trunc('second', now()) where id = 1`);
  r = await call({ action: "events" });
  check(r.body.events?.double_xp === true && Math.abs(Date.parse(r.body.events?.live_quiz_at) - Date.parse(r.body.time)) < 10_000,
    "events: double XP on, a live quiz that just started", r.body);
  psql(`update site_settings set live_quiz_at = now() - interval '11 minutes' where id = 1`);
  r = await call({ action: "events" });
  check(r.body.events?.double_xp === true && r.body.events?.live_quiz_at === null, "events: a live quiz is over after 10 minutes", r.body);
  psql(`update site_settings set double_xp = false, live_quiz_at = null where id = 1`);
  r = await call({ action: "events" }, { deps: { limit: (k, max) => !(k === "game-events" && max === 120) } });
  check(r.status === 429, "events: 120 a minute, in a bucket of their own");

  // ---------------------------------------------------------------- limits and missing SQL
  r = await call({ action: "link", roblox_id: 7199, code: "NOPE99" }, { deps: { limit: (k) => !k.startsWith("game-link:") } });
  check(r.status === 429 && r.body.error === "rate_limited", "link tries are limited");
  r = await call({ action: "wallet", roblox_id: 7171 }, { deps: { limit: () => false } });
  check(r.status === 429, "calls are limited");
  r = await call({ action: "wallet", roblox_id: 7171 }, { deps: { rpc: async () => ({ data: null, error: { message: "Could not find the function public.game_wallet(p_roblox) in the schema cache", code: "PGRST202" } }) } });
  check(r.status === 503 && r.body.error === "sql_update_needed", "before the SQL update: 503");
  r = await call({ action: "wallet", roblox_id: 7171 }, { deps: { rpc: async () => ({ data: null, error: { message: "connection reset", code: "08006" } }) } });
  check(r.status === 500 && r.body.error === "database_error" && !/connection/.test(JSON.stringify(r.body)), "database trouble: 500 without details");
  console.log(`game api: ${n} checks`);
}

main().catch((e) => { console.log("FAIL:", e); process.exit(1); });
