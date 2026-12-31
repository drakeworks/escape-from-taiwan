extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 300
## WP-203: the rifle holds in the game: standing, walking, running, aiming, the shot, a hit, changing magazines (one guard each, side by side).
## GUARD the catalogue id; pictures to /tmp/look/guards_1.jpg (front) and _2.jpg (from their left).
func run() -> void:
	var root := Node3D.new()
	get_tree().root.add_child(root)
	get_tree().current_scene = root
	var light := (load("res://taipei101/scenes/parts/lighting.tscn") as PackedScene).instantiate()
	root.add_child(light)
	var floor_ := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	floor_.mesh = pm
	root.add_child(floor_)
	var id := OS.get_environment("GUARD") if OS.get_environment("GUARD") != "" else "character.penglai_guard"
	var kinds := [["idle", 0.4], ["walk", 0.25], ["walk", 0.75], ["run", 0.2], ["aim", 0.3], ["aim_walk", 0.5], ["attack_1", 0.25], ["hit", 0.4], ["reload", 0.2], ["reload", 0.46]]
	for i in kinds.size():
		var v := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		v.catalog_id = StringName(id)
		root.add_child(v)
		v.position = Vector3((i - (kinds.size() - 1) * 0.5) * 1.15, 0, 0)
		v.rotation.y = deg_to_rad(float(OS.get_environment("TURN"))) + PI
		await frames(1)
		var n := v.clip_name(StringName(kinds[i][0]))
		check(v.animation_player != null and v.animation_player.has_animation(n), "%s: %s" % [kinds[i][0], n])
		v.animation_player.play(n)
		v.animation_player.seek(v.animation_player.get_animation(n).length * kinds[i][1], true)
		v.animation_player.pause()
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		c.visible = false
	var cam := Camera3D.new()
	cam.fov = 9.2
	root.add_child(cam)
	cam.position = Vector3(0, 1.05, 14.5)
	cam.rotation_degrees.x = -0.4
	cam.make_current()
	await frames(8)
	get_viewport().get_texture().get_image().save_jpg("/tmp/look/guards.jpg", 0.92)
