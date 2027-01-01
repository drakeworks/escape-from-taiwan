extends "res://tools/qa/test_case.gd"
## WP-139: smoother play round the city.
## - Shader warm-up: at region start every material (the scene's, hidden ones included, and the Taipei 101
##   storeys' that are built later) is drawn once behind a cover, so shaders compile during loading.
## - Rain stays outside: under a roof (an apartment living room, the Taipei 101 lobby) the rain streaks are
##   hidden; on the open lane they show.
## - Ground overlays that can overlap sit at least 1.2 cm apart (at 1-2 mm they flickered from afar).

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
var SLOT := "qa_eft_smooth_%d" % OS.get_process_id()


func run() -> void:
	TaipeiRegion.story_clock = true
	GameMode.set_mode(GameMode.Mode.STORY)
	Damageable.god_mode = true
	CogitoSceneManager.delete_save_slot(SLOT)
	CogitoSceneManager.switch_active_slot_to(SLOT)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	var region := get_tree().current_scene as TaipeiRegion
	var warmed := await wait_until(func(): return region.warmed_materials > 0, 20.0)
	await frames(5)
	var marks := region.get_node_or_null("MarkPictures") as MarkPictures
	check(marks != null and marks.count() >= 16, "the pictures of every mark a fight leaves are with the renderer before the first shot (%d)" % (marks.count() if marks else 0))      # WP-240
	var left := get_tree().root.find_children("WarmupQuads", "", true, false).size() + get_tree().root.find_children("*", "ShaderWarmup", true, false).size()
	check(warmed and region.warmed_materials >= T101Materials.ALL.size() and left == 0,
		"shader warm-up drew %d materials at region start (the %d Taipei 101 materials included) and cleaned up" % [region.warmed_materials, T101Materials.ALL.size()])

	# Rain.
	var w := Weather.find(get_tree())
	w.set_state(Weather.State.RAIN, true)
	var p := find_player() as EFTPlayer
	p.set_physics_process(false)
	var xs := region.find_child("XinyiSouth", true, false) as XinyiSouth
	var apt := xs.apartment
	var unit : String = apt.units.keys()[0]
	var spots := [
		["an apartment living room", apt.unit_point(unit, 4.5, 3.2, 0.9), true],
		["the open lane", Vector3(XinyiSouthBuilder.LANE_A.get_center().x, XinyiSouthBuilder.GROUND + 0.9, XinyiSouthBuilder.LANE_A.get_center().y), false],
		["the Taipei 101 lobby", Vector3(20.0, T101Spec.elevation(1) + 0.9, 20.0), true],
	]
	var wrong := []
	for s in spots:
		p.global_position = s[1]
		await frames(2)
		await seconds(0.5)
		if w.indoors != s[2] or w.rain_particles.visible == s[2]:
			wrong.append("%s: indoors %s, streaks %s" % [s[0], w.indoors, w.rain_particles.visible])
	check(wrong.is_empty() and w.rain > 0.9, "rain streaks are hidden under a roof (a living room, the Taipei 101 lobby) and show on the open lane %s" % [wrong])
	p.set_physics_process(true)

	# Overlays.
	var layers := [0.0, XinyiSouthBuilder.OVERLAY_Y, XinyiSouthBuilder.OVERLAY_LANE_B_Y, XinyiSouthBuilder.PUDDLE_Y,
		XinyiSouthBuilder.OVERLAY_GREEN_Y, XinyiSouthBuilder.OVERLAY_MARKING_Y]
	var gaps := []
	for i in range(1, layers.size()):
		gaps.append(snappedf(layers[i] - layers[i - 1], 0.001))
	check(gaps.all(func(g): return g >= 0.0115), "ground overlays are at least 1.2 cm apart: lanes, the crossing lane, puddles, green strips, painted lines %s" % [gaps])
	CogitoSceneManager.delete_save_slot(SLOT)
