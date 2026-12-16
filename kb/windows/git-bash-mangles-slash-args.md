---
title: Git Bash rewrites /switch arguments passed to Windows programs
date: 2026-12-16
tags: [windows, git-bash, msys, cmd, mklink, symlink, junction]
source: claude-wiki install.sh
---

## Symptom
From Git Bash, `cmd //c mklink /J "C:\path\link" "C:\path\target"` fails with:
`Invalid switch - "C:\Users\<you>\.claude\skills\wiki-stash".`

## Cause
MSYS path conversion: Git Bash rewrites arguments that look like Unix paths (`/J`) before passing them to native Windows programs, so `mklink` never sees its `/J` switch.

## Fix
Don't call `cmd` from bash with slash switches. Use PowerShell with Windows paths inside one quoted string:
```bash
powershell.exe -NoProfile -NonInteractive -Command \
  "New-Item -ItemType Junction -Path '$(cygpath -w "$dst")' -Target '$(cygpath -w "$src")' | Out-Null"
```
Alternatives: `MSYS_NO_PATHCONV=1 cmd /c mklink /J ...` or doubled slashes (`//J`), but both are easy to get wrong.

Related Windows link facts:
- Symlinks (`ln -s` with `MSYS=winsymlinks:nativestrict`, or `mklink /D`) need **Developer Mode** or admin. Without `nativestrict`, Git Bash's `ln -s` silently makes a **copy**.
- Directory **junctions** need no special rights, so they're the fallback for linking folders. There's no file equivalent (hardlinks break when git replaces the file).

## Verify
`ls -l` in Git Bash shows the junction as a link; `dir` in cmd shows `<JUNCTION>`.

## Didn't work
- `cmd //c mklink /J ...` from Git Bash: `/J` gets mangled (above).
