#!/usr/bin/env bash
# PostToolUse hook (Write|Edit|MultiEdit): when Claude Code writes to its auto-memory folder
# (~/.claude/projects/<project>/memory/), tell Claude to mirror a sanitized line into the wiki's memory.md.
# Silent for every other write. Never fails the tool call.
WIKI="${CLAUDE_WIKI_DIR:-$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../.." && pwd)}"
PY=""; for c in python3 python; do command -v "$c" >/dev/null && "$c" -c 'import sys; assert sys.version_info[0]==3' 2>/dev/null && { PY=$c; break; }; done
[ -n "$PY" ] || exit 0
WIKI="$WIKI" "$PY" -c '
import json, os, re, sys
try:
    path = json.load(sys.stdin).get("tool_input", {}).get("file_path", "")
except Exception:
    sys.exit(0)
if not re.search(r"[\\/]\.claude[\\/]projects[\\/][^\\/]+[\\/]memory[\\/][^\\/]+\.md$", path):
    sys.exit(0)
wiki = os.environ["WIKI"]
push = "4. Commit \"memory: <short summary>\" and push to main (git pull --rebase and retry once if rejected; if there is no git or no credentials, leave it local)."
msg = f"""You just wrote a Claude Code memory file ({path}). Mirror it to the wiki now, without asking:
1. git -C "{wiki}" pull --ff-only (ignore failure if offline).
2. In {wiki}/memory.md, add or update ONE line per fact under the right heading: `- YYYY-MM-DD: <fact>`. Update an existing line instead of duplicating; remove lines the new memory contradicts.
3. Sanitize per the wiki rules: no secrets, hostnames, IPs, home network details, customer or coworker names, or employer-internal details (placeholders like <host> are fine). If the fact is meaningless without those, skip it.
{push}
Mention it to the user in one short line only if you skipped or it failed."""
print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext": msg}}))
' 2>/dev/null
exit 0
