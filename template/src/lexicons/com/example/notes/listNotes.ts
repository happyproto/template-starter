import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params, Output } from "happyview:lexicons/com.example.notes.listNotes";
import { COLLECTION } from "../../../../lib/templates/example-notes/collection";
import { noteView } from "../../../../lib/templates/example-notes/noteView";

export default async function handle(input: Params, ctx: QueryCtx): Promise<Output> {
  let query = db.records(COLLECTION).sort("createdAt", "desc").limit(input.limit).cursor(input.cursor);
  if (input.actor) {
    query = query.did(input.actor);
  }
  const page = await query.run();
  return { notes: page.records.map(noteView), cursor: page.cursor ?? undefined };
}
