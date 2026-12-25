"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/utils";

const TABS = [
  { href: "/curtin", label: "Home" },
  { href: "/curtin/plan", label: "Break plan" },
  { href: "/curtin/map", label: "Course map" },
  { href: "/curtin/projects", label: "Projects" },
  { href: "/curtin/assignments", label: "Assignments" },
  { href: "/curtin/exams", label: "Exam prep" },
  { href: "/curtin/rhcsa", label: "Red Hat" },
];

export function CurtinTabs() {
  const path = usePathname();
  const on = (h: string) => (h === "/curtin" ? path === h : path.startsWith(h));
  return (
    <nav aria-label="Curtin" className="-mx-4 mb-5 flex gap-2 overflow-x-auto px-4 pb-1">
      {TABS.map((t) => (
        <Link key={t.href} href={t.href} aria-current={on(t.href) ? "page" : undefined}
          className={cn("btn btn-sm shrink-0", on(t.href) ? "btn-primary" : "btn-ghost")}>
          {t.label}
        </Link>
      ))}
    </nav>
  );
}
