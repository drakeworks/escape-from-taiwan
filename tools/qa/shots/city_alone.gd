extends Node3D
## Taipei's blocks between the places built by hand (CityFabric), with the streets and nothing else (LANE_SCRIPT), for quick looks.
const KEEP : Array[Rect2] = [Rect2(-112, 95, 104, 97), Rect2(-696, -42, 152, 93), Rect2(-187, 194, 84, 94), Rect2(-696, 99, 152, 114), Rect2(329, -111, 150, 166)]
var fabric : CityFabric


func _ready() -> void:
	T101SiteBuilder.inner_key = "asphalt"
	T101SiteBuilder.inner_paved = CityFabric.taipei_paved()
	var site := (load("res://taipei101/scenes/parts/site.tscn") as PackedScene).instantiate()
	add_child(site)
	var far := (load("res://taipei101/scenes/parts/backdrop.tscn") as PackedScene).instantiate()
	far.set("street_blocks", true)
	far.set("keep_clear", Rect2(-706, -706, 1412, 1412))
	add_child(far)
	var t := Time.get_ticks_msec()
	fabric = CityFabric.taipei(KEEP)
	print("set out in %d ms: %d rows, %d lanes, %d trees" % [Time.get_ticks_msec() - t, fabric.rows.size(), fabric.lanes.size(), fabric.trees.size()])
	add_child(fabric)
	t = Time.get_ticks_msec()
	var v := OS.get_environment("LANE_VIEWS").split_floats(",")
	fabric.build(Vector3(v[0], v[1], v[2]))
	print("built in %d ms, %d shown" % [Time.get_ticks_msec() - t, fabric._shown.size()])
	var off := OS.get_environment("CITY_OFF")
	for m in fabric.find_children("Far_*", "MultiMeshInstance3D", true, false):
		(m as Node3D).visible = !off.contains("far")
		if off.contains("shadow"):
			(m as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if off.contains("near"):
		fabric.set_process(false)
		for k : int in fabric._shown.keys():
			fabric._hide(k)
	if off.contains("site"):
		site.visible = false


func settle(from: Vector3) -> void:
	if !OS.get_environment("CITY_OFF").contains("near"):
		fabric.settle(from)
