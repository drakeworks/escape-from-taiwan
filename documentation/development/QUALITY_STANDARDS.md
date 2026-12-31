# Quality standards

**Purpose:** the bar every change must meet before its work package can be COMPLETE.

## Code

- Statically typed GDScript where the type is known (`var x : float`, `-> void`). Godot 4.2 treats "cannot infer type" as a parse error in many cases; fix it with explicit types.
- `class_name` for reusable types. A doc comment (`##`) on each class and public method says what it does, not how.
- Tuning values in exported properties or settings resources, not literals inside logic.
- Systems communicate through signals or registries (EntityRegistry, autoloads), not long node paths or `get_parent().get_parent()`.
- No per-frame allocations in hot paths (AI ticks, MultiMesh updates). Timers or staggered updates instead of `_process` where possible.
- Every stateful system supports save/load, or documents why not.
- Errors are reported with `push_error`/`push_warning` and a clear message. Never silently `return` on a bad state that hides a bug.
- No leftover debug prints in gameplay code (tests and tools may print).
- Static caches cleared on scene exit (DEVELOPMENT_RULES.md).

## Scenes and resources

- Scenes are small and composable; reusable parts are their own scenes.
- Generated scenes are regenerated with their tool, never hand-edited into a state the generator cannot reproduce.
- Collision uses simple shapes where possible. Trimesh only for static, generated architecture.
- Physics layers and masks follow `PhysicsLayers`.
- Real-world scale: 1 unit = 1 m; −Z is forward/north; storey and door sizes are plausible (door 0.9-1.2 m wide, 2.1-2.3 m high).

## Gameplay and UX

- Every interactable shows a prompt with the action key/button.
- Every player-facing action works with keyboard/mouse and gamepad (from WP-002 on).
- UI readable at 1080p and usable at 720p.
- Text in the world uses invented names. Traditional Chinese signage needs a licensed CJK font.

## Documentation

- Every work package updates the documents listed in AI_SESSION_PROTOCOL.md step F.
- New systems: purpose, location, API, save behaviour, tests (TECHNICAL_ARCHITECTURE.md / CURRENT_PROJECT_STATE.md).
- Statuses follow the vocabulary in DEVELOPMENT_RULES.md; uncertainty is stated explicitly.

## Definition of done (work package)

1. Every acceptance criterion in the work package file is met.
2. New automated tests cover the criteria and pass.
3. The quick tier with the tests of what changed and of what uses it passes, with no new errors in the import log (the full QA only when the owner asks, D-307).
4. Documentation is updated, including the completion record in the work package file.
5. The work is committed and pushed (a verified checkpoint ZIP only when the owner asks, D-307).
