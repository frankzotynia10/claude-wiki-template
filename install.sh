#!/usr/bin/env bash
# Install claude-wiki into ~/.claude. Idempotent; safe to re-run.
# --memory-mirror:    turn on the hook that copies Claude Code memories to memory.md and pushes them (off by default)
# --no-memory-mirror: turn it off again
# Neither: keep whatever is installed now.
set -euo pipefail

MIRROR=keep
for a in "$@"; do
  case "$a" in
    --memory-mirror) MIRROR=on ;;
    --no-memory-mirror) MIRROR=off ;;
    *) echo "error: unknown option: $a (supported: --memory-mirror, --no-memory-mirror)"; exit 1 ;;
  esac
done

# Git Bash on Windows: make ln -s create real symlinks (Developer Mode) or fail, never silent copies.
export MSYS=winsymlinks:nativestrict

PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null && "$c" -c 'import sys; assert sys.version_info[0] == 3' 2>/dev/null; then PY="$c"; break; fi
done
[ -n "$PY" ] || { echo "error: Python 3 not found (on Windows install it from python.org, not the Store stub)"; exit 1; }

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
mkdir -p "$CLAUDE_HOME/skills"

link() { # src-dir dst
  if [ -e "$2" ] && [ "$(readlink -f "$2")" = "$(readlink -f "$1")" ]; then echo "ok: $2"; return; fi
  if [ -e "$2" ] || [ -L "$2" ]; then
    echo "skip: $2 already exists and points elsewhere (move it aside to let install manage it)"; return
  fi
  if ln -sfn "$1" "$2" 2>/dev/null && [ -L "$2" ]; then echo "linked: $2 -> $1"; return; fi
  # Windows without Developer Mode: a directory junction needs no special rights.
  # Done via PowerShell: Git Bash rewrites slash-arguments like mklink's /J before cmd sees them.
  if command -v cygpath >/dev/null && command -v powershell.exe >/dev/null \
     && powershell.exe -NoProfile -NonInteractive -Command \
        "New-Item -ItemType Junction -Path '$(cygpath -w "$2")' -Target '$(cygpath -w "$1")' | Out-Null" \
     && [ -d "$2" ]; then
    echo "junction: $2 -> $1"; return
  fi
  echo "error: can't link $2 -> $1"; exit 1
}

# 1. Skills: wiki-stash, wiki-recall, handoff (/handoff)
for s in wiki-stash wiki-recall handoff; do link "$REPO/.claude/skills/$s" "$CLAUDE_HOME/skills/$s"; done
# /handoff used to be a command file; remove that old link if present
old="$CLAUDE_HOME/commands/handoff.md"
if [ -L "$old" ] || { [ -f "$old" ] && grep -q 'HANDOFF.md' "$old"; }; then rm -f "$old"; echo "removed old command: $old"; fi

# 2. Merge SessionStart hooks into settings.json: handoff note + wiki refresh/index
SETTINGS="$CLAUDE_HOME/settings.json"
[ -f "$SETTINGS" ] && cp "$SETTINGS" "$SETTINGS.bak.$(date +%Y%m%d%H%M%S)"
"$PY" - "$SETTINGS" "$REPO" "$MIRROR" <<'PY'
import json, os, sys
path, repo, mirror = sys.argv[1], sys.argv[2], sys.argv[3]
# Explicit UTF-8: Python on Windows defaults to cp1252 and would garble non-ASCII settings.
s = json.load(open(path, encoding="utf-8-sig")) if os.path.exists(path) and os.path.getsize(path) else {}
hooks = s.setdefault("hooks", {})
if mirror == "keep":
    mirror = "on" if any("kits/memory/on-write.sh" in h.get("command", "") for x in hooks.get("PostToolUse", []) for h in x.get("hooks", [])) else "off"
wanted = [  # (event, hook group)
    ("SessionStart", json.load(open(f"{repo}/kits/handoff/hooks.json", encoding="utf-8"))["hooks"]["SessionStart"][0]),
    ("SessionStart", {"matcher": "startup|clear", "hooks": [{"type": "command", "command": f'bash "{repo}/kits/wiki/session-start.sh"'}]}),
    ("PostToolUse", {"matcher": "Write|Edit|MultiEdit", "hooks": [{"type": "command", "command": f'bash "{repo}/kits/memory/on-write.sh"'}]}),
]
for event, g in wanted:
    groups = hooks.setdefault(event, [])
    cmd = g["hooks"][0]["command"]
    script = cmd.split("kits/")[-1].rstrip('"') if "kits/" in cmd else None
    # drop this script's hooks from older installs (old command format, repo path or matcher)
    for old in groups:
        old["hooks"] = [h for h in old.get("hooks", []) if (h.get("command") == cmd and old.get("matcher") == g["matcher"])
                        or not (h.get("command") == cmd or (script and ("kits/" + script) in h.get("command", "")))]
    if script == "memory/on-write.sh" and mirror == "off":
        for old in groups:
            old["hooks"] = [h for h in old["hooks"] if h.get("command") != cmd]
    groups[:] = [x for x in groups if x["hooks"]]
    if script == "memory/on-write.sh" and mirror == "off":
        if not groups: del hooks[event]
        print("hook: memory mirror off"); continue
    if any(h.get("command") == cmd for x in groups for h in x["hooks"]):
        print("hook: already present:", cmd[:60])
    else:
        groups.append(g); print("hook: added:", cmd[:60])
with open(path, "w", encoding="utf-8") as f:
    json.dump(s, f, indent=2, ensure_ascii=False); f.write("\n")
PY

# 3. Global gitignore for handoff notes
GI="$(git config --global core.excludesFile || true)"
if [ -z "$GI" ]; then GI="$HOME/.config/git/ignore"; mkdir -p "$(dirname "$GI")"; git config --global core.excludesFile "$GI"; fi
GI="${GI/#\~/$HOME}"; touch "$GI"
grep -qxF '.claude/HANDOFF.md' "$GI" || { echo '.claude/HANDOFF.md' >> "$GI"; echo "gitignore: added to $GI"; }

# 4. Clean up the old CLAUDE.md pointer from earlier installs (the wiki hook replaces it)
MEM="$CLAUDE_HOME/CLAUDE.md"
if [ -f "$MEM" ] && grep -q 'BEGIN claude-wiki' "$MEM"; then
  sed -i.bak '/<!-- BEGIN claude-wiki -->/,/<!-- END claude-wiki -->/d' "$MEM"; echo "memory: removed old pointer from $MEM"
fi

echo "done. Restart Claude Code to pick up the skills, command and hook."
