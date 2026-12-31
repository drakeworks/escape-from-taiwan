extends Node
## WP-020: renders the hit markers (body, head, kill) and hurt indicators (right, behind) for review.
## Usage: godot --path . res://tools/qa/shots/combat_feedback_shot.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	if OS.get_cmdline_user_args().size() > 0:
		out = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var bg := ColorRect.new()
	bg.color = Color(0.32, 0.36, 0.33)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var hud := CombatFeedbackHUD.new()
	add_child(hud)
	hud.set_process(false)
	for kind in [&"body", &"head", &"kill"]:
		hud.show_hit(kind)
		if kind == &"kill":
			hud.show_hurt(PI * 0.5)
			hud.show_hurt(PI)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/combat_feedback_%s.png" % [out, kind])
	print("SHOT DONE")
	get_tree().quit()
