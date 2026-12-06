---
tier: standard
min-era: 2024
---

# Worked examples (standard tier)

Concrete command walkthroughs for smaller or standard-tier models.

## Unified log triage: count faults by process

1. Verify `/usr/bin/log` returns entries before adding any predicate:

```bash
/usr/bin/log show --last 1m --style compact | head -3
```

2. Rank processes by fault count over the last hour (replace `fault` with `error` for errors):

```bash
/usr/bin/log show --last 1h --predicate 'messageType == fault' --style ndjson |
  python3 -I -c '
import sys, json, collections
c = collections.Counter()
for line in sys.stdin:
    try: c[json.loads(line).get("processImagePath", "").rsplit("/", 1)[-1]] += 1
    except ValueError: pass
for p, n in c.most_common(15): print(f"{n:7} {p}")'
```

3. Inspect a specific process with surrounding context:

```bash
/usr/bin/log show --last 15m --predicate 'process == "<name>"' --style compact
```

4. Check non-Apple launchd jobs with non-zero positive exit codes:

```bash
launchctl list | awk 'NR>1 && $2 > 0 && $3 !~ /^com[.]apple[.]/'
```

## Disk space: measure before and after deletion

1. Record baseline free space on the Data volume:

```bash
df -k /System/Volumes/Data
```

2. Size top-level candidates one level at a time:

```bash
du -xsh ~/Library/Caches/* | sort -h | tail -20
```

3. Inspect Chromium code-signing clones without deleting open ones:

```bash
clone_root="$(dirname "$(getconf DARWIN_USER_TEMP_DIR)")/X"
ls -la "$clone_root"/*.code_sign_clone
lsof +D "$clone_root/<bundle-id>.code_sign_clone"
```

4. Find idle Rust `target/` directories that sit beside a `Cargo.toml`:

```bash
find ~/git -maxdepth 5 -type d -name target -prune
stat -f '%Sm' -t '%Y-%m-%d' <repo>/target/debug
```

5. After deleting explicitly named paths, re-run `df -k /System/Volumes/Data` and report the KiB difference.

## Spotlight repair: mildest-step-first sequence

1. Run read-only diagnostics:

```bash
scripts/spotlight-repair check
```

2. If `check` exits 1, ask the user to run `scripts/spotlight-repair fix` (restarts `mds` by PID if needed and imports missing apps).
3. If `fix` still reports a broken Data volume index, ask the user to run `scripts/spotlight-repair rebuild`.
4. If the volume is healthy but one app stays missing, inspect its importer output:

```bash
mdimport -t -d1 "/Applications/<App>.app"
```
