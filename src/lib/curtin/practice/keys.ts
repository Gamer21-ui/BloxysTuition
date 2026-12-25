import "server-only";
import type { ExamKey } from "./types";
import { KEYS_Y2S1 } from "./exam-keys-y2s1";

// All model answers (server only). Add a new semester's file here.
export const EXAM_KEYS: Record<string, ExamKey> = { ...KEYS_Y2S1 };
export const modelAnswer = (k: string) => EXAM_KEYS[k]?.model ?? "";
