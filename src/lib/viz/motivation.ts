import type { Viz } from "./types";

/** Scene for "Bloxy's Stuff: Motivation Factory" (O Level Business 7081, People in organisations). */
export type Pay = "time" | "salary" | "piece" | "commission" | "bonus" | "profit";
export type Perk = "rotation" | "enlargement" | "enrichment" | "team" | "training" | "promotion" | "fringe";
export type Style = "autocratic" | "democratic" | "laissez";
export type Job = "washer" | "seller" | "dev";
/** Things that drain a MANAGER's motivation, hour by hour (Fun's rule). */
export type MgrIssue = "noPromotion" | "noProfit" | "notHeard" | "mistake";
export type MotivScene = {
  mode: "floor" | "maslow" | "herzberg" | "board" | "org" | "sandbox";
  division?: "cars" | "games";
  pay?: Pay;
  perks?: Perk[];
  hours?: number;          // hours into the shift (boredom on repetitive work after 3)
  maslow?: number;         // how many Maslow levels are met (0–5)
  hygiene?: boolean;       // Herzberg: pay, conditions, security OK?
  structure?: "tall" | "flat";
  style?: Style;
  delegate?: boolean;
  job?: Job;               // default: washer in the car division, dev in the game studio
  mgrIssues?: MgrIssue[];  // what's demotivating the manager (drains them every hour of the shift)
  hi?: string[];
};

export const JOBS: Record<Job, { name: string; division: "cars" | "games"; unit: string; item: string }> = {
  washer: { name: "Car washer", division: "cars", unit: "cars", item: "[car]" },
  seller: { name: "Car seller", division: "cars", unit: "sales", item: "[sale]" },
  dev: { name: "Game developer", division: "games", unit: "builds", item: "[game]" },
};
export const jobOf = (s: MotivScene): Job => s.job || (s.division === "games" ? "dev" : "washer");

export const MGR_ISSUES: Record<MgrIssue, { name: string; theory: string }> = {
  noPromotion: { name: "No promotion chances", theory: "no achievement to aim for (Herzberg motivator missing)" },
  noProfit: { name: "Owner keeps all the profit", theory: "no profit sharing: effort isn't rewarded (financial)" },
  notHeard: { name: "Bosses never listen to them", theory: "autocratic top: no say, no esteem (Maslow esteem)" },
  mistake: { name: "Delegated task went wrong", theory: "a worker messed up, and the manager is still responsible (delegation)" },
};
export const MGR_START = 70;   // same as a manager on salary with enrichment and promotion chances
export const DRAIN_PER_ISSUE = 4;   // bar points per hour, per issue
/** The manager's bar after `hours`, and how much it fell. */
export function manager(s: MotivScene) {
  const issues = s.mgrIssues || [];
  const perHour = issues.length * DRAIN_PER_ISSUE;
  const hours = s.hours || 0;
  const bar = Math.max(10, Math.round(MGR_START - perHour * hours));
  return { bar, perHour, lost: MGR_START - bar, draining: perHour > 0 && hours > 0, issues };
}
/** Fun's rule: while the manager drains, the team drains by the same amount,
 *  but never below (manager bar - gap). gap grows from 5 (motivated manager) to 15 (fully demotivated).
 *  Only while draining: a stable manager doesn't cap anyone, people recover. Never RAISES a bar. */
export function teamAfterManager(teamBar: number, m: { bar: number; lost: number; draining: boolean }) {
  if (!m.draining) return { bar: teamBar, gap: 0, floor: 0, drop: 0 };
  const gap = Math.round(5 + 10 * (1 - m.bar / 100));
  const floor = m.bar - gap;
  const bar = teamBar > floor ? Math.max(floor, teamBar - m.lost) : teamBar;
  return { bar, gap, floor, drop: teamBar - bar };
}

