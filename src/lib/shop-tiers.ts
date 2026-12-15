/** Website shop price tiers (decided rules, phase 2). The database enforces the same ranges (shop_items_price_tier). */
export const PRICE_TIER: Record<string, readonly [number, number]> = {
  common: [120, 250], rare: [250, 450], epic: [450, 800], legendary: [1000, 1300],
};
/** Legendary cosmetics are level-locked at this level or higher. */
export const LEGENDARY_MIN_LEVEL = 10;

type Item = { kind: string; rarity: string; tutor_only?: boolean | null; reward_only?: boolean | null };

/** The price range an item must stay in, or null when it has no tier (owner exclusives, rewards, power-ups). */
export function priceRange(it: Item): readonly [number, number] | null {
  if (it.tutor_only || it.reward_only || it.kind === "streak_freeze" || it.kind === "powerup") return null;
  return PRICE_TIER[it.rarity] ?? null;
}

/** Lowest level lock allowed for the item (legendary cosmetics: 10). */
export const minLevelFor = (it: Item) => (priceRange(it) && it.rarity === "legendary" ? LEGENDARY_MIN_LEVEL : 1);
