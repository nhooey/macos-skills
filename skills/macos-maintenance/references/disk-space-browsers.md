# Browsers

## Chromium code-signing clones

Chrome, Brave, Edge, and other Chromium browsers create an APFS clone of their app bundle on each launch so updates do not break the running copy.
Clones from crashed or killed launches remain behind and accumulate.

| Path pattern                                                                              | Observed on                        |
| ----------------------------------------------------------------------------------------- | ---------------------------------- |
| `$(getconf DARWIN_USER_TEMP_DIR)/../X/<bundle id>.code_sign_clone/code_sign_clone.XXXXXX` | macOS 27.2; Chrome 157, Brave 1.99 |

Discovery rule: list `$(dirname "$(getconf DARWIN_USER_TEMP_DIR)")/X/` and inspect `*.code_sign_clone` folders.

- Treat `du` totals as nominal (90 clones can report 51G while sharing most blocks) and measure reclaimed space with `df -k /System/Volumes/Data`.
- Delete only clones with no open handles: quit the browser or check `lsof +D <the .code_sign_clone folder>`.
- Verify each target matches `code_sign_clone.` plus 6 characters and is owned by the user.
- Because a running browser creates a new clone immediately, capture the candidate list, verify it, and delete from that fixed list rather than re-listing.
- Ask before quitting a browser the user or an automation session is using.
