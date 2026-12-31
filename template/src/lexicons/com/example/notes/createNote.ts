import record from "happyview.record";
import time from "internal.time";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input, Output } from "happyview:lexicons/com.example.notes.createNote";
import { COLLECTION } from "../../../../lib/templates/example-notes/collection";

export default function handle(input: Input, ctx: ProcedureCtx): Promise<Output> {
  return record.create(COLLECTION, {
    text: input.text,
    createdAt: time.to_iso8601(time.now()),
  });
}
