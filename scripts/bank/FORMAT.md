# Question bank file format (scripts/bank/<course-slug>.mjs)

```js
// <Course title> <code> question bank. Fresh questions written in Cambridge style (not copied from past papers).
export default {
  course: "o-business",          // must match the slug in seed-data / alevel files
  style: "business",             // key in answer-styles.mjs
  chapters: {
    "1": {                       // chapter number exactly as in the course file
      quick: `markdown`,         // QUICK NOTES: only what the existing notes miss (see below)
      questions: [
        {
          id: "o-business-1-1",  // <course>-<chapter>-<n>, never reuse or renumber
          part: "1.4",           // syllabus part it tests
          paper: "P1",           // which Cambridge paper it imitates (P1, P2, P3, P4...)
          cmd: "Explain",        // command word (Identify, State, Define, Outline, Explain, Analyse, Calculate, Describe, Discuss, Evaluate, Justify, Recommend, Write an algorithm...)
          marks: 4,
          stem: "Case or data shared by a group of questions, or null",
          q: "The question exactly as the student sees it.",
          scheme: ["1 mark: ...", "1 mark: ...", "Max 2 if no application"],  // examiner-style mark points
          model: "Full model answer written in the subject's answer style.",
        },
      ],
      games: [                   // PLANS ONLY, Fun builds these himself
        { name: "...", idea: "...", how: "...", teaches: "1.4, 1.5" },
      ],
    },
  },
};
```

Quick notes = 3 short sections per chapter: **Must-know definitions** (exam wording),
**Common mistakes**, **Exam technique** (command words, mark-earning moves, formulas).
They add to the part notes already on the site, they don't replace them.
