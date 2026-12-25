import type { Assignment, ExamQuestion, Lab } from "./types";
import { ASSIGNMENTS_Y2S1 } from "./assignments-y2s1";
import { EXAMS_Y2S1 } from "./exams-y2s1";
import { LABS_RHCSA } from "./labs";
import { ASSIGNMENTS_LATER } from "./assignments-later";
import { EXAMS_LATER } from "./exams-later";

// Everything in the practice tracks, in one place. Add a new semester's file here.
export const ASSIGNMENTS: Assignment[] = [...ASSIGNMENTS_Y2S1, ...ASSIGNMENTS_LATER];
export const EXAMS: ExamQuestion[] = [...EXAMS_Y2S1, ...EXAMS_LATER];
export const LABS: Lab[] = [...LABS_RHCSA];

export const assignmentByKey = (k: string) => ASSIGNMENTS.find((a) => a.key === k);
export const assignmentsForUnit = (code: string) => ASSIGNMENTS.filter((a) => a.unit === code);
export const examsForUnit = (code: string) => EXAMS.filter((q) => q.unit === code);
export const unitsWithExams = () => [...new Set(EXAMS.map((q) => q.unit))];
