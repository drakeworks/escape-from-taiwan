class_name HomeTalks
extends RefCounted
## WP-215: the twelve talks at home of the story pack (part C): what the others say to each other while Zhen is in the flat. Rows for [SmallScenes]
## ("talk"): sixty quiet seconds, both there, nobody hungry, one a visit, each once, in this order; walked out on, it is played another time.

const ALL := [
	# id, who has to be there, what must have happened, what must not, funny
	["home_hui_kao_sugar", [&"ah_hui", &"uncle_kao"], ["a1_rage_done"], [], true],
	["home_hui_kao_stool", [&"ah_hui", &"uncle_kao"], ["a1_stool_seen"], ["a2_kao_left", "a1_stool_new"], false],
	["home_hui_maya_eaten", [&"ah_hui", &"maya"], ["a2_maya_joined"], [], false],
	["home_hui_kao_quake", [&"ah_hui", &"uncle_kao"], ["a2_market_done"], [], true],
	["home_kao_maya_bowl", [&"uncle_kao", &"maya"], ["a2_bowl_given", "a2_jun_alive"], [], false],
	["home_kao_jun_army", [&"uncle_kao", &"jun"], ["a2_jun_told"], [], false],
	["home_jun_kao_snack", [&"jun", &"uncle_kao"], ["a2_jun_told"], [], true],
	["home_hui_jun_married", [&"ah_hui", &"jun", &"maya"], ["a2_jun_told"], [], true],
	["home_maya_hui_place", [&"maya", &"ah_hui"], ["a2_kitchen_open"], [], false],
	["home_kao_lin_stool", [&"uncle_kao", &"dr_lin_room"], ["a2_lin_settled"], ["a2_kao_left"], false],
	["home_hui_lin_night", [&"ah_hui", &"dr_lin_room"], ["a2_lin_settled"], [], false],
	["home_maya_lin_names", [&"maya", &"dr_lin_room"], ["a2_lin_settled"], [], false],
]


static func add_to(s: SmallScenes) -> void:
	for t : Array in ALL:
		var id : String = t[0]
		var others : Array = (t[1] as Array).filter(func(v): return v != &"uncle_kao")
		var row := {"id": StringName(id), "done": "heard_" + id, "after": t[2], "without": t[3], "home": true, "talk": true, "who": others, "up": (t[1] as Array).has(&"uncle_kao"),
			"steps": func(): return steps(s, id)}
		if t[4]:
			row["funny"] = true
		if id == "home_hui_lin_night":
			row["when"] = s.night
		elif id == "home_jun_kao_snack":
			row["then"] = func(): s.mm().set_flag("home_radio_off_at", s.hours())
		s.scenes.append(row)


static func steps(s: SmallScenes, id: String) -> Array:
	match id:
		"home_hui_kao_sugar":
			return ["home_hui_kao_sugar.01", "home_hui_kao_sugar.02", "home_hui_kao_sugar.03", "home_hui_kao_sugar.04", "home_hui_kao_sugar.05"]
		"home_hui_kao_stool":
			return ["home_hui_kao_stool.01", "home_hui_kao_stool.02", 0.8, "home_hui_kao_stool.03", "home_hui_kao_stool.04", "home_hui_kao_stool.05"]
		"home_hui_maya_eaten":
			return ["home_hui_maya_eaten.01", "home_hui_maya_eaten.02", "home_hui_maya_eaten.03", 1.0, "home_hui_maya_eaten.04", "home_hui_maya_eaten.05"]
		"home_hui_kao_quake":
			return [func(): s.things.quake(), 4.0, "home_hui_kao_quake.01", "home_hui_kao_quake.02", "home_hui_kao_quake.03", "home_hui_kao_quake.04", "home_hui_kao_quake.05"]
		"home_kao_maya_bowl":
			return ["home_kao_maya_bowl.01", "home_kao_maya_bowl.02", 1.2, "home_kao_maya_bowl.03", "home_kao_maya_bowl.04", "home_kao_maya_bowl.05"]
		"home_kao_jun_army":
			return ["home_kao_jun_army.01", "home_kao_jun_army.02", "home_kao_jun_army.03", 0.8, "home_kao_jun_army.04"]
		"home_jun_kao_snack":
			return [func(): s.things.radio(true, false), 2.0, "home_jun_kao_snack.01", "home_jun_kao_snack.02", "home_jun_kao_snack.03", func(): s.things.radio(false, false), 1.5, "home_jun_kao_snack.04"]
		"home_hui_jun_married":
			return ["home_hui_jun_married.01", "home_hui_jun_married.02", "home_hui_jun_married.03", "home_hui_jun_married.04"]
		"home_maya_hui_place":
			return ["home_maya_hui_place.01", "home_maya_hui_place.02", "home_maya_hui_place.03", 2.0, "home_maya_hui_place.04"]
		"home_kao_lin_stool":
			return ["home_kao_lin_stool.01", "home_kao_lin_stool.02", 1.0, "home_kao_lin_stool.03", "home_kao_lin_stool.04", "home_kao_lin_stool.05"]
		"home_hui_lin_night":
			return ["home_hui_lin_night.01", "home_hui_lin_night.02", "home_hui_lin_night.03", "home_hui_lin_night.04", 1.2, "home_hui_lin_night.05"]
		"home_maya_lin_names":
			return ["home_maya_lin_names.01", "home_maya_lin_names.02", "home_maya_lin_names.03", 2.0, "home_maya_lin_names.04"]
	return []
