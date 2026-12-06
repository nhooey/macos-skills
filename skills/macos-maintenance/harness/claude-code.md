# Claude Code harness details

## Skill paths and scripts

In Claude Code, invoke the bundled Spotlight repair script using `${CLAUDE_SKILL_DIR}`:

```bash
"${CLAUDE_SKILL_DIR}/scripts/spotlight-repair" check
```

Give the user that resolved absolute path for `fix`, `restart`, and `rebuild` commands they run in their own terminal.

## Preferences injection

Claude Code supports inline shell expansion for reading user and project preferences files:

!`cat "${CLAUDE_SKILL_DIR}/../macos-maintenance.preferences.md" "${CLAUDE_SKILL_DIR}/../macos-hygiene-trash-for-ad-hoc-deletes.preferences.md" "${CLAUDE_PROJECT_DIR}/.agents/skills/macos-maintenance.preferences.md" "${CLAUDE_PROJECT_DIR}/.agents/skills/macos-hygiene-trash-for-ad-hoc-deletes.preferences.md" 2>/dev/null || true`

## Safety hooks and browser sessions

- If a Claude Code safety hook blocks `rm -rf` outside the working directory during disk cleanup, give the user the exact command with every path written out instead of working around the hook.
- Quitting Chrome to clear Chromium code-signing clones stops Claude in Chrome; ask before quitting an active browser session.
