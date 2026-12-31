# WP-NNN: <Title>

> Copy to `documentation/work_packages/WP-NNN.md`. Use the next free ID from the register; never reuse IDs.
> Write it from the actual code: every file path and class name must exist (or be marked "new").
> A package must fit one AI session; if it does not, split it.

| Field | Value |
|---|---|
| ID | WP-NNN |
| Phase | Pnn - <phase name> |
| Priority | P0 / P1 / P2 / P3 |
| Status | NOT STARTED |
| Estimated scope | S / M / L |
| Milestone | M1 … M6 |
| Dependencies | WP-…, D-… |

## 1. Objective
One or two sentences: what will exist and work when this package is complete.

## 2. Existing project context
What already exists that this builds on (classes, scenes, tests), verified by reading the files. Mention relevant decisions and known issues.

## 3. Relevant files and systems
- `path/to/file.gd` – why it matters

## 4. Prerequisites
- Packages that must be COMPLETE; decisions that must be ACCEPTED; tools or assets needed.

## 5. Exact scope
- Bullet list of what is included.

## 6. Explicitly excluded
- What is not part of this package (and which package covers it).

## 7. Implementation steps
1. …
n. Update documentation and produce a checkpoint as required by `documentation/development/AI_SESSION_PROTOCOL.md`.

## 8. Files expected to be created or modified
- `game/...` (new)
- `project.godot` (modified: …)

## 9. Technical requirements
- Performance, save compatibility, conventions, engine version constraints.

## 10. Acceptance criteria
- Observable, testable statements. "COMPLETE" requires all of them with evidence.

## 11. Testing procedure
- New test file(s) `tools/qa/tests/test_eft_<area>.gd` and what they check.
- When done: `tools/qa/qa.sh quick` with these tests and those round them (the full QA only when the owner asks, D-307).
- Manual/visual checks, if any (and what to record if they cannot be performed).

## 12. Potential risks
- Risk – mitigation.

## 13. Dependencies
- WP-… – must be COMPLETE before starting.

## 14. Completion evidence
What must be recorded to prove completion (test output, screenshots, measurements).

## 15. Follow-up work packages
- WP-…

## Completion record
Not completed. When completing, record: checkpoint number, date, files changed, tests run with results, deviations from this plan, and for a P0 package or a player-journey change the independent check's result (AI_SESSION_PROTOCOL.md step E.8).
