# Ad-hoc deletes with `/usr/bin/trash`

On macOS, move files and folders you delete yourself during a session (outside repository code) to the Trash, named path by named path, so the user can recover them:

```bash
/usr/bin/trash --verbose --stopOnError build/old-report.html notes.tmp
```

- `--verbose` prints each path as it moves.
- `--stopOnError` stops at the first failure instead of continuing.
- Never move files into `~/.Trash` manually, and list paths before naming them (`shell-hygiene`).

## When to use `rm` instead

Use `rm` on named paths, and state which reason applies, when:

- **Space must be reclaimed immediately:** large build outputs or a full disk.
- **The path is throwaway:** inside the session's scratch directory or another temporary directory you created.

## Never in repository code

This rule applies only to ad-hoc agent cleanup.
Committed scripts, Makefiles, and dev shell commands must stay portable: use `rm` on named paths and never branch on macOS to call `trash`.

## Preferences

Check for user or project overrides in `macos-maintenance.preferences.md` (or `macos-hygiene-trash-for-ad-hoc-deletes.preferences.md`) beside this skill's directory, then in `.agents/skills/` inside the project.
Project preferences override user preferences, and user preferences override defaults.
