import json
f='/home/claude/wt219/tools/wpgen/wp_data_c.py'; s=open(f).read()
J=lambda x: json.dumps(x,ensure_ascii=False)
def wp(id,title,size,deps,objective,context,files,scope,excluded,steps,expected,tech,acceptance,testing,risks):
    return ('wp(id="%s", title=%s, phase="P25", priority="P1", status="NOT STARTED", size="%s", milestone="M5",\n   deps=%s,\n   objective=%s,\n   context=%s,\n   files=%s,\n   prereqs=["None"],\n   scope=%s,\n   excluded=%s,\n   steps=%s,\n   expected=%s,\n   tech=%s,\n   acceptance=%s,\n   testing=%s,\n   risks=%s,\n   evidence="", followups=[])\n\n'
      % (id,J(title),size,J(deps),J(objective),J(context),J(files),J(scope),J(excluded),J(steps),J(expected),J(tech),J(acceptance),J(testing),J(risks)))
out=""
out+=wp("WP-231","How things move","L",["WP-224"],
 "Bodies stand, walk, strike and fall on the ground they are on; doors swing like doors; vehicles roll on their wheels.",
 "The sweep of 0263 (WP-224) judged pictures only. The owner on 2026-12-30: go with the next step. Measured on a bare floor first: feet that carried a body slid by 20 to 60 of 100 of its way, soles hung 5 cm over the floor or sank into it, a blow landed when the clip pleased, bodies fell through walls and lay in the air over stairs.",
 ["game/characters/humanoid/body_ground.gd","game/characters/humanoid/humanoid_character.gd","game/characters/infected/states/attack_state.gd","game/player/zhen_body.gd","tools/assets/people/settle.py, shambles.py, retarget.py","framework/objects/Cogito_Door.gd","tools/qa/visual/motion_lab.gd, ground_audit.gd, scene_films.gd","tools/qa/tests/test_eft_body_motion.gd"],
 ["The clips touch the floor (settle.py), the walks of the infected and of the people are made for the speeds they go.","BodyGround: the foot that carries stays where it was set down, each foot stands on what is under it, sideways and backwards the hips turn; for whoever is near the camera.","A blow lands when the attack says; who is hit while walking walks on; a body falls where there is room and lies along the ground.","Doors gather way and come to rest."],
 ["New clips from outside.","Cloth and hair that swing."],
 ["Measure every kind at its speeds.","Clips.","Feet.","Blows and falls.","Doors, vehicles.","Films of the streets.","A test."],
 ["Feet that slip by no more than 3 of 100 walking and 14 of 100 running"],
 ["The bones are written anew by the animation every frame: what is placed after it must be placed every frame, so only near the camera (15 m; 8 m in a crowd)."],
 ["test_eft_body_motion; the motion lab for all ten kinds; films of the regions."],["To be filled in on completion."],["Measured on a slow machine: 0.15 ms a body."])
out+=wp("WP-232","Taipei 101's upper floors, and the city as its top sees it","L",["WP-224"],
 "From the tower's top one looks on Taipei: streets, blocks, rivers, the airport, the hills. The floors one can visit up there are furnished places.",
 "Left out of the sweep of 0263. From the observatory the city was a beige plain with strewn boxes in white haze; 33F was an empty office, 88F to 101F bare plates.",
 ["tools/assets/city/basin_plan.py, basin_rows.gd, basin_paint.py","assets/street/city/","game/world/city/basin_city.gd, basin_plan.gd","taipei101/core/t101_lighting.gd","taipei101/interiors/t101_fit.gd, t101_prints.gd, t101_upper_floors.gd, t101_tower_floor.gd, t101_offices.gd, t101_floor_streamer.gd, t101_damper.gd","game/world/regions/taipei/t101_penglai.gd","tools/assets/street/modules_tower.py, tower_prints.py"],
 ["The basin to 15 km: roads, rivers with bridges, parks, fifty thousand houses in rows, landmarks, hills; shown only from above the roofs.","The haze thins with height.","33F as Penglai Biomedical: reception, lab, cold room, the chief executive's office. 35F, 88F, 89F, 91F, 101F and the roof fitted out.","Lamps go out with the power; battery lamps and the cold room's alarm stay.","The storeys the damper's well joins are kept together."],
 ["Floors that cannot be entered."],
 ["The plan of the basin.","Houses, ground, hills.","Haze.","The floors.","Cost."],["A city under the observatory","Seven furnished floors"],
 ["The houses are rows drawn by a shader: 50,000 in 159 draws."],
 ["Pictures from every side of 89F and 91F; the floors at full size with the power on and off; drawing within the budget."],["To be filled in on completion."],["None known."])
out+=wp("WP-233","The test menu","M",["WP-003"],
 "Whoever tries the game out gets to any moment and place of it with a click, switches off what is in the way, and sends what is wrong in one file.",
 "The owner on 2026-12-30: is there a way to enable debug commands while testing? Of seven proposed: do all 7, and make sure it works with a Mac keyboard too. The console (WP-003) needed typing and F keys.",
 ["game/debug/test_menu.gd, test_switches.gd, test_places.gd, story_chapters.gd, bug_report.gd, free_camera.gd, dev_tools.gd","game/debug/chapters.zip","tools/qa/bots/make_chapters.sh","tools/qa/open_report.sh","tools/qa/tests/test_eft_test_menu.gd, test_eft_test_places.gd, test_eft_chapters.gd"],
 ["A menu to click: the key left of 1, Cmd+T, the pause menu, the title.","Begin at any mission: saves the campaign's bots made as each began, in slots of their own.","Travel to every known place of the five regions.","Switches for Zhen, the infected and the view; slow motion; a free camera.","B or Cmd+B: a report of something wrong in one file on the desktop; tools/qa/open_report.sh opens it here."],
 ["A test menu in the game as sold: all of it is off without the debug setting."],
 ["The menu and its switches.","Places.","Chapters from the bots' saves.","The report, and opening it.","Keys of a Mac.","Tests."],["Seven pages","A chapter for every mission of the story"],
 ["A chapter is a save: when a save's meaning changes, make_chapters.sh makes them again."],
 ["Every chapter loads with its mission under way; every place stands on firm ground; the keys as a Mac sends them."],["To be filled in on completion."],["None known."])
a=s.index('wp(id="WP-179"'); s=s[:a]+out+s[a:]
open(f,'w').write(s)
