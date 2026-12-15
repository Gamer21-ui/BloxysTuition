// 🎯 Bounty rules (must match bounty_settle in the database).
/** What you get for ending someone's streak: +2.5% XP per streak win (max 50%) and 250 coins per 5 wins. */
export const bountyOf = (streak: number) => ({ pct: Math.min(streak * 2.5, 50), coins: Math.floor(streak / 5) * 250 });
/** The streaker's own bonus on each win while on 3+: +2% XP per streak win (max 20%). */
export const hotPct = (streak: number) => (streak >= 3 ? Math.min(streak * 2, 20) : 0);
export const WANTED_AT = 3;

/** Claim rules kept in economy_rules (database update 0040): the owner's loss and the anti-farming pause. */
export type ClaimRules = { lossPct: number; perOwner: number; pauseDays: number };
export const CLAIM_RULE_KEYS = ["bounty_owner_loss_percent", "bounty_claims_per_owner", "bounty_claim_pause_days"] as const;

/** economy_rules rows -> ClaimRules, or null until the update is installed. */
export function claimRules(rows: { key: string; value: number | string }[] | null | undefined): ClaimRules | null {
  const v = (k: string) => { const r = rows?.find((x) => x.key === k); return r ? Number(r.value) : NaN; };
  const out = { lossPct: v(CLAIM_RULE_KEYS[0]), perOwner: v(CLAIM_RULE_KEYS[1]), pauseDays: v(CLAIM_RULE_KEYS[2]) };
  return Object.values(out).every(Number.isFinite) ? out : null;
}

/** "half" / "30%" */
export const lossText = (pct: number) => (pct === 50 ? "half" : `${pct}%`);
/** "2 weeks" / "10 days" */
export const pauseText = (days: number) => (days % 7 === 0 ? `${days / 7} week${days === 7 ? "" : "s"}` : `${days} day${days === 1 ? "" : "s"}`);
