# Repo structure for agents

Why the tree is shaped the way it is. The layout follows Interpretable Context
Methodology (ICM: folder structure is the agent architecture), as a **record library**:
the repeating unit is a skill, each skill is a same-shaped folder on one shelf, and small
routing files point down to it.

## Roles

| Path | ICM role | Notes |
|---|---|---|
| `AGENTS.md` | catalog (entry) | routes only; no rules live here |
| `CLAUDE.md`, `GEMINI.md` | catalog (pointer) | one-line `@AGENTS.md` imports, never a second copy |
| `skills/` | shelf of records | shape and rules in `skills/CONTEXT.md` |
| `skills/<name>/SKILL.md` | contract (per record) | the skill's inputs, process, outputs and checks |
| `_templates/skill/` | template | a new skill is a copy of this |
| `schemas/skill-frontmatter.md` | factory | one home for frontmatter rules |
| `shared/` | factory | canonical vendored code + rekordbox safety; `shared/CONTEXT.md` |
| `templates/web-app/` | factory | overlay for the `web-app` skill |
| `bin/`, `scripts/` | tools | install / list / validate / test / sync |
| `docs/` | human docs | install targets, Cursor, scope, this file |

## Where ICM defaults are broken on purpose

- **No `_tools/`, `_shared/`.** `bin/`, `scripts/`, `shared/` and `templates/` keep their
  names: the README quickstart, `bin/ai-core-skills`, `scripts/sync-shared.sh`,
  `skills/web-app/scripts/scaffold.sh` and users' muscle memory all hardcode them.
- **`skills/` never moves.** `--link` installs symlink `~/.claude/skills/<name>` (and
  the other targets) to `<clone>/skills/<name>`, and `.claude/skills`, `.cursor/skills`,
  `.agents/skills` point at it. Moving it silently breaks every linked install.
- **The per-record contract is `SKILL.md`, not `CONTEXT.md`.** The Agent Skills format
  fixes that name, and a skill folder is copied verbatim into agents' skill directories,
  so no extra routing file goes inside one.
- **No generated `_index.md`.** `./bin/ai-core-skills list` is the generated index;
  the README skills table is the human-curated one.
- **`skills/web-app` is not self-contained.** `scaffold.sh` reads `templates/web-app/`
  from the clone, so it works from a clone or a `--link` install, not a copy install.

## Migration map (ICM restructure, 2026-12-21)

No file was moved or deleted. Content moved out of `AGENTS.md` into its own home:

| Old home | New home |
|---|---|
| `AGENTS.md` "Rules for skills", "Adding a skill" | `skills/CONTEXT.md` |
| `AGENTS.md` frontmatter rule | `schemas/skill-frontmatter.md` (already there; now linked, not repeated) |
| `AGENTS.md` "Shared code", "rekordbox safety" | `shared/CONTEXT.md` |
| `CLAUDE.md` markdown link to `AGENTS.md` | `@AGENTS.md` import |
| (none) | `GEMINI.md` pointer, `_templates/skill/`, this file |
