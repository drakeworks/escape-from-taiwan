extends Node3D
## Every row of [CityStamps] side by side, as it is built: arcaded ones on one side of a road, lanes on the next, the towers behind (LANE_SCRIPT).


func _ready() -> void:
	var x := {"a": 0.0, "m": 0.0, "l": 0.0, "o": 0.0}
	var ground := MeshKit.new()
	T101Materials.apply(ground, ["asphalt"])
	ground.box("asphalt", Vector3(100, 0.0, 0), Vector3(600, 0.02, 400))
	ground.build_into(self, "Ground", false)
	for id : String in CityStamps.ids():
		var t := Time.get_ticks_msec()
		var made := CityStamps.make(id)
		var street : StreetKit = made.street
		var k := id[0]
		var holder := Node3D.new()
		holder.position = Vector3(x[k], 0, {"a": 0.0, "m": 0.0, "l": 60.0, "o": 140.0}[k])
		add_child(holder)
		street.build_into(holder, id)
		var n := 0
		for p : String in street.parts:
			n += (street.parts[p] as Array).size()
		print("%s built in %d ms: %d parts of %d kinds, %d signs, %d wall vertices" % [id, Time.get_ticks_msec() - t, n, street.parts.size(), street.signs.size(), street.walls.vertex_count])
		x[k] += CityStamps.size_of(id).x
		if k == "a":
			x["m"] = x["a"]
