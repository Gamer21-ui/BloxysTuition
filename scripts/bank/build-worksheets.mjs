// Turns the question bank into printable Markdown worksheets, one pair per chapter:
//   content/worksheets/<course>/ch<N>-questions.md   (give to students)
//   content/worksheets/<course>/ch<N>-answers.md     (answer scheme: mark points + model answer)
//   content/worksheets/<course>/ch<N>-games.md       (game plans, for Fun only)
// Run: node scripts/bank/build-worksheets.mjs
import { mkdirSync, readdirSync, writeFileSync } from "node:fs";
import styles from "./answer-styles.mjs";
import papers from "./past-papers.mjs";

const here = new URL(".", import.meta.url);
const outRoot = new URL("../../content/worksheets/", import.meta.url);
const files = readdirSync(here).filter((f) => f.endsWith(".mjs") && !["answer-styles.mjs", "past-papers.mjs", "build-worksheets.mjs"].includes(f));
let count = 0;
for (const f of files) {
  let banks = (await import(new URL(f, here))).default;
  if (!Array.isArray(banks)) banks = [banks];
  for (const bank of banks) {
    const dir = new URL(bank.course + "/", outRoot);
    mkdirSync(dir, { recursive: true });
    const st = styles[bank.style];
    for (const [n, ch] of Object.entries(bank.chapters)) {
      const total = ch.questions.reduce((s, x) => s + x.marks, 0);
      const qs = [`# ${bank.course} chapter ${n}: practice questions`, `Total: ${total} marks. Answer every part. Marks for each part are in [brackets].`, ""];
      const ans = [`# ${bank.course} chapter ${n}: answer scheme`, `**How to answer (${st.name}):** ${st.rule}`, ...st.steps.map((s, i) => `${i + 1}. ${s}`), ""];
      let lastStem = null;
      ch.questions.forEach((x, i) => {
        if (x.stem && x.stem !== lastStem) qs.push(`> ${x.stem.replace(/\n/g, "\n> ")}`, "");
        lastStem = x.stem;
        qs.push(`**${i + 1}.** ${x.q} **[${x.marks}]**`, "");
        ans.push(`## ${i + 1}. ${x.cmd} [${x.marks}] (${x.paper}, ${x.part})`, x.q, "", "**Mark points**", ...x.scheme.map((s) => `- ${s}`), "", "**Model answer**", x.model, "");
      });
      if (papers[bank.course]) qs.push("---", `Real past papers and mark schemes: ${papers[bank.course]}`);
      const games = [`# ${bank.course} chapter ${n}: game plans`, ...(ch.games || []).flatMap((g) => [`## ${g.name}`, `**Idea:** ${g.idea}`, `**How it plays:** ${g.how}`, `**Teaches:** ${g.teaches}`, ""])];
      writeFileSync(new URL(`ch${n}-questions.md`, dir), qs.join("\n"));
      writeFileSync(new URL(`ch${n}-answers.md`, dir), ans.join("\n"));
      writeFileSync(new URL(`ch${n}-games.md`, dir), games.join("\n"));
      writeFileSync(new URL(`ch${n}-quick-notes.md`, dir), `# ${bank.course} chapter ${n}: quick notes\n\n${ch.quick}\n`);
      count++;
    }
  }
}
console.log(`[OK] ${count} chapters written to content/worksheets/`);
