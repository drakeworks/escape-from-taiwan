# AI session protocol

**This document controls every development session** – any AI model, any tool (Cursor, Claude, other agents), any conversation. A new session has no memory of previous conversations; everything it needs is in this repository.

**One session = one work package.** The session ends with updated documentation, a commit and a push, even if the package is not finished. A ZIP checkpoint and an app are built only when the owner asks (2026-12-31).

---

## Step A – Load project context

Before changing any file, read in this order:

1. `documentation/project/PROJECT_OVERVIEW.md`
2. `documentation/project/GAME_DESIGN_DOCUMENT.md`
3. `documentation/project/TECHNICAL_ARCHITECTURE.md`
4. `documentation/project/CURRENT_PROJECT_STATE.md`
5. `documentation/roadmap/MASTER_ROADMAP.md`
6. `documentation/roadmap/DEVELOPMENT_PHASES.md`
7. `documentation/roadmap/WORK_PACKAGE_REGISTER.md`
8. `documentation/development/DEVELOPMENT_RULES.md`
9. `documentation/progress/DEVELOPMENT_LOG.md` (at least the last three entries)
10. `documentation/progress/NEXT_SESSION_HANDOVER.md`
11. The work package file you will execute, and `PROJECT_DECISIONS.md` entries it mentions.
12. The actual project files relevant to the task.

**Never assume the documentation is perfectly accurate.** Cross-check claims that matter for your task against the code, for example "this class exists", "this test passes" or "this signal is emitted". Record any mismatch in KNOWN_ISSUES.md and fix the documentation.

**Environment check:**
- Find a Godot 4.2.x binary (`which godot`, `GODOT` environment variable, or ask the user).
- Without Godot you cannot run tests. Say so at the start, and do not mark anything TESTED or COMPLETE.
- If the project came as a ZIP without `.git/`, you may `git init` and commit the baseline before changing anything.
- Do the first import before running tests:
  `godot --headless --editor --path . --quit-after 3000`, then once more with `--quit-after 300`.
  (`tools/qa/run_checks.sh` does this automatically.)

## Step B – Determine the next task

1. Start from "Next recommended work package" in NEXT_SESSION_HANDOVER.md. If the user named a package, use that one, but still check its dependencies.
2. In the register, check that package's:
   - **status:** must be NOT STARTED, PLANNED or IN PROGRESS – not BLOCKED;
   - **dependencies:** every listed WP must be COMPLETE, and every listed decision must be ACCEPTED;
   - **priority**, relative to other ready packages;
   - **size:** it must fit one session.
3. **If the package is an outline** (status PLANNED, no detailed file), refine it first:
   - Write its detailed file from `templates/WORK_PACKAGE_TEMPLATE.md`, based on the actual code.
   - If it is marked EPIC or is larger than one session, split it into new packages using the next free IDs. Never reuse or renumber IDs.
   - Update the register and the dependency map. Refinement alone can be the session's work.
4. **If the package is blocked,** do not skip it silently:
   - Report the blocker to the user (for example "WP-004 is BLOCKED until the user uploads the asset packs").
   - Choose the next ready package and record why in the session report.
5. Never start a package whose dependencies are incomplete.

## Step C – Confirm the session scope

Before implementing, state the following in the conversation (and keep it for the session report):

- the work package ID and title;
- the objective in one or two sentences;
- the files you intend to create or modify;
- the dependencies, and confirmation that they are complete;
- the tests you will add and run;
- the risks.

If a significant architectural decision is needed, add it to PROJECT_DECISIONS.md:
- **PROPOSED** if the user should confirm it;
- **ACCEPTED** if it is a technical choice inside the package's scope.

Avoid unrelated improvements and scope creep. Note ideas in KNOWN_ISSUES.md or as new outline packages instead.

## Step D – Implement the work package

- Implement only the approved package.
- Preserve working systems; follow existing conventions (TECHNICAL_ARCHITECTURE.md); reuse COGITO/framework functionality where it fits.
- No new dependencies (addons, external tools) without a decision record.
- Keep changes modular: game code in `game/`; generic framework changes only with framework tests passing.
- No undocumented temporary hacks. If a shortcut is unavoidable, mark it `# TEMP(WP-xxx): reason` and add it to KNOWN_ISSUES.md.
- Do not delete assets or scenes without a reason recorded in the session report. Do not overwrite previous sessions' work.
- **If the package turns out too large:**
  1. Stop at a coherent point.
  2. Split the remainder into new packages.
  3. Mark the current package IN PROGRESS with an exact description of what is done and what remains.

## Step E – Test and verify

Run, as applicable:

