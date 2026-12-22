# AI Core — skill store

Agent skills that work in **Claude Code**, **Cursor**, **OpenAI Codex**, **Google Antigravity**, and the **Gemini CLI**. Every skill is a folder with a `SKILL.md` (the open [Agent Skills](https://agentskills.io) format), so any agent that reads that format can use it.

## Quickstart

```bash
git clone https://github.com/SammyEl-Sherif/sam-ai-core.git ~/Projects/sam-ai-core
cd ~/Projects/sam-ai-core

# Install every skill for every supported agent.
# --link symlinks to this clone, so `git pull` updates your skills.
./bin/ai-core-skills install --target all --link

# Or pick an agent and/or specific skills
./bin/ai-core-skills install --target claude
./bin/ai-core-skills install --target cursor --only track-downloader,vocals

./bin/ai-core-skills list            # what's here
./bin/ai-core-skills install --target all --dry-run   # preview
```

Restart your agent (or start a new chat) after installing. Then just ask in plain language, e.g. *"download this YouTube link as a wav"* — the agent picks the matching skill.

| Agent | `--target` | Installs to |
| --- | --- | --- |
| Claude Code (CLI, desktop, IDE) | `claude` | `~/.claude/skills/<name>/` |
| Cursor | `cursor` | `~/.cursor/skills/<name>/` |
| OpenAI Codex | `codex` | `~/.agents/skills/<name>/` |
| Google Antigravity (App + CLI) | `antigravity` | `~/.gemini/config/skills/<name>/` |
| Gemini CLI | `gemini` | `~/.gemini/skills/<name>/` |
| All of Claude, Cursor, Codex, Antigravity | `all` | all of the above |

Prefer not to install? Open a chat **inside this repo** — `.claude/skills`, `.cursor/skills`, and `.agents/skills` all point at `skills/`, so every agent sees them. Project-scoped installs into another repo: see [docs/install-targets.md](docs/install-targets.md).

## Skills

Ask your agent in plain language; it loads the matching skill. The **Use it when** column shows the kind of request that triggers each one.

### Building software

| Skill | What it does | Use it when |
| --- | --- | --- |
| [web-app](skills/web-app/) | Scaffolds a Next.js + Supabase product: feature-sliced modules, SQL controllers, Jest, SEO, Vercel Analytics, SCSS design system. | *"Start a new web app for …"*, *"scaffold a Next.js + Supabase project"*, extending an app built from it. |
| [spike](skills/spike/) | Finds high-signal sources (companies, practitioners, papers, repos, docs) for a rough question, lets you curate them, then rewrites a sharper prompt anchored on them. | `/spike`, *"what do the best teams do for …"*, choosing an architecture, refining a prompt before deciding. |

### Music: rekordbox library

macOS + [rekordbox](https://rekordbox.com) 6/7. These read the encrypted `master.db` read-only. Any that write require rekordbox to be **closed**, back up first, and review every change with you.

| Skill | What it does | Use it when |
| --- | --- | --- |
| [rekordbox-metadata](skills/rekordbox-metadata/) | Cleans titles, identifies tracks via MusicBrainz + Discogs, fills in tags and genres; you approve every change, then sync with rekordbox's Reload Tag. | *"Fix the metadata on these tracks"*, *"my titles are full of WEB 320 junk"*, *"fill in the genres in my library"*. |
| [track-centralizer](skills/track-centralizer/) | Moves every file your collection uses into one folder (never renames, undo manifest), then walks you through relocating in rekordbox. | *"My tracks are scattered across Downloads and old drives"*, *"consolidate my library into one folder"*. |
| [playlist-dedupe](skills/playlist-dedupe/) | Finds duplicate tracks in a playlist or the whole library and keeps the best-quality copy; version-aware (won't merge an extended mix with the radio edit). | *"This playlist has a bunch of dupes"*, *"I have the same song twice in different quality"*. |
| [upgrade-finder](skills/upgrade-finder/) | For a playlist's low-bitrate tracks, finds higher-quality files you already own; optional swap. | *"Do I have better copies of these MP3s?"*, *"find upgrades for my Disco playlist"*. |
| [version-finder](skills/version-finder/) | Lists every version, edit, and remix of a song in your library with format, bitrate, BPM, key, and playlists. | *"What versions of Artist - Title do I have?"*, *"do I have the extended mix?"* |
| [rekordbox-stream-to-wav](skills/rekordbox-stream-to-wav/) | Replaces a playlist's Spotify/SoundCloud tracks with WAVs from YouTube, each reviewed with you, so it plays offline and on CDJs. | *"Download the Spotify tracks in my playlist"*, *"make this playlist work offline"*. |

### Music: audio utilities

Work on plain files; no rekordbox needed.

| Skill | What it does | Use it when |
| --- | --- | --- |
| [track-downloader](skills/track-downloader/) | Downloads a YouTube link's best audio as WAV into `~/Music/Track Collection`; skips links already downloaded. | *"Download this track"*, *"grab this YouTube link as a wav"*. |
| [vocals](skills/vocals/) | Downloads a YouTube track and splits it with demucs, leaving an isolated vocal (a-cappella) WAV. | *"Rip an acapella of this link"*, *"I need a vocal sample from this song"*. |
| [audio-converter](skills/audio-converter/) | Converts between WAV, AIFF, and AAC with macOS's built-in `afconvert`; never overwrites originals. | *"Convert these AIFFs to WAV"*, *"compress this folder to AAC for the CDJs"*. |

Only download or sample content you have the rights to.

## Music setup

Install what the skills you use need (each skill's README lists its own):

```bash
pip3 install pyrekordbox mutagen --break-system-packages   # rekordbox skills; mutagen for rekordbox-metadata
brew install yt-dlp ffmpeg                                 # track-downloader, vocals, rekordbox-stream-to-wav
pip3 install demucs --break-system-packages                # vocals
```

- **rekordbox-metadata**: the first `scan` writes `~/.config/rekordbox-metadata.yaml`; set `music_directory` there before going further. Optional `DISCOGS_TOKEN` env var (or `~/.env`) adds Discogs lookups.
- **Claude Code**: the rekordbox skills read `~/Library/Pioneer/rekordbox`, so start Claude with `claude --add-dir ~/Library/Pioneer/rekordbox` (or approve the access when asked).

## Layout

| Path | Purpose |
| --- | --- |
| `skills/<name>/` | One skill: `SKILL.md` (agent instructions), `README.md` (for humans), `scripts/`, `references/` |
| `shared/rekordbox/` | Canonical rekordbox helpers, vendored into skills as `scripts/rbshared/` |
| `bin/ai-core-skills` | install / list / validate / test |
| `scripts/validate-skills.sh` | Frontmatter lint + shared-code drift check |
| `scripts/sync-shared.sh` | Copy `shared/` into the skills that use it |
| `templates/web-app/` | Next.js + Supabase scaffold overlay |
| `_templates/skill/` | Blank skill to copy when adding one |
| `AGENTS.md` | Entry point for agents working on this repo (`CLAUDE.md`, `GEMINI.md` point to it) |

Why it's shaped this way: [docs/structure.md](docs/structure.md).

## Contributing

See [skills/CONTEXT.md](skills/CONTEXT.md). In short: copy `_templates/skill/` to `skills/<kebab-name>/` (`name` = directory, trigger-rich `description` ≤ 1024 chars), keep the skill self-contained, then:

```bash
./bin/ai-core-skills validate && ./bin/ai-core-skills test
```
