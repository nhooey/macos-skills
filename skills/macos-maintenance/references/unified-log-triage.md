# Unified log triage

## Always invoke `/usr/bin/log`

In zsh, `log` is a shell builtin (for `watch`), so `log show ...` fails with `log: too many arguments` on stderr and produces no stdout.
Adding `2>/dev/null` turns that failure into what looks like an empty log.
Always write `/usr/bin/log show` and `/usr/bin/log stream` in every shell.

## Prove a query before trusting empty output

1. Confirm output with no predicate first: `/usr/bin/log show --last 1m --style compact | head -3` must print lines.
2. Keep stderr visible while building predicates so syntax or key errors are not hidden.
3. Widen `--start` and `--end` windows by a few seconds on each side (timestamps have 1-second resolution), and wait a second or two before reading a window that just ended.

## Count by process before reading

A healthy Mac logs tens of thousands of errors per hour.
Count faults (`messageType == fault`) or errors (`messageType == error`) by process over NDJSON (`--style ndjson`), then inspect individual processes with `--predicate 'process == "<name>"'`.

## Routine Apple noise

Ignore these unless the user's symptom directly involves that daemon:

| Signal                                                   | Why it is routine                                                                                                                                     |
| -------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| Thousands of errors/hour from Apple daemons              | `cfprefsd` missing preference files, `mediaanalysisd`/`intelligenceflowd` missing streams, `runningboardd` memory-limit calls, `WindowServer` lookups |
| `syspolicyd`: `cannot open file at line ... of [<hash>]` | Gatekeeper checking an unseen binary when `/private/var/db/DetachedSignatures` does not exist; negligible cost                                        |
| Entitlement, identity, and CFPrefs faults                | Emitted steadily by `apsd`, `runningboardd`, `biomesyncd`, `imagent`, and similar system daemons                                                      |
| `launchctl list` showing `-9` for `com.apple.*`          | launchd terminates idle Apple services with SIGKILL to reclaim memory and restarts them on demand                                                     |
| `*.cpu_resource.diag` reports                            | macOS notes daemons with sustained CPU usage (for example, `spotlightknowledged` while indexing)                                                      |

## Actionable signals

- **Non-Apple crash reports:** `~/Library/Logs/DiagnosticReports/*.ips` and `/Library/Logs/DiagnosticReports/` (first line is a JSON header with app name/version; `exception` and `termination` hold the signal; quote filenames because they contain spaces).
- **Non-Apple process faults/errors** and user daemon/agent logs in `~/Library/Logs/`.
- **Non-Apple launchd jobs with positive exit codes:** `launchctl list | awk 'NR>1 && $2 > 0 && $3 !~ /^com[.]apple[.]/'`.
- **Rate spikes or onset changes:** an error occurring at multiples of its baseline rate or starting after a specific event or update.
