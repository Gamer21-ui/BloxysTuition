// Holiday dates (src/lib/holiday.ts): each change happens at midnight Mauritius time (run by scripts/dev/test.sh).
import { countdown, doubleXpName, holidayAt } from "../../src/lib/holiday";
let fails = 0, n = 0;
const ok = (c: boolean, m: string) => { n++; if (!c) { fails++; console.log("FAIL", m); } };
const at = (iso: string) => holidayAt(Date.parse(iso));
const phase = (iso: string) => at(iso)?.phase ?? null;

ok(phase("2026-12-23T19:59:59Z") === null, "23 Dec 23:59:59: nothing yet");
ok(phase("2026-12-23T20:00:00Z") === "christmas" && at("2026-12-23T20:00:00Z")?.year === 2027, "24 Dec 00:00: Christmas, 2027 next");
ok(phase("2026-12-26T19:59:59Z") === "christmas", "26 Dec 23:59:59: still Christmas");
ok(phase("2026-12-26T20:00:00Z") === "newyear", "27 Dec 00:00: New Year countdown");
ok(phase("2026-12-31T19:59:59Z") === "newyear" && at("2026-12-31T19:59:59Z")?.newYearAt === Date.parse("2026-12-31T20:00:00Z"),
  "31 Dec 23:59:59: countdown to 1 Jan 00:00 Mauritius time (20:00 UTC)");
ok(phase("2026-12-31T20:00:00Z") === "happy" && at("2026-12-31T20:00:00Z")?.year === 2027, "1 Jan 00:00: Happy 2027");
ok(phase("2027-01-02T19:59:59Z") === "happy", "2 Jan 23:59:59: still Happy New Year");
ok(phase("2027-01-02T20:00:00Z") === null && phase("2027-06-15T12:00:00Z") === null, "3 Jan 00:00 and June: nothing");
ok(at("2027-12-25T12:00:00Z")?.year === 2028 && phase("2028-01-01T00:00:00Z") === "happy", "next year too: 2028");
ok(doubleXpName(at("2026-12-25T08:00:00Z")) === "Christmas double XP" && doubleXpName(at("2026-12-30T08:00:00Z")) === "New Year double XP"
  && doubleXpName(at("2027-01-01T08:00:00Z")) === "New Year double XP" && doubleXpName(null) === "Double XP", "double XP names");
ok(countdown(6 * 86_400_000 + 4 * 3_600_000 + 59_000) === "6d 4h" && countdown(4 * 3_600_000 + 5 * 60_000) === "4h 05m"
  && countdown(189_000) === "3m 09s" && countdown(-5) === "0m 00s", "countdown text");

console.log(`holiday: ${n} checks, ${fails} failures`); process.exit(fails ? 1 : 0);
