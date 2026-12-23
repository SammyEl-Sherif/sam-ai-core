# sam-ai-core - agent skill store

A store of agent skills in the open Agent Skills format. What leaves it: skill folders
that `bin/ai-core-skills install` copies or symlinks into an agent's skills directory.
`CLAUDE.md` and `GEMINI.md` point here; user-facing docs are in [README.md](README.md).

When a user's request matches a skill's `description`, load that skill's `SKILL.md` and
follow it; each skill's own docs are authoritative for its workflow and guardrails.
`.claude/skills`, `.cursor/skills` and `.agents/skills` are symlinks to `skills/`.

## Where things live

| Path | What it holds |
|---|---|
| `skills/<name>/` | the shelf: one skill per folder; shape and rules in [skills/CONTEXT.md](skills/CONTEXT.md) |
| `_templates/skill/` | the stamp: a new skill starts as a copy of this |
| `schemas/` | factory: the `SKILL.md` frontmatter contract |
| `shared/` | factory: canonical code vendored into skills; rules in [shared/CONTEXT.md](shared/CONTEXT.md) |
| `templates/web-app/` | factory: app overlay used by the `web-app` skill's `scaffold.sh` |
| `bin/ai-core-skills` | install / list / validate / test |
| `scripts/` | repo tools `bin/` calls: `validate-skills.sh`, `sync-shared.sh` |
| `docs/` | human docs: install targets, Cursor, scope, [structure](docs/structure.md) |

## Route by task

| If | Go to | Then stop at |
|---|---|---|
| using a skill | `skills/<name>/SKILL.md` | that skill's own checks |
| using or editing any rekordbox skill | first [rekordbox safety](shared/CONTEXT.md#rekordbox-safety-applies-to-every-rekordbox-skill), then its `SKILL.md` | no DB write without rekordbox closed, a backup, and the user confirming the exact changes |
| adding or editing a skill | [skills/CONTEXT.md](skills/CONTEXT.md) | `validate` + `test` pass |
| editing rekordbox shared code | [shared/CONTEXT.md](shared/CONTEXT.md) | `validate` passes (no drift) |
| changing install targets | `bin/ai-core-skills`, [docs/install-targets.md](docs/install-targets.md) | `install --target all --dry-run` looks right |
| building, restyling or delegating any UI (web, desktop, native) | [docs/specs/frontend-design.md](docs/specs/frontend-design.md); an existing design system and the user's brief win | its acceptance checklist (section 7) |
| asked what skills exist | `./bin/ai-core-skills list` | report its output |
| asked why the layout is shaped this way | [docs/structure.md](docs/structure.md) | |

## Checks

```sh
./bin/ai-core-skills validate   # frontmatter + shared-code drift
./bin/ai-core-skills test       # every skills/*/scripts/test_*.py, offline
```

## Commits

`feat:` for features, `bugfix:` for fixes.
