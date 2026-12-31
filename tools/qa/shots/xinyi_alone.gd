extends Node3D
## Xinyi South's streets by themselves (no rooms, stores or people), for lane_view.gd (WP-208).


func _ready() -> void:
	var b := XinyiSouthBuilder.new()
	add_child(b)
	var d := XinyiSouthDressing.new()
	add_child(d)
	var k := XinyiSouthStreetKit.new()
	add_child(k)
	k.build(b, d.signs)
	print("fronts %d, cages %d" % [k.fronts, k.street.cages])
