# Programming

## Fast directory scanning

- Prefer `dua` over `du -sh` for fast directory breakdown on macOS APFS.
- Still use `df -k /System/Volumes/Data` before and after deletion as the ground truth for space reclaimed on APFS clones.

## Rust `target/` folders

Build artifacts inside each repo (often 1 to 40G per repo) are rebuilt by the next `cargo build`.

- Find candidates: `find <code roots> -maxdepth 5 -type d -name target -prune`, keeping only directories with a sibling `Cargo.toml`.
- Include sibling `*.worktrees/` directories and coding-agent worktree roots (such as `~/.gemini/antigravity-cli/worktrees`) alongside normal code roots when scanning.
- Check idleness with `stat -f '%Sm' -t '%Y-%m-%d' <repo>/target/debug`.
- Skip repos with an active `cargo` or `rustc` process, or repos built by a running service or agent session.

## Coding-agent transcripts and logs

- Check coding-agent transcript and log directories (such as `~/.gemini/antigravity-cli/` and `~/.local/share/claude-transcripts-archive/`) during home-directory triage.
- Ask before deleting session history, logs, or archived transcripts.

## JetBrains IDEs

Each IDE version maintains its own folders, and previous versions' folders remain after upgrades:

| Path                                                         | Contents                                 |
| ------------------------------------------------------------ | ---------------------------------------- |
| `~/Library/Caches/JetBrains/<Product><version>`              | Indexes and that version's Local History |
| `~/Library/Logs/JetBrains/<Product><version>`                | Logs                                     |
| `~/Library/Application Support/JetBrains/<Product><version>` | Settings and plugins                     |

Discovery rule: compare folder versions against each installed IDE's `CFBundleShortVersionString`.
Older versions' caches can be removed, but tell the user that Local History is removed with them.
Settings folders are not caches; the installed version imports them once.

## Homebrew

- Preview with `brew cleanup -n --prune=all`.
- Remove downloaded bottles and casks in `~/Library/Caches/Homebrew` with `brew cleanup --prune=all`; installed apps remain untouched.

## Language package caches

| Tool   | Cleanup command                         | Fallback when not on `PATH`        |
| ------ | --------------------------------------- | ---------------------------------- |
| pip    | `pip3 cache purge`                      | Delete `pip3 cache dir`'s folder   |
| Go     | `go clean -cache`                       | Delete `~/Library/Caches/go-build` |
| Poetry | `poetry cache clear --all <cache name>` | Delete `~/Library/Caches/pypoetry` |

In Nix setups, `go` and `poetry` are often available only inside project dev shells.

## Docker and OrbStack

On OrbStack 2.2, `~/OrbStack` is a live view into machines and Docker, not ordinary folders: delete through `docker` and `orb`, never in Finder.

- **Docker:** inspect unused space with `docker system df`; remove unused images by name with `docker rmi <repo:tag>`, keeping images referenced by containers (`docker ps -a`).
- **Machines:** inspect sizes with `orb list`; clean NixOS machines from inside as described in [Nix](disk-space-nix.md).
- Reclaimed space appears on macOS via `df` once OrbStack shrinks its disk image.
