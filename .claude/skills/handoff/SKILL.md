---
name: handoff
description: Write a short handover note to .claude/HANDOFF.md so the next session (after /clear) picks up cleanly. Run only when the user types /handoff.
disable-model-invocation: true
---
Write a handover note for the next session and save it to `.claude/HANDOFF.md` in the current project (overwrite any existing file).

Rules:
- 15 lines max. Terse bullets, no prose. No secrets, hostnames, IPs or personal names.
- First line: `# Handoff — <UTC timestamp> — branch <current git branch>`
- Sections, in this order:
  1. **Goal**: what we're trying to accomplish (1 line).
  2. **State**: what's done and verified working (commit SHAs if relevant).
  3. **Tried and failed**: each approach that didn't work and *why*. Most important section.
  4. **Exact commands**: test/build commands, and the exact failure output if something is broken.
  5. **Next step**: the single next concrete action.
  6. **Key files**: paths that matter, `file:line` where useful.

$ARGUMENTS

If something we solved this session is worth keeping long-term, say so and offer to stash it in the wiki (wiki-stash skill).

After writing the file, reply with only: "Handoff saved. Run /clear to start fresh with it loaded."
