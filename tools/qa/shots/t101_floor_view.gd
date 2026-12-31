extends Node3D
## Floors of Taipei 101 alone, for lane_view.gd (LANE_SCRIPT): T101_FLOORS="P:1,T:20" (P the mall's podium, T the tower), lights on unless
## T101_DARK is set.

func _ready() -> void:
	T101Fit.lights_on = OS.get_environment("T101_DARK") == ""
	T101InteriorZones.register_all()
	for spec in OS.get_environment("T101_FLOORS").split(",", false):
		var a := spec.split(":")
		var n : Node3D = T101Mall.build_level(int(a[1])) if a[0] == "P" else T101TowerFloor.build(int(a[1]))
		add_child(n)
		var t := 0
		for m in n.find_children("*", "MultiMeshInstance3D", true, false):
			var mm : MultiMesh = m.multimesh
			t += mm.instance_count
		print("FLOOR %s: %d drawing nodes" % [spec, n.find_children("*", "GeometryInstance3D", true, false).size()])
