class_name SceneGroups
extends RefCounted
## WP-253 (D-320): the widest, barest grounds get a few large groups, each of which tells what happened there, and each with a light of its own at night, so that
## there is always something to walk to. All of it is data: a group stands at [code]at[/code] and is turned by [code]turn[/code] degrees.
## - things: [part, x, z, turn, stops the player, colour, {y, pitch, roll, scale, lit}]
## - cars: [vehicle, x, z, turn, how ("", "burnt", "crash", "boot"), colour]; nose to +z before it is turned
## - heaps: [x, z, half as wide, half as deep, how many, how high] of cases and bags
## - trails: [x0, z0, x1, z1, how many] of what was dropped on the way
## - boards: [x, z, turn, words]; it is read from its +z side
## - missing: [x, z, turn]: a partition with the pictures of those who are looked for
## - floods: [x, z, where it shines x, z, colour]: a lamp on a pole, from dusk to dawn
## - fires: [x, z, in a drum, how big]: WatchFire
## - lanterns: [x, z, how far it reaches, colour]
## - paint: [figures, x, z, how high]: letters of bars on the ground
## - graves: [x, z, rows, in a row]
## What the story, the lanes and the infected's ways need free is checked by test_eft_scene_groups (KEEP).

const COLD := Color(0.84, 0.92, 1.0)
const WARM := Color(1.0, 0.82, 0.58)
const ARMY := Color(0.17, 0.20, 0.11)
const GREEN_DRUM := Color(0.20, 0.27, 0.16)

