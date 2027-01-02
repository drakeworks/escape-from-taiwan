# M1 manual checklist (WP-043)

The automated evidence for milestone M1 is in `DEVELOPMENT_LOG.md` ("M1 milestone report"). These checks
need a person at a computer with a display and a GPU: an AI agent working headless cannot judge feel,
camera comfort, readability or real-hardware performance. **Status: NOT YET DONE (needs the user).**

How to run: open the project in Godot 4.2.2 and press F5 (main scene: the EFT main menu), or run
`godot --path .`. Start **Story**. The developer console (F1) and overlay (F3) help: `help`, `tp list`,
`give <id> [n]`, `spawn infected`, `god`, `time <hour>`.

Mark each line **pass / fail / note**. A failure in a line marked **(M1)** blocks the milestone.

## A. Movement and camera (release criteria 1, 2)
- [ ] (M1) Walking, sprinting, crouching and jumping feel natural; no sliding, no stuck spots on Lane A, Lane B, the parking lot and Alley C.
- [ ] (M1) Stairs in the safehouse, the apartment and the commercial building are climbable without snagging.
- [ ] (M1) The first-person camera never clips into walls or shows the inside of the body when hugging walls, crouching in corners or looking down.
- [ ] Mouse sensitivity, invert Y and head bob comfort (options) behave as expected.
- [ ] Aim down sights (right mouse) with the pistol and the nail gun: the zoom is smooth, the crosshair hides.

## B. Buildings, doors, containers (3, 4, 5)
- [ ] (M1) Enter every building: FamiWay, the apartment (lobby, stairs, flats 2–5 W/E, roof), the commercial building (clinic, office), the safehouse (all floors, roof).
- [ ] (M1) Doors open, close and lock as labelled; the safehouse bolt works from inside.
- [ ] (M1) **KI-038:** walk to and search these containers (not proven by the automated check): in any flat the kitchen fridge, the bathroom cabinet and the wardrobe; the FamiWay fresh fridges 2–4, the snack shelf by the counter and the back room shelves; the two storage shelves on commercial 2F; **the safehouse fridge**. Note any you cannot reach.
- [ ] Searching shows progress and is cancelled when you walk away; container screens are readable.
- [ ] Store items in the safehouse chest and fridge, leave, come back: still there.

## C. Items and survival (6)
- [ ] (M1) Equip and draw the bat, cleaver, pipe, steering-wheel lock, pistol, nail gun and slingshot; quick slots 1–4.
- [ ] (M1) Eat and drink; bandage a bleeding wound; painkillers with a limp; the first aid kit.
- [ ] The HUD bars (health, stamina, hunger, thirst), status icons and hints are readable; note the hint overlap with the region banner (KI-036).

## D. Infected and combat (7, 8)
- [ ] (M1) Infected notice you (sight in daylight, noise when you run or shoot), chase you, attack; you can block with melee weapons.
- [ ] (M1) Melee hits register where you aim; heavy swings stagger; weapons wear and break.
- [ ] (M1) Pistol, nail gun and slingshot hit where the crosshair points; reloading takes your ammo; the slingshot ball drops visibly.
- [ ] Combat feels fair at the PROPOSED numbers (damage, stamina, infected damage); note anything too easy or too hard.

## E. Mission, safehouse, death (9, 10)
- [ ] (M1) The Supply Run starts in the safehouse; the tracker and marker (K) guide you to the FamiWay and the clinic; returning completes it.
- [ ] (M1) Die on purpose: the death screen offers load / safehouse / menu; "Return to safehouse" drops your backpack in a bag you can recover.
- [ ] How long did the Supply Run take (target 20–30 minutes on a first try)? Was it too easy or too hard?

## F. Save and load (11)
- [ ] (M1) Save at the bed, quit to the main menu, quit the game, start it again, load: everything as you left it.
- [ ] Move between regions if available and check the autosave slot appears.

## G. Stability and performance (12)
- [ ] (M1) Play for 20 minutes: no crash, no frozen state, no error popups.
- [ ] (M1) Press F3 at the views below and note FPS and draw calls on your hardware (target D-017: GTX 1660 / RX 580, 1080p, 60 fps): safehouse flat, Lane A × Lane B, inside FamiWay, Xinyi Rd facing Taipei 101, parking lot with infected around.
- [ ] Free roam (title → Test menu → Places → Free roam): no infected, no hunger or damage, noclip (N) and teleports (F2) work.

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

Signed off by: ______  Date: ______
