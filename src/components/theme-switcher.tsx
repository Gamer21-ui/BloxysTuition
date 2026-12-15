"use client";
import { useEffect, useState } from "react";
import { Moon, Sun } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { THEMES, type ThemeId } from "@/lib/brand";
import { cn } from "@/lib/utils";
import { applyThemeColor } from "@/lib/theme-color";

function setCookie(name: string, value: string) {
  document.cookie = `${name}=${value}; path=/; max-age=31536000; samesite=lax`;
}

/** light/dark lives in a cookie; the profile keeps a copy so the Roblox game can follow it (an error before database update 0045: ignored) */
async function saveMode(userId: string, m: string) {
  await createClient().from("profiles").update({ theme_mode: m === "dark" ? "dark" : "light" }).eq("id", userId);
}

export function ThemeSwitcher({ userId, initial, savedMode }: { userId: string; initial: ThemeId; savedMode?: string | null }) {
  const [theme, setTheme] = useState<ThemeId>(initial);
  const [mode, setMode] = useState(() => (typeof document !== "undefined" ? document.documentElement.dataset.mode : "light") || "light");
  // the profile's copy is behind (dark mode picked before it was saved): catch it up once
  useEffect(() => {
    const m = document.documentElement.dataset.mode === "dark" ? "dark" : "light";
    if (savedMode && savedMode !== m) void saveMode(userId, m);
  }, [userId, savedMode]);

  async function pick(t: ThemeId) {
    setTheme(t);
    document.documentElement.dataset.theme = t;
    setCookie("fb_theme", t);
    applyThemeColor(t, document.documentElement.dataset.mode);
    await createClient().from("profiles").update({ theme: t }).eq("id", userId);
  }
  async function toggleMode() {
    const m = mode === "dark" ? "light" : "dark";
    setMode(m);
    document.documentElement.dataset.mode = m;
    setCookie("fb_mode", m);
    applyThemeColor(document.documentElement.dataset.theme, m);
    await saveMode(userId, m);
  }

  return (
    <div className="space-y-3">
      <div className="grid gap-3 sm:grid-cols-3">
        {THEMES.map((t) => (
          <button
            key={t.id}
            onClick={() => pick(t.id)}
            className={cn("card text-left transition hover:-translate-y-0.5", theme === t.id && "ring-4 ring-accent")}
            data-theme={t.id}
            aria-pressed={theme === t.id}
          >
            <div className="font-display text-lg">{t.label}</div>
            <div className="text-sm text-muted">{t.hint}</div>
            <div className="mt-3 flex gap-1.5">
              {["primary", "accent", "xp", "bad"].map((c) => (
                <span key={c} className="h-5 w-5 border-2 border-line" style={{ background: `rgb(var(--${c}))`, borderRadius: "var(--radius)" }} />
              ))}
            </div>
          </button>
        ))}
      </div>
      {(theme === "bloxy" || theme === "retro") && (
        <button className="btn btn-ghost btn-sm" onClick={toggleMode}>
          {mode === "dark" ? <Sun size={16} /> : <Moon size={16} />} {mode === "dark" ? "Light mode" : "Dark mode"}
        </button>
      )}
    </div>
  );
}
