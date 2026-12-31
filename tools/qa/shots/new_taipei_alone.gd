extends Node3D
## New Taipei's landing by itself, for lane_view.gd (WP-208).


func _ready() -> void:
	add_child(NewTaipeiLanding.new())
