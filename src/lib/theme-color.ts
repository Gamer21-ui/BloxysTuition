/** Colour for the phone's status bar / browser bar: matches the page background of each theme, never the bright brand green. */
const COLORS: Record<string, { light: string; dark: string }> = {
  bloxy: { light: "#eff7ff", dark: "#131f24" },
  gamer: { light: "#090911", dark: "#090911" },   // gamer is always dark
  retro: { light: "#d8d8d8", dark: "#1e1e22" },
};
export function themeColor(theme?: string | null, mode?: string | null) {
  const c = COLORS[theme || "bloxy"] || COLORS.bloxy;
  return mode === "dark" ? c.dark : c.light;
}
/** keep the bar in step when someone switches theme without reloading */
export function applyThemeColor(theme?: string | null, mode?: string | null) {
  if (typeof document === "undefined") return;
  document.querySelectorAll('meta[name="theme-color"]').forEach((m) => m.setAttribute("content", themeColor(theme, mode)));
}

/** The rest of each theme for the Roblox game's GUI (globals.css): panels, the main button colour and text. */
const GAME_COLORS: Record<string, { light: [string, string, string]; dark: [string, string, string]; name: string }> = {
  //            surface     primary     ink          (light)      surface     primary     ink         (dark)
  bloxy: { name: "Bloxy", light: ["#ffffff", "#58cc02", "#1e293b"], dark: ["#202f36", "#58cc02", "#f1f7fa"] },
  gamer: { name: "Dark Gamer", light: ["#11111f", "#ff4655", "#e9ebff"], dark: ["#11111f", "#ff4655", "#e9ebff"] },
  retro: { name: "Retro", light: ["#ffffff", "#0d69ac", "#141414"], dark: ["#303036", "#348ed6", "#ebebeb"] },
};
export type GameTheme = { name: string; background: string; surface: string; accent: string; text: string };
/** profile.theme for the game: the student's site theme as "#RRGGBB" colours, or null for a theme it doesn't know */
export function gameTheme(theme?: string | null, mode?: string | null): GameTheme | null {
  const g = theme ? GAME_COLORS[theme] : undefined;
  if (!g) return null;
  const dark = mode === "dark" && theme !== "gamer";
  const [surface, accent, text] = dark ? g.dark : g.light;
  const up = (s: string) => s.toUpperCase();
  return { name: g.name + (dark ? " (dark)" : ""), background: up(themeColor(theme, mode)), surface: up(surface), accent: up(accent), text: up(text) };
}
