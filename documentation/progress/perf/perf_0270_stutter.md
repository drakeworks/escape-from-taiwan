# Halts while playing, on an M1 (WP-240, 0270)

MacBook with Apple M1, 2560x1600, Medium, render scale 50 %, `tools/qa/perf/stutter.gd`. Milliseconds a frame; one run each.

| What | Median | Worst before | Worst now |
|---|---|---|---|
| Running through Xinyi (3,058 frames, 6 over 33 ms) | 17.6 | 46 | 49 |
| Driving round the city (6,586 frames, 9 over 33 ms) | 16.1 | 80 | 63 |
| Into the tower lobby | 17 | 117 | 62 |
| First bottle thrown | 18.8 | 66 | 25 |
| First fire bottle | 19.4 | 82 | 23 |
| First pistol shot | 19.9 | 63 | 66 |
| Shotgun taken out | 20.0 | 62 | 60 |
| First Beehive Blast | 27.9 | 114 | 71 |
| Crowd of 10 / 20 / 40 chasing | 22.8 / 35 / 67 | - | - |

- Running and driving: "before" is the first run with this package, "now" the last one, on its final state.
- The game keeps at most 12 infected alive, 8 in a raid's wave; 40 are only ever there in a test (KI-035).
- The way into Taipei 101: each mall floor changed the navigation map, and Godot searched the whole map for both ends of each of 35 links, 40 of 55 ms. Now only links within 90 m, and the escalators next to the player's level, are on it.
- Three single frames of 60 to 70 ms remain: the pistol, the shotgun, the Beehive Blast.
- Jumps of the tool itself (to the top of the tower and back to the street, up to 264 ms) happen in play only from the test menu.
