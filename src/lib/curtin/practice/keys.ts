import "server-only";
import type { ExamKey } from "./types";
import { KEYS_Y2S1 } from "./exam-keys-y2s1";
import { KEYS_LATER } from "./exam-keys-later";

// All model answers (server only). Add a new semester's file here.
export const EXAM_KEYS: Record<string, ExamKey> = { ...KEYS_Y2S1, ...KEYS_LATER };
export const modelAnswer = (k: string) => EXAM_KEYS[k]?.model ?? "";
