# macos-skills

Coding-agent skills for macOS, packaged as a Nix flake.

Each skill is a self-contained directory under [`skills/`](skills/) with a `SKILL.md` (frontmatter + instructions) that an agent loads on demand.
The flake builds every skill into an installable package and exposes apps that reconcile an agent's skill directory to exactly the set this flake declares.
Skills are built by [`agent-skills-nix`](https://github.com/nhooey/agent-skills-nix).

## Skills

| Skill                                                    | What it does                                                                                                                                                                                                                                    |
| -------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`macos-maintenance`](skills/macos-maintenance/SKILL.md) | Router for macOS maintenance with topic references: disk space and APFS clone sizing (browsers, programming, Nix), ad-hoc `/usr/bin/trash` deletes, Spotlight Data-volume index repair (`scripts/spotlight-repair`), and `/usr/bin/log` triage. |

Topic references under [`skills/macos-maintenance/references/`](skills/macos-maintenance/references/):

- [`disk-space.md`](skills/macos-maintenance/references/disk-space.md): measures free space on `/System/Volumes/Data` with `df` (since `du` overstates APFS clones), discovers moving cache paths, and links category guides for [browsers](skills/macos-maintenance/references/disk-space-browsers.md), [programming](skills/macos-maintenance/references/disk-space-programming.md), and [Nix](skills/macos-maintenance/references/disk-space-nix.md).
- [`trash.md`](skills/macos-maintenance/references/trash.md): moves ad-hoc agent deletes outside repository code to the Trash with `/usr/bin/trash --verbose --stopOnError`, reserving `rm` for space reclamation and scratch directories and keeping committed scripts portable.
- [`spotlight-repair.md`](skills/macos-maintenance/references/spotlight-repair.md): diagnoses why Spotlight misses apps on `/System/Volumes/Data` and repairs the index mildest step first (restart `mds` by PID, re-import, rebuild) with `scripts/spotlight-repair`.
- [`unified-log-triage.md`](skills/macos-maintenance/references/unified-log-triage.md): triages unified logs, crash reports, and launchd jobs using `/usr/bin/log` (avoiding zsh's `log` builtin), proves queries before trusting empty output, counts by process, and separates routine Apple daemon noise from real faults.

Optional companion files:

- [`harness/claude-code.md`](skills/macos-maintenance/harness/claude-code.md): Claude Code path variables, preferences expansion, safety-hook handoff, and Chrome automation notes.
- [`model-tiers/standard.md`](skills/macos-maintenance/model-tiers/standard.md): step-by-step worked command examples for standard-tier models.

## Install

Each skill is an output package, plus an aggregate `default` that bundles them all.

```bash
# Preview what installing every skill would change, without writing anything
nix run github:nhooey/macos-skills#preview

# Install all skills into the agent's skill directory
nix run github:nhooey/macos-skills#install

# Converge the skill directory to exactly this flake's declared set
nix run github:nhooey/macos-skills#reconcile

# Remove the skills this flake installed
nix run github:nhooey/macos-skills#uninstall

# Remove only this flake's broken (garbage-collected) skill entries
nix run github:nhooey/macos-skills#reap

# Remove every skill entry this flake owns, live or broken
nix run github:nhooey/macos-skills#purge
```

`nix run github:nhooey/macos-skills` with no app name runs `preview`.

Package outputs:

- `agent-skills-nhooey-macos-all`: the aggregate of every skill (also `default`)
- `agent-skill-nhooey-macos-maintenance`

## Development

```bash
nix develop        # enter the dev shell; run `menu` to list commands
macos-skills lint  # in the dev shell: shellcheck the skills' scripts and scripts/
macos-skills test  # in the dev shell: the bats suites in tests/ (args pass to bats)
nix fmt            # nixfmt + nixf-diagnose over *.nix, yamlfmt over *.yaml, markdown-sentence-per-line over *.md
nix flake check    # the treefmt check, plus `macos-skills all`
```
