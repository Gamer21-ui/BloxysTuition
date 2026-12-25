import type { Metadata } from "next";
import { requireTutor } from "@/lib/auth";
import { CurtinTabs } from "./tabs";

export const metadata: Metadata = { title: "Curtin" };

// Fun's own BSc IT study area. Only the tutor account gets in (students are sent to their dashboard), and the
// database hides every curtin_ row from anyone else too, so hiding the menu link is never the only guard.
export default async function CurtinLayout({ children }: { children: React.ReactNode }) {
  await requireTutor();
  return (
    <div className="mx-auto max-w-5xl">
      <CurtinTabs />
      {children}
    </div>
  );
}
