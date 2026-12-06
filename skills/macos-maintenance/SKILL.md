---
name: macos-maintenance
description: Use on macOS for disk space, ad-hoc file deletion, Spotlight/mdfind issues, or log, crash, and launchd triage.
---

# macOS maintenance

Router for macOS maintenance tasks.
Load the matching topic reference before acting.

## Topic routing

| Task                                                                    | Read                                                                         |
| ----------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| Freeing disk space, APFS clone sizing, cache or VM cleanup              | [references/disk-space.md](references/disk-space.md)                         |
| Chromium code-signing clones (`*.code_sign_clone`)                      | [references/disk-space-browsers.md](references/disk-space-browsers.md)       |
| Rust `target/`, JetBrains, Homebrew, language caches, Docker / OrbStack | [references/disk-space-programming.md](references/disk-space-programming.md) |
| Nix store generations, GC roots, and NixOS VMs                          | [references/disk-space-nix.md](references/disk-space-nix.md)                 |
| Ad-hoc file or folder deletion outside repository code                  | [references/trash.md](references/trash.md)                                   |
| Spotlight or `mdfind` missing apps, `-405`, or unknown indexing state   | [references/spotlight-repair.md](references/spotlight-repair.md)             |
| Unified log queries, crash reports, launchd job states, empty `log`     | [references/unified-log-triage.md](references/unified-log-triage.md)         |

## Non-obvious macOS gotchas

- **Ad-hoc deletes:** Use `/usr/bin/trash --verbose --stopOnError <paths>` for session cleanup outside repository code, never `rm` unless reclaiming space or removing scratch paths, and never `trash` inside committed scripts.
- **Disk space:** Measure free space on `/System/Volumes/Data` with `df -k` before and after each delete; `du` overstates APFS clones (`cp -c`, Chromium `.code_sign_clone`, Nix store copies).
- **Spotlight:** `/Applications` lives on `/System/Volumes/Data`, so `mdutil -E /` does nothing for it and `mdutil -i on` fails with `-405`; SIP blocks `launchctl kickstart com.apple.metadata.mds` (error 150), so restart `mds` by PID via `scripts/spotlight-repair`.
- **Unified logs:** Always invoke `/usr/bin/log`, because zsh's `log` builtin shadows it and `2>/dev/null` hides `log: too many arguments` as empty output.

## Optional context

- **Claude Code harness details:** [harness/claude-code.md](harness/claude-code.md)
- **Step-by-step worked examples (standard tier):** [model-tiers/standard.md](model-tiers/standard.md)

## Related skills

Load this alongside this skill when it applies and appears in your listing:

- `shell-hygiene`: naming paths explicitly after listing them, asking before machine-wide actions or `sudo` commands, and signalling only a confirmed PID.
