// Cambridge International AS & A Level Biology 9700 (syllabus for 2025–2027; same topics for 2028–2030).
// AS = topics 1–11 (Papers 1, 2, 3). A Level = topics 12–19 (Papers 4, 5, AS assumed).
import as1 from "./biology-as-1.mjs";
import as2 from "./biology-as-2.mjs";
import a1 from "./biology-a-1.mjs";
import a2 from "./biology-a-2.mjs";

const AS = {
  slug: "as-biology", code: "9700", title: "AS Level Biology", tier: "AS", color: "#10b981", icon: "dna",
  exam_label: "Cambridge International AS Level Biology 9700 · Nov 2027",
  description: "Topics 1–11. Paper 1: 40 multiple choice (1h15). Paper 2: structured questions (1h15). Paper 3: advanced practical skills (2h).",
  chapters: [...as1, ...as2],
};
const A = {
  slug: "a-biology", code: "9700", title: "A Level Biology", tier: "A", color: "#10b981", icon: "dna",
  exam_label: "Cambridge International A Level Biology 9700 · Nov 2028",
  description: "Topics 12–19 (AS content assumed). Paper 4: structured questions (2h). Paper 5: planning, analysis and evaluation (1h15).",
  chapters: [...a1, ...a2],
};
export default [AS, A];
