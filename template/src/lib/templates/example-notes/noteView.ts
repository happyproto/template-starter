import type { RecordEnvelope } from "happyview.db";
import type { noteView as NoteView } from "happyview:lexicons/com.example.notes.defs";
import type { Record as Note } from "happyview:lexicons/com.example.notes.note";

export function noteView(entry: RecordEnvelope): NoteView {
  const { text, createdAt } = entry.record as Note;
  return { uri: entry.uri, cid: entry.cid ?? undefined, author: entry.did, text, createdAt };
}