export const PAY: Record<Pay, { name: string; note: string }> = {
  time: { name: "Time rate (wage)", note: "paid per hour worked" },
  salary: { name: "Salary", note: "fixed amount per month" },
  piece: { name: "Piece rate", note: "paid per unit made (Taylor)" },
  commission: { name: "Commission", note: "% of each sale" },
  bonus: { name: "Bonus", note: "extra lump sum for hitting a target" },
  profit: { name: "Profit sharing", note: "share of the company's profit" },
};
export const PERKS: Record<Perk, { name: string; note: string; financial?: boolean }> = {
  fringe: { name: "Fringe benefits", note: "staff discount, company car, health insurance", financial: true },
  rotation: { name: "Job rotation", note: "swap between tasks for variety" },
  enlargement: { name: "Job enlargement", note: "more tasks at the same level" },
  enrichment: { name: "Job enrichment", note: "more responsibility and harder tasks" },
  team: { name: "Team working", note: "work in a group with shared goals" },
  training: { name: "Training", note: "new skills, more confidence" },
  promotion: { name: "Promotion chances", note: "a path to a higher job" },
};
export const MASLOW = [
  { id: "physio", name: "Physiological", eg: "pay for food, breaks, water" },
  { id: "safety", name: "Safety", eg: "job security, safe conditions, contract" },
  { id: "social", name: "Social", eg: "friends at work, team working" },
  { id: "esteem", name: "Esteem", eg: "recognition, praise, job title" },
  { id: "self", name: "Self-actualisation", eg: "reach full potential, challenging work" },
];
export const STYLES: Record<Style, { name: string; note: string }> = {
  autocratic: { name: "Autocratic", note: "leader decides alone" },
  democratic: { name: "Democratic", note: "staff are asked and involved" },
  laissez: { name: "Laissez-faire", note: "staff decide for themselves" },
};

export type Result = { bar: number; speed: number; mood: "happy" | "meh" | "angry"; why: string[]; costPerHour: number; unitsPerHour: number };

