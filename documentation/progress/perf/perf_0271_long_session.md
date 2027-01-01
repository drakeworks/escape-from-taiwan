# A long session, on an M1 (WP-241, 0271)

MacBook with Apple M1, 16 GB, window 1280x800 on the Retina screen, Medium, render scale 50 %, `tools/qa/perf/long_session.gd`. A round: a run and a drive through the city, six places, four throws, three weapons, eight powers, the pages, a save and a load; every second round a journey to another region and back. After each round the same spot at 14:00.

## Two hours (32 rounds, 32 saves loaded, 16 journeys; before the footstep fix)

| After | Memory (MB) | Own count | Graphics | Objects | Nodes | Resources |
|---|---|---|---|---|---|---|
| start | 2434 | 648 | 1796 | 78264 | 35364 | 5033 |
| round 3, 12 min | 1895 | 715 | 1834 | 79961 | 35368 | 5653 |
| round 8, 31 min | 2183 | 730 | 1898 | 80678 | 35354 | 6005 |
| round 16, 62 min | 2150 | 730 | 1897 | 80724 | 35363 | 6011 |
| round 24, 92 min | 2085 | 731 | 1898 | 80754 | 35362 | 6011 |
| round 32, 123 min | 2111 | 732 | 1899 | 80777 | 35356 | 6011 |

- Growth ends at about round 8: things seen for the first time. The script compared with round 3 and failed on this run (resources up 6 %, 5 % allowed); it compares with round 10 or 11 now.
- No orphan nodes, no crash, no script error but one harmless message at each load (put right).
- The frame rate was held at 60 in that run, because the options turn vertical sync on again at every load. A second run of 58 minutes (15 rounds) measured it free: 12.1 ms at the start, 10.8 to 13.3 ms afterwards, 11.4 ms after round 9 and 11.7 ms after round 15.

## Halts

| What | Before | Now |
|---|---|---|
| An infected begins to chase, first time after a load (its first footstep) | 61 ms | 20 ms |
| Worst frame while the pistol is used, rounds 2 to 4 | 61 ms | 22 ms |
| One frame about 12 minutes after the start, in round 4 (KI-110) | 98 to 546 ms | 99 ms |

- The footstep: FootstepSurfaces listed every ground overlay of the region: 49 ms in Taipei (17,478 overlays), 73 to 76 ms in Keelung, Tamsui and Songshan.
- Still there, once each: the first hint on the screen after the start (62 to 65 ms) and the first shotgun shot (58 ms in one run).
- **KI-110, what it is not:** the rain or any change of weather, a new node or resource, something read from the disk (the verbose log is empty there), the writing of the pipeline cache (the log shows that only while loading and on closing), the navigation map, a spoken line, the footsteps. 45 runs over the same way without drawing did not show it. Samples of the main thread at that moment in round 3 and round 4 show no function that takes 100 ms longer.
- A screen saver over the window makes macOS hand out about one picture a second: measure under `caffeinate -di`, and look at the median first.
