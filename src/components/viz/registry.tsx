"use client";
import { ControlView, CpuView, type SceneProps } from "./scenes";
import { NetView, SoftView, WebView } from "./scenes-2";
import { MotivView } from "./scenes-3";

/** Scene picture for each viz id. */
export const SCENES: Record<string, (p: SceneProps<never>) => React.ReactNode> = {
  "cpu-fde": CpuView as never,
  "control-lab": ControlView as never,
  "software-layers": SoftView as never,
  "network-packets": NetView as never,
  "web-journey": WebView as never,
  "motivation-factory": MotivView as never,
};
