// How each subject's answer schemes are written. EDIT FREELY: this is Fun's teaching voice.
// Every question in scripts/bank/<course>.mjs has a `scheme` (mark points, like an examiner)
// AND a `model` answer written in the style below, so students learn HOW to think, not just WHAT to write.
export default {
  business: {
    name: "Business: explain the how and the why",
    rule: "Write every answer as if the reader knows nothing about business. Build it in four steps.",
    steps: [
      "Knowledge: name the idea and define it in one line.",
      "Understanding: explain how it works, step by step (because... so... which means...).",
      "Application: tie it to the case, using its name, numbers and situation. No case facts = no application marks.",
      "Reasoning / evaluation: 'Overall this means... However it depends on... But it's still the right choice because...'",
    ],
    tip: "On 2-mark 'identify/state' questions, stop at knowledge. On 'explain' add understanding + application. On 'justify/recommend/evaluate' do all four and make a decision.",
  },
  economics: {
    name: "Economics: chain of reasoning + diagram",
    rule: "Every point is a chain: cause -> mechanism -> effect on the economy or the stakeholder. Draw and label a diagram whenever one fits.",
    steps: [
      "Define the key term from the question.",
      "Build the chain: 'X happens, so Y, which leads to Z' (at least two links).",
      "Diagram: label axes, curves, equilibrium, and the shift with an arrow. Refer to it in words.",
      "Evaluate (discuss/assess questions): give the other side, then 'it depends on' (elasticity, time period, size of change, starting point), then a judgement.",
    ],
    tip: "One developed chain beats three bullet points. Use real data from the question.",
  },
  accounting: {
    name: "Accounting: method first, then the figure",
    rule: "Show the working line by line so method marks are earned even if the final figure is wrong. Correct format, headings and dates matter.",
    steps: [
      "Write the format or formula first (e.g. Current ratio = current assets : current liabilities).",
      "Substitute the figures from the question, one per line, labelled.",
      "Give the answer with the right unit ($, %, :1, times, days) and correct rounding.",
      "Written parts: state, then explain the effect on the business or the user of the accounts. 'Advise' = decision + two reasons + one counter-point.",
    ],
    tip: "Debit what comes in / the expense or asset; credit what goes out / the source. Say it out loud before writing the entry.",
  },
  "computer-science": {
    name: "Computer Science: think like the computer",
    rule: "Theory = precise technical terms, one mark point per idea. Programming = plan before code: understand the problem, decompose it, trace it, then write pseudocode, then the language.",
    steps: [
      "Theory: use the exact keyword (e.g. 'volatile', 'MAR holds the address'). One idea per mark, no repetition.",
      "Programming step 1, understand: what are the inputs, outputs and rules? Write a test case by hand.",
      "Step 2, decompose: list the small jobs (input + validate, loop, decision, output) before writing anything.",
      "Step 3, pseudocode: write it in Cambridge pseudocode, indented, with meaningful identifiers and comments.",
      "Step 4, check: dry-run with a trace table, including a boundary and an invalid value. Only then translate to Python/VB.",
    ],
    tip: "Model answers for programming questions show the thinking path ('First I need... so I'll use a loop because...') before the final code.",
  },
  biology: {
    name: "Biology: precise terms, structure -> function",
    rule: "Examiners mark keywords. Link every structure to its function, and every data point to a biological reason.",
    steps: [
      "Use the exact term (e.g. 'complementary shape', 'partially permeable', 'active site').",
      "Structure -> function: 'X has feature Y, so it can do Z'.",
      "Data questions: describe the trend with figures and units, then explain with biology.",
      "Practical questions: independent, dependent and controlled variables, how to control them, repeats and reliability.",
    ],
    tip: "Never write 'it' or 'they' without saying what. Quote numbers from graphs with units.",
  },
};
