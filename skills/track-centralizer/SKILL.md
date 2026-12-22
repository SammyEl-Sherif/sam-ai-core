---
name: track-centralizer
description: >-
  Find every file the rekordbox collection uses and move them all into ONE user-
  chosen folder, then walk the user through relocating them in rekordbox. Reads
  master.db read-only, classifies tracks (movable / already there / missing /
  streaming), plans collision-safe moves that NEVER rename files (same-name
  files go to _conflicts/ subfolders so relocate-by-filename works), shows the
  plan (sizes, free space, conflicts, likely dupes), then -- rekordbox closed,
  user confirmed -- moves with verified copy-then-delete and writes an undo
  manifest. Never writes the DB; ends with Auto Relocate in rekordbox. Use when
  the user wants files gathered in one place: "centralize my rekordbox
  collection", "consolidate my library into one folder", "my tracks are
  scattered across Downloads and old drives", "move everything rekordbox uses
  into ~/Music so I can back it up".
---

# track-centralizer

Find every audio file the rekordbox collection points at, **move** them all into
one folder the user chooses, and then hand the last step to the user: relocating
the tracks inside rekordbox so the database points at the new home. Files move;
the database is **never** written by this skill.

## Why it works this way

- rekordbox stores its library in an **encrypted** SQLite database (`master.db`);
  the scan reads it via `pyrekordbox` (install once with
  `pip3 install pyrekordbox --break-system-packages`). Reading is safe with
  rekordbox open.
- **Filenames are sacred.** rekordbox re-links missing tracks by filename, so a
  moved file must keep its exact basename. Two different files with the same
  name are both kept — the extras go to `_conflicts/2/`, `_conflicts/3/`, …
  under the destination, names unchanged.
- **Moving is the risky half, so it's engineered to never lose a file**: atomic
  rename on the same volume; copy → verify → rename → delete-source across
  volumes; never overwrites; every completed move is logged immediately to an
  undo manifest.
- Scripts live in `scripts/` and run with `python3` from any directory (shared
  helpers are found via `sys.path`).

## The workflow

### Step 1 — Get the destination

Ask for the destination folder if not given (e.g. `~/Music/rekordbox-library`).
It doesn't need to exist yet. If parts of the library should stay put (e.g. an
external drive), collect those as `--exclude-path` terms.

### Step 2 — Scan and plan (read-only; rekordbox may stay open)

```
python3 scripts/scan_tracks.py --dest "~/Music/rekordbox-library" --out /tmp/rb-centralize-plan.json
```

Optional: `--exclude-path "/Volumes/Archive,OldDrive"` to leave matching paths
alone. Relay the printed summary to the user faithfully:

- counts per class: **to_move**, **already** (under dest), **missing** (DB
  points at a file that isn't on disk — this skill can't fix those; suggest
  checking unmounted drives), **excluded**, **non_local** (streaming tracks)
- GB to move, how much crosses volumes, free space on the destination (flag a
  shortfall — do not proceed past one)
- **name conflicts** headed for `_conflicts/` and **probable duplicate files**
  (same name + size; suggest `playlist-dedupe` afterwards)
- where the files live today (source-folder breakdown)

**If you are running inside a GUI frontend** (or the user asks for a
machine-readable plan): in addition to the prose summary, emit the move plan as
a fenced ` ```plan-json ` code block — a JSON array with one object per
planned move, keys `file`, `from`, `to`, `class`, `size_mb` (derive the rows
from the plan JSON written by `scan_tracks.py`; cap at the first 500 rows and
say how many were omitted). GUI frontends render this block as a review table.

### Step 3 — Confirm, then move (rekordbox CLOSED)

Dry-run first and show it:

```
python3 scripts/centralize.py /tmp/rb-centralize-plan.json
```

Get the user's **explicit go-ahead**, have them **quit rekordbox fully** (the
script refuses to run while it's open), then:

```
python3 scripts/centralize.py /tmp/rb-centralize-plan.json --execute
```

(`--verify-hash` for SHA-256 verification of cross-volume copies, if the user
wants it.) Report: moved count, any skips (skipped files stay at their original
paths — nothing is ever lost), and the **manifest path** — the user should keep
it until they're happy; `undo_centralize.py <manifest> --execute` reverses the
whole run.

### Step 4 — Prompt the user to relocate in rekordbox

This is a **required** step — until it's done, every moved track shows a `!`
missing-file icon in rekordbox. Walk the user through it:

1. Open rekordbox. Add the new central folder under **Preferences → Advanced →
   Database → Auto Relocate Search Folders**.
2. **File → Display All Missing Files**, select all rows, right-click →
   **Auto Relocate**. rekordbox re-links each track to the same-named file in
   the new folder. All cues, grids, playlists, and play data survive — only the
   path changes.
3. If any files landed in `_conflicts/` subfolders, warn the user: those share
   a filename, so Auto Relocate may pick the wrong copy. Relocate those few
   manually (right-click the track → **Relocate** → pick the exact file in its
   `_conflicts/<n>/` folder — the plan JSON says which file went where).

### Step 5 — Verify

After the user relocates, re-run the Step 2 scan with the same `--dest`:
everything previously `to_move` should now read `already`, and the missing
count should be unchanged. Report the result; if stragglers remain, list them.

## Guardrails

- **Never writes the rekordbox database** — no exceptions. Read it only through
  `pyrekordbox` (it's encrypted SQLCipher), never plain `sqlite3`. Re-pointing tracks
  is done by the user inside rekordbox (Step 4).
- **Never renames, overwrites, or deletes a file.** Moves only, original
  basenames kept; an occupied target path skips that move and reports it.
- **Scan/dry-run are safe with rekordbox open; `--execute` refuses unless
  rekordbox is fully quit**, for both centralize and undo.
- **Do not proceed** past a free-space warning, and never invent handling for
  `missing` tracks — report them and move on.
- Cross-volume moves are copy-verify-then-delete: a crash can leave a stray
  `.part` file, never a lost track.
- The undo manifest at `<dest>/_centralize/manifest-<ts>.jsonl` is the record
  of everything done — always tell the user where it is.
- Sidecar files (e.g. Serato `.asd`) are not in the rekordbox DB and are not
  moved; mention this if the user's folders contain them.
