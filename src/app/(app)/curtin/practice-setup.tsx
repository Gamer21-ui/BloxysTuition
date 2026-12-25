import { Card } from "@/components/ui";

/** shown until the practice SQL update (0052) has been run */
export function PracticeSetupNeeded() {
  return (
    <Card className="space-y-2">
      <p className="font-bold text-bad">[!] The practice part isn&apos;t installed yet.</p>
      <p className="text-sm text-muted">
        Run the files in <code>supabase/updates/2026-12-25-curtin-practice/</code> in Supabase, in order, after the Curtin
        update. You can read everything below already; starting, checking and handing in work needs the update.
      </p>
    </Card>
  );
}
