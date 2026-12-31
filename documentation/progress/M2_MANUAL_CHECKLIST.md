# M2 manual checklist (WP-126)

The automated evidence for milestone M2 is in `DEVELOPMENT_LOG.md` ("M2 milestone report", checkpoint
0075). These checks need a person at a computer with a display and a GPU. An AI agent working headless
cannot judge feel, comfort, readability, fun or real-hardware performance. **Status: NOT YET DONE (needs the
user).** M2's exit is your sign-off on the slice.

How to run: open the project in Godot 4.2.2 and press F5, or run `godot --path .`. Start **Story**.

Developer helpers:
- the console (F1): `help`, `tp list`, `give <id> [n]`, `spawn infected`, `god`, `time <hour>`;
- the overlay (F3).

Mark each line **pass / fail / note**. A failure in a line marked **(M2)** blocks the milestone. The M1
checklist (`M1_MANUAL_CHECKLIST.md`) is still open too. Its lines also hold for M2.

## A. The session (acceptance: a 45-60 minute session over the district and Taipei 101)
- [ ] (M2) Play the slice from a new story game without the console, as a player would. A suggested route (the automated playthrough follows it):
  1. **Safehouse:** craft a bandage at the workbench.
  2. **Clinic:** search the treatment cabinet for the first serum syringe, the pharmacy shelves for painkillers, and the store bag for a fuel can.
  3. **Survivor:** in the Lane B walk-up, take her request and give her the painkillers.
  4. **FamiWay:** fuel the generator and take the Taipei 101 request from the kiosk board.
  5. **Home and car:** stash your haul at home, then drive the car from the parking lot.
  6. **Taipei 101:**
     - enter through the south entrance;
     - read the guard's note and search the security desk;
     - take the fuel can from a B2 car boot and start the generator;
     - ride a lift, take the 2F pharmacy cabinet, and use the 89F radio.
  7. **Home:** bolt the door and sleep.
- [ ] How long did it take? Where did you get stuck or bored, and where was it fun?
- [ ] (M2) Nothing blocks completion: every item the route needs can be found.

## B. Survival depth
- [ ] (M2) Survival doors:
  - nail planks across a door (E) and pull them off (F);
  - force a locked door with a crowbar (loud);
  - infected break doors, the planks first.
- [ ] (M2) Fatigue and rest, infection stages, painkillers and the antiviral feel understandable. The HUD shows what is wrong.
- [ ] (M2) Sleeping at the safehouse bed is refused when it should be: an unbolted door, infected close by, or bleeding. Sleeping until morning saves.
- [ ] Crafting: the workbench menu is readable, uses the flat's storage, and the nailed bat and taped cleaver work.

## C. Combat
- [ ] (M2) Infected variants are distinguishable, and a group alerts its neighbours.
- [ ] (M2) Combat feedback (hit flashes, sounds, knockback, staggers) makes hits clear.
- [ ] The melee arsenal: the wok and golf umbrella blocks, the bamboo spear's reach, the MRT hammer, and the fire extinguisher's spray.
- [ ] Improvised ranged weapons: the speargun pins and recovers its spear, the flare gun lights the night, the PVC cannon's spread.
- [ ] Rare firearms: the police shotgun (12-gauge only in police lockers), and the gang pistol from the gang stash.
- [ ] Throwables (G): the arc preview, a bottle as a lure, firecrackers, a Kaoliang cocktail, a butane canister.

## D. Serum powers (Q casts, Z switches)
- [ ] (M2) Each power has one clear activation, effect, area and end. Each looks funny and Taiwanese, and works against groups:
  - **Beehive Blast:** the firework rack and its rocket barrage.
  - **Divine Slipper:** the homing, bouncing slipper.
  - **Tapioca Vortex:** the milk tea swirl pulling infected in, then the burst.
  - **Uncle Rage:** the red-stool spin and its shockwave.
- [ ] (M2) The visuals never make the fight unreadable. Uncle Rage never turns your camera, and nothing makes you queasy.
- [ ] (M2) Serum cost and cooldowns feel fair. Only one power is equipped at a time, and switching is clear on the HUD.
- [ ] Powers do not reach through walls. Note any case that feels wrong, such as a Beehive rocket coming down over a fence.
- [ ] Where should the syringes be found? Today they are placeholders:
  - Beehive: the clinic's treatment cabinet;
  - Slipper: the survivor's thanks;
  - Vortex: the FamiWay drinks fridge;
  - Uncle Rage: the gang stash.

## E. Stores
- [ ] (M2) The 7GO downtown and FamiWay both read as Taiwanese convenience stores.
- [ ] Store power: the generator runs on a fuel can, and the breaker works. Lights, the sign and appliances follow the power.
- [ ] The microwave and the coffee machine work when powered. Fresh fridge food is spoiled when a store has been without power for 3 days.
- [ ] (M2) The kiosk: news, the request board, map printing (FamiWay only) and the transport pass. It refuses without power.

## F. Survivor and dialogue
- [ ] (M2) The survivor follows and waits on command, fights close infected and flees when hurt.
- [ ] (M2) The dialogue box is readable. Choices work with the keys 1-9 and the mouse, and Escape leaves.
- [ ] Who should she be (name, story, voice)? This is still open.

## G. The car
- [ ] (M2) Get in and out (interact). Drive on the movement keys, with jump as the handbrake.
- [ ] (M2) The handling is fun, not twitchy. The cockpit view is readable.
- [ ] (M2) Getting out never puts you inside a wall. The engine noise draws infected.
- [ ] Weapons and powers are off while you drive.

## H. Taipei 101
- [ ] (M2) The lobby (south entrance), office storeys, the mall and the parking levels have infected that behave on their floors.
- [ ] (M2) The B2 generator is needed for the lifts. Keycards are needed for the sky-lobby shuttles and the observatory lifts. The fire stairs go up or down one storey, with debris above 33F and 57F.
- [ ] (M2) Streaming: walking, riding lifts and using the stairs never show missing floors, pop-in in front of you, or hitches.
- [ ] Loot on the floors; the radio and pharmacy missions.

## I. Quality of the slice
- [ ] (M2) Lighting and atmosphere are close to what you want for the final game in this slice: day and night, rain or fog, and interiors.
- [ ] Audio is still mostly placeholder (noise events, few sounds). Note which sounds matter most to replace first.

## J. Save, stability, performance
- [ ] (M2) Save at the bed or by sleeping, then quit, restart and load. Powers, missions, the car, the Taipei 101 power and searched containers are as you left them.
- [ ] (M2) Play for 45 minutes: no crash, no frozen state, no error popups.
- [ ] (M2) Press F3 and note FPS and draw calls on your hardware (target D-017: GTX 1660 / RX 580, 1080p, 60 fps) at these views:
  - the safehouse flat;
  - Lane A × Lane B;
  - inside FamiWay;
  - Xinyi Rd facing Taipei 101;
  - the parking lot with infected around;
  - the Taipei 101 lobby, an office storey, the 89F observatory, and the mall 1F shop row.

## Result
| Section | Result | Notes |
|---|---|---|
| A | | |
| B | | |
| C | | |
| D | | |
| E | | |
| F | | |
| G | | |
| H | | |
| I | | |
| J | | |

Signed off by: ______  Date: ______
