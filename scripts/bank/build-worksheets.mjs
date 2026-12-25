// Turns the question bank into ready-to-upload worksheets, one set per chapter:
//   content/worksheets/<course>/chN-quick-notes.md  -> student notes (upload as a Library resource)
//   content/worksheets/<course>/chN-questions.md    -> student question sheet with answer lines (homework question file)
//   content/worksheets/<course>/chN-answers.md      -> answer scheme: mark points + model answer (homework "Mark scheme", released after the deadline)
//   content/worksheets/<course>/chN-games.md        -> game plans, for Fun only (never upload)
// Then scripts/bank/build-pdfs.sh turns the first three into PDFs.
// Run: node scripts/bank/build-worksheets.mjs
import { mkdirSync, readdirSync, writeFileSync } from "node:fs";
import styles from "./answer-styles.mjs";
import papers from "./past-papers.mjs";
import { COURSES as O } from "../seed-data.mjs";
import aEco from "../alevel/economics.mjs";
import aBus from "../alevel/business.mjs";
import aCS from "../alevel/computer-science.mjs";
import aBio from "../alevel/biology.mjs";

const COURSE = Object.fromEntries([...O, ...aEco, ...aBus, ...aCS, ...aBio].map((c) => [c.slug, c]));
const here = new URL(".", import.meta.url);
const outRoot = new URL("../../content/worksheets/", import.meta.url);
const skip = ["answer-styles.mjs", "past-papers.mjs", "build-worksheets.mjs"];
const files = readdirSync(here).filter((f) => f.endsWith(".mjs") && !skip.includes(f));
// answer lines: about 1.5 lines per mark, programming / long answers get more room
const lines = (x) => Math.min(40, Math.max(2, Math.round(x.marks * (/write|algorithm|program|pseudocode/i.test(x.cmd + x.q) ? 2.5 : 1.6))));
// Markdown needs a blank line before a table or list; the bank text often has none, so add it (not inside code fences).
const kindOf = (l) => (/^\s*\|/.test(l) ? "table" : /^\s*([-*]|\d+[.)])\s/.test(l) ? "list" : l.trim() === "" ? "blank" : "text");
function md(s) {
  if (!s) return s;
  const out = []; let fence = false, prev = "blank";
  for (const l of String(s).split("\n")) {
    if (/^\s*(~~~|\x60\x60\x60)/.test(l)) { if (!fence && prev !== "blank") out.push(""); fence = !fence; out.push(l); prev = fence ? "code" : "text"; continue; }
    if (fence || /^ {4}/.test(l) && prev === "code") { out.push(l); continue; }
    const k = kindOf(l);
    if ((k === "table" || k === "list") && prev !== k && prev !== "blank") out.push("");
    if (k === "text" && prev === "table") out.push("");
    out.push(l); prev = k;
  }
  return out.join("\n");
}
const quote = (s) => md(s).split("\n").map((l) => "> " + l).join("\n");
const list = (arr) => arr.map((s) => `- ${s}`).join("\n");
let count = 0;
const index = [];
for (const f of files) {
  let banks = (await import(new URL(f, here))).default;
  if (!Array.isArray(banks)) banks = [banks];
  for (const bank of banks) {
    const course = COURSE[bank.course];
    if (!course) throw new Error("unknown course " + bank.course);
    const dir = new URL(bank.course + "/", outRoot);
    mkdirSync(dir, { recursive: true });
    const st = styles[bank.style];
    for (const [n, ch] of Object.entries(bank.chapters)) {
      const chTitle = course.chapters.find((c) => c.n === n)?.t || "";
      const head = `${course.title} (${course.code}) · Chapter ${n}: ${chTitle}`;
      const total = ch.questions.reduce((s, x) => s + x.marks, 0);
      const qs = [`# Practice questions`, `**${head}**`, "", `Name: ______________________   Date: ____________   Score: ______ / ${total}`, "",
        `Answer every question. The marks for each question are in [brackets]: use them to judge how much to write.`, ""];
      const ans = [`# Answer scheme`, `**${head}**`, "", `**How to answer (${st.name}):** ${st.rule}`, "", st.steps.map((s, i) => `${i + 1}. ${s}`).join("\n"), "", `*Tip:* ${st.tip}`, ""];
      let lastStem = null;
      ch.questions.forEach((x, i) => {
        if (x.stem && x.stem !== lastStem) qs.push(quote(x.stem), "");
        lastStem = x.stem;
        qs.push(`**${i + 1}.** ${md(x.q)} **[${x.marks}]**`, "", ...Array(lines(x)).fill("\\_".repeat(78) + "\n"), "");
        ans.push(`## ${i + 1}. ${x.cmd} [${x.marks} marks]`, `*${x.paper} style, syllabus ${x.part}*`, "");
        if (x.stem) ans.push(quote(x.stem), "");
        ans.push(md(x.q), "", "**Mark points**", "", list(x.scheme), "", "**Model answer**", "", md(x.model), "");
      });
      const link = papers[bank.course];
      if (link) qs.push("---", `Want more? Real Cambridge past papers and mark schemes: ${link}`);
      writeFileSync(new URL(`ch${n}-questions.md`, dir), qs.join("\n"));
      writeFileSync(new URL(`ch${n}-answers.md`, dir), ans.join("\n"));
      writeFileSync(new URL(`ch${n}-quick-notes.md`, dir), `# Quick notes\n**${head}**\n\n${md(ch.quick)}\n`);
      writeFileSync(new URL(`ch${n}-games.md`, dir), [`# Game plans (tutor only)`, `**${head}**`, "", ...(ch.games || []).flatMap((g) => [`## ${g.name}`, `**Idea:** ${g.idea}`, "", `**How it plays:** ${g.how}`, "", `**Teaches:** ${g.teaches}`, ""])].join("\n"));
      index.push(`${bank.course}\tch${n}\t${course.title}\tChapter ${n}: ${chTitle}\t${ch.questions.length} questions\t${total} marks`);
      count++;
    }
  }
}
writeFileSync(new URL("index.tsv", outRoot), index.join("\n") + "\n");
console.log(`[OK] ${count} chapters written to content/worksheets/`);