const GROUPS := {
	&"keelung": [
		{"id": "field_hospital", "at": [-131.0, -88.0], "turn": 0.0,
			"things": [["tent_army", -12.0, -9.0, 0.0, true], ["tent_army", -4.4, -9.0, 0.0, true], ["tent_army", -12.0, 7.5, 180.0, true], ["tent_army", -4.4, 7.5, 180.0, true],
				["gurney", -12.5, -3.4, 78.0, true], ["gurney", -9.4, -3.7, 95.0, true], ["gurney", -2.9, -3.2, 104.0, true], ["iv_stand", -11.0, -4.5, 20.0, true], ["iv_stand", -8.0, -4.4, 140.0, true],
				["treat_table", -6.1, -4.0, 0.0, true], ["med_cart", -5.6, 2.9, 180.0, true], ["up_medical", -14.3, 2.3, 90.0, true], ["up_medical", -14.4, 1.2, 82.0, true], ["oxygen_bottle", -9.7, 3.2, 0.0, true], ["oxygen_bottle", -9.3, 3.5, 0.0, true],
				["cot", -12.2, 2.6, 90.0, true], ["cot", -2.5, 2.7, 86.0, true], ["wheelchair", 0.7, 2.2, 210.0, true], ["wheelchair", 1.7, 3.2, 150.0, true], ["litter_bag", -7.7, 3.4, 0.0, true], ["litter_bag", -7.1, 2.9, 70.0, true],
				["school_desk", 5.2, -1.5, 90.0, true], ["school_desk", 5.2, -0.5, 90.0, true], ["chair_wood", 4.2, -1.0, 90.0, true], ["aid_box", 5.1, 0.8, 84.0, true], ["mrt_belt", 7.5, -3.2, 0.0, true], ["mrt_belt", 9.6, -3.2, 2.0, true],
				["mrt_belt", 7.5, 1.9, 0.0, true], ["mrt_belt", 9.6, 1.9, -3.0, true], ["suitcase_red", 8.5, -1.4, 30.0, true], ["stools", 8.9, 0.6, 12.0, true], ["litter_case", 7.1, 3.1, 100.0, false], ["bags", 10.0, 3.4, 20.0, true],
				["body_bag", -15.0, -17.2, 2.0, true], ["body_bag", -13.8, -17.3, -3.0, true], ["body_bag", -12.6, -17.1, 1.0, true], ["body_bag", -11.4, -17.2, 4.0, true], ["body_bag", -10.2, -17.3, -2.0, true], ["body_bag", -9.0, -17.1, 1.0, true],
				["shroud", -14.3, -20.0, 92.0, true], ["shroud", -12.9, -20.1, 88.0, true], ["shroud", -11.5, -20.0, 91.0, true], ["shroud", -10.1, -19.9, 87.0, true], ["mrt_belt", -14.0, -14.6, 0.0, true], ["mrt_belt", -11.9, -14.6, 0.0, true], ["mrt_belt", -9.8, -14.6, 0.0, true],
				["genset", 3.6, 9.4, 90.0, true], ["jerrycans", 5.4, 8.7, 20.0, true], ["litter_paper", 1.9, -1.6, 50.0, false], ["litter_paper", -6.9, 0.2, 200.0, false], ["litter_paper", 7.9, -0.4, 120.0, false], ["litter_box", 0.4, -4.4, 40.0, false], ["clothes_heap", -10.6, 1.2, 60.0, false]],
			"boards": [[3.4, -4.9, 90.0, "檢傷站  TRIAGE\n發燒走左邊  Fever: left\n其他人請等候  All others: wait"]],
			"floods": [[3.4, 6.0, -6.5, -0.6, COLD]], "lanterns": [[-7.6, -16.9, 7.0, WARM]]},
		{"id": "one_bag_each", "at": [-69.0, -76.0], "turn": 0.0,
			"heaps": [[0.0, 0.0, 4.4, 3.2, 56, 1.75]],
			"things": [["trolleys", 5.0, 3.6, 78.0, true], ["trolley_field", -5.8, 1.4, 30.0, true], ["wheelchair", -5.2, -3.4, 60.0, true], ["bicycle", 3.4, -5.4, 15.0, true], ["plush_pine", -2.4, 4.2, 40.0, false], ["umbrella_open", 1.5, 4.7, 200.0, false, Color(0.55, 0.12, 0.14), {"y": 0.15}],
				["litter_case", -6.8, -0.9, 100.0, false], ["clothes_heap", -0.8, 4.5, 30.0, false], ["clothes_heap", 3.0, 4.3, 160.0, false], ["litter_paper", -4.6, 5.6, 10.0, false], ["litter_paper", 0.2, 6.3, 80.0, false], ["litter_paper", -7.9, 2.7, 140.0, false], ["suitcase_red", -6.3, 4.4, 20.0, true]],
			"boards": [[-3.4, 5.6, -12.0, "一人一件\nONE BAG EACH\n其餘請留在這裡  Leave the rest here"]],
			"floods": [[5.4, -3.6, -0.5, 1.0, COLD]]},
		{"id": "still_here", "at": [-86.0, -386.0], "turn": 0.0,
			"paint": [["505", 2.0, -19.5, 10.0]],
			"fires": [[4.0, 0.0, false, 1.6]],
			"things": [["tent_dome", -2.2, -2.4, 70.0, true, Color(0.10, 0.28, 0.50)], ["cargo_tarp", -2.6, 3.2, 96.0, true, Color(0.30, 0.20, 0.11), {"scale": 0.72}], ["tent_dome", 2.4, 6.6, 170.0, true], ["tent_dome", 7.0, 6.0, 215.0, true, Color(0.45, 0.10, 0.10)],
				["tent_dome", 10.4, -3.2, -70.0, true, Color(0.24, 0.32, 0.42)], ["driftwood", 1.6, -3.6, 30.0, true], ["stools", 4.2, 3.0, 10.0, true], ["crate_wood", 6.6, 2.0, 20.0, true], ["camp_kitchen", 9.6, 1.6, -82.0, true], ["water_barrel", 11.2, 3.8, 0.0, true], ["water_barrel", 11.3, 4.7, 0.0, true],
				["boxes_home", -4.9, 0.4, 82.0, true], ["boxes_home", -4.6, 6.2, 96.0, true], ["clothes_heap", 0.4, 4.4, 20.0, false], ["pallet", 8.4, -5.6, 12.0, true], ["pallet", 9.9, -6.0, 3.0, true], ["jerrycan", 7.2, -4.6, 70.0, false], ["lifebuoy", 22.4, 0.0, -90.0, true],
				["litter_bag", -3.9, 8.0, 0.0, true], ["litter_paper", 5.6, 8.6, 30.0, false], ["bags", 0.1, -5.9, 200.0, true], ["shroud", -8.6, 8.0, 14.0, true], ["shroud", -8.9, 9.5, 11.0, true], ["shroud", -8.7, 11.0, 15.0, true]],
			"boards": [[0.4, 10.4, 8.0, "我們還在這裡\nWE ARE STILL HERE\n31   24   17   9"]], "lanterns": [[-6.9, 9.6, 6.0, WARM]]},
		{"id": "convoy", "at": [-166.0, -296.0], "turn": 0.0,
			"cars": [["lorry_army", 0.0, 24.0, 182.0, "", ARMY], ["lorry_army", 0.5, 11.0, 177.0, "", ARMY], ["lorry_army", 3.0, -4.0, 152.0, "", ARMY], ["bus", -1.6, -20.0, 184.0, "burnt"]],
			"things": [["sandbags", 7.4, 2.4, 100.0, true], ["sandbags", 7.2, 4.4, 84.0, true], ["sandbags", 6.1, 5.7, 20.0, true], ["razor_wire", 7.4, -8.0, 98.0, false], ["razor_wire", 7.2, -11.0, 92.0, false], ["crates", -3.0, 4.8, 20.0, true], ["crates", -3.3, 6.0, 74.0, true], ["cases_pb", -3.7, 2.9, 8.0, true],
				["pallet", 4.6, 16.4, 12.0, true], ["drum", 3.8, 9.0, 0.0, true, GREEN_DRUM], ["drum", 4.5, 9.3, 50.0, true, GREEN_DRUM], ["drum", 4.0, 9.8, 90.0, true, GREEN_DRUM], ["supply_box", 4.4, 12.6, 40.0, true], ["aid_box", 3.0, 19.0, 15.0, true],
				["body_bag", 5.4, -14.2, 32.0, true], ["body_bag", 6.6, -14.9, 26.0, true], ["tyres", -2.9, 17.2, 0.0, true], ["tyres", -3.0, 18.1, 40.0, true], ["genset_petrol", 7.6, 7.4, 160.0, true], ["litter_box", 2.2, 3.4, 10.0, false], ["litter_bag", 3.2, 21.6, 10.0, true], ["litter_paper", 5.6, -1.0, 75.0, false]],
			"boards": [[3.6, 29.6, 4.0, "車隊 3  CONVOY 3\n等候登船\nWait here to be loaded"]], "floods": [[7.0, 9.4, 1.4, 1.5, COLD]]},
		{"id": "crew_fire", "at": [73.0, -51.5], "turn": 0.0,
			"fires": [[0.0, 0.0, true, 1.0]],
			"things": [["container_open", 1.0, -5.6, 0.0, true, Color(0.52, 0.13, 0.09)], ["sofa_home", 0.2, 2.5, 180.0, true], ["stools", -2.4, 0.5, 80.0, true], ["st_stool", 2.0, 0.1, 0.0, true], ["crate_wood", 2.5, 1.7, 10.0, true], ["tyres", 4.6, -1.5, 0.0, true], ["tyres", 4.8, -0.5, 30.0, true],
				["drum", -4.4, -2.2, 0.0, true, Color(0.10, 0.26, 0.50)], ["drum", -5.0, -1.5, 40.0, true, Color(0.55, 0.14, 0.08)], ["drum", -4.2, -1.4, 80.0, true, Color(0.24, 0.26, 0.26)], ["cases_pb", -4.2, -4.4, 6.0, true], ["radio_field", 2.4, 1.7, 200.0, false, Color.WHITE, {"y": 0.6}], ["bicycle", 5.4, 1.8, 104.0, true],
				["rod_rack", -9.6, 1.0, -90.0, true, Color.WHITE, {"y": -0.16}], ["net_heap", -7.6, -4.6, 20.0, true], ["litter_bag", 3.5, 3.4, 0.0, true], ["litter_bag", -2.1, 3.2, 60.0, true], ["box_meals", -1.4, 1.6, 20.0, false], ["litter_paper", 1.2, 4.0, 100.0, false]]},
		{"id": "no_ship", "at": [76.0, -411.5], "turn": 0.0,
			"things": [["container_20", 3.2, 2.6, 0.0, true, Color(0.14, 0.36, 0.24)], ["chair_garden", -3.4, -4.2, 176.0, true], ["rod_rack", -6.6, -5.4, 180.0, true, Color.WHITE, {"y": -0.16}], ["camp_stove", -1.4, 1.9, 80.0, true], ["crate_seat", -2.1, -3.6, 10.0, true], ["water_barrel", 7.0, 2.2, 0.0, true], ["water_barrel", 7.1, 3.1, 0.0, true],
				["up_rain", 7.2, 0.9, 90.0, true], ["veg_bed", -6.2, 4.0, 0.0, true], ["veg_bed", -8.7, 4.0, 2.0, true], ["mattress", 0.9, 0.5, 0.0, true, Color(0.40, 0.48, 0.56)], ["blanket_fold", 1.4, 0.5, 20.0, false, Color(0.40, 0.18, 0.14), {"y": 0.27}], ["boxes_home", -2.6, 3.9, 4.0, true], ["litter_bag", 5.2, 0.2, 0.0, true], ["clothes_heap", 2.8, -0.9, 130.0, false]],
			"boards": [[-10.6, 1.2, 150.0, "正正正正正\n船沒有來\nNo ship came"]], "lanterns": [[-1.0, -1.4, 11.0, WARM]]},
		{"id": "quay_lamps", "at": [0.0, 0.0], "turn": 0.0, "floods": [[80.9, -305.0, 72.0, -300.0, WARM], [80.9, -216.0, 72.0, -212.0, WARM], [141.0, -230.0, 136.0, -224.0, WARM], [141.0, -345.0, 136.0, -340.0, WARM], [-174.0, -215.0, -168.0, -219.0, WARM], [-98.0, -344.0, -106.0, -340.0, WARM]]},
	],
	&"songshan": [
		{"id": "stairs_to_nothing", "at": [28.0, -71.0], "turn": 0.0,
			"cars": [["bus", 14.5, -1.4, 74.0, "burnt"]],
			"things": [["airstairs", 0.0, 0.0, 0.0, true], ["mrt_belt", -7.6, -1.9, 0.0, true], ["mrt_belt", -9.7, -1.9, 3.0, true], ["mrt_belt", -7.6, 1.9, 0.0, true], ["mrt_belt", -9.7, 1.8, -4.0, true], ["suitcase_red", -6.4, 0.3, 30.0, true], ["litter_case", -5.1, 2.3, 200.0, false], ["bags", -8.4, 0.2, 70.0, true],
				["trolleys", -10.4, 5.2, 20.0, true], ["wheelchair", -5.4, -3.7, 130.0, true], ["shroud", 4.6, 4.2, 25.0, true], ["shroud", 5.4, 5.6, 30.0, true], ["body_bag", 7.4, 4.8, 110.0, true], ["litter_case", 2.4, 3.4, 15.0, false], ["clothes_heap", 1.0, 2.6, 80.0, false], ["genset", -1.4, -5.2, 0.0, true], ["jerrycans", 0.9, -5.4, 30.0, true]],
			"trails": [[-64.0, 31.0, -38.0, 27.5, 16], [-25.0, 7.5, -11.0, 1.0, 12]],
			"boards": [[-5.4, 4.6, -70.0, "撤離航班  EVACUATION FLIGHT\n候補 1-214  Standby 1-214\n請等候廣播  Wait for the call"]], "floods": [[3.0, -4.4, -2.0, 1.0, COLD]]},
		{"id": "relief_drop", "at": [-104.0, -134.5], "turn": 12.0,
			"cars": [["lorry_army", 9.0, 2.6, 205.0, "", ARMY]],
			"things": [["tarp", -4.5, -3.0, 24.0, false, Color(0.80, 0.34, 0.10), {"y": 0.42, "scale": 0.9}], ["cargo_tarp", 0.0, 0.0, 6.0, true, Color(0.28, 0.30, 0.18)], ["cases_pb", 2.5, 1.5, 14.0, true], ["cases_pb", 2.9, -0.2, -20.0, true], ["pallet", 0.3, 3.0, 40.0, true], ["crate_wood", -2.1, 2.4, 20.0, true], ["crate_wood", 3.9, 3.6, 70.0, true],
				["litter_box", -0.6, 5.0, 20.0, false], ["litter_box", 2.1, 5.6, 100.0, false], ["litter_box", -3.3, 4.0, 160.0, false], ["box_meals", 1.0, 4.9, 15.0, false], ["box_meals", -1.7, 4.1, 70.0, false], ["box_meals", 3.2, 6.6, 40.0, false], ["water_jugs", 4.9, 1.2, 80.0, true], ["litter_paper", -0.5, 6.6, 20.0, false], ["genset_petrol", 6.0, 6.0, 30.0, true]],
			"floods": [[5.4, 5.2, 0.0, 1.0, COLD]]},
		{"id": "trainer_crash", "at": [216.0, -129.0], "turn": -38.0,
			"cars": [["ambulance", 8.4, 5.8, 228.0, ""]],
			"things": [["plane_light", 0.0, 0.0, 0.0, true, Color.WHITE, {"y": 0.28, "pitch": 7.0, "roll": -13.0}], ["litter_case", 1.4, 4.2, 40.0, false], ["truck_panel", 2.0, 7.0, 20.0, false, Color.WHITE, {"y": 0.05, "pitch": 80.0, "scale": 2.2}], ["wheel_car", -1.6, 9.0, 10.0, false, Color.WHITE, {"y": 0.06, "pitch": 86.0}],
				["gurney", 4.9, 4.4, 50.0, true], ["body_bag", 3.3, 6.4, 62.0, true], ["aid_box", 5.9, 3.2, 20.0, true], ["cone", -4.6, 3.2, 0.0, false], ["cone", -5.0, -1.4, 0.0, false], ["cone", 0.6, 10.2, 0.0, false], ["litter_bag", 2.6, 8.4, 0.0, true], ["genset_petrol", 7.9, 1.0, 100.0, true]],
			"floods": [[7.4, 0.0, 0.5, 2.0, COLD]]},
		{"id": "runway_shut", "at": [-277.0, -100.0], "turn": 90.0,
			"cars": [["lorry_army", -9.5, 0.0, 84.0, "", ARMY], ["bus", 9.0, 0.4, 92.0, ""]],
			"things": [["sandbags", -4.0, 1.2, 0.0, true], ["sandbags", -2.05, 1.3, 3.0, true], ["sandbags", -0.1, 1.2, -2.0, true], ["sandbags", 1.85, 1.3, 2.0, true], ["razor_wire", -4.2, 3.4, 2.0, false], ["razor_wire", -1.2, 3.5, -3.0, false], ["razor_wire", 1.8, 3.4, 1.0, false], ["crates", -3.2, -1.2, 10.0, true],
				["drum", -1.4, -1.6, 0.0, true, GREEN_DRUM], ["drum", -0.7, -1.4, 30.0, true, GREEN_DRUM], ["litter_box", 0.9, -1.1, 40.0, false], ["cot", -5.0, -3.6, 90.0, true], ["camp_stove", -2.4, -3.9, 10.0, true], ["stools", -0.9, -3.5, 20.0, true], ["barricade", 16.0, 0.6, 10.0, true], ["barricade", 17.2, 0.3, -6.0, true], ["barricade", -15.6, 0.8, 12.0, true], ["barricade", -16.8, 0.5, -4.0, true]],
			"fires": [[1.4, -3.4, true, 0.9]], "floods": [[3.4, -1.6, 0.0, 4.0, COLD]],
			"boards": [[-0.1, 2.4, 0.0, "跑道關閉  RUNWAY CLOSED\n最後一班已離開\nThe last flight has gone"]]},
		{"id": "names", "at": [-224.0, -12.0], "turn": 0.0,
			"graves": [[0.0, -3.0, 4, 9]],
			"things": [["offering_table", 0.0, 9.0, 0.0, true], ["water_barrel", 2.2, 9.2, 0.0, true], ["chair_wood", -2.4, 9.3, 20.0, true], ["litter_paper", 4.6, 9.9, 40.0, false], ["shroud", 13.6, -5.0, 88.0, true], ["shroud", 13.7, -3.4, 92.0, true]],
			"boards": [[-5.0, 9.4, 10.0, "他們有名字\nTHEY HAVE NAMES\n請抄下來  Please copy them down"]], "lanterns": [[0.0, 7.6, 10.0, WARM], [-6.0, -3.0, 8.0, WARM], [6.0, -6.6, 8.0, WARM]]},
		{"id": "left_on_the_grass", "at": [250.0, -32.0], "turn": 0.0,
			"cars": [["car_paint_white", -13.0, 6.0, 96.0, ""], ["car_paint_silver", -6.0, 8.0, 104.0, "boot"], ["black_metal", 1.0, 6.4, 88.0, ""], ["car_paint_blue", 8.0, 9.0, 110.0, ""], ["car_paint_red", -10.0, -2.0, 74.0, ""], ["car_paint_yellow", -2.6, -2.8, 120.0, ""], ["car_paint_white", 5.0, -1.0, 96.0, "boot"], ["steel_brushed", 13.0, 1.0, 100.0, ""], ["car_paint_silver", -4.0, -12.0, 60.0, "crash"]],
			"things": [["tent_dome", 2.0, 2.4, 20.0, true, Color(0.46, 0.20, 0.08)], ["stools", -0.6, 3.0, 50.0, true], ["litter_case", -9.0, 9.2, 30.0, false], ["bags", 1.6, 0.2, 90.0, true], ["litter_bag", 8.4, 1.4, 0.0, true], ["clothes_heap", -7.4, 2.4, 50.0, false], ["litter_paper", 4.0, 4.6, 20.0, false], ["boxes_home", 9.6, 4.6, 12.0, true]],
			"floods": [[-3.4, 2.6, 1.0, 1.0, WARM]]},
	],
	&"tamsui": [
		{"id": "six_to_a_boat", "at": [-262.0, 40.0], "turn": 0.0,
			"fires": [[3.0, 2.4, false, 1.3]],
			"things": [["boat_small", -7.0, -6.0, 186.0, true], ["boat_small", -10.5, 0.4, 171.0, true], ["boat_small", -5.5, 7.4, 204.0, true], ["tent_dome", 8.2, 8.6, 210.0, true, Color(0.10, 0.28, 0.50)], ["tent_dome", 11.0, 4.2, 250.0, true, Color(0.40, 0.42, 0.12)], ["driftwood", 1.0, 6.0, 12.0, true], ["net_heap", -1.6, 12.4, 30.0, true], ["stools", 5.2, 4.4, 60.0, true],
				["lifebuoy", 6.8, -2.6, 90.0, true], ["litter_case", -2.6, -4.0, 20.0, false], ["suitcase_red", -3.6, 2.4, 110.0, true], ["litter_case", -6.4, 2.6, 200.0, false], ["bags", -1.0, -7.2, 70.0, true], ["clothes_heap", -9.4, -3.0, 30.0, false], ["umbrella_open", 7.4, 11.6, 60.0, false, Color(0.12, 0.28, 0.42), {"y": 0.15}], ["litter_bag", 11.8, 8.0, 0.0, true], ["jerrycan", -7.8, 4.6, 10.0, false]],
			"boards": [[6.4, -5.4, 80.0, "一船六人\nSIX TO A BOAT\n小孩先  Children first"]]},
		{"id": "washed_ashore", "at": [-264.0, -66.0], "turn": 0.0,
			"things": [["container_open", 0.0, 0.0, 28.0, true, Color(0.10, 0.24, 0.46), {"y": -0.32, "pitch": 3.0, "roll": -5.0}], ["cases_pb", 5.2, 1.0, 40.0, true], ["crate_wood", 6.4, -1.8, 10.0, true], ["crate_wood", 4.4, 3.4, 65.0, true], ["litter_box", 7.3, 1.4, 30.0, false], ["litter_box", 8.4, -0.4, 110.0, false], ["litter_box", 6.0, 5.0, 200.0, false], ["litter_box", 3.0, 5.6, 80.0, false],
				["tyres", -5.0, 3.4, 0.0, true, Color.WHITE, {"y": -0.3, "roll": 20.0}], ["net_heap", -5.4, -4.2, 20.0, true], ["driftwood", 3.0, -6.0, 200.0, true], ["driftwood", -7.4, 6.4, 40.0, true], ["rope_coil", -2.0, 5.2, 0.0, false], ["shoes_rows", 8.8, 3.6, 20.0, false], ["litter_paper", 9.6, 2.0, 70.0, false],
				["drum", -3.0, 9.4, 0.0, true, Color(0.60, 0.08, 0.05), {"y": -0.5, "pitch": 16.0, "roll": 9.0, "scale": 2.1}], ["lamp_wharf", -2.72, 9.91, 0.0, false, Color.WHITE, {"y": 1.34, "pitch": 16.0, "roll": 9.0, "scale": 2.2}]],
			"lanterns": [[-2.7, 9.9, 13.0, Color(0.25, 1.0, 0.45), 1.75]]},
		{"id": "no_driver", "at": [-184.0, -85.0], "turn": 0.0,
			"cars": [["bus", -8.0, -6.5, 90.0, ""], ["bus", -7.0, -1.0, 93.0, ""]],
			"things": [["tent_army", 9.4, -7.0, 0.0, true], ["mrt_belt", 1.0, 2.6, 0.0, true], ["mrt_belt", 3.1, 2.6, 2.0, true], ["mrt_belt", 5.2, 2.6, -2.0, true], ["mrt_belt", 1.0, 5.6, 0.0, true], ["mrt_belt", 3.1, 5.6, -3.0, true], ["school_desk", 7.2, 1.2, 80.0, true], ["chair_wood", 8.2, 1.3, -90.0, true], ["litter_case", 2.0, 4.1, 30.0, false], ["suitcase_red", 3.9, 4.3, 80.0, true],
				["bags", 0.0, 4.0, 10.0, true], ["stools", 5.8, 4.4, 30.0, true], ["litter_bag", 12.9, -2.6, 0.0, true], ["box_meals", 7.0, 2.6, 30.0, false], ["water_jugs", 9.0, 3.0, 20.0, true], ["litter_paper", -3.0, 3.4, 60.0, false], ["litter_paper", 4.4, 7.2, 150.0, false], ["wheelchair", -1.9, 5.0, 200.0, true], ["genset_petrol", 4.0, -7.4, 10.0, true]],
			"boards": [[-1.6, 2.9, -8.0, "往台中  TO TAICHUNG\n座位 90  90 seats\n沒有司機  NO DRIVER"]], "floods": [[4.0, -5.4, 2.0, 2.5, COLD]]},
		{"id": "one_bowl_each", "at": [158.0, 43.0], "turn": 0.0,
			"fires": [[0.0, 0.0, true, 1.0]],
			"things": [["camp_kitchen", 0.0, -3.6, 0.0, true], ["camp_kitchen", 3.4, -3.5, 4.0, true], ["water_barrel", -2.4, -3.6, 0.0, true], ["water_barrel", -3.1, -3.3, 40.0, true], ["table_set", -4.6, 1.8, 10.0, true], ["table_set", -1.2, 4.6, 80.0, true], ["table_set", 4.0, 3.4, 30.0, true], ["parasol", 4.4, 0.0, 0.0, true], ["stools", 1.6, 2.0, 20.0, true],
				["crates", 6.4, -3.0, 80.0, true], ["cases_pb", 6.6, -1.4, 5.0, true], ["litter_bag", 7.2, 1.0, 0.0, true], ["litter_bag", 7.6, 1.7, 70.0, true], ["box_meals", -2.0, 2.0, 50.0, false], ["litter_paper", 0.6, 6.6, 20.0, false], ["litter_paper", -6.2, 4.6, 100.0, false], ["bicycle", -7.0, -1.6, 80.0, true]],
			"boards": [[-3.4, -1.0, 20.0, "熱粥  HOT CONGEE\n每人一碗  One bowl each\n今天沒有了  None left today"]], "lanterns": [[3.3, -2.9, 8.0, WARM, 2.0]]},
	],
	&"taipei_tower": [
		{"id": "missing", "at": [48.0, 42.0], "turn": 0.0,
			"missing": [[-5.3, -2.9, 17.0], [0.0, -4.9, 0.0], [5.4, -3.3, -20.0]],
			"things": [["offering_table", 0.0, -2.9, 0.0, true], ["water_lantern", -6.6, -1.6, 10.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", -5.2, -2.0, 30.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", -3.9, -2.3, 80.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", -1.6, -4.1, 0.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", -0.5, -4.3, 40.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", 1.5, -4.2, 15.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", 3.9, -2.4, 60.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", 5.3, -2.2, 20.0, false, Color(1.0, 0.84, 0.60), {"lit": true}], ["water_lantern", 6.7, -2.0, 5.0, false, Color(1.0, 0.84, 0.60), {"lit": true}],
				["chair_wood", 2.8, -0.9, 200.0, true], ["chair_wood", -2.6, -0.4, 160.0, true], ["umbrella_open", -7.6, 0.6, 40.0, false, Color(0.12, 0.28, 0.42), {"y": 0.15}], ["clothes_heap", 7.6, -0.6, 20.0, false], ["bicycle", 8.8, 1.2, 70.0, true], ["litter_paper", -1.2, 1.4, 30.0, false], ["litter_paper", 4.4, 0.8, 130.0, false], ["litter_paper", -4.6, 1.0, 80.0, false], ["litter_bag", 3.9, 1.9, 0.0, true], ["plush_pine", 0.9, -2.3, 20.0, false]],
			"lanterns": [[-4.6, -1.2, 8.0, WARM, 1.1], [0.0, -1.7, 7.0, WARM, 1.3], [4.7, -1.5, 8.0, WARM, 1.1]]},
		{"id": "tour_group_14", "at": [48.0, -93.0], "turn": 0.0,
			"cars": [["bus", -7.6, 2.4, 8.0, ""], ["bus", 9.4, -2.0, 171.0, ""]],
			"heaps": [[0.6, -4.2, 2.7, 1.9, 22, 1.15]],
			"things": [["mrt_belt", -2.6, 3.4, 90.0, true], ["mrt_belt", -2.6, 5.5, 92.0, true], ["mrt_belt", 2.9, 3.4, 90.0, true], ["mrt_belt", 2.9, 5.5, 87.0, true], ["litter_case", 0.2, 3.0, 40.0, false], ["suitcase_red", 1.2, 4.6, 100.0, true], ["litter_case", -0.9, 6.6, 200.0, false], ["umbrella_open", -0.6, 1.0, 30.0, false, Color(0.62, 0.50, 0.10), {"y": 0.15}],
				["tent_dome", 2.8, -9.2, 200.0, true], ["stools", -1.6, -8.6, 30.0, true], ["litter_bag", 4.9, -7.4, 0.0, true], ["litter_bag", 5.4, -6.9, 50.0, true], ["box_meals", -0.4, -7.0, 20.0, false], ["clothes_heap", 4.2, 0.6, 60.0, false], ["litter_paper", 0.4, 8.4, 100.0, false], ["genset_petrol", 4.6, -11.0, 20.0, true]],
			"boards": [[-0.2, 9.8, 4.0, "14 團請在此集合\nTOUR GROUP 14 MEET HERE\n巴士會回來  The bus will come back"]], "floods": [[4.8, -9.8, 0.4, -1.0, COLD]]},
	],
	&"hospital_yard": [
		{"id": "no_more_room", "at": [-140.0, 259.0], "turn": 0.0,
			"cars": [["ambulance", 14.6, 2.6, -74.0, ""], ["ambulance", -17.6, 1.4, 14.0, ""]],
			"things": [["tent_army", -11.4, -4.3, 0.0, true], ["tent_army", -3.9, -4.3, 0.0, true], ["body_bag", 2.60, -5.65, 2.0, true], ["body_bag", 3.85, -5.50, -3.0, true], ["body_bag", 5.10, -5.65, 1.0, true], ["body_bag", 6.35, -5.50, 4.0, true], ["body_bag", 7.60, -5.65, -2.0, true], ["body_bag", 8.85, -5.50, 1.0, true], ["body_bag", 10.10, -5.65, 3.0, true], ["body_bag", 2.80, -3.06, -2.0, true], ["body_bag", 4.05, -2.92, 3.0, true], ["body_bag", 5.30, -3.06, 1.0, true], ["body_bag", 6.55, -2.92, -4.0, true], ["body_bag", 7.80, -3.06, 2.0, true], ["body_bag", 9.05, -2.92, 0.0, true], ["shroud", 11.6, -5.9, 92.0, true], ["shroud", 11.5, -4.2, 88.0, true], ["shroud", 11.6, -2.6, 90.0, true],
				["mrt_belt", 3.4, -0.9, 0.0, true], ["mrt_belt", 5.5, -0.9, 2.0, true], ["mrt_belt", 7.6, -0.9, -2.0, true], ["gurney", -8.4, 1.0, 80.0, true], ["gurney", -5.4, 1.5, 104.0, true], ["gurney", 0.9, 1.0, 62.0, true], ["gurney", 10.0, 1.4, 20.0, true], ["iv_stand", -6.9, 0.6, 20.0, true], ["oxygen_bottle", -0.2, -3.0, 0.0, true], ["oxygen_bottle", 0.2, -2.7, 0.0, true],
				["up_medical", -7.7, -6.4, 0.0, true], ["wheelchair", -12.6, 1.0, 130.0, true], ["litter_bag", -14.9, -0.6, 0.0, true], ["litter_bag", -15.4, 0.1, 80.0, true], ["litter_paper", 3.6, 1.6, 30.0, false], ["litter_paper", -2.4, 2.4, 110.0, false], ["clothes_heap", 8.2, 0.9, 20.0, false], ["genset", -16.6, -5.2, 0.0, true], ["jerrycans", -14.9, -6.6, 15.0, true]],
			"boards": [[1.2, -1.2, 0.0, "往生者暫置區\nNO MORE ROOM\n請勿再送來  Bring no more here"]], "floods": [[12.8, -7.2, 5.0, -2.4, COLD]], "lanterns": [[9.0, -7.6, 6.0, WARM]]},
	],
	&"lab_yard": [
		{"id": "volunteers", "at": [381.0, -21.0], "turn": 0.0,
			"cars": [["bus", -1.0, 7.4, 91.0, ""]],
			"heaps": [[-7.4, -3.4, 2.2, 1.5, 18, 1.0]],
			"things": [["tent_army", 9.0, -1.4, 0.0, true], ["mrt_belt", -4.0, 2.5, 0.0, true], ["mrt_belt", -1.9, 2.5, 2.0, true], ["mrt_belt", 0.2, 2.5, -2.0, true], ["mrt_belt", -4.0, -0.5, 0.0, true], ["mrt_belt", -1.9, -0.5, -3.0, true], ["mrt_belt", 0.2, -0.5, 0.0, true], ["school_desk", 2.9, 0.4, 90.0, true], ["school_desk", 2.9, 1.5, 90.0, true], ["chair_wood", 4.0, 1.0, -90.0, true],
				["gurney", 2.4, -3.6, 92.0, true], ["gurney", 4.9, -5.0, 78.0, true], ["med_cart", 0.2, -3.8, 10.0, true], ["stools", -5.9, 1.0, 40.0, true], ["shoes_rows", -4.4, -3.2, 0.0, false], ["suitcase_red", -4.9, -4.8, 60.0, true], ["litter_paper", 1.4, 1.2, 20.0, false], ["litter_paper", -2.6, 1.0, 140.0, false], ["clothes_heap", -9.9, -1.8, 30.0, false]],
			"boards": [[-9.4, 2.2, -78.0, "試驗志工  TRIAL VOLUNTEERS\n隨身物品請留在這裡\nLeave your belongings here"]], "floods": [[5.0, 3.2, -2.0, 0.0, COLD]]},
	],
}

## What has to stay free: rectangles on the ground (x, z), and why.
const KEEP := {
	&"keelung": [[Rect2(-104.5, -103.0, 21.0, 21.0), "the landing circle"], [Rect2(-116.0, -120.0, 12.0, 100.0), "the way from the gate to the terminal"], [Rect2(-88.0, -112.0, 4.0, 84.0), "the yard guard's round"], [Rect2(-152.0, -332.0, 12.0, 6.0), "the foot of the fort's ramp"],
		[Rect2(-92.0, -370.0, 30.0, 140.0), "the ship's berth"], [Rect2(-70.0, -298.0, 9.0, 9.0), "the ship's departure"], [Rect2(58.0, -248.0, 12.0, 30.0), "Victor and the freighter"], [Rect2(96.0, -62.0, 16.0, 46.0), "the crew's gate"], [Rect2(136.0, -302.0, 4.0, 224.0), "the crew's round, east"], [Rect2(102.0, -202.0, 4.0, 134.0), "the crew's round, in the aisle"]],
	&"songshan": [[Rect2(-262.0, -109.0, 522.0, 18.0), "the take-off"], [Rect2(-236.0, -61.0, 480.0, 14.0), "the taxiway"], [Rect2(-227.0, -108.0, 14.0, 62.0), "the way onto the runway"], [Rect2(-155.0, -134.0, 10.0, 42.0), "the first wreck's way"], [Rect2(-46.0, -144.0, 12.0, 44.0), "the baggage train's way"],
		[Rect2(55.0, -131.0, 10.0, 43.0), "the second car's way"], [Rect2(164.0, -140.0, 12.0, 44.0), "the catering truck's way"], [Rect2(108.0, -62.0, 48.0, 60.0), "the hangar and its apron"]],
	&"taipei_tower": [[Rect2(33.0, -9.0, 30.0, 18.0), "the tower's east door"], [Rect2(-9.0, 33.0, 18.0, 22.0), "the tower's south door"], [Rect2(66.0, -111.0, 30.0, 166.0), "Songzhi Road"], [Rect2(-191.0, 53.0, 257.0, 45.0), "Xinyi Road"]],
	&"hospital_yard": [[Rect2(-184.0, 263.5, 78.0, 6.0), "the yard's lane"], [Rect2(-184.0, 245.0, 24.0, 24.0), "the way in from the west"], [Rect2(-156.0, 245.0, 40.0, 4.0), "along the building"]],
	&"lab_yard": [[Rect2(360.5, -71.0, 3.0, 92.0), "the yard guard's round"], [Rect2(394.0, -12.0, 62.0, 4.0), "the other guard's round"], [Rect2(345.0, -36.0, 40.0, 8.0), "the way from the gate to the lobby"]],
	&"tamsui": [[Rect2(-292.0, -24.0, 50.0, 24.0), "the Golden Harvest"], [Rect2(-235.0, -5.0, 420.0, 10.0), "the road"], [Rect2(36.0, 22.0, 8.0, 40.0), "the way to the pier"]],
}
## What a heap and a trail are made of, and how often.
const CASES := ["suitcase_red", "litter_case", "litter_bag", "bags", "suitcase_red", "litter_box", "suitcase_red", "trunk"]
const CASE_COLOURS := [Color(0.10, 0.12, 0.16), Color(0.36, 0.08, 0.09), Color(0.16, 0.28, 0.34), Color(0.40, 0.33, 0.22), Color(0.20, 0.22, 0.14), Color(0.30, 0.16, 0.28)]
const SEEN := 130.0          # the small parts of a group are drawn this far off: from across the yard it is more than its tents
const LAMP_SEEN := 190.0
const POLE_TOP := 7.5
const HEAD := Vector3(0, 7.86, 0.16)   # the lamps' faces on the pole, tilted down


## Builds [param id]'s groups into [param r]: drawn by a kit of their own, solid in [param furn] (before it is built, so before the navigation is baked).
## [param ground] is the ground's height at a place (x, z); without it, 0.
static func build(r: Node3D, id: StringName, furn: MeshKit, ground := Callable()) -> int:
	if !GROUPS.has(id):
		return 0
	var kit := StreetKit.new(furn, 2530, true)
	kit.near = SEEN
	var root := Node3D.new()
	root.name = "SceneGroups"
	r.add_child(root)
	for g : Dictionary in GROUPS[id]:
		_group(root, kit, furn, g, ground)
	kit.build_parts(root, "Groups")
	if !kit.marks.is_empty():
		kit.build_marks(root, "Groups")
	return (GROUPS[id] as Array).size()


## A place in a group on the region's ground.
static func spot(g: Dictionary, x: float, z: float, ground := Callable()) -> Vector3:
	var p := Vector3(g.at[0], 0, g.at[1]) + Basis(Vector3.UP, deg_to_rad(g.turn)) * Vector3(x, 0, z)
	p.y = float(ground.call(p.x, p.z)) if ground.is_valid() else 0.0
	return p


## Where a thing stands, turned, tilted and scaled.
static func place_of(g: Dictionary, t: Array, ground := Callable()) -> Transform3D:
	var o : Dictionary = t[6] if t.size() > 6 else {}
	var b := Basis(Vector3.UP, deg_to_rad(float(g.turn) + float(t[3]))) * Basis(Vector3.RIGHT, deg_to_rad(o.get("pitch", 0.0))) * Basis(Vector3.BACK, deg_to_rad(o.get("roll", 0.0)))
	return Transform3D(b * Basis.from_scale(Vector3.ONE * float(o.get("scale", 1.0))), spot(g, t[1], t[2], ground) + Vector3(0, 0.01 + float(o.get("y", 0.0)), 0))


## The solid boxes of a group's things: [where (turned), size], for the walls' kit and the test.
static func solids(g: Dictionary, ground := Callable()) -> Array:
	var out := []
	for t : Array in g.get("things", []):
		if !t[4]:
			continue
		var xf := place_of(g, t, ground)
		var box := StreetKit.part_mesh(t[0]).get_aabb()
		if t[0] == "mast_light" or t[0] == "parasol":
			box = AABB(Vector3(-0.15, 0, -0.15), Vector3(0.3, 2.4, 0.3))
		out.append([xf * Transform3D(Basis.IDENTITY, box.get_center()), box.size * Vector3(0.96, 1.0, 0.96), t[0]])
	for h : Array in g.get("heaps", []):
		var b := Basis(Vector3.UP, deg_to_rad(g.turn))
		var at := spot(g, h[0], h[1], ground)
		out.append([Transform3D(b, at + Vector3(0, h[5] * 0.22, 0)), Vector3(h[2] * 1.75, h[5] * 0.44, h[3] * 1.75), "heap"])
		out.append([Transform3D(b, at + Vector3(0, h[5] * 0.5, 0)), Vector3(h[2] * 1.0, h[5], h[3] * 1.0), "heap"])
	for b_ : Array in g.get("boards", []):
		out.append([Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + b_[2])), spot(g, b_[0], b_[1], ground) + Vector3(0, 1.0, 0)), Vector3(2.2, 2.0, 0.14), "board"])
	for w : Array in g.get("missing", []):
		out.append([Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + w[2])), spot(g, w[0], w[1], ground) + Vector3(0, 1.2, 0)), Vector3(4.6, 2.4, 0.16), "missing"])
	for l : Array in g.get("floods", []):
		out.append([Transform3D(Basis.IDENTITY, spot(g, l[0], l[1], ground) + Vector3(0, 2.0, 0)), Vector3(0.28, 4.0, 0.28), "pole"])
	for f : Array in g.get("fires", []):
		out.append([Transform3D(Basis.IDENTITY, spot(g, f[0], f[1], ground) + Vector3(0, 0.45, 0)), Vector3(0.62, 0.9, 0.62) if f[2] else Vector3(1.0, 0.6, 1.0) * f[3], "fire"])
	return out


