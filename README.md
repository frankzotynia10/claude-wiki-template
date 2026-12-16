# claude-wiki-template

A personal wiki that Claude Code reads and writes. Solve something once, save it, and ask "how did we fix that last time?" months later.

| You say | What happens |
|---|---|
| "stash this", "save this to the wiki" | Claude writes the fix to `kb/<topic>/`, indexes it, then commits and pushes it to your copy of this repo |
| "how did we fix X last time?" | Claude searches the wiki and answers from the entry |
| `/handoff`, then `/clear` | Claude writes a short note, and the fresh session starts with it loaded |

Every new session, and every `/clear`, loads the wiki's index so Claude knows what's in it.

## Set up

### 1. Make your own private copy

On this page, click **Use this template > Create a new repository**. Name it `claude-wiki` and set it to **Private**: it will fill up with your own notes.

Don't clone this template directly. You couldn't push your entries to it.

### 2. Install what it needs

- **Claude Code**, signed in
- **Git**. On Windows, Git for Windows (it includes Git Bash, which runs the hooks)
- **Python 3**. On Windows, from python.org with "Add to PATH" ticked (the Microsoft Store stub doesn't work)

### 3. Clone and install

**Windows (PowerShell):**

```powershell
git clone https://github.com/<your-username>/claude-wiki "$HOME\claude-wiki"
& "C:\Program Files\Git\bin\bash.exe" -lc 'bash ~/claude-wiki/install.sh'
```

**macOS / Linux:**

```bash
git clone https://github.com/<your-username>/claude-wiki ~/claude-wiki
bash ~/claude-wiki/install.sh
```

To limit what Git can reach on a shared or work machine, sign in with a fine-grained personal access token: only the `claude-wiki` repo, with **Contents: Read and write**.

### 4. Check it

Restart Claude Code and ask "what's in my wiki?" It should list the two sample entries.

### 5. Make it yours

Fill in [profile/about-me.md](profile/about-me.md). Optionally, paste [profile/claude-preferences.md](profile/claude-preferences.md) into your Claude settings. Delete the sample entries whenever you like, along with their lines in `INDEX.md`.

## What the installer changes

- Links the `wiki-stash`, `wiki-recall` and `handoff` skills into `~/.claude/skills/`
- Adds two `SessionStart` hooks to `~/.claude/settings.json`, and saves a backup next to it. One pulls your wiki and loads its index and memory; the other loads a handoff note if there is one
- Adds `.claude/HANDOFF.md` to your global gitignore

It's safe to re-run. Re-run it after moving the repo or changing `install.sh`.

## Optional: memory mirror

Claude Code saves small memories on each machine. With the mirror on, Claude also adds a one-line version to `memory.md` and **pushes it without asking**, so your other machines get it. It's told to leave out sensitive details, but nothing enforces that, so it's off by default.

Add `--memory-mirror` to the install command to turn it on, or `--no-memory-mirror` to turn it off.

## Keep sensitive things out

Even in a private repo, write entries as if they were public: no secrets, hostnames, IPs, internal URLs, or customer and coworker names. `wiki-stash` tells Claude to replace them with placeholders, but check what it saves. If you use this for work, follow your employer's rules on where notes can be stored.

## Troubleshooting

| Symptom | Fix |
|---|---|
| Clone asks for a password or returns 403 | The token is missing, expired, or doesn't cover your `claude-wiki` repo |
| `error: Python 3 not found` | Install it from python.org with "Add to PATH", then open a new terminal |
| `skip: ... already exists` or `error: can't link ...` | Something else is at `~/.claude/skills/<name>`. Move it aside and re-run |
| Claude doesn't know about the wiki | Run `bash ~/claude-wiki/kits/wiki/session-start.sh` in Git Bash or a terminal. It should print the index |
| Wiki isn't updating from another machine | `git -C ~/claude-wiki pull --rebase`, then `git -C ~/claude-wiki push` |

## Layout

```
INDEX.md            one line per entry, with keywords
TEMPLATE.md         entry format
kb/<topic>/         entries
memory.md           mirrored memories (optional)
profile/            about you
.claude/skills/     wiki-recall, wiki-stash, handoff
kits/               hook scripts
install.sh          installer
```
