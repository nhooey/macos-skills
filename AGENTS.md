# macos-skills

Coding-agent skills for macOS, packaged as a Nix flake. Each skill is a directory under `skills/` with a `SKILL.md`, built by agent-skills-nix; the bats suites for the skills' scripts and `scripts/macos-skills` live in `tests/`.

## Build and test

- `nix develop`: the dev shell; project AI skills are declared in `.agents/skills.yaml` and reconciled with `nix run github:nhooey/agent-skills-nix#reconcile`.
- `nix build`: builds every skill under `skills/` as a package, and the aggregate.
- `nix flake check`: runs `macos-skills all`, and fails on any file `nix fmt` would change.
- `macos-skills lint | test | all`: in the dev shell, shellcheck over the skills' scripts and `scripts/`, the bats suites under `tests/` (`test` passes its arguments to bats), or both; `macos-skills --help` lists the options.
- `nix fmt`: formats Nix files with `nixfmt` (and checks them with `nixf-diagnose`), YAML files with `yamlfmt`, and Markdown files with `markdown-sentence-per-line`.
