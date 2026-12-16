---
name: wiki-stash
description: Save a fix, workaround or how-to to the user's personal wiki (the claude-wiki repo) for later recall. Use when the user says "stash this", "save this to the wiki", "remember this fix", "write this down for next time". Also offer it (one line, don't do it unasked) after solving a non-trivial problem that took real debugging.
---

# Stash an entry in the wiki

## 1. Find the wiki
First of these that contains `INDEX.md` (normally a git checkout of `claude-wiki`):
1. `$CLAUDE_WIKI_DIR`
2. `~/claude-wiki`
3. `/home/user/claude-wiki` (cloud sessions)
4. the repo containing this skill: `dirname "$(readlink -f <this SKILL.md>)"`, three levels up

None found: in a cloud session, attach the user's own `claude-wiki` repo (add_repo) and clone it; locally, tell the user and stop.

Then, if it's a git checkout, `git -C "$WIKI" pull --ff-only` so you don't clobber entries from other sessions. If it isn't (installed from a ZIP), write the entry anyway, skip step 6, and tell the user it's saved locally only.

## 2. Check for an existing entry
Grep `INDEX.md` and `kb/` for the key error string and terms. If there's already an entry for this problem, **update it** (add what's new, bump `date`) instead of making a new one.

## 3. Write the entry
- Path: `kb/<topic>/<kebab-slug>.md`. Reuse an existing topic folder if one fits (`ls kb/`); create a new one only if none does.
- Format: follow `TEMPLATE.md` exactly (frontmatter + Symptom / Cause / Fix / Verify / Didn't work).
- Pull facts from the actual session: real commands, real error text, real file paths, commit/PR refs. **Don't invent** "didn't work" items; leave that section out if nothing failed.
- Keep it short. It's a reference card, not a story.

## 4. Sanitize (mandatory)
Before committing, scan the diff and replace with placeholders: secrets/tokens, hostnames, IPs, domains of private infra, home network layout, customer names, coworker names, email addresses. Use `<host>`, `<ip>`, `<customer>`, `<coworker>`.

## 5. Index it
Add one line to `INDEX.md` under the topic heading (create the heading if needed), newest first:
`- [Title](kb/<topic>/<slug>.md) — comma-separated keywords and error strings`

## 6. Commit and push
```bash
git -C "$WIKI" add -A && git -C "$WIKI" commit -m "wiki: <title>"
git -C "$WIKI" push origin HEAD:main
```
If the push is rejected because `main` moved, `git pull --rebase` and push again. If the session only lets you push to a designated branch, push there and tell the user it needs merging. If there are no push credentials, leave the commit local and say so.

Reply with one line: the entry path and its title.
