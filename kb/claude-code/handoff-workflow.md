---
title: Manual context handover instead of auto-compaction
date: 2026-12-15
tags: [claude-code, hooks, context, compaction]
source: kits/handoff in this repo
---

## Symptom
Long sessions auto-compact; the summary is lossy and drops failed attempts and exact error text, so the session repeats mistakes.

## Fix
`.claude/skills/handoff` + `kits/handoff/hooks.json` (installed by `install.sh`):
- `/handoff [focus]` writes `.claude/HANDOFF.md` (15 lines or fewer: goal, state, tried and failed + why, exact commands, next step, key files).
- `SessionStart` hook (matcher `startup|clear`) injects the note's text into the new session's context.
- Workflow: finish a task → `/handoff` → `/clear`.
- `HANDOFF.md` is in the global gitignore so it never gets committed.

Hook command (stdout from a SessionStart hook is added to context):
```bash
f="$CLAUDE_PROJECT_DIR/.claude/HANDOFF.md"; if [ -f "$f" ]; then echo '## Handoff from previous session'; cat "$f"; fi; exit 0
```

## Gotchas
- Cloud sessions: the note dies with the container. `/clear` within one cloud session works; a new cloud session won't see it.
- `startup` loads old notes too. Change the matcher to `clear` only if that's annoying.
- The "2.26x tokens after compaction" claim from Reddit was an uncontrolled week-over-week comparison. The real win is keeping the details you choose to keep.
- `/compact <focus instructions>` is the lighter alternative.