/** The one rule-book both the picture and the tasks use. bar 0–100; speed = bar ÷ 45 (45 = the plain hourly worker). */
export function motivate(s: MotivScene): Result {
  const why: string[] = [];
  const perks = new Set(s.perks || []);
  const job = jobOf(s);
  const repetitive = job === "washer";               // washing cars is repetitive; selling and game dev are varied
  let bar = 45;
  const pay = s.pay || "time";
  if (pay === "piece") {
    if (job === "washer") { bar += 40; why.push("+40 piece rate: paid per car, so faster = more R$ (Taylor)"); }
    else if (job === "seller") { bar += 25; why.push("+25 piece rate per car sold: works, but commission fits sellers better"); }
    else { bar += 5; why.push("+5 piece rate: creative work is hard to count, so it fits badly"); }
  }
  if (pay === "commission") {
    if (job === "seller") { bar += 30; why.push("+30 commission: every sale earns them a %"); }
    else { bar -= 15; why.push(`-15 commission for a ${JOBS[job].name.toLowerCase()}: they make no sales, so it's a pay cut (Herzberg hygiene)`); }
  }
  if (pay === "bonus") { bar += 15; why.push("+15 bonus for hitting the target"); }
  if (pay === "profit") { bar += 10; why.push("+10 profit sharing: they gain when the company does"); }
  if (perks.has("fringe")) { bar += 6; why.push("+6 fringe benefits"); }
  const hrs = s.hours || 0;
  if (repetitive && hrs > 3 && !perks.has("rotation")) {
    const drop = Math.min(40, Math.round((hrs - 3) * 20));
    bar -= drop; why.push(`-${drop} boredom: the same task for ${hrs} hours (Taylor's weak spot)`);
  }
  if (perks.has("rotation")) { bar += 5; why.push("+5 job rotation: variety stops boredom"); }
  if (perks.has("enlargement")) { bar += 4; why.push("+4 job enlargement: more tasks, a bit less dull"); }
  if (perks.has("team")) { bar += 12; why.push("+12 team working: belonging (Maslow's social need)"); }
  if (perks.has("training")) { bar += 8; why.push("+8 training: confidence and skills"); }
  const motivators = (perks.has("enrichment") ? 15 : 0) + (perks.has("promotion") ? 10 : 0) + (s.delegate ? 12 : 0);
  if (s.hygiene === false) {
    if (motivators) why.push("motivators do nothing while hygiene factors are bad (Herzberg)");
    bar = Math.min(bar, 30); why.push("capped at 30: poor pay/conditions make them dissatisfied (Herzberg hygiene)");
  } else if (motivators) {
    bar += motivators;
    if (perks.has("enrichment")) why.push("+15 job enrichment: responsibility is a Herzberg motivator");
    if (perks.has("promotion")) why.push("+10 promotion chances: achievement (motivator)");
    if (s.delegate) why.push("+12 delegation: trusted with a task (responsibility)");
  }
  if (s.style === "democratic") { bar += 8; why.push("+8 democratic leader: their ideas are heard"); }
  if (s.style === "autocratic") { bar -= 10; why.push("-10 autocratic leader: told what to do, no say"); }
  if (s.style === "laissez") {
    if (job === "dev") { bar += 8; why.push("+8 laissez-faire suits skilled, self-motivated developers"); }
    else { bar -= 12; why.push("-12 laissez-faire: no direction, work drifts"); }
  }
  if (typeof s.maslow === "number" && s.maslow < 5) {
    const cap = 20 + s.maslow * 16;
    if (bar > cap) { bar = cap; why.push(`capped at ${cap}: an unmet lower need blocks the higher ones (Maslow)`); }
  }
  bar = Math.max(5, Math.min(100, bar));
  const m = manager(s);
  const t = teamAfterManager(bar, m);
  if (t.drop > 0) { bar = Math.max(5, t.bar); why.push(`-${t.drop} their manager is draining (${m.bar}%): the team drains too, down to ${t.floor}% (manager - ${t.gap})`); }
  let speed = bar / 45;
  if (s.structure === "tall") { speed *= 0.85; why.push("x0.85 speed: orders pass through many levels (tall structure)"); }
  speed = Math.round(speed * 10) / 10;
  const unitsPerHour = Math.round(6 * speed);
  const extra = (perks.has("fringe") ? 3 : 0) + (perks.has("training") ? 4 : 0) + (perks.has("team") ? 1 : 0) + (perks.has("promotion") ? 2 : 0) + (perks.has("enrichment") ? 2 : 0);
  const base = pay === "piece" ? 2 * unitsPerHour : pay === "commission" ? 4 + unitsPerHour : pay === "bonus" ? 13 : pay === "profit" ? 14 : 10;
  return { bar, speed, mood: bar >= 65 ? "happy" : bar >= 40 ? "meh" : "angry", why, costPerHour: base + extra, unitsPerHour };
}