static func _group(root: Node3D, kit: StreetKit, furn: MeshKit, g: Dictionary, ground: Callable) -> void:
	for t : Array in g.get("things", []):
		kit.part(t[0], place_of(g, t, ground), t[5] if t.size() > 5 else Color.WHITE, 2.0 if t.size() > 6 and (t[6] as Dictionary).get("lit", false) else 0.45)
	for s : Array in solids(g, ground):
		var xf : Transform3D = s[0]
		furn.solid_box("wood_dark", xf.origin, (s[1] as Vector3) * xf.basis.get_scale(), xf.basis.orthonormalized())
	for c : Array in g.get("cars", []):
		var at := Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + c[3])), spot(g, c[1], c[2], ground))
		if c.size() > 5:
			VehicleModels.leave(root, furn, at, c[0], c[4], c[5])
		else:
			VehicleModels.leave(root, furn, at, c[0], c[4])
	for h : Array in g.get("heaps", []):
		_heap(kit, g, h, ground)
	for l : Array in g.get("trails", []):
		for k in int(l[4]):
			var u := (k + 0.5) / float(l[4])
			var side := _rand(g, k, 1) * 5.0 - 2.5
			var at := spot(g, lerpf(l[0], l[2], u) + side * 0.3, lerpf(l[1], l[3], u) + side, ground)
			kit.part(["litter_case", "suitcase_red", "litter_bag", "litter_paper", "clothes_heap", "litter_box"][k % 6], Transform3D(Basis(Vector3.UP, k * 2.3), at + Vector3(0, 0.01, 0)), CASE_COLOURS[k % CASE_COLOURS.size()] if k % 6 != 3 else Color.WHITE, 0.45)
	for b : Array in g.get("boards", []):
		_board(root, kit, furn, g, b, ground)
	for w : Array in g.get("missing", []):
		_missing(root, kit, furn, g, w, ground)
	for l : Array in g.get("floods", []):
		_flood(root, kit, g, l, ground)
	for f : Array in g.get("fires", []):
		var at := spot(g, f[0], f[1], ground)
		WatchFire.place(root, at + Vector3(0, 0.005, 0), f[2], f[3])
		_halo(root, at + Vector3(0, 1.2 if f[2] else 0.9 * f[3], 0), Color(1.0, 0.50, 0.16), 4.0 * sqrt(f[3]))
	for l : Array in g.get("lanterns", []):
		_lantern(root, kit, g, l, ground)
	for p : Array in g.get("paint", []):
		_paint(kit, g, p, ground)
	for v : Array in g.get("graves", []):
		_graves(root, kit, g, v, ground)


