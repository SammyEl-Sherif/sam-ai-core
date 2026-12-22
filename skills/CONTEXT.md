# skills - one skill per folder

One job: hold the skills this repo ships. Each `skills/<name>/` is one record, and every
record has the same shape. This file is the shape and the rules; it is not a skill (the
installer and `validate` only look at subfolders holding a `SKILL.md`).

## Shape of a skill

```
skills/<name>/
├─ SKILL.md        the contract an agent follows: frontmatter + workflow (required)
├─ README.md       for humans: what it does, prerequisites, usage, safety (required)
├─ scripts/        code SKILL.md calls; test_*.py for offline self-checks
└─ references/     stable reference the skill loads on demand
```

Frontmatter: [schemas/skill-frontmatter.md](../schemas/skill-frontmatter.md).
Status is on disk: a skill exists when `skills/<name>/SKILL.md` does; list them with
`./bin/ai-core-skills list`.

## Rules

- **Self-contained.** An installed skill is copied alone into e.g.
  `~/.claude/skills/<name>/`, so it may only reference files inside its own folder,
  plus sibling skills by name via `Path(__file__).resolve().parents[2] / "<skill>"`
  (all skills are installed together; `rekordbox-stream-to-wav` calls
  `track-downloader` this way).
- **Paths in SKILL.md are relative to the skill folder** (`python3 scripts/foo.py`).
  Scripts must run from any working directory: resolve sibling files from `__file__`.
- **Shared code** is vendored, never imported across folders: see
  [shared/CONTEXT.md](../shared/CONTEXT.md). Never edit a `scripts/rbshared/` copy.
- **rekordbox skills** follow the safety rules in [shared/CONTEXT.md](../shared/CONTEXT.md).
- Logic worth testing gets an offline `scripts/test_*.py` (no network, no database).

## Adding a skill

1. Copy `_templates/skill/` to `skills/<name>/` and fill in every `{placeholder}`.
2. Add `scripts/` / `references/` as needed; opt into shared code per `shared/CONTEXT.md`.
3. Add it to the skills table in [README.md](../README.md#skills).

## Check

`./bin/ai-core-skills validate && ./bin/ai-core-skills test` both pass.
