# Install targets

`bin/ai-core-skills install --target <t>` copies (or with `--link`, symlinks) each skill
into `<destination>/<skill-name>/`. Other skills already in the destination are left alone;
re-running refreshes only this repo's skills.

| Target | Agent | Default destination |
| --- | --- | --- |
| `claude` | Claude Code (CLI, desktop, IDE extensions) | `~/.claude/skills/` |
| `cursor` | Cursor | `~/.cursor/skills/` |
| `codex` | OpenAI Codex (CLI, IDE, app) | `~/.agents/skills/` |
| `antigravity` | Google Antigravity App + CLI | `~/.gemini/config/skills/` |
| `gemini` | Gemini CLI / Antigravity CLI | `~/.gemini/skills/` |
| `all` | claude + cursor + codex + antigravity | each of the above |
| `claude-project` | Claude Code, one repo | `<project-root>/.claude/skills/` |
| `cursor-project` | Cursor, one repo | `<project-root>/.cursor/skills/` |
| `agents-project` | Codex + Antigravity, one repo | `<project-root>/.agents/skills/` |

Options:

| Option | Purpose |
| --- | --- |
| `--only a,b` | Install just these skills |
| `--link` | Symlink to this clone, so `git pull` updates installed skills |
| `--dest <dir>` | Override the destination base (not with `all`) |
| `--project-root <dir>` | Repo for `*-project` targets (default: cwd) |
| `--dry-run` | Print what would happen |

`AI_CORE_SKILLS_ROOT` overrides the auto-detected repo root.

## Notes

- **Older Antigravity IDE builds** read `~/.gemini/antigravity/skills/`; use
  `--target antigravity --dest ~/.gemini/antigravity/skills` there.
- **Older installs** of this repo put skills under `<dest>/ai-core/`, which Claude
  Code and Codex don't discover. The installer flags that folder; delete it.
- **Windows**: `--link` and the in-repo `.claude/.cursor/.agents` symlinks need
  symlink support; use copy mode. The music skills are macOS-only anyway.
- Project-scoped installs: commit the skills folder if the team should share them,
  otherwise gitignore it and document the install command.

See [cursor.md](cursor.md) for Cursor-specific notes.
