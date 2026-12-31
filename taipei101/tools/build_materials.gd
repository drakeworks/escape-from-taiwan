extends Node
## Writes every Taipei 101 material to res://taipei101/materials/*.tres.
## godot --headless --path . res://taipei101/tools/build_materials.tscn [-- overwrite]
func _ready() -> void:
	var n := T101Materials.generate_all("overwrite" in OS.get_cmdline_user_args())
	print("MATERIALS WRITTEN ", n)
	get_tree().quit()