static func _rand(g: Dictionary, k: int, salt: int) -> float:
	return float(hash(Vector3i(int(g.at[0]) * 7 + int(g.at[1]), k, salt)) % 10007) / 10007.0


## Cases and bags thrown on one another: a hill of them, the steepest in the middle.
static func _heap(kit: StreetKit, g: Dictionary, h: Array, ground: Callable) -> void:
	var n : int = h[4]
	for k in n:
		var out := sqrt((k + 0.5) / n)
		var a := k * 2.39996
		var at := spot(g, h[0] + cos(a) * out * h[2], h[1] + sin(a) * out * h[3], ground)
		var high := maxf(0.0, (1.0 - out * out) * (h[5] - 0.45))
		var lean := minf(1.0, high * 1.4)
		var b := Basis(Vector3.UP, _rand(g, k, 3) * TAU) * Basis(Vector3.RIGHT, (_rand(g, k, 4) - 0.5) * 1.5 * lean) * Basis(Vector3.BACK, (_rand(g, k, 5) - 0.5) * 1.3 * lean)
		kit.part(CASES[k % CASES.size()], Transform3D(b, at + Vector3(0, high + 0.01, 0)), CASE_COLOURS[(k * 5 + k / 7) % CASE_COLOURS.size()], 0.4)
		if out < 0.86 and k % 2 == 0:      # what lies under it, so that one does not see through the hill
			kit.part("litter_case", Transform3D(Basis(Vector3.UP, a), at + Vector3(0, high * 0.45, 0)), CASE_COLOURS[k % CASE_COLOURS.size()], 0.5)


