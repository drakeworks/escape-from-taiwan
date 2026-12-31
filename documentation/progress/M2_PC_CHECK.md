# M2 PC check (15 minutes, D-096)

**Purpose:** the user's short check of the final M2 build on their own PC, in place of the full
[M2_MANUAL_CHECKLIST.md](M2_MANUAL_CHECKLIST.md). It covers what the automated tests cannot: how the game
looks on a real graphics card, how fast it runs, and how it feels to play. Anything not covered here is
recorded as waived at the M2 sign-off (WP-126).

**Build:** `EscapeFromTaiwan_Checkpoint_0087.zip` (or later). Open the project in Godot 4.2.2 and press Play, or
run the main scene `res://game/menus/eft_main_menu.tscn`.

## Before you start
- Options → Graphics quality: start on **Medium**. **F3** shows the debug overlay with the FPS and draw calls;
  **F1** opens the console (`help` lists the commands).

## 15 minutes
1. **Start (2 min).** New story game. Look around the safehouse and step out onto Lane A.
   - [ ] What FPS do you get on Medium? Try High and Low: which one would you play on?
2. **The street (5 min).** Walk Lane A to Xinyi Rd, past the FamiWay, the garbage truck (listen: Für Elise)
   and the noodle shop.
   - [ ] Does it read as Taipei? Which details work, and which look wrong or out of place?
   - [ ] The new models: zombies, survivors, cars, scooters, trees, bin bags. Does the cartoon style of the
     zombies fit, or should we look for more realistic ones?
   - [ ] Jump to the evening with the console (F1, `time 19.5`): the lamps, signs, lanterns and the first rain
     (`weather rain` if it is dry).
3. **A fight (5 min).** Let a few infected find you. Use a melee weapon, a throwable and a power (Q).
   - [ ] Do the controls and combat feel right (mouse, movement, hits)? Anything clumsy?
4. **Stop and save (3 min).** Go back to the safehouse, bolt the door, sleep in the bed (it saves), quit and
   load.
   - [ ] Did anything break, stall or look broken anywhere? (Screenshots help.)
   - [ ] Walk through every room of the safehouse flat: does any furniture still block a doorway or poke
     through a wall? (Fixed in 0082; the apartment block and the commercial building were fixed too.)
   - [ ] Walk around inside the FamiWay (Lane A) and the 7GO (Xinyi Rd): the aisles, behind the counter,
     the back room. Can you get everywhere without getting stuck? (Fixed in 0083.)
   - [ ] Taipei 101 (optional, 0084): call a lift in the lobby. Is it clear what to do next (the "Restore the
     Power" marker)? With the console you can skip the trip: `give fuel_can`, then the generator in B2.
     Does the tower load more smoothly than before?
   - [ ] Smoothness (0085): do you still get stutters when new streets, shops or tower floors come into view?
     In the rain (`weather rain`), does it still rain inside buildings? Does anything still flicker (road
     lines, puddles, the plaza paving round Taipei 101)? If textures "explode", a screenshot please.

## Reply with
- The FPS on Low / Medium / High, and your graphics card.
- Your answers above, in a few words each, and anything else that bugged you.
