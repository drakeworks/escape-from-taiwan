import json
s=json.load(open('/tmp/spec_264.json'))
qa=open('/tmp/qa265.txt').read().strip(); perf=open('/tmp/perf265.txt').read().strip(); n=int(open('/tmp/n265.txt').read())
D='2026-12-30'
s.update(cp="0265",prev_cp="0264",wp="WP-231 to WP-233",title="Movement, the tower's top and the test menu",d="D-300 to D-302",
d_row="""| D-300 | Whoever is near the camera has his feet placed after the animation (BodyGround): the foot that carries stays, each foot stands on what is under it. Clips are made to touch the floor; blows land when the attack says; bodies fall where there is room. | 0265 |
| D-301 | From above the roofs the camera sees a city of its own (BasinCity: rows of houses drawn by a shader, a painted ground, hills to 15 km) and thinner haze; at street level the old one. The storeys the damper's well joins are kept together. | 0265 |
| D-302 | The test menu: all there is for trying the game out can be clicked, without F keys; chapters are saves the campaign's bots made, begun in slots of their own; what is wrong is reported in one file. Off without the debug setting. | 0265 |""",
d_sec="""### D-302 The test menu (WP-233)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** %(D)s
- **Why:** the owner tries the game out on a Mac; the console wanted typing and F keys, and what he saw had to be described in words.
- **Decision (opening):** the key left of 1 whatever is printed on it (` ~ § ±), Cmd+T, the pause menu, the title. B or Cmd+B goes straight to the report. No F key.
- **Decision (chapters):** beginning at a mission loads the save the campaign's bots made as that mission began (game/debug/chapters.zip, tools/qa/bots/make_chapters.sh): Zhen has what a player has by then. It is played in slots of its own ("test", "test_autosave"); the player's saves are left alone.
- **Decision (floors):** after a jump (a save loaded, somebody set down elsewhere) the player's own storey of Taipei 101 is built at once, not on the thread (T101FloorStreamer._catch).
- **Decision (reports):** one file on the desktop: the picture from before the menu opened, the spot, what is looked at, the mission, the state, a save, the log's end. tools/qa/open_report.sh says what is in it and draws the same view from the same save. Nothing is sent by the game.
- **Decision (sold game):** all of it hangs on escape_from_taiwan/debug/enabled, as the console does.

### D-301 Taipei from above (WP-232)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** %(D)s
- **Why:** from the observatory the city was a beige plain with strewn boxes in white haze, the hills cut off.
- **Decision (city):** the basin is planned once by a tool (roads, rivers, parks, the airport, blocks, hills), its houses are rows whose roofs and windows a shader draws, its ground one painted picture. It is shown only while the camera is above 34 m; below, the city of before.
- **Decision (what happened there):** twelve blocks burn, a column of smoke over each by day and night (seen faintly from the street too); by night their glow lies on the houses round them, and there is light only where somebody has power: the old government quarter, the airport, Neihu's data halls, a hospital quarter. 5,342 points of light in one draw.
- **Decision (haze):** it thins from 40 m to 300 m of height; the sky under the horizon turns to haze up there.
- **Decision (floors):** 33F is Penglai Biomedical; 35F, 88F, 89F, 91F, 101F and the roof are furnished; big pictures have a sheet of their own (tower_prints). Lamps burn only with the building's power; battery lamps when it is out.
- **Decision (well):** 88F, 89F and 91F are loaded and shown together: one looks from each into the others.

### D-300 Bodies on the ground (WP-231)
- **Status:** ACCEPTED (checkpoint 0265) · **Date:** %(D)s
- **Why:** measured on a bare floor, the foot that carries slid by 12 to 33 of 100 of the way, soles sank up to 3 cm into the floor or hung as far over it, blows landed when the clip pleased, bodies fell through walls. Now 0 to 2 of 100.
- **Decision (clips):** tools/assets/people/settle.py sets every clip on the floor; shambles.py makes the walks for the speeds they go.
- **Decision (feet):** BodyGround runs after the animation for whoever is within 15 m of the camera (8 m when ten or more are): two bones a leg, one ray a foot; hips down as far as the lower foot asks; sideways and backwards the hips turn and the back turns the shoulders on.
- **Decision (blows, hits, falls):** a blow's clip is played so fast that it lands when the attack says; hits and blows move only what is above the hips of one who walks; a body turns to where there is room and lies along the ground.
- **Decision (doors):** they gather way and come to rest.""" % {'D':D},
ki=[],
changelog="""## Checkpoint 0265 – %s – WP-231 to WP-233: movement, the tower's top, the test menu

**New**
- A test menu: the key left of 1, Cmd+T, or "Test menu" in the pause menu and on the title. Begin at any mission, go to any place, switch hunger, damage, the infected and the display off and on, slow the world, fly a camera.
- B or Cmd+B: "something's wrong here" puts one file on the desktop with the picture, the spot, the mission and a save.
- From the top of Taipei 101 one sees Taipei: streets, blocks, rivers, bridges, the airport, the hills; twelve fires with their smoke, and by night the few quarters that still have light.
- Seven furnished floors up there, among them Penglai's offices on 33F.

**Changed**
- Feet stay where they are set down and stand on steps, kerbs and slopes. Blows land when they are seen to land. Who is hit while walking walks on.
- Bodies fall where there is room and lie along stairs and slopes.
- Doors gather way and come to rest instead of leaping.
- The tower's lamps go out with its power.

**Fixed**
- A save made on 33F of Taipei 101 began on the roof of the mall: the floor was built too late and Zhen fell past it.
- A horde that was announced from the far end of Taipei never came.
- One looked through the damper's well on the roofs of the city; the damper was green and black by night.
- Some buttons lost their last letter in a large window.
- An infected went on after somebody who was no longer there.""" % D,
devlog="""## Checkpoint 0265 – %s – WP-231 to WP-233 (D-300, D-301, D-302)

- **What:** the owner said go with the next step (a sweep of how things move, and of Taipei 101's upper floors) and asked for all seven of the proposed debug features, on a Mac's keyboard too. New tools: motion_lab.gd, ground_audit.gd, scene_films.gd, settle.py, shambles.py, basin_plan.py, basin_rows.gd, basin_paint.py, modules_tower.py, tower_prints.py, make_chapters.sh, open_report.sh.
- **Learned:** movement can be measured on a bare floor before any film is taken: how fast the carrying foot goes over the ground says it all. A freed object is true in Godot 4.2: a target must be asked whether it still is one. Three Taipeis at once do not fit into 8 GB. The chapters of the test menu found on their first run what no test had: a save on a floor of the tower that is not built yet.
- **QA:** """ % D+qa+"""
- **Next:** the owner's playthrough on his Mac (a build goes with this checkpoint), with the test menu.""",
state_line="WP-231 to WP-233 (how things move, the tower's top and the city from above, the test menu)",
state_bullet="- **Movement, the tower's top, the test menu (WP-231 to WP-233, D-300 to D-302):** feet: game/characters/humanoid/body_ground.gd, measured by tools/qa/visual/motion_lab.gd; the city from above: game/world/city/basin_city.gd (tools/assets/city/basin_plan.py, basin_rows.gd, basin_paint.py, in that order); 33F: t101_penglai.gd; the test menu: game/debug/ (chapters: tools/qa/bots/make_chapters.sh; a report that comes in: tools/qa/open_report.sh).",
handover_stop="How things move, Taipei 101's upper floors with the city under them, and the test menu are done (WP-231 to WP-233; D-300 to D-302). All work that does not need the owner is done.",
handover_next=["  1. The owner's playthrough on his Mac, with the test menu (the key left of 1, or Cmd+T). What he finds comes as EFT-report-….zip: open it with tools/qa/open_report.sh. Watch the frame rate (KI-062, KI-004). A build went out with 0265.","  2. The owner's word on the city from the tower and the menus (cp0264, cp0265), the faces and the powers (cp0263), the Golden Harvest's singing, the night of the fireworks, the night and menu music (WP-206) and the voices (WP-171); the names in the credits; commercial or not (RF-28).","  3. If nothing comes: lips that move with the words (follow-up of WP-222), cloth and hair that swing, KI-074, KI-075. No agents on this machine and no more download requests (the owner, 2026-12-24)."],
completed="WP-231 to WP-233: how things move, Taipei 101's upper floors and the city from its top, the test menu",
tests_total=n,
manifest_changes="- WP-231: game/characters/humanoid, game/characters/infected, game/player/zhen_body.gd, game/assets/people (clips), framework/objects/Cogito_Door.gd, tools/assets/people, tools/qa/visual.\\n- WP-232: taipei101 (core, interiors, site), game/world/city, game/world/regions/taipei, assets/street/city, assets/street (tw_* parts, tower_prints), taipei101/navmeshes (33F, 35F, 89F), tools/assets/city, tools/assets/street.\\n- WP-233: game/debug, game/core/controls.gd, game/menus/eft_main_menu.gd, project.godot (dev_menu, dev_report), export_presets.cfg (chapters.zip), tools/qa/bots, tools/qa/open_report.sh.\\n- Tests: test_eft_body_motion, test_eft_test_menu, test_eft_test_places and test_eft_chapters are new; test_eft_input and test_eft_zhen_body changed.",
qa_line=qa, next_rec="The owner's playthrough on his Mac (WP-165, WP-166, WP-174 and WP-185 wait for it), now with the test menu, and his word on the city, the menus, the faces, the powers and the music.",
wps=[
{"wp":"WP-231","evidence":"D-300. documentation/progress/evidence/cp0265.","testing":["test_eft_body_motion (new), test_eft_zhen_body, test_eft_humanoid, the infected's and the fight's tests, motion_lab.gd for all ten kinds, films of the regions' streets (scene_films.gd)."]},
{"wp":"WP-232","evidence":"D-301. documentation/progress/evidence/cp0265. "+perf,"testing":["Pictures from every side of the top floors by day and by night, with the power on and off; test_t101_*, test_eft_movement_sweep, test_eft_graphics_audit; perf_regions."]},
{"wp":"WP-233","evidence":"D-302. documentation/progress/evidence/cp0265. "+qa,"testing":["test_eft_test_menu (every page, the keys a Mac sends, the switches, a report), test_eft_test_places (every place of five regions on firm ground), test_eft_chapters (every mission's beginning loads with the mission under way)."]}])
json.dump(s,open('/tmp/spec_265.json','w'),ensure_ascii=False,indent=1)
