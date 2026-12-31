extends Node
## Entry scene of the soak run (WP-043): adds the driver to the root (the current scene is replaced when
## the game starts) and gets out of the way.

func _ready() -> void:
	var d := Node.new()
	d.set_script(load("res://tools/qa/soak/soak_driver.gd"))
	d.name = "SoakDriver"
	get_tree().root.add_child.call_deferred(d)
	if HeadlessMeshKeeper.active():   # WP-178 (KI-041): see HeadlessMeshKeeper
		var k := HeadlessMeshKeeper.new()
		k.name = "HeadlessMeshKeeper"
		get_tree().root.add_child.call_deferred(k)
