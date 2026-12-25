// Shapes of the practice content (mock assignments, exam questions, Red Hat labs). The database keeps the keys,
// XP, rubric weights and answers (supabase/migrations/0052_curtin_practice.sql); its seed is generated from these files
// by scripts/curtin-practice-seed.ts, so they can't drift apart.

export type Criterion = {
  name: string;
  weight: number;          // all weights of an assignment add up to 100
  /** what a 4 (excellent) looks like, so self-marking is against a standard, not a feeling */
  top: string;
};

export type Assignment = {
  key: string;
  unit: string;
  title: string;
  /** realistic time budget in hours */
  hours: number;
  /** the least time between Start and Submit the database allows */
  minHours: number;
  xp: number;
  /** Markdown: the scenario and the specification */
  brief: string;
  deliverables: string[];
  rules: string[];
  rubric: Criterion[];
};

export type ExamQuestion = {
  key: string;
  unit: string;
  kind: "check" | "written";
  xp: number;
  /** Markdown */
  question: string;
  /** what to type, for check questions */
  format?: string;
  /** one worked hint, shown free (exams need method, not mystery) */
  hint: string;
  /** rough exam marks, for timing practice */
  marks: number;
};

export type Lab = {
  key: string;
  area: string;
  title: string;
  xp: number;
  /** Markdown: the tasks */
  tasks: string;
  /** commands whose output proves it works */
  check: string[];
};

/** server only: model answers and, for check questions, the accepted answers (normalised like curtin_norm) */
export type ExamKey = { model: string; answers?: string[]; num?: number; tol?: number };
