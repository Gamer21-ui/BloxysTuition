// Shapes of the Curtin study content. The text lives in these files; the database holds the keys,
// XP and answers (see supabase/migrations/0051_curtin.sql). scripts/dev/curtin-check.ts keeps both in step.

/** a topic's text is the note src/lib/curtin/notes/<UNIT>/<id>.md; its problems are those with this topic */
export type Topic = { id: string; title: string };

export type UnitContent = {
  code: string;
  /** one or two sentences: what the unit is about */
  summary: string;
  /** "deep" units have full topics; "overview" units have what to expect, filled in later semesters */
  topics?: Topic[];
  expect?: string[];
  /** a personal project key that belongs to this unit */
  project?: string;
  /** shown as a warning when the content is a best guess (later units, 2020-era handbook only) */
  uncertain?: string;
};

export type Problem = {
  key: string;
  unit: string;
  topic: string;
  kind: "answer" | "build";
  title: string;
  /** Markdown */
  prompt: string;
  xp: number;
  hints: number;
  /** what to type, for answer problems, e.g. "a number" */
  format?: string;
};

export type Session = {
  key: string;       // w1d1
  week: number;
  day: number;
  unit: string;
  title: string;
  /** what to do in the ~1h40 main block */
  tasks: string[];
  /** the 20-minute maths task */
  maths: string;
  problems?: string[];
  milestone?: string;
};

export type Week = { week: number; theme: string; unit: string; maths: string; goal: string; sessions: Session[] };

export type Milestone = { key: string; title: string; detail: string; xp: number; unit: string };
export type Project = { key: string; title: string; unit: string; emoji: string; why: string; level?: string; milestones: Milestone[] };
