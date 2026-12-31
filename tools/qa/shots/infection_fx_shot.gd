extends Node
## WP-031: renders the infection blur at full strength over a test pattern (shader compiles; looks right).
## Usage: godot --path . res://tools/qa/shots/infection_fx_shot.tscn -- <out_dir>

func _ready() -> void:
	var out := "/tmp/shots"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	var bg := CanvasLayer.new()
	add_child(bg)
	for i in 12:
		var r := ColorRect.new()
		r.color = Color.from_hsv(i / 12.0, 0.7, 0.9)
		r.position = Vector2(i * 110, 0)
		r.size = Vector2(55, 720)
		bg.add_child(r)
	var l := Label.new()
	l.text = "INFECTION BLUR TEST"
	l.add_theme_font_size_override("font_size", 64)
	l.position = Vector2(300, 320)
	bg.add_child(l)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/infection_fx_off.png")
	var fx := InfectionFX.new()
	add_child(fx)
	fx.rect.visible = true
	fx._set_strength(1.0)
	for i in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "/infection_fx_on.png")
	print("SHOT DONE")
	get_tree().quit()
