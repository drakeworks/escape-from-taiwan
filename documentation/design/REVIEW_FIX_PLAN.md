# The critical review's 20 fixes, as work packages

**Purpose:** which package answers which fix, in which order, and what is still open. For the owner and for the session that builds a package.
**Status:** all 20 fixes APPROVED by the owner on 2027-01-01 (D-330), the four that change his story among them (5, 11, 14, 17). Nothing here is built yet.

The review read the scripts, all 1,070 spoken lines and the game's numbers at 0270 to 0272. It did not play the game. "Fun" in it is an opinion until new players have played.

## The fixes and their packages

| Fix | What was approved | Package |
|---|---|---|
| 1 | Each big fight has its own enemy and its own job | [WP-261](../work_packages/WP-261.md) market and temple; [WP-274](../work_packages/WP-274.md) runway |
| 2 | A short prompt the first time each control is needed | [FIRST_PLAYTHROUGH_PLAN.md](FIRST_PLAYTHROUGH_PLAN.md), package 5: no package of its own here |
| 3 | Serum comes back: after sleep, a little per kill, a sure vial before each big fight | [WP-259](../work_packages/WP-259.md) |
| 4 | A dose every three story days, with effects when it is late; dying does not help | [WP-260](../work_packages/WP-260.md) |
| 5 | Uncle Kao offers to stay only if he came; whoever stays costs something the player sees | [WP-266](../work_packages/WP-266.md) |
| 6 | Zhen works the shift while the others talk | [WP-258](../work_packages/WP-258.md), after package 5 |
| 7 | One strong scene for each way out instead of errands | [WP-273](../work_packages/WP-273.md) boat, [WP-274](../work_packages/WP-274.md) plane, [WP-275](../work_packages/WP-275.md) freighter and broadcast, [WP-276](../work_packages/WP-276.md) staying |
| 8 | Lulu's news and Ko's offer by radio, on the way home from the lab | [WP-271](../work_packages/WP-271.md) |
| 9 | Act 1: one trip to the shops | [WP-257](../work_packages/WP-257.md) |
| 10 | Endings decided by choices, not by steps nobody can miss | [WP-270](../work_packages/WP-270.md) |
| 11 | The gangway: Zhen tells or hides the bite, and the last picture answers | [WP-267](../work_packages/WP-267.md) |
| 12 | The ten days count from Zhen's arrival in Keelung; Mr. Wu turns if he is late | [WP-264](../work_packages/WP-264.md) |
| 13 | Three or four Penglai guards search the lanes in the Raid | [WP-262](../work_packages/WP-262.md) |
| 14 | Forgotten choices come back once; Dr. Lin can be got out of the car | [WP-269](../work_packages/WP-269.md), [WP-268](../work_packages/WP-268.md) |
| 15 | Four signpost missions become one: get the truck, with A-Ming's friends | [WP-272](../work_packages/WP-272.md) |
| 16 | A good meal is a reward; difficulty changes the big fights and the doses | [WP-263](../work_packages/WP-263.md), with WP-260 and WP-261 |
| 17 | Victor lets Zhen go because he believes his own band cured him | [WP-265](../work_packages/WP-265.md) |
| 18 | The cure and the 340 add up | [WP-256](../work_packages/WP-256.md) |
| 19 | The ten-day rule in full once; Keelung opens after the fireworks | [WP-256](../work_packages/WP-256.md) lines, [WP-264](../work_packages/WP-264.md) the road |
| 20 | Real voices for the six strongest scenes, about 80 lines | [WP-277](../work_packages/WP-277.md), BLOCKED |

[WP-278](../work_packages/WP-278.md) plays the changed story through at the end, and makes new chapters for the test menu.

One detail differs from the review: "Across the River" comes before the temple, so it cannot be part of the truck. It becomes the first step of Incense at the Gate.

## Order

1. **Before new players try it:** package 5 of the first playthrough plan, then WP-258, WP-257 and WP-259.
2. **Three to five new players**, with the playtest sheet. What they say may change everything below.
3. **The core:** WP-261, WP-260, WP-262, WP-263.
4. **The story's weight:** WP-256, WP-265, WP-264, WP-266, WP-267, WP-268, WP-269, then WP-270.
5. **Trimming:** WP-271, WP-272, WP-273, WP-274, WP-275, WP-276.
6. **The end:** WP-278, then WP-277 once no line changes any more.

## Together with the first playthrough plan

[FIRST_PLAYTHROUGH_PLAN.md](FIRST_PLAYTHROUGH_PLAN.md) has WP-243 to WP-255 and goes first wherever both touch the same thing:

| Its package | What waits for it |
|---|---|
| 1 Honest measuring (WP-243) | WP-261, WP-262: fights measured before it are too easy |
| 2 Fighting, 8 Danger with a rhythm | WP-261: what a fight costs changes with them |
| 5 The first ten minutes | WP-258: the same scene |
| 9 Things worth searching for | WP-263: the amount of food |

## What they need

- **Voices:** 12 packages change or add spoken lines: WP-256, WP-264 to WP-269, WP-271 to WP-273, WP-275 and WP-276. The placeholder voices come from `tools/voice/setup_voice_tools.sh`, about 870 MB, which is not on the owner's Mac. Ask before downloading.
- **The owner's eye:** packages with new lines show him old and new side by side before the voices are made.
- **Old saves:** missions change under players who are in the middle of them. Each package tests that.

## Open: the owner has not decided these

1. **Other lines.** The review proposed more rewrites than fixes 17 to 19. Not approved yet, so in no package: `a2_victor_call.02`, `a2_lin_list.01`, `a1_radio89.03`, `a1_raid.04`, `a1_prologue.21`, `a4_ko.02`, `a4_last_night.06`, `side_lu.07`; Lulu's coast guard in `a2_studio.05` and `a2_bridges.02`; the radio item `r_em_3`; the mission text that Commander Ko is dead, also when he is not; and phrases said three times or more ("I work in a shop", "I take something for it", Uncle Kao's "Thirty years").
2. **More kinds of infected in the streets of Tamsui, Keelung and Songshan.** The review names the lack under fix 1; the approved fix covers only the big fights.
3. **A pause in Keelung.** Mr. Wu, Ah-Kuan, Victor, the announcement and Colonel Ho follow each other almost without a break. The approved fix 19 does not change that.
4. **The plane has four seats**, and up to eight people can come along.
5. **Victor's "Six days ago".** Ten days are over on the last night, whenever that comes. "This week" would always be right.
