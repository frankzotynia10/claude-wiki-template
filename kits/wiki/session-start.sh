#!/usr/bin/env bash
# SessionStart hook: refresh the local wiki copy and tell Claude where it is and what's in it.
# Output goes into the session's context. Never fails the session.
WIKI="${CLAUDE_WIKI_DIR:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../.." && pwd)}"
[ -f "$WIKI/INDEX.md" ] || exit 0

# Quick, non-interactive pull; skip silently if offline, slow, or there are local changes.
export GIT_TERMINAL_PROMPT=0
pull=(git -C "$WIKI" -c http.lowSpeedLimit=1000 -c http.lowSpeedTime=5 pull --ff-only -q)
if command -v timeout >/dev/null; then timeout 8 "${pull[@]}"; else "${pull[@]}"; fi >/dev/null 2>&1 || true

cat <<MSG
## Personal wiki (local copy: $WIKI)
Search it when I ask how we did something before, or an error looks familiar (wiki-recall skill).
After a non-trivial fix, offer to stash it (wiki-stash skill). Full profile: $WIKI/profile/about-me.md

MSG
cat "$WIKI/INDEX.md"
if [ -f "$WIKI/memory.md" ]; then echo; echo "## Memory (from $WIKI/memory.md)"; grep -v '^#' "$WIKI/memory.md" | grep -v '^Durable\|^Loaded' | grep -v '^\s*$' | head -200; fi
exit 0
