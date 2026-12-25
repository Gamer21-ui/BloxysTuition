import { Card } from "@/components/ui";

/** shown until the Curtin SQL update has been run in Supabase */
export function SetupNeeded() {
  return (
    <Card className="space-y-2">
      <h1 className="text-2xl">Curtin study area</h1>
      <p className="font-bold text-bad">[!] The database part isn&apos;t installed yet.</p>
      <p className="text-sm text-muted">
        Run the two files in <code>supabase/updates/2026-12-25-curtin/</code> in Supabase (SQL Editor, Run), part 1 then part 2, then reload this page.
        It only adds new curtin_ tables and functions; nothing in the tuition site changes.
      </p>
    </Card>
  );
}
