# Nix

## Host store

`/nix/store` retains every path referenced by a system generation, profile, or GC root, so garbage collection only frees unreferenced paths.

### Audit GC roots first

Check what is pinning store paths before running `nix-collect-garbage`:

- **Per-user roots:** inspect `/nix/var/nix/gcroots/per-user/$USER/` for old profiles and pinned outputs.
- **Auto roots:** inspect `/nix/var/nix/gcroots/auto/` for stale `.direnv/` links, cached devshell exports, and stray `result` or `.devenv` symlinks.
- **Standalone Home Manager profiles:** check `~/.local/state/nix/profiles/home-manager*` for orphaned generations that are no longer managed by nix-darwin.

### Prune generations and run GC

- **System generations:** list nix-darwin generations with `ls -l /nix/var/nix/profiles/ | grep system-`.
- **Root vs. user pruning:** user-level `LaunchAgent`s cannot delete root-owned `/nix/var/nix/profiles/system-*` generations, so pruning system generations requires a root `LaunchDaemon` (`nix.gc`) or `sudo`.
- **Scheduled retention:** read the `org.nixos.nix-gc` retention window with `plutil -p /Library/LaunchDaemons/org.nixos.nix-gc.plist`.
- **Manual collection:** a one-off `sudo nix-collect-garbage --delete-older-than <age>` frees only what older generations held; ask before running it because rollback past that age is lost.
- **`keep-outputs = true` caveat:** do not disable `keep-outputs = true` blindly when using `nix-direnv`, because devshell toolchains will re-download after every GC; unpin stale GC roots first and measure `df` before changing retention settings.

### macOS App Management TCC block on `/nix/store/*.app`

macOS TCC can block `nix-daemon` from unlinking `.app` bundles with `fchmodat ... .app: Operation not permitted` when `com.apple.provenance` or `com.apple.macl` extended attributes are present.

1. Grant **App Management** to your terminal in System Settings → Privacy & Security → App Management.
2. Strip `com.apple.provenance` first if needed with `sudo xattr -dr com.apple.provenance <app-path>`.
3. Delete the blocked store path locally bypassing `nix-daemon` via `sudo nix-store --store local --delete <store-path>`.
4. Finish collection and deduplication with `sudo nix-collect-garbage --delete-older-than <age> && nix store optimise`.

## Nix inside a VM

A NixOS VM in OrbStack or another hypervisor keeps its own store, often larger than the host's.

- Enumerate all NixOS VMs with `orb list` rather than assuming a single hardcoded VM name.
- After confirming no build is running inside a VM, run `orb -m <machine> -u root nix-collect-garbage -d`.
- `-d` deletes all old generations in that VM, preventing rollback.
- Measure both inside (`df -h /`) and on macOS (`df -k /System/Volumes/Data`) after the VM disk image shrinks.
