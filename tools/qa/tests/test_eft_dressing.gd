extends "res://tools/qa/test_case.gd"
## WP-037: Xinyi South dressing and the draw-call fixes. The dressing is built from signage.json (every
## sign, every character in the subset CJK font), is visual only (no colliders, so the navmesh and routes
## are unchanged), batched (one merged mesh, one rubbish MultiMesh, no shadows from small props), has
## lamps (white LED, on from dusk, one flickering; WP-130) and looping ambience; the Taipei 101 lifts are limited to 120 m (they were 787
## draw calls from the district) and the tower barricades are one mesh each. Draw calls themselves are
## measured by tools/qa/shots/perf_capture.tscn (needs a renderer).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"

var d : XinyiSouthDressing


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene
	d = region.find_child("Dressing", true, false) as XinyiSouthDressing
	var f := FileAccess.open(XinyiSouthDressing.SIGNAGE, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	var expected_labels := 0
	var first_day := 0
	for s in data.signs:
		if String(s.get("stage", XinyiSouthDressing.STAGE)) == XinyiSouthDressing.STAGE:
			first_day += 1
			expected_labels += 0 if s.kind in ["shop", "vertical"] else (1 if s.kind == "graffiti" else 2)   # boards hang on the fronts (WP-208), painted
	# First day (WP-134): signs marked for later chapters are kept in the file but not built.
	check(d != null and d.signs.size() == first_day and d.signs.size() + d.later_signs.size() == data.signs.size() and d.signs.size() >= 15 and d.labels.size() == expected_labels,
		"the district dressing builds the %d first-day signs from signage.json (%d text labels; %d kept for later)" % [d.signs.size() if d else 0, d.labels.size() if d else 0, d.later_signs.size() if d else 0])

	var kit := region.find_child("StreetKit", true, false) as XinyiSouthStreetKit
	var unhung := (data.signs as Array).filter(func(s: Dictionary) -> bool: return s.kind in ["shop", "vertical"] and !kit.street.used.has("xinyi:" + String(s.id)))
	check(unhung.is_empty(), "every named shop's board and upright sign hangs on a front %s" % [unhung])

	# The subset font has every character the signs use.
	var font := XinyiSouthDressing.FONT as FontFile
	var missing := []
	for s in data.signs:
		for ch in String(s.zh) + String(s.en):
			if ch != "\n" and !font.has_char(ch.unicode_at(0)) and !missing.has(ch):
				missing.append(ch)
	check(missing.is_empty() and d.labels.all(func(l): return l.font == font), "the subset Noto Sans TC font covers every sign character (missing: %s)" % [missing])
	var lic := FileAccess.file_exists("res://assets/Fonts/NotoSansTC/LICENSE.txt") and FileAccess.get_file_as_string("res://assets/LICENSES.md").contains("noto_sans_tc_signage")
	check(lic and FileAccess.get_file_as_string("res://assets/LICENSES.md").contains("ambience_generated"), "the font licence (OFL) and the generated ambience are recorded in assets/LICENSES.md")

	# Visual only and batched.
	var bodies := d.find_children("*", "CollisionObject3D", true, false)
	var meshes := d.find_children("*", "MeshInstance3D", true, false)
	var shadowless := meshes.all(func(m): return m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF) and d.bags.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
		and d.fallen.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF \
		and d.labels.all(func(l): return l.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	check(bodies.is_empty() and meshes.size() == 1 and d.bags.multimesh.instance_count >= 10 and shadowless,
		"visual only (no colliders), one merged mesh, %d rubbish bags in one MultiMesh, no shadows from props" % d.bags.multimesh.instance_count)

	# Lamps and ambience. Street lamps are off by day and on from dusk (WP-130): sampled at night.
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting")
	var off_by_day : bool = d.lights.all(func(l): return !l.visible or l.light_energy == 0.0)
	lighting.set_time_of_day(21.5)
	await frames(3)
	var steady : Array = d.lights.filter(func(l): return !(l in d.flicker_lights))
	var on_at_night : bool = steady.all(func(l): return l.visible and l.light_energy > 1.0)
	var energies := {}
	for i in 40:
		await frames(3)
		energies[snappedf(d.flicker_lights[0].light_energy, 0.01)] = true
	lighting.set_time_of_day(11.0)
	await frames(2)
	check(d.lights.size() >= 10 and d.flicker_lights.size() == 1 and energies.size() >= 3 and d.lights.all(func(l): return !l.shadow_enabled) and off_by_day and on_at_night,
		"%d working street lamps without shadows, off by day and on at night, one flickering (%d brightness levels seen); one is dead" % [d.lights.size(), energies.size()])
	check(d.ambience.size() == 2 and d.ambience.all(func(a): return (a.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD and a.autoplay),
		"two looping ambience sources (wind over the lanes, a dripping pipe in Alley C)")

	# Draw-call fixes outside the district.
	var lifts := region.get_node("Elevators")
	var geo := lifts.find_children("*", "GeometryInstance3D", true, false)
	var limited := geo.all(func(g): return g.visibility_range_end > 0.0 and g.visibility_range_end <= TaipeiRegion.LIFT_VISIBILITY_RANGE)
	check(geo.size() > 0 and limited, "all %d lift meshes stop drawing beyond %.0f m (they sit in the closed core)" % [geo.size(), TaipeiRegion.LIFT_VISIBILITY_RANGE])
	var dressing := region.get_node("OutbreakDressing")
	var bar := dressing.get_node_or_null("Barricade_tower_east")
	check(bar != null and bar.find_children("*", "MeshInstance3D", true, false).size() == 1 and dressing.get_node_or_null("PoliceTape") != null,
		"tower barricades are one mesh each and the police tape is one mesh")

	# Routes unchanged: the store and clinic loot-plan containers stay reachable is covered by
	# test_eft_district_encounters; here: no dressing node is a static collider source for the navmesh.
	var nav_children := region.find_children("Navigation", "", true, false)
	var under_nav := nav_children.size() > 0 and (nav_children[0] as Node).is_ancestor_of(d)
	check(!under_nav, "the dressing is outside the navigation bake root")
