extends "res://tools/qa/test_case.gd"
## Camera: first/third-person switching, zoom, body visibility layers, spring-arm collision,
## interaction ray alignment in third person.

func run() -> void:
	await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var cc : PlayerCameraController = p.get_node("CameraController")
	var fp : Camera3D = cc.first_person_camera
	var tp : Camera3D = cc.third_person_camera
	await frames(5)
	check(cc.mode == PlayerCameraController.CameraMode.FIRST_PERSON, "starts in first person")
	check(get_viewport().get_camera_3d() == fp, "first-person camera is current")
	check(!fp.get_cull_mask_value(cc.body_render_layer), "first-person camera does not render the body layer")
	check(tp.get_cull_mask_value(cc.body_render_layer), "third-person camera renders the body layer")
	check(!cc.body_visual.visible, "body hidden in first person")

	tap("camera_toggle")
	await frames(3)
	check(cc.is_third_person(), "camera_toggle action switches to third person")
	check(get_viewport().get_camera_3d() == tp, "third-person camera is current")
	check(cc.body_visual.visible, "body visible in third person")
	check(tp.global_position.distance_to(p.head.global_position) > 1.5, "third-person camera sits behind the head")

	# Zoom in third person changes arm length.
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	await frames(30)
	var len0 := cc.third_person_arm.get_hit_length()
	tap("zoom_out")
	tap("zoom_out")
	await frames(40)
	check(cc.third_person_arm.get_hit_length() > len0 + 0.5, "zoom_out lengthens the arm (%.2f -> %.2f)" % [len0, cc.third_person_arm.get_hit_length()])
	tap("zoom_in")
	tap("zoom_in")
	tap("zoom_in")
	tap("zoom_in")
	await frames(40)
	check(cc.third_person_arm.get_hit_length() < len0, "zoom_in shortens the arm")
	cc.reset_zoom()

	# Spring arm collision: stand with the 6 m LOD pillar (x=-12, z=4) right behind the player.
	place_player(p, Vector3(-12, 0.85, 5.6), Vector3(-12, 0.85, 20))
	p.head.rotation.x = 0.0
	await frames(40)
	check(cc.third_person_arm.get_hit_length() < cc.distance_default - 0.5, "arm shortens when a wall is behind the player (%.2f)" % cc.third_person_arm.get_hit_length())

	# Interaction ray follows the third-person camera.
	var ray : RayCast3D = p.player_interaction_component.interaction_raycast
	check(ray.global_position.distance_to(tp.global_position) < 0.05, "interaction ray starts at the third-person camera")
	check(absf(ray.target_position.z) > 2.5, "ray length extended by camera distance")

	# Back to first person; FOV zoom.
	cc.toggle_mode()
	await frames(5)
	check(!cc.is_third_person() and get_viewport().get_camera_3d() == fp, "toggles back to first person")
	check(ray.global_position.distance_to(fp.global_position) < 0.05, "ray restored to the first-person camera")
	tap("zoom_in")
	tap("zoom_in")
	await frames(40)
	check(fp.fov < cc.fov_default - 15.0, "zoom_in narrows first-person FOV (%.1f)" % fp.fov)
	tap("zoom_out")
	tap("zoom_out")
	await frames(40)
	check(absf(fp.fov - cc.fov_default) < 1.0, "zoom_out restores FOV")

	# Camera input is ignored while movement is paused (menus open).
	p._on_pause_movement()
	tap("camera_toggle")
	await frames(3)
	check(!cc.is_third_person(), "no camera toggle while paused")
	p._on_resume_movement()