## A board on two posts, written on by hand.
static func _board(root: Node3D, kit: StreetKit, furn: MeshKit, g: Dictionary, b: Array, ground: Callable) -> void:
	var at := Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + b[2])), spot(g, b[0], b[1], ground))
	for x : float in [-0.92, 0.92]:
		furn.box("wood_light", at * Vector3(x, 1.0, -0.06), Vector3(0.07, 2.0, 0.07), at.basis)
	furn.box("white_paint", at * Vector3(0, 1.42, -0.01), Vector3(2.06, 1.02, 0.03), at.basis)
	var l := Label3D.new()
	l.text = b[3]
	l.font = StreetKit.LETTERS
	l.font_size = 64
	var wide := 1.0
	var lines : PackedStringArray = (b[3] as String).split("\n")
	for t in lines:
		wide = maxf(wide, StreetKit.LETTERS.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x)
	l.pixel_size = minf(1.88 / wide, 0.90 / (lines.size() * 92.0))      # as large as the board lets it
	l.modulate = Color(0.08, 0.07, 0.07)
	l.outline_size = 0
	l.shaded = true
	l.line_spacing = 6.0
	l.double_sided = false
	l.transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 1.42, 0.012))
	l.visibility_range_end = 45.0
	root.add_child(l)


## A partition set up in the open, and on it those who are looked for.
static func _missing(root: Node3D, kit: StreetKit, furn: MeshKit, g: Dictionary, w: Array, ground: Callable) -> void:
	var at := Transform3D(Basis(Vector3.UP, deg_to_rad(float(g.turn) + w[2])), spot(g, w[0], w[1], ground))
	furn.box("wood_light", at * Vector3(0, 1.28, 0), Vector3(4.5, 2.2, 0.06), at.basis)
	for x : float in [-2.2, 0.0, 2.2]:
		furn.box("wood_dark", at * Vector3(x, 1.2, -0.08), Vector3(0.09, 2.4, 0.09), at.basis)
		furn.box("wood_dark", at * Vector3(x, 0.05, -0.1), Vector3(0.09, 0.1, 1.1), at.basis)
	# two rows of notices, no two boards alike, and here and there a photograph
	for k in 4:
		var turned := Basis(Vector3.BACK, (PI if (k + int(absf(w[0]))) % 2 else 0.0) + 0.02 * sin(k * 2.0 + w[0])) * Basis.from_scale(Vector3(0.86, 0.58 + 0.04 * (k % 3), 1.0))
		kit.part("letters_wall", at * Transform3D(turned, Vector3(-1.1 + 2.16 * (k % 2), 1.63 - 0.86 * (k / 2), 0.032 + 0.002 * k)), Color.WHITE, 0.25)
	for k in 9:
		if (k + int(absf(w[1]))) % 3 == 1:
			continue
		kit.part("photo_wedding", at * Transform3D(Basis(Vector3.BACK, 0.16 * sin(k * 2.7 + w[0])) * Basis.from_scale(Vector3.ONE * 1.25), Vector3(-1.95 + k * 0.49, 1.2 + 0.05 * sin(k * 4.1), 0.045)), Color.WHITE, 0.3)
	var l := Label3D.new()
	l.text = "尋人  MISSING"
	l.font = StreetKit.LETTERS
	l.font_size = 64
	l.pixel_size = 0.0032
	l.modulate = Color(0.30, 0.05, 0.04)
	l.outline_size = 0
	l.shaded = true
	l.double_sided = false
	l.transform = at * Transform3D(Basis.IDENTITY, Vector3(0, 2.20, 0.036))
	l.visibility_range_end = 70.0
	root.add_child(l)


