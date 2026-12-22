# shared - canonical code vendored into skills

One job: hold the single editable copy of code several skills use. Skills must be
self-contained once installed, so this code is copied into them, not imported from here.

## shared/rekordbox/

`rb_common.py`, `resolve_playlist.py`, `apply_core.py`, `references/data-model.md`.
`scripts/sync-shared.sh` vendors it into each consumer as `skills/<name>/scripts/rbshared/`;
scripts import it with:

```python
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent / "rbshared"))
from rb_common import get_db, track_facts  # etc.
```

**Edit only `shared/rekordbox/`, then run `scripts/sync-shared.sh`.** Never edit a
`scripts/rbshared/` copy; `validate` fails if any copy drifts. A new skill opts in just
by referencing `rbshared` in a script and running the sync. Everything inside
`shared/rekordbox/` is copied, so keep notes like this one outside it.

## rekordbox safety (applies to every rekordbox skill)

This file is not installed with skills, so each rekordbox skill's `SKILL.md` must
restate the rules that apply to it; keep them in step when editing either.

- `master.db` is encrypted SQLCipher: always open it through `pyrekordbox`, never `sqlite3`.
- Reading is fine with rekordbox open. Writing requires rekordbox **closed**, a
  backup first, and explicit user confirmation of the exact changes.

## Check

`./bin/ai-core-skills validate` passes (no drift) and `./bin/ai-core-skills test` passes.
