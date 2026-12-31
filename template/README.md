# Example notes

Short text notes that your users write to their own repos, with XRPCs to create, read, list, and delete them.

## What it installs

- **Lexicon:** `com.example.notes.note`, a record with `text` and `createdAt`. Backfill is off by default; turn it on to index the notes already on the network.
- **Queries:** `com.example.notes.getNote` (one note by at-uri) and `com.example.notes.listNotes` (newest first, from every account or one `actor`).
- **Procedures:** `com.example.notes.createNote` and `com.example.notes.deleteNote`, which write to the caller's own repo. Only the account that wrote a note can delete it.
- **Plugins:** `happyview-typescript`, `happyview-db`, and `happyview-record`, each 1.0.0 or later.
