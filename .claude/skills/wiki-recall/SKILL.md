---
name: wiki-recall
description: Look up how we solved something before in the user's personal wiki (the claude-wiki repo). Use when the user asks "how did we do/fix X last time", "did we solve this before", "what was the fix for", "check the wiki", or when hitting an error that looks like something previously solved (OS quirks, Docker, proxy, auth, build tools, Claude Code setup, etc.).
---

# Recall from the wiki

## 1. Find the wiki
Same order as wiki-stash: `$CLAUDE_WIKI_DIR`, `~/claude-wiki`, `/home/user/claude-wiki`, or three levels up from this skill's real path. In a cloud session without it, attach the user's own `claude-wiki` repo (add_repo) and clone it. Run `git -C "$WIKI" pull --ff-only` (ignore failures if offline).

## 2. Search
1. `INDEX.md` first (titles plus keywords), and `memory.md` (one-line facts and preferences).
2. Then full text: `rg -i -n '<terms>|<exact error fragment>' "$WIKI/kb"`. Try synonyms (e.g. "UAC" / "elevated" / "admin"; "compose" / "docker").
3. Read the matching entry or entries in full.

For questions about the user's goals, priorities or how they like to work, read `profile/about-me.md`.

## 3. Answer
- Lead with the fix (commands/code), then cause in one line, then any "Didn't work" items so we don't repeat them.
- Cite the entry path (`kb/<topic>/<slug>.md`).
- If the entry looks stale or doesn't quite match the current problem, say so.
- Nothing found: say so plainly, don't make up a past fix. Once it's solved, offer to stash it.
