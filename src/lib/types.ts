export type Tier = "O" | "AS" | "A";
export type PubStatus = "draft" | "locked" | "scheduled" | "published";

export interface Profile {
  id: string;
  discord_id: string | null;
  discord_username: string | null;
  display_name: string;
  discord_avatar_url: string | null;
  role: "student" | "tutor";
  status: "pending" | "approved" | "suspended";
  tier: Tier;
  subjects: string[] | null;
  tutorial_version?: number;
  rating?: number;
  ranked_played?: number;
  ranked_wins?: number;
  prestige?: number;
  lifetime_xp?: number;
  special?: boolean;
  contact: string | null;
  parent_name: string | null;
  parent_contact: string | null;
  roblox_username: string | null;
  roblox_user_id: number | null;
  roblox_headshot_url: string | null;
  avatar_mode: "discord" | "roblox" | "blocky" | "both";
  blocky: BlockyConfig;
  title: string | null;
  theme: "bloxy" | "gamer" | "retro";
  /** light/dark copy for the Roblox game (database update 0045; the site itself reads the fb_mode cookie) */
  theme_mode?: "light" | "dark";
  xp: number;
  coins: number;
  streak: number;
  best_streak: number;
  last_study_date: string | null;
  announced_level: number;
  name_style: string | null;
  frame: string | null;
  streak_freezes: number;
  game_roblox_id?: number | null;
  game_linked_at?: string | null;
  created_at: string;
}

export interface BlockyConfig {
  skin?: string;
  shirt?: string;
  pants?: string;
  face?: "smile" | "cool" | "wink" | "grin" | "focused";
  hat?: "none" | "cap" | "crown" | "tophat" | "headphones" | "halo" | "viking" | "wizard" | "cowboy" | "beanie" | "party" | "chef" | "ninja" | "owner_crown"
    | "fedora" | "horns" | "frost_crown" | "neon_phones" | "bunny" | "mushroom" | "tricorn" | "kabuto" | "astronaut";
  face_acc?: "none" | "shades" | "nerd" | "eyepatch" | "monocle" | "laser_visor"
    | "warden_helm" | "anvilstar_visor" | "riftwalker_cowl" | "tidebreaker_mask" | "voltfox_mask" | "bytefire_visor" | "gearjack_goggles" | "paperstorm_mask";
  back?: "none" | "angel_wings" | "demon_wings" | "butterfly" | "cape" | "blade" | "jetpack" | "shadow_aura"
    | "warden_cloak" | "anvilstar_mantle" | "riftwalker_portal" | "tidebreaker_cape";
  /** Doomsday Heroes suits (drawn over the shirt and trousers) */
  suit?: "none" | "warden_armour" | "anvilstar_suit" | "riftwalker_suit" | "tidebreaker_suit" | "voltfox_suit" | "bytefire_suit" | "gearjack_suit" | "paperstorm_suit";
  pattern?: "none" | "stars" | "checker" | "stripes" | "grass" | "galaxy" | "owner";
  bg?: string;
}

export interface Card {
  id: string;
  display_name: string;
  avatar_mode: Profile["avatar_mode"];
  discord_avatar_url: string | null;
  roblox_headshot_url: string | null;
  blocky: BlockyConfig;
  title: string | null;
  level: number;
  name_style?: string | null;
  frame?: string | null;
  rating?: number;
  ranked_played?: number;
  prestige?: number;
}
