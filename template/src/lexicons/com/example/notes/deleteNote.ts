import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/com.example.notes.deleteNote";
import { refuseUnlessOwned } from "../../../../lib/templates/example-notes/refuseUnlessOwned";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const refused = refuseUnlessOwned(input.uri, ctx);
  if (refused) {
    return refused;
  }
  if (!(await record.load(input.uri))) {
    return { error: "NotFound", message: `${input.uri} is not indexed here` };
  }
  await record.delete(input.uri);
  return {};
}
