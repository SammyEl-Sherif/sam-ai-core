# Skill frontmatter contract

Every skill lives at `skills/<name>/SKILL.md` and must begin with YAML frontmatter:

```yaml
---
name: <kebab-case; must match directory name>
description: <What it does and when the agent should load it, with trigger phrases. Max 1024 chars; YAML block scalars (>-) are fine.>
---
```

Optional keys (ignored by validation unless noted):

- `metadata`: free-form map for target-specific hints
- `environments`: list such as `cloud`, `local`

The Markdown body follows the frontmatter. Keep skills self-contained: installs copy each skill folder on its own, so reference only files inside it (paths relative to the skill folder). Shared code is vendored via `scripts/sync-shared.sh`; see [shared/CONTEXT.md](../shared/CONTEXT.md). The full skill shape and rules: [skills/CONTEXT.md](../skills/CONTEXT.md).
