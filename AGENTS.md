# Instructions for AI coding agents

This repository is **Escape from Taiwan**, a single-player, first-person survival-action game in Godot 4.2.2, built on a Cogito-derived framework. It is developed in small work packages across independent AI sessions.

Before changing anything:

1. Read `documentation/development/AI_SESSION_PROTOCOL.md` and follow it exactly (steps A-G).
2. Start from `documentation/progress/NEXT_SESSION_HANDOVER.md` for the current state and the next work package.

Key rules (full list: `documentation/development/DEVELOPMENT_RULES.md`):

- **Scope:** one work package per session; no unrelated changes.
- **Code placement:** game code goes in `game/`; keep `framework/` genre-neutral.
- **Tests:** add tests in `tools/qa/tests/test_eft_*.gd` and, when a package is done, run them with the tests round what you changed: `tools/qa/qa.sh quick test_eft_<x> ...`. **The full QA only when the owner asks** (D-307). Never claim a test ran if it did not.
- **Finishing:** update the documents listed in protocol step F, commit (`WP-xxx: …`) and push. **Only when the owner asks** (his decision of 2026-12-31): the checkpoint ZIP (`python3 tools/checkpoint/make_checkpoint.py --number NNNN --godot <godot>`) and the Mac app (`tools/build/build.py`).
