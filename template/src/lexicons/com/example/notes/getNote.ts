import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/com.example.notes.getNote";
import { COLLECTION } from "../../../../lib/templates/example-notes/collection";
import { noteView } from "../../../../lib/templates/example-notes/noteView";
import { parseUri } from "../../../../lib/templates/example-notes/parseUri";

export default async function handle(input: Params, ctx: QueryCtx) {
  const entry = parseUri(input.uri)?.collection === COLLECTION ? await db.get(input.uri) : null;
  if (!entry) {
    return { error: "NotFound", message: `${input.uri} is not a note indexed here` };
  }
  return { note: noteView(entry) };
}
