import { createAdminClient } from "@/lib/supabase/admin";
import { rateLimit } from "@/lib/ratelimit";
import { handleGame } from "@/lib/game-api";

/**
 * The Roblox game server's door into the website. Contract: docs/ROBLOX-API.md; logic: src/lib/game-api.ts.
 * ROBLOX_GAME_KEY is the shared secret; set ROBLOX_GAME_KEY_NEXT as well while changing it, so both work.
 */
export async function POST(req: Request) {
  return handleGame(req, {
    rpc: (fn, args) => createAdminClient().rpc(fn, args),
    keys: [process.env.ROBLOX_GAME_KEY, process.env.ROBLOX_GAME_KEY_NEXT],
    limit: rateLimit,
  });
}
