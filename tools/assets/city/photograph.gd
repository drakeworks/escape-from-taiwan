extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 560
## Photographs every row of [CityStamps] from its four sides and above, in an even light and again with only its lit windows and signs, for
## the city's far drawing (WP-208): one picture each to CITY_OUT (/tmp/city; the second in night/), put together by tools/assets/city/city_far.py. Run it with a renderer:
##   xvfb-run godot --path . res://tools/qa/test_runner.tscn -- res://tools/assets/city/photograph.gd
const PPM := 12.0


func run() -> void:
	var out := OS.get_environment("CITY_OUT") if OS.get_environment("CITY_OUT") != "" else "/tmp/city"
	DirAccess.make_dir_recursive_absolute(out + "/night")
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_4X
	get_tree().root.add_child(vp)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.5, 0.5)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.ssao_enabled = true
	env.ssao_radius = 2.4
	env.ssao_intensity = 3.0
	env.ssao_light_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.far = 200.0
	vp.add_child(cam)
	cam.make_current()
	var only := OS.get_environment("CITY_ONLY").split(",", false)
	for id : String in CityStamps.ids():
		if !only.is_empty() and !only.has(id):
			continue
		var kit := CityFabric._show_kit(id)
		var rids := []
		for d : Array in kit.draws:
			if d[1] > 0.0:
				continue
			var rid := RenderingServer.instance_create2(d[0], vp.world_3d.scenario if vp.world_3d else vp.find_world_3d().scenario)
			rids.append(rid)
		var s := CityStamps.size_of(id)
		var top := CityStamps.height_of(id) + CityStamps.HEAD
		for v : Array in [["front", Vector3(s.x * 0.5, top * 0.5, 40.0), Vector3.ZERO, s.x, top], ["back", Vector3(s.x * 0.5, top * 0.5, -s.y - 40.0), Vector3(0, PI, 0), s.x, top],
				["a", Vector3(-40.0, top * 0.5, -s.y * 0.5), Vector3(0, -PI * 0.5, 0), s.y, top], ["b", Vector3(s.x + 40.0, top * 0.5, -s.y * 0.5), Vector3(0, PI * 0.5, 0), s.y, top],
				["roof", Vector3(s.x * 0.5, top + 40.0, -s.y * 0.5), Vector3(-PI * 0.5, 0, 0), s.x, s.y]]:
			vp.size = Vector2i(roundi(v[3] * PPM), roundi(v[4] * PPM))
			cam.position = v[1]
			cam.rotation = v[2]
			cam.size = v[4]
			for night : bool in [false, true]:   # once in an even light, once with nothing but its own windows and signs
				env.ambient_light_energy = 0.0 if night else 1.0
				env.background_color = Color.BLACK if night else Color(0.5, 0.5, 0.5)
				StreetKit.set_lit(1.0 if night else 0.0)
				await frames(4)
				vp.get_texture().get_image().save_png("%s/%s%s_%s.png" % [out, "night/" if night else "", id, v[0]])
		for rid : RID in rids:
			RenderingServer.free_rid(rid)
	StreetKit.set_lit(0.0)
	check(true, "%d rows photographed" % CityStamps.ids().size())
