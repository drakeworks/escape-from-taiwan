# Session report template

> Copy this block to the top of `documentation/progress/DEVELOPMENT_LOG.md` (newest first) at the end of every session.
> Report only what actually happened. Write "not tested" where a test was not run.

## Checkpoint NNNN – WP-NNN <Title> – YYYY-MM-DD

- **Agent / model:** (e.g. Claude, Cursor agent) · **Godot binary:** (version, path or "not available")
- **Work package status at end:** COMPLETE / TESTED / IMPLEMENTED / IN PROGRESS / BLOCKED
- **Scope confirmed:** (one line; note any deviation from the WP file and why)

### Changes
- **Created:**
  - `path` – purpose
- **Modified:**
  - `path` – what changed
- **Deleted/moved:**
  - `path` – reason

### Tests run
| Command / test | Result |
|---|---|
| `tools/qa/run_checks.sh …` | ALL CHECKS PASSED / failures listed |
| `test_eft_….gd` | n checks, all pass |

- **Not tested (and why):** …

### Decisions
- D-NNN … (status)

### Issues
- **New:** KI-NNN …
- **Resolved:** KI-NNN …

### Remaining work
- …

### Checkpoint
- **Archive:** `deliveries/EscapeFromTaiwan_Checkpoint_NNNN.zip`
- **Verification:** (paste the RESULT lines from `<zip>.verify.txt`)
- **Git commit:** `<hash>` on `escape-from-taiwan`

### Next recommended work package
WP-NNN – reason.