## A lamp on a pole. It lights a round place before it, and is seen from across the yard.
static func _flood(root: Node3D, kit: StreetKit, g: Dictionary, l: Array, ground: Callable) -> void:
	var at := spot(g, l[0], l[1], ground)
	var to := spot(g, l[2], l[3], ground)
	var way := Vector3(to.x - at.x, 0, to.z - at.z)
	var turned := Basis(Vector3.UP, atan2(way.x, way.z))
	kit.part("lamp_flood", Transform3D(turned, at), Color.WHITE, 0.45)
	var glass := BoxMesh.new()      # only the lamps' faces shine, not the pole
	glass.size = Vector3(0.44, 0.20, 0.03)
	var m := StandardMaterial3D.new()
	m.albedo_color = (l[4] as Color).darkened(0.25)
	m.emission_enabled = true
	m.emission = l[4]
	glass.material = m
	var faces := []
	for x : float in [-0.4, 0.4]:
		faces.append(Transform3D(turned * Basis(Vector3.RIGHT, 0.9), at + turned * Vector3(x, HEAD.y, HEAD.z)))
	var heads := _many(root, "LampFaces", glass, faces)
	heads.visibility_range_end = 0.0
	heads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	StreetLights.glow_at_dusk(heads, m, 6.0)
	_halo(root, at + turned * HEAD, l[4], 4.2)
	var s := SpotLight3D.new()
	s.light_color = l[4]
	s.light_energy = 14.0
	s.spot_range = 24.0
	s.spot_angle = 58.0
	s.spot_angle_attenuation = 0.7
	s.spot_attenuation = 0.8
	s.shadow_enabled = false
	s.distance_fade_enabled = true
	s.distance_fade_begin = LAMP_SEEN
	s.distance_fade_length = 40.0
	root.add_child(s)
	s.position = at + Vector3(0, POLE_TOP, 0) + way.normalized() * 0.5
	s.look_at_from_position(s.position, s.position + way.normalized() * minf(way.length(), 7.0) * 0.55 + Vector3(0, -POLE_TOP, 0), Vector3.UP)
	StreetLights.at_dusk(s)


