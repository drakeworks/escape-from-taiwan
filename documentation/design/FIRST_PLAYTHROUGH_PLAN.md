# Polish plan before the first playthrough

**Purpose:** what to put right before the owner plays the game through for the first time, in which order, and how we will know each part is done. Written 2027-01-01 on version 0272, after a round of exploring.
**Status:** ACCEPTED 2027-01-01, with the choices named at the end. **Stage 1 is built:** packages 1 to 7 are WP-243 to WP-249, versions 0273 to 0279. **Stage 2** (packages 8 to 12) is under way by the owner's go of 2027-01-01: package 8 is WP-250 (0280), package 9 is WP-251 (0281), package 10 is WP-252 (0282), package 11 is WP-253 (0283). On 2027-01-02 the owner gave the go for stage 3 as well, straight after stage 2.

## In short

The game is stable and complete, but it does not yet **feel** or **explain itself** like the games it will be compared with. Five things would spoil a first run:

1. Nobody tells the player how to open the bag, hit, block or run. The first fight comes after 84 seconds.
2. Fighting drops more than half of fast clicks, and a blow has no weight.
3. Two keys in the controls menu do nothing: **V (melee)** and **T (flashlight)**. There is no torch in the game.
4. Loud sounds go far over the maximum level, so they distort. The main menu is very quiet beside them.
5. Six bars sit in the middle of the view, over the infected he is fighting.

## How this was found

| What I did | How sure |
|---|---|
| Timed clicks, blows and kills with 13 melee weapons; fights against 1 to 4 infected | Measured. The fighter is a simple robot, not a person |
| Played the opening as somebody who knows nothing | Measured and photographed |
| Walked five stretches of one minute or less in four regions, at true speed | Measured, but a small sample |
| Sent 116 infected at Zhen from the game's own spawn places in all five regions: 115 arrived | Measured |
| Rolled every container in all five regions and counted what is in them | Measured |
| Recorded how loud things are | Measured. Nobody has listened |
| Opened all 30 screens at 1920x1080, and looked at streets and rooms by day and night | Looked at |
| Distances between the 41 objectives of Acts 1 and most of 2 | Measured. Acts 3 and 4 not yet |

**Not looked at in this round:** how guns, powers, driving, sneaking and the gamepad feel, and the pace of Acts 3 and 4. That is package 10.

**What package 10 found** (WP-252, all put right in it):

- **Guns:** the number of shots is right for each. The view climbed with every shot and stayed up (five pistol shots: 17 degrees).
- **Powers:** seven of nine do in a fight what they say, and Lure Scream is meant for before one. Beehive Blast did nothing to a crowd already close, and cost him more health than no power at all.
- **Driving:** the vehicles are good. Nobody was told that one can drive, or how to get out.
- **Sneaking:** was not worth it: seen from as far off as walking, and a blow from behind counted no more.
- **Gamepad:** the stick jumped from nothing to 45 degrees a second, and aiming did not slow it.
- **Pace of Acts 3 and 4:** good. No way is longer than 475 m, and no scene between two objectives longer than 109 seconds. The long ways are at the end of Act 2, to the lab and back (almost 1 km each): that is what the new line about cars is for.

## What other games do, and where we stand

