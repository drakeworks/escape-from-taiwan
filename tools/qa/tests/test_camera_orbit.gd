extends "res://tools/qa/test_case.gd"
## Free-orbit third-person camera: mouse orbits the camera without turning the body, movement is relative
## to the camera, the body turns to face its movement, and leaving orbit restores the normal rig.

func run() -> void:
	await open_scene("res://demo/demo_world.tscn")
	var p := find_player()
	var cc : PlayerCameraController = p.get_node("CameraController")
	cc.enabled_modes = [PlayerCameraController.CameraMode.FIRST_PERSON, PlayerCameraController.CameraMode.ORBIT,
		PlayerCameraController.CameraMode.THIRD_PERSON]
	place_player(p, Vector3(20, 0.85, 8), Vector3(20, 0.85, -10))
	await frames(10)
	tap("camera_toggle")
	await frames(5)
	check(cc.mode == PlayerCameraController.CameraMode.ORBIT, "toggle cycles first person -> orbit")
	var cam := get_viewport().get_camera_3d()
	check(cam == cc.get_active_camera() and cam.name == "OrbitCamera", "orbit camera is current")
	check(cc.body_visual.visible, "body visible while orbiting")
	await frames(30)
	check(cam.global_position.distance_to(p.global_position) > 2.5, "orbit camera sits away from the player (%.2f)" % cam.global_position.distance_to(p.global_position))

	# Mouse orbit: camera yaw changes, body does not.
	var body_yaw := p.rotation.y
	var yaw0 := cc.get_orbit_yaw()
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(300, 0)
	send(mm)
	await frames(5)
	check(absf(angle_difference(cc.get_orbit_yaw(), yaw0)) > 0.3, "mouse motion orbits the camera")
	check(absf(angle_difference(p.rotation.y, body_yaw)) < 0.01, "body does not turn from mouse motion")

	# Movement relative to the camera; body turns to face it.
	var start := p.global_position
	press("forward")
	await seconds(1.0)
	release("forward")
	var moved := p.global_position - start
	moved.y = 0.0
	var cam_fwd := -cam.global_transform.basis.z
	cam_fwd.y = 0.0
	check(moved.length() > 1.0, "player moves in orbit mode (%.2f m)" % moved.length())
	check(moved.normalized().dot(cam_fwd.normalized()) > 0.9, "forward moves where the camera looks (dot %.2f)" % moved.normalized().dot(cam_fwd.normalized()))
	var facing := -p.global_transform.basis.z
	facing.y = 0.0
	check(facing.normalized().dot(moved.normalized()) > 0.8, "body turned to face its movement")

	# Next toggle: over-the-shoulder third person; then back to first person with handlers cleared.
	tap("camera_toggle")
	await frames(5)
	check(cc.mode == PlayerCameraController.CameraMode.THIRD_PERSON and get_viewport().get_camera_3d() == cc.third_person_camera, "orbit -> over-the-shoulder")
	check(p.look_input_handler == null and p.move_reference == null, "orbit hooks released")
	tap("camera_toggle")
	await frames(5)
	check(cc.mode == PlayerCameraController.CameraMode.FIRST_PERSON and get_viewport().get_camera_3d() == cc.first_person_camera, "back to first person")
