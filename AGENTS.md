# AGENTS.md

Guidance for AI agents (Claude Code, Cursor, Codex, Antigravity, Gemini CLI, …)
working in this repo. `CLAUDE.md` points here.

## What this repo is

A store of agent skills in the open Agent Skills format (`skills/<name>/SKILL.md`).
People clone it and run `bin/ai-core-skills install` to copy or symlink the skills
into their agent's skills directory. See [README.md](README.md) for the user-facing
list and install targets.

When a user's request matches a skill's `description`, load that skill's
`SKILL.md` and follow it; the skill's own docs are authoritative for its workflow
and guardrails. `.claude/skills`, `.cursor/skills`, and `.agents/skills` are
symlinks to `skills/`, so skills are discoverable when an agent runs inside this repo.

## Rules for skills

- **Self-contained.** An installed skill is copied alone into e.g.
  `~/.claude/skills/<name>/`, so it may only reference files inside its own
  folder, plus sibling skills by name via `Path(__file__).resolve().parents[2] / "<skill>"`
  (all skills are installed together; `rekordbox-stream-to-wav` calls
  `track-downloader` this way).
- **Paths in SKILL.md are relative to the skill folder** (`python3 scripts/foo.py`).
  Scripts must run from any working directory: resolve sibling files from `__file__`.
- **Frontmatter**: `name` equals the directory name (kebab-case); `description` says
  what it does and when to use it, with example user phrasings, **≤ 1024 chars**.
- Every skill has a `README.md` for humans: what it does, prerequisites, usage, safety.
- Logic worth testing gets an offline `scripts/test_*.py` (no network, no database).
  `bin/ai-core-skills test` runs them all.

## Shared code

`shared/rekordbox/` (`rb_common.py`, `resolve_playlist.py`, `apply_core.py`,
`references/data-model.md`) is the canonical copy of code used by several rekordbox
skills. `scripts/sync-shared.sh` vendors it into each consumer as
`skills/<name>/scripts/rbshared/`; scripts import it with:

```python
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent / "rbshared"))
from rb_common import get_db, track_facts  # etc.
```

**Edit only `shared/rekordbox/`, then run `scripts/sync-shared.sh`.** Never edit a
`scripts/rbshared/` copy; `validate` fails if any copy drifts. A new skill opts in
just by referencing `rbshared` in a script and running the sync.

## rekordbox safety (applies to every rekordbox skill)

- `master.db` is encrypted SQLCipher: always open it through `pyrekordbox`, never `sqlite3`.
- Reading is fine with rekordbox open. Writing requires rekordbox **closed**, a
  backup first, and explicit user confirmation of the exact changes.

## Adding a skill

1. Create `skills/<name>/` with `SKILL.md`, `README.md`, and `scripts/` / `references/` as needed.
2. Add it to the skills table in `README.md`.
3. Run:

   ```sh
   ./bin/ai-core-skills validate
   ./bin/ai-core-skills test
   ```

## Commits

`feat:` for features, `bugfix:` for fixes.
