// Print one SELECT the tutor can paste in Supabase to see which updates are installed (true/false per update).
// Usage: node scripts/dev/check-query.mjs [how many recent, default all]
import { readFileSync } from "node:fs";
const all = Object.entries(JSON.parse(readFileSync("supabase/updates/checks.json", "utf8")));
const n = +(process.argv[2] || all.length);
console.log("select\n" + all.slice(-n).map(([k, v]) => `  (${v}) as "${k}"`).join(",\n") + ";");
