# Learning file: how the question bank is built

This explains the Dec 25 2026 question bank so you can edit it, extend it, and later put it on the site yourself.

## 1. Where everything lives

| File | What it is | Edit it? |
|---|---|---|
| `scripts/bank/answer-styles.mjs` | Your answer style per subject (Business 4 steps, Economics chain + diagram, Accounting method first, CS think-like-the-computer, Biology keywords) | Yes, this is your teaching voice |
| `scripts/bank/<course>.mjs` | One file per course (AS + A share a file): per chapter `gaps`, `quick`, `questions`, `games` | Yes |
| `scripts/bank/past-papers.mjs` | Links to Cambridge's official past paper pages | Yes, if a link moves |
| `scripts/bank/FORMAT.md` | The exact shape of a question | Read it before adding questions |
| `scripts/bank/build-worksheets.mjs` | Turns the bank into Markdown worksheets | Only if you want a new layout |
| `content/worksheets/<course>/` | Generated: `chN-questions.md` (students), `chN-answers.md` (scheme + model), `chN-quick-notes.md`, `chN-games.md` (you only) | No, rebuild instead |

## 2. The shape of one question

```js
{ id: "o-business-4-3", part: "4.2", paper: "P1", cmd: "Justify", marks: 6,
  stem: "Case text shared with nearby questions",
  q: "Do you think ... should buy ...? Justify your answer.",
  scheme: ["Level 3 (5-6): ...", "Advantages: ...", "Decision must use the case"],
  model: "Knowledge: ... For: ... Against: ... Decision: ..." }
```

- `scheme` is how an examiner marks: one line per mark point or level, plus caps ("max 2 without application").
- `model` is how YOU want students to think, written in the subject's style from answer-styles.mjs.
- `id` never changes once students have used it (marks and progress would point at it later). Add new questions with the next number.

## 3. Everyday jobs

- **Fix a question or answer:** edit the text in `scripts/bank/<course>.mjs`, then run `node scripts/bank/build-worksheets.mjs`.
- **Change how a subject is answered:** edit `answer-styles.mjs`. It prints at the top of every answer sheet. Existing model answers don't rewrite themselves, so change the ones you care about by hand.
- **Add a question:** copy one in the same chapter, give it the next id, rebuild.
- **Check nothing broke:** `node -e "import('./scripts/bank/o-business.mjs').then(()=>console.log('ok'))"` (a missing comma or backtick shows up here).

## 4. Why the questions are written fresh

Cambridge owns its papers and mark schemes, so copying them onto a public site isn't allowed. These questions imitate the command words, mark sizes and case style of the real papers with invented Mauritian cases. For the real thing, every worksheet ends with the official past paper link.

## 5. Putting it on the site later (not done yet, waits for your yes)

The site's quizzes are multiple choice only, so written questions need somewhere new. Two options:
1. **Quick:** upload the worksheets as chapter resources, or set them as homework with the answer sheet as the released solution.
2. **Proper:** a new `bank_questions` table (id, course, chapter, part, paper, cmd, marks, stem, q, scheme jsonb, model) seeded from these files the same way `build-seed.mjs` seeds `questions`, plus a page that shows a question, lets the student write an answer, then reveals the scheme and model so they self-mark. Your edits on the site should win over the seed, like `parts.body` does today (`coalesce`).

## 6. Things worth checking yourself
- Mark splits on essays are examiner-style guides, not official Cambridge weightings.
- CS pseudocode: library routines (`MOD`, `DIV`, `ROUND`, `RANDOM`), `SUPER.NEW` in A Level OOP, and SEEK before PUTRECORD in random files.
- Accounting: revaluation of non-current assets and preference shares, check they're in the 7707 syllabus.
- A Economics 7.1 behavioural economics wording against your syllabus copy.
- A few parts have no question of their own yet (only quick notes): O Business 4.5, 6.3; O Accounting 5.1 (tested inside 5.6); O Economics 2.8, 3.2, 3.4, 4.5; A Economics 7.4, 7.7, 8.2, 9.3, 11.4.