1. The new tests for this package: `godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/tests/test_eft_<x>.gd`
2. The quick tier with the tests of what you changed: `tools/qa/qa.sh quick test_eft_<x> ...` (name its own tests, those of its group and those of whatever uses what you changed; after a wide change, more of them). The full QA (`qa.sh periodic`, or `run_checks.sh` without names) runs **only when the owner asks** (D-307); say in the report when it last ran and suggest it before a build that goes to players (FULL_GAME_TEST_PLAN.md section 5n). It must end with `ALL CHECKS PASSED`, or each failure must be explained as pre-existing (listed in KNOWN_ISSUES.md) and shown to fail without your change as well.
3. Script errors and resource loading: these are part of the quick tier (import log, `check_project.tscn`).
4. Scene references: if scenes were generated, run the generators and `tools/demo/clean_instance_overrides.py`.
5. Save/load compatibility, when the package touches saved data: load a save made before your change if the format changed, and add a migration.
6. Performance, when relevant: draw calls, primitives and frame time from the debug overlay (WP-003) or `taipei101/tools/shoot.tscn`.
7. Visual checks, when a renderer is available: screenshots with the shoot tool, using xvfb plus the Vulkan software driver (lavapipe) if there is no GPU. Screenshots kept as evidence are JPEG (WP-183, D-250): `python3 tools/checkpoint/evidence_jpeg.py` converts PNGs over 200 KB and updates references; a checkpoint's own evidence stays under 1 MB (make_checkpoint.py warns). At a full QA the look sweep (WP-182, D-253, FULL_GAME_TEST_PLAN section 5f) writes a contact sheet; the independent checker compares it with the last sheet and logs what changed or looks wrong in DEVELOPMENT_LOG.md.

8. **Independent check (WP-176, D-237).** Before a **P0** package, or one that changes a player journey (story flags, region travel, saves, items, death), is marked COMPLETE: a separate agent that did not write the work checks it. Start a fresh subagent where the session can (no access to this session's reasoning), and give it only the package file, the commit's diff and the test logs. It (a) checks each acceptance criterion against evidence it can see, marking each proven, unproven or contradicted; (b) walks one player journey the change touches, by reading the code path end to end or running a test that plays it; (c) lists what is untested. Anything it finds is fixed, or recorded as a KI, before the package is completed. Its report goes into the package's DEVELOPMENT_LOG entry under "Independent check". Where no subagent can be started, the session re-reads the work as an outsider, from the package file and the diff only, and says that it did so. Why: KI-051 and KI-034 passed tests written alongside the code for many checkpoints (studio review 1, RF-19).

**Record what was actually run and the results.** Never claim a test ran if it did not. A manual check without a display is "not tested".

## Step F – Update project documentation

At minimum update:

| Document | What to change |
|---|---|
| `project/CURRENT_PROJECT_STATE.md` | Status rows and the detailed sections for touched systems; checkpoint number and date |
| `roadmap/MASTER_ROADMAP.md` | Overall progress table; next recommended package |
| `roadmap/DEVELOPMENT_PHASES.md` | Phase status |
| `roadmap/WORK_PACKAGE_REGISTER.md` | Status and evidence of the package; new or split packages |
| `progress/DEVELOPMENT_LOG.md` | New entry from `templates/SESSION_REPORT_TEMPLATE.md` |
| `progress/CHANGELOG.md` | New section for the checkpoint |
| `progress/KNOWN_ISSUES.md` | New, changed and resolved issues |
| `progress/NEXT_SESSION_HANDOVER.md` | Rewrite from `templates/HANDOVER_TEMPLATE.md` |
| The work package file | Status and completion record (checkpoint, files, tests, deviations) |
| `project/PROJECT_DECISIONS.md` | Decisions made |
| `CHECKPOINT_MANIFEST.md` | Regenerated for the new checkpoint |

Mark a package **COMPLETE** only if every acceptance criterion is met with evidence. Otherwise use IMPLEMENTED (code done, not fully tested), TESTED (tests pass, but some criterion is unmet or needs user confirmation), IN PROGRESS or BLOCKED.

## Step G – Prepare the next session

1. Rewrite `progress/NEXT_SESSION_HANDOVER.md` from the template. It must stand alone and include:
   - the project, checkpoint, phase, and last completed package;
   - completed packages and any in-progress work;
   - known issues and important decisions;
   - files changed, tests performed and tests still needed;
   - the next recommended package and exact instructions;
   - warnings;
   - a short copyable prompt for a new AI chat.
2. Update `CHECKPOINT_MANIFEST.md` at the project root (next number, package, phase, changes, limitations, next package).
3. Commit to git: `git add -A && git commit -m "WP-xxx: <title> (checkpoint NNNN)"`.
4. **Only when the owner asks (2026-12-31; otherwise push the commit and skip 4 and 5):** build the checkpoint: `python3 tools/checkpoint/make_checkpoint.py --number NNNN --godot <godot>`.
   - The tool refuses to overwrite an existing archive.
   - It lists, tests and extracts the ZIP, then imports and checks the extracted project.
5. If checkpoint creation or verification fails, report the failure clearly. Do not claim a downloadable package exists.
6. Give the user:
   - a short report: what changed, the tests and results, the package status, the next package;
   - the ZIP or the app, if one was asked for.

## Copyable start prompt (for the user)

> You are continuing development of **Escape from Taiwan** (Godot 4.2.2, Cogito-derived framework). The attached ZIP is the latest checkpoint. Extract it, then follow `documentation/development/AI_SESSION_PROTOCOL.md` exactly: load the context documents (steps A-B), confirm the next work package from `documentation/progress/NEXT_SESSION_HANDOVER.md` with me (step C), implement only that package (D), test it (E), update the documentation (F), and finish with a commit and a push (G; a ZIP only if I ask). Do not claim anything is tested or complete without evidence.