| Subject | Elsewhere | Ours |
|---|---|---|
| Weight of a blow | A [study of impact in action games](https://arxiv.org/pdf/2208.06155) names three things: a short freeze at contact, sound that fits, and camera control. Lacking even one weakens it. Techland [spent months](https://www.gamesradar.com/history-and-future-of-dying-light-2) on Dying Light's weapon animations and on how the infected react | Sound: yes. Freeze: none. Camera: moves when Zhen is hit, not when he hits |
| Different weapons | Obsidian set the freeze [separately for every weapon](https://www.pcgamer.com/games/rpg/if-youve-been-worried-about-avowed-not-looking-punchy-enough-obsidians-combat-designer-has-a-hitstop-animation-superpower-that-might-reassure-you) in Avowed | Every melee weapon swings along the same path |
| Pace | Left 4 Dead [builds up, holds a peak for 3 to 5 seconds, then rests for 30 to 45](https://cdn.fastly.steamstatic.com/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf) | No rhythm: infected stand where they stand |
| Field of view | PC Gamer calls the slider [the most important graphics option](https://pcgamer.com/why-low-fov-in-first-person-games-can-make-you-feel-nauseous), because it can stop a game making people sick | Fixed at 75, no setting |
| Text size | Microsoft's guide asks for [18 pixels on a PC and 26 on a console](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101) at 1080p | Smallest is 21: fine on a PC |
| Shoving, torch, bars that hide | Left 4 Dead shoves; Dying Light's nights need a torch; Resident Evil 7 shows almost nothing on screen (from my own knowledge, not looked up) | None of the three |

## The packages, in order

Target numbers are starting points. They are tuned again after the owner has played.

### Stage 1: what would spoil the run

**1. Honest measuring (small)**
- **Now:** infected notice Zhen by the computer's clock, not the game's. In fast test runs they are nearly blind, so some of our tests were easier than the game.
- **Change:** noticing, healing and hit timers go by game time. The tests round them run again.
- **Done when:** a fast run and a true-speed run give the same fight.

**2. Fighting feels right (large)**
- **Now:** 20 clicks at 0.3 seconds apart give 7 swings; a click during a swing is thrown away. All melee weapons share one path. Heavy blows are slower than light ones *and* cost more breath (bat: 3.9 s and 33 breath against 3.3 s and 25; he has 30). 21 of 23 blows counted as head hits without aiming.
- **Change:**
  - A click during a swing is remembered and follows at once.
  - Weapon and victim freeze for a moment at contact: about 0.05 s light, 0.1 s heavy. The view kicks slightly, and not with "reduced motion" on.
  - At least three paths: across, back again, and overhead for heavy. Knife and spear stab.
  - Heavy blows are worth it: fewer blows, knocks him back, less breath than now.
  - Infected fall the way they were hit. The head has to be aimed at.
- **Done when:** no click is lost at any speed; a heavy attack kills a walker at least as quickly as light ones; films of six weapons look different from each other.

**3. Shove and bare hands (medium)**
- **Now:** V does nothing. Without a weapon the mouse button does nothing either.
- **Change:** V shoves with anything in hand, or nothing: the infected staggers back about 1.5 m, no damage, costs breath. Bare hands punch weakly.
- **Done when:** he can get out from between two walkers with empty hands.

**4. A torch (medium)**
- **Now:** T does nothing, the bag has an empty "Light" place, and AA batteries lie in many containers. Away from lit streets the night is close to black; at night two of the eight hospital and lab rooms were about half black (47 and 60 % of the picture).
- **Change:** a torch in Zhen's flat on the first morning, on T and Y. Infected see its light from further away, so using it is a choice. After that the darkest rooms are looked at again (KI-064).
- **Done when:** every story room can be played with the torch, and walking without it is safer but harder.

**5. The first ten minutes (large)**
- **Now:** 84 seconds of talk, then the porter attacks. The only word about the weapon is that the umbrella "is in your inventory". He can stand behind the counter and the porter never reaches him. The view starts on shelves, not on the customer who is talking. He starts at 80 health, his thirst drops by 5 % during the scene, and the serum bar is shown before he has any serum.
- **Change:**
  - The view starts on Mr. Wu, and the first thing to do comes within 15 seconds: serve him.
  - The umbrella goes into his hand, not the bag.
  - One short line at a time, when it is first needed: look and walk, use, hit, hold to hit hard, block, shove, run, crouch, bag, map, journal. Each is shown until done once, never again, and can be switched off.
  - The porter comes round the counter.
  - Hunger and thirst stand still, full health, no serum bar yet.
  - "New game" asks how hard it should be.
- **Done when:** a robot that does only what the screen tells it wins the first fight, and every control has been taught by the end of the supply run.

**6. A clear view (medium)**
- **Now:** six bars stand in the lower middle and hide the lower half of whoever he fights. Subtitles sit high because of them. The bars, hints and key prompts show through the death screen and the menus. The bag has an empty box titled "Inventory", and calls a quick slot "empty" while the strip shows something on that key.
- **Change:** health and breath small at the lower left; breath only while it changes; hunger, thirst, rest and serum only when they change or run low, and always in the bag. Nothing shows through full screens. The box tells about the chosen thing: what it does, damage, condition, weight.
- **Done when:** nothing but the crosshair and subtitles is in the middle; all 30 screens are looked at again in five window sizes.

**7. Sound that does not hurt (medium)**
- **Now:** over the maximum: shotgun by 14 dB, pistol 5, nail gun 3, a bat blow 3. Nothing limits it. The menu is at -35 dB and the street at -24. An infected coming at him is no louder than the empty street. Voices are even and good.
- **Change:** a limiter on everything; weapons balanced against each other; louder menu; groans and steps of infected within 15 m clearly above the street, and from the right side.
- **Done when:** nothing goes over -1 dB; menu and street are within 6 dB; an infected behind him can be heard before he strikes.

### Stage 2: what makes it a better game

**8. Danger with a rhythm (large)**
- **Now:** in two one-minute walks in central Taipei he met one infected each and nobody chased him; over all five walks 16 came near and 3 chased him. Two Act 2 objectives lie 460 and 570 m away over such streets. Three walkers cost a robot with a bat about 30 health in 9 seconds and kill it in 3 of 48 tries; two walkers cost 20, two runners 12. (The first version of this plan said 12 for three walkers: measured with half-blind infected, before package 1.) A brute was beaten in 25 seconds in only 2 of 10 tries: the robot was out of breath for 12 to 16 of them.
- **Change:**
  - Something like Left 4 Dead's rhythm, slower: on foot in the city something happens about every 60 to 90 seconds (a group of 2 to 4, somebody in a doorway, a noise round the corner), then at least 30 to 45 seconds of rest. Never during a talk, in a safehouse, or at low health.
  - Groups come from more than one side. The brute gets a weak moment after each blow.
  - Breath returns a little sooner after a fight.
  - The number alive at once stays as it is: crowds in Taipei already run at about 40 frames a second.
- **Done when:** the same walks meet something at that rhythm, and a robot with a bat still loses 20 to 35 health to three walkers and beats a brute in under 30 seconds.

**9. Things worth searching for (medium)**
- **Now:** if everything is searched, there is food for about 98 in-game days (Taipei 41, New Taipei 20, Keelung 18, Tamsui 17, Songshan 1.5). A full stomach lasts two. Hunger never matters and shelves are dull.
- **Change:** about a third of the food; in its place medicine, materials, ammunition and a rare good find in places that are hard to reach. Hunger stays forgiving.
- **Done when:** about 30 days of food in all, and every sort of place has something of its own to offer.

**10. A second look round (medium)**
- Guns, the nine powers, driving, sneaking, the gamepad, and the pace of Acts 3 and 4, measured in the same way. What is found goes into this plan before the app is built.

**11. Empty squares and dark corners (large)**
- **Now:** the plaza by the tower, Keelung's port yard and the car parks are wide, flat and bare. At night there is little to walk towards.
- **Change:** signs of what happened there (a first-aid tent, a queue of luggage, a barricade, a bus across the road), and at night islands of light to walk from and to. Few, large groups, measured for speed.
- **Done when:** from every spot in the pictures there is something to walk to, and no place is slower than before.

**12. Settings (small)**
- Field of view from 65 to 100. The options page uses the whole screen, not its left half. The makers' entries on the main menu ("Framework demo", "Taipei 101 showcase", "Free Roam") go behind the test menu.

### Stage 3: the run

**13. Full test and a new Mac app.** Then the owner plays. What only a person can say: is it fun, is it frightening, is it too long, do the voices and the music fit.

## The owner's choices (the middle column was accepted)

| Question | My choice | The other way |
|---|---|---|
| Does the torch need batteries? | **No.** Hunger, thirst, rest and breath are enough to look after | Batteries make the night harder, and one more bar |
| How dangerous are the streets? | **Tense:** something every 60 to 90 seconds | Quieter: 2 to 3 minutes. Busier: 30 to 45 seconds |
| When does the owner play? | **After stages 1 and 2** | After stage 1: sooner, but with empty streets |

## Looked at and left alone

Text sizes, the trade screen, the workbench, the map, the main menu's picture, the loudness of the voices, infected finding their way, and heavy blows stopping an attack (12 of 12).

## Measuring again

`tools/qa/probes/`: `feel_probe.gd` (clicks, kills, fights), `open_probe.gd` (the opening), `meet_probe.gd` (walks), `come_probe.gd` (do they arrive), `loot_probe.gd`, `sound_probe.gd`. Since package 1 (WP-243) they may run faster than the clock with `--fixed-fps 60`.