## The ring of light round a lamp, for those who are far off.
static func _halo(root: Node3D, at: Vector3, colour: Color, wide: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * wide
	var m := ShaderMaterial.new()
	m.shader = preload("res://game/world/street/lamp_halo.gdshader")
	m.set_shader_parameter("colour", colour)
	q.material = m
	var mi := MeshInstance3D.new()
	mi.name = "Halo"
	mi.mesh = q
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 420.0
	root.add_child(mi, true)
	StreetLights.glow_at_dusk(mi, m, 1.0)


static func _lantern(root: Node3D, kit: StreetKit, g: Dictionary, l: Array, ground: Callable) -> void:
	var high : float = l[4] if l.size() > 4 else 0.0
	var at := spot(g, l[0], l[1], ground)
	if high == 0.0:
		kit.part("lantern_camp", Transform3D(Basis.IDENTITY, at + Vector3(0, 0.01, 0)), Color.WHITE, 2.0)
	var o := OmniLight3D.new()
	o.light_color = l[3]
	o.light_energy = 1.5
	o.omni_range = l[2]
	o.omni_attenuation = 1.1
	o.shadow_enabled = false
	o.distance_fade_enabled = true
	o.distance_fade_begin = 110.0
	o.distance_fade_length = 30.0
	o.position = at + Vector3(0, high if high > 0.0 else 0.55, 0)
	root.add_child(o)
	_halo(root, o.position, l[3], 1.6 if high == 0.0 else 2.6)
	StreetLights.at_dusk(o)


## Large letters of bars, as somebody paints them with a broom: they are for whoever flies over.
static func _paint(kit: StreetKit, g: Dictionary, p: Array, ground: Callable) -> void:
	var high : float = p[3]
	var w := high * 0.52
	var t := high * 0.13
	var bars := {"a": [0.0, -0.5, w, t], "g": [0.0, 0.0, w, t], "d": [0.0, 0.5, w, t], "f": [-0.5, -0.25, t, high * 0.42], "b": [0.5, -0.25, t, high * 0.42], "e": [-0.5, 0.25, t, high * 0.42], "c": [0.5, 0.25, t, high * 0.42]}
	var text : String = p[0]
	for i in text.length():
		var x : float = float(p[1]) + (i - (text.length() - 1) * 0.5) * high * 0.72
		for s in String(KeelungYards.STROKES[text[i]]):
			var b : Array = bars[s]
			kit.mark("", spot(g, x + b[0] * (w - t), p[2] + b[1] * (high - t), ground) + Vector3(0, 0.015, 0), deg_to_rad(float(g.turn) + 2.0 * sin(i * 3.0 + b[2])), Color(0.84, 0.83, 0.78), Vector2(b[2] - t * 0.25, b[3] - t * 0.25), 0.8)


## Graves dug in a hurry: a mound each, a stake with a strip of white cloth, here and there a small lamp.
static func _graves(root: Node3D, kit: StreetKit, g: Dictionary, v: Array, ground: Callable) -> void:
	var mounds := []
	var stakes := []
	var strips := []
	for i in int(v[2]):
		for j in int(v[3]):
			var k := i * int(v[3]) + j
			if _rand(g, k, 6) > 0.93:
				continue
			var at := spot(g, v[0] + (j - (v[3] - 1) * 0.5) * 2.3 + 0.2 * sin(k * 2.0), v[1] + (i - (v[2] - 1) * 0.5) * 3.7 + 0.2 * sin(k * 3.1), ground)
			var yaw := deg_to_rad(g.turn) + 0.09 * sin(k * 1.7)
			mounds.append(Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(0.52, 0.30 + 0.07 * sin(k * 2.9), 1.08)), at - Vector3(0, 0.05, 0)))
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 0.10 * sin(k * 4.1))
			stakes.append(Transform3D(b, at + b * Vector3(0, 0.55, -1.22)))
			strips.append(Transform3D(b, at + b * Vector3(0.10, 0.86, -1.20)))
			if k % 5 == 2:
				kit.part("water_lantern", Transform3D(Basis(Vector3.UP, yaw), at + Basis(Vector3.UP, yaw) * Vector3(0.34, 0.01, -1.34)), Color(1.0, 0.86, 0.62), 2.0)
	var mound := SphereMesh.new()
	mound.radius = 1.0
	mound.height = 2.0
	mound.radial_segments = 14
	mound.rings = 7
	mound.material = StreetKit.plain("grave_soil", Color(0.155, 0.110, 0.072), 1.0)
	var stake := BoxMesh.new()
	stake.size = Vector3(0.05, 1.1, 0.03)
	stake.material = StreetKit.plain("grave_stake", Color(0.33, 0.24, 0.15), 0.9)
	var strip := BoxMesh.new()
	strip.size = Vector3(0.16, 0.46, 0.006)
	strip.material = StreetKit.plain("grave_cloth", Color(0.80, 0.79, 0.74), 0.95)
	_many(root, "Graves", mound, mounds)
	_many(root, "GraveStakes", stake, stakes)
	_many(root, "GraveCloth", strip, strips)


static func _many(root: Node3D, what: String, mesh: Mesh, at: Array) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = at.size()
	for k in at.size():
		mm.set_instance_transform(k, at[k])
	var mi := MultiMeshInstance3D.new()
	mi.name = what
	mi.multimesh = mm
	mi.visibility_range_end = 260.0
	root.add_child(mi, true)
	return mi
