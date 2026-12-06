# Spotlight index repair

`/Applications` and user home directories live on `/System/Volumes/Data`, which has a separate Spotlight index from the sealed system volume at `/`.

- **Check the Data volume:** `mdutil -s /` can report `"Indexing enabled."` while `mdutil -s /System/Volumes/Data` reports `"Error: unknown indexing state."`, and `mdutil -i on` fails with `-405`.
- **`mdutil -E /` does not fix `/Applications`:** it rebuilds only the system volume's index and leaves Data broken.
- **Broken Data indexes silently drop imports:** `mdimport` exits 0 without indexing until `mds` reloads the volume index.
- **SIP blocks `launchctl kickstart`:** while SIP is enabled, `launchctl kickstart` refuses `com.apple.metadata.mds` (error 150); ending `mds` by PID lets launchd restart it immediately.

## Bundled script: `scripts/spotlight-repair`

`scripts/spotlight-repair` uses only built-in macOS tools and checks app bundles directly under `/Applications`, `/Applications/Utilities`, and `~/Applications`.
Invoke it by its full path, and give the user that full path for commands they run.

| Command            | Behaviour                                                                            | Needs `sudo`  |
| ------------------ | ------------------------------------------------------------------------------------ | ------------- |
| `check` (default)  | Prints each volume's state and apps Spotlight misses; exits 1 if anything is off     | No            |
| `fix`              | Runs `check`, restarts `mds` if Data is not enabled, imports missing apps, re-checks | For `restart` |
| `restart`          | Ends `mds` by PID; launchd spawns a new instance that reloads the volume indexes     | Yes           |
| `import [PATH...]` | Runs `mdimport` on given paths, or on all missing apps when omitted                  | No            |
| `rebuild`          | Runs `mdutil -E /System/Volumes/Data` to erase and rebuild the Data volume's index   | Yes           |

## Repair order (mildest step first)

1. Run `scripts/spotlight-repair check` yourself (read-only).
2. Ask the user to run `scripts/spotlight-repair fix` in their own terminal (`shell-hygiene`).
3. If `fix` reports the Data index is still broken, ask the user to run `scripts/spotlight-repair rebuild`; search results remain incomplete until rebuilding finishes (minutes to hours), and `check` confirms when state returns to `"Indexing enabled."`.
4. Reboot the Mac only if `rebuild` also fails.

If Data is enabled but one specific app stays missing after `import`, check System Settings -> Spotlight -> Search Privacy or inspect what the importer sees with `mdimport -t -d1 <app>`.
