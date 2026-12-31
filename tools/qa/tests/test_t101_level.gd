extends "res://tools/qa/test_case.gd"
## Taipei 101 level: loads, player stands on the plaza, tower and podium are solid, time presets work,
## the level's camera cycle includes the orbit camera, and the main menu offers the level.

func run() -> void:
	var menu := await open_scene("res://demo/demo_main_menu.tscn")
	await frames(5)
	var entry := menu.find_child("Extra_Taipei 101", true, false) as Button
	check(entry != null, "main menu has a Taipei 101 entry")

	var level := await open_scene("res://taipei101/scenes/taipei101.tscn")
	check(level is T101World, "level root is a T101World")
	var p := find_player()
	check(p != null, "player present")
	await frames(60)
	check(p.is_on_floor() and absf(p.global_position.y - 0.0) < 1.5, "player stands on the east plaza (y %.2f)" % p.global_position.y)
	check(p.camera.far >= 8000.0, "camera far clip suits a 509 m tower")
	var cc : PlayerCameraController = p.get_node("CameraController")
	check(PlayerCameraController.CameraMode.ORBIT in cc.enabled_modes, "orbit camera enabled in this level")

	# Tower is solid: walking west from the plaza toward the facade stops at the glass (no door here at z=12).
	place_player(p, Vector3(40, 0.9, 12), Vector3(0, 0.9, 12))
	await frames(10)
	press("forward")
	await seconds(3.0)
	release("forward")
	check(p.global_position.x > T101Spec.half_width_at(1.0) - 0.5, "tower facade blocks the player (x %.2f)" % p.global_position.x)

	# Height function and geometry agree: the tip is at 509.2 m.
	check(is_equal_approx(T101Spec.HEIGHT_TIP, 509.2), "spec tip height 509.2 m")
	var space := p.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(0, 600, 0), Vector3(0, 300, 0))
	var hit := space.intersect_ray(q)
	check(!hit.is_empty() and hit.position.y > 440.0, "roof/crown is solid above 440 m (hit %s)" % [hit.get("position", "none")])

	# Time of day.
	var lighting := get_tree().get_first_node_in_group(&"t101_lighting") as T101Lighting
	check(lighting != null, "lighting controller present")
	lighting.apply_time_preset("night")
	await frames(2)
	check(lighting.night > 0.9, "night preset is dark (night %.2f)" % lighting.night)
	# KI-094: from the tower's upper floors the moon shows roofs and streets; in the street the night stays as dark as it was.
	lighting.high = 0.0
	lighting._moonlight(0.0)
	var low := lighting.moon.light_energy
	lighting.high = 1.0
	lighting._moonlight(0.0)
	check(low > 0.0 and low < 0.1 and lighting.moon.light_energy > low * 5.0 and lighting.moon.shadow_enabled, "moon %.2f in the street, %.2f from the top, there with shadows" % [low, lighting.moon.light_energy])
	lighting.high = 0.0
	lighting.apply_time_preset("day")
	await frames(2)
	check(lighting.night < 0.05, "day preset is bright")
	var h0 := lighting.time_of_day
	tap("t101_time_next")
	await frames(2)
	check(!is_equal_approx(lighting.time_of_day, h0), "t101_time_next action changes the time (%.1f -> %.1f)" % [h0, lighting.time_of_day])
