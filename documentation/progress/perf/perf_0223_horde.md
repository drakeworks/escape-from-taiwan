# Horde profile (WP-174, checkpoint 0223)

Headless, Taipei region, Lane A x Lane B (-40, 1.2, 165), the player still and protected. Tools:
`tools/qa/perf/horde_profile.gd` (each part switched off in turn) and `tools/qa/perf/horde_ab.gd`
(a saving switched off and on in alternating rounds, so drift cancels). Run either with
`godot --headless --path . res://tools/qa/test_runner.tscn -- res://tools/qa/perf/<file>.gd`.

**Caveat:** a 2-core shared VM with the dummy renderer. Two runs of the same configuration differ by
up to 3 ms, so only differences seen in alternating rounds are trusted. GPU work (skinning, drawing) is
not measured at all; the owner's frame-time display (WP-161) at the night-market raid is the number
that decides this package.

## Where 40 infected spend physics time (ms per physics frame)

| Configuration | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| No infected | 2.60 | 1.89 | 2.54 |
| 40 idle, 8-30 m (FULL) | 15.21 | 8.54 | 13.70 |
| 40 chasing the player | 15.12 | 13.67 | 15.06 |
| 40 idle, 45-110 m (REDUCED) | 4.22 | 4.94 | 4.67 |

Each part off on its own (run 2; the chasing figure drifted 13.7 to 7.9 over the run as the horde
settled around the player, so read the drops against the measurement just before):

| Part switched off | Physics drop (ms) |
|---|---|
| Perception (sight rays, hearing) | ~0.6 |
| Avoidance | ~0 |
| Animation (the humanoid node: tree, speed scale) | ~2.5 |
| Bone followers (hit zones following the skeleton) | ~1.2 |
| Hit-zone areas | ~1.9 |
| State machine | ~0.3 |
| The body's own physics (move_and_slide) | ~1.1 |
| Navigation agent | ~0.8 |
| Body collision | ~1.5 |

No one part dominates: about 0.25-0.3 ms per chasing infected, spread over animation, hit zones,
collision and movement. A far infected (REDUCED, perception 4x slower) costs about 0.06 ms.

## What was tried

| Change | Saving (alternating rounds) | Kept |
|---|---|---|
| A standing agent on fixed ground skips move_and_slide (checks again every 20 frames; never on a moving floor) | 40 idle: 1.08, 0.14, 0.37 ms (8 rounds); 40 corpses: 0.69, 0.21, 0.41 ms | Yes (small, no visible change) |
| Animation every 2nd frame at 15-40 m, every 4th beyond | 2nd: -1.07 ms (none); 4th: 0.24 ms physics, 0.94 ms process, then nothing on a rerun | No (no saving the headless measurement can show) |

## Next

The owner's number at the night-market raid (FULL_GAME_TEST_PLAN section 8) decides: if the Mac holds
the target, WP-174 closes as not needed; if not, the profile says the cuts must come from several parts
together (fewer hit zones on far infected, collision off for corpses sooner, a lighter animation graph),
each measured on the Mac.