export const MOTIVATION_VIZ: Viz<MotivScene> = {
  id: "motivation-factory",
  course: "o-business",
  chapter: "2",
  title: "Bloxy's Stuff: Motivation Factory",
  emoji: "🏭",
  blurb: "Run the car wash and the game studio. Change pay, perks and managers, and watch every worker's motivation bar, mood and speed react.",
  steps: [
    {
      title: "Welcome to Bloxy's Stuff",
      caption: "Bloxy's Stuff has two divisions: the CAR DEALERSHIP (wash bay and sales) and the GAME DEV STUDIO. Every worker has a MOTIVATION BAR. The higher the bar, the faster they work. Right now the car washer is paid R$10 an hour (time rate) and works at normal speed.",
      scene: { mode: "floor", division: "cars", pay: "time" },
      task: { kind: "choice", prompt: "Why does a business want MOTIVATED workers?", options: ["Higher productivity, less absence and fewer workers leaving", "So it can pay them less", "Motivated workers don't need managers", "It is required by law"], answer: 0 },
      why: "Motivation = the reasons that make people want to work well. Motivated staff are more productive, absent less often and stay longer (lower labour turnover), which saves recruitment and training costs.",
    },
    {
      title: "Taylor: pay per car",
      caption: "Taylor believed workers are motivated mainly by MONEY. Switch the washer from R$10 an hour to PIECE RATE: R$2 per car. Now every extra car means extra R$, so the bar jumps +40 and speed almost doubles.",
      scene: { mode: "floor", division: "cars", pay: "piece", hi: ["bar"] },
      task: { kind: "choice", prompt: "Which payment method fits Taylor's theory best?", options: ["Piece rate", "Salary", "Job rotation", "Team working"], answer: 0 },
      why: "Taylor: money is the main motivator, so pay by results (piece rate). Exam tip: piece rate suits work where output is easy to count, like cars washed or boxes packed.",
    },
    {
      title: "The 3-hour wall",
      caption: "Four hours in, the washer is bored: same car, same sponge. The bar drops even though the pay is still R$2 a car. Rushing for R$ also means cars get missed spots. This is the WEAKNESS of Taylor: money alone ignores people's other needs.",
      scene: { mode: "floor", division: "cars", pay: "piece", hours: 4.5, hi: ["bar"] },
      task: { kind: "choice", prompt: "What is a DISADVANTAGE of piece rate for the car wash?", options: ["Workers may rush, so quality falls", "It costs nothing", "Workers slow down on purpose", "It cannot be measured"], answer: 0 },
      why: "Piece rate rewards quantity, not quality: staff may rush, so quality checks are needed. Repetitive work also gets boring.",
    },
    {
      title: "Fix the boredom",
      caption: "Two fixes. JOB ROTATION: the washer swaps between washing, drying and valeting. TEAM WORKING: the wash crew works as a team with a shared goal. The bar recovers. (Extra, not in your exam: Elton Mayo's Hawthorne studies found that attention and good team relationships raise output.)",
      scene: { mode: "floor", division: "cars", pay: "piece", hours: 4.5, perks: ["rotation", "team"], hi: ["rotation", "team"] },
      task: { kind: "choice", prompt: "The washer now swaps between washing, drying and valeting. What is this called?", options: ["Job rotation", "Job enrichment", "Delegation", "Piece rate"], answer: 0 },
      why: "Job rotation = moving between tasks of a similar level for variety. It reduces boredom but doesn't add responsibility (that's job enrichment).",
    },
    {
      title: "Maslow: needs come in layers",
      caption: "Meet Kai, a game tester. He's paid enough to eat (level 1 met), but his contract ends next week. Maslow says a higher need only motivates once the lower ones are met, so Kai's bar is STUCK no matter how many team games you add.",
      scene: { mode: "maslow", division: "games", maslow: 1, perks: ["team"] },
      task: { kind: "tap", prompt: "Tap the need that is NOT met and is blocking Kai.", targets: MASLOW.map((m) => m.id), answer: "safety" },
      why: "Kai lacks SAFETY (job security). Fix it with a permanent contract, then social and esteem needs start to matter. Order, bottom to top: physiological, safety, social, esteem, self-actualisation.",
    },
    {
      title: "Herzberg: two kinds of factor",
      caption: "Herzberg split factors into two. HYGIENE factors (pay, conditions, security, supervision) don't motivate, but if they're bad, staff are DISSATISFIED. MOTIVATORS (achievement, recognition, responsibility, promotion) really push the bar up. The studio has a broken air-con and late pay, so job enrichment does nothing yet.",
      scene: { mode: "herzberg", division: "games", hygiene: false, perks: ["enrichment"] },
      task: { kind: "choice", prompt: "Which one is a Herzberg MOTIVATOR?", options: ["Being given responsibility for a whole game level", "Fixing the air-con", "A pay rise to the market rate", "A safe chair and desk"], answer: 0 },
      why: "Responsibility is a motivator. Air-con, pay and safe equipment are hygiene factors: they stop dissatisfaction but don't motivate on their own. Fix hygiene first, then add motivators.",
    },
    {
      title: "Financial or non-financial?",
      caption: "Exam questions love this split. FINANCIAL rewards involve money. NON-FINANCIAL methods change the job or how staff feel about it. The car SALESPERSON needs a reward that grows with every car they sell.",
      scene: { mode: "board", division: "cars" },
      task: { kind: "tap", prompt: "Tap the best FINANCIAL reward for a car salesperson.", targets: ["time", "salary", "piece", "commission", "bonus", "profit", "fringe", "rotation", "enlargement", "enrichment", "team", "training", "promotion"], answer: "commission" },
      why: "Commission = a % of each sale, so sellers are rewarded for selling more. Downside: they may push customers too hard. Non-financial methods: job rotation, enlargement, enrichment, team working, training, promotion chances.",
    },
    {
      title: "The hierarchy",
      caption: "Press H. The ORGANISATION CHART shows the HIERARCHY (levels of authority). Managers wear suits with gold tags; employees wear uniforms with blue tags. Orders travel down the CHAIN OF COMMAND. SPAN OF CONTROL = how many people report directly to one manager. A low manager bar slows everyone below them.",
      scene: { mode: "org", structure: "tall" },
      task: { kind: "tap", prompt: "Tap the manager with the WIDEST span of control.", targets: ["ceo", "carsMgr", "gamesMgr", "washLead", "salesLead", "devLead"], answer: "devLead" },
      why: "The Dev Lead has 4 people reporting directly to them, the widest span here. A tall structure has many levels (slow communication, narrow spans); a flat structure has few levels (faster, but wider spans to manage).",
    },
    {
      title: "Delegation",
      caption: "The Studio Manager DELEGATES: she gives Kai the authority to design the boss level. Kai's bar jumps (responsibility is a motivator) and the manager has more time for planning. But she is still RESPONSIBLE if the level flops.",
      scene: { mode: "org", structure: "flat", delegate: true, hi: ["gamesMgr", "kai"] },
      task: { kind: "choice", prompt: "After delegating a task, who is still responsible for it?", options: ["The manager", "The worker only", "Nobody", "The customer"], answer: 0 },
      why: "Delegation passes AUTHORITY to do a task down, but the manager keeps the RESPONSIBILITY. Benefits: manager saves time; workers feel trusted and motivated.",
    },
    {
      title: "When the manager stops trying",
      caption: "Five hours into a bad day for the managers: the CEO never listens to them, and a task they delegated went wrong (they're still responsible). Their bars drain every hour. The teams' pay hasn't changed and they rotate jobs as a team, but their bars drain WITH their manager, down to just below the manager's. Managers motivate the people under them, so a demotivated manager drags the whole chain of command down.",
      scene: { mode: "org", structure: "flat", hours: 5, perks: ["rotation", "team"], mgrIssues: ["notHeard", "mistake"], hi: ["carsMgr", "gamesMgr"] },
      task: { kind: "choice", prompt: "The washers' pay didn't change. Why did their motivation fall?", options: ["Their manager is demotivated, so the support and direction coming down the chain of command got worse", "Washers are always paid too little", "Flat structures always demotivate workers", "The CEO cut their wages"], answer: 0 },
      why: "Motivation flows down the hierarchy. A demotivated manager gives less direction, praise and support, so the team's motivation falls too. Fix the manager's problems (listen to them, promotion chances, profit sharing) and the team recovers.",
    },
    {
      title: "Leadership styles",
      caption: "A car recall: faulty brakes on 40 cars sold this month. The Dealership Manager must act in minutes. AUTOCRATIC leaders decide alone (fast). DEMOCRATIC leaders involve staff (better ideas, slower). LAISSEZ-FAIRE leaders let staff decide (suits skilled, self-motivated teams, like game developers).",
      scene: { mode: "org", structure: "flat", style: "autocratic", hi: ["carsMgr"] },
      task: { kind: "choice", prompt: "Which style suits the urgent car recall best?", options: ["Autocratic", "Democratic", "Laissez-faire", "None: wait for a meeting"], answer: 0 },
      why: "In a crisis a quick decision matters, so autocratic works. Day to day it can demotivate. Democratic suits decisions that need staff ideas; laissez-faire suits skilled, motivated staff.",
    },
    {
      title: "Run the Motivation Factory",
      caption: "Your turn. Pick a job, a pay method, non-financial methods, hygiene, a leadership style and the manager's problems. Watch the bar, the speed, the output AND the cost per hour. Tap [?] Theory if you need a reminder. The best manager gets high output without wasting R$.",
      scene: { mode: "sandbox", division: "cars", pay: "time", hours: 1, hygiene: true, style: "democratic" },
      sandbox: true,
    },
  ],
};
