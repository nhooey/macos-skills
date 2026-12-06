# Disk space on macOS

## Measure on the Data volume

- Read free space with `df -k /System/Volumes/Data`; `/` is the sealed system volume and does not reflect user disk space.
- Record free KiB before and after each deletion; the `df` delta is the only reliable measure of space freed.
- Size one level at a time with `du -xsh`, largest branch first: `~/Library/Caches`, `~/Library/Application Support`, home folders, `/Applications`, and the per-user temp root.
- Run full home-folder `du` scans in the background, as they can take over 10 minutes.

## APFS clones

APFS clones (`cp -c` and self-cloned app bundles) share blocks with their source until modified.
`du` counts each clone in full, so deleting clones can free far less than `du` reports.
Report clone-heavy folder sizes as nominal and their gain as unknown until `df` is checked after deletion.

## Discovery rules

Paths shift across macOS and app versions, so discover them on the host rather than trusting fixed paths:

| Target                 | Discovery command                                                                  |
| ---------------------- | ---------------------------------------------------------------------------------- |
| Per-user temp / C / X  | `getconf DARWIN_USER_TEMP_DIR` (`../C` is caches, `../X` is code signing)          |
| App caches             | `du -xsh ~/Library/Caches/*`                                                       |
| App data and settings  | `~/Library/Application Support/<vendor>` and `~/Library/Containers/<bundle id>`    |
| Installed app version  | `defaults read "/Applications/<App>.app/Contents/Info" CFBundleShortVersionString` |
| Open handles in folder | `lsof +D <folder>` (exit 1 with no output means nothing is open)                   |
| Tool cache location    | Query the tool directly (`pip3 cache dir`, `go env GOCACHE`)                       |

## Safe deletion

- Prefer the owning tool's cleanup command (`brew cleanup`, `pip3 cache purge`, `docker rmi`, `nix-collect-garbage`) over manual folder deletion.
- Name every path explicitly after listing it (`shell-hygiene`); never delete by glob, unchecked variable, or whole cache root.
- Moving to the Trash frees no space until the Trash is emptied.
- Check what a folder holds besides cache before deleting (for example, JetBrains cache directories also hold Local History).
- Ask before deleting user files, app data, VM images, or installed apps.

## Category references

- [Browsers](disk-space-browsers.md): Chromium code-signing clones.
- [Programming](disk-space-programming.md): Rust `target/`, JetBrains caches, Homebrew, language caches, Docker and OrbStack.
- [Nix](disk-space-nix.md): system generations, garbage collection, and Nix inside VMs.
