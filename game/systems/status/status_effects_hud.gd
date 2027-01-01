extends CanvasLayer
class_name StatusEffectsHUD
## Status effect icons at the top right (WP-029): icon, name and time left; a suppressed effect is dimmed.

const GROUP := &"status_effects_hud"

var _box : VBoxContainer


func _init() -> void:
	layer = 5
	add_to_group(PlayerHudManager.LAYERS)
	add_to_group(GROUP)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	margin.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	_box = VBoxContainer.new()
	_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	margin.add_child(_box)


## Where the rows end, from the top of the screen (0: none).
func ends() -> float:
	return _box.get_global_rect().position.y + _box.get_combined_minimum_size().y if _box.get_child_count() > 0 else 0.0


## Number of rows shown (tests).
func row_count() -> int:
	return _box.get_child_count()


func show_effects(se: StatusEffects) -> void:
	var ids := se.active.keys()
	var extra_keys : Array = se.extras.keys()
	var total := ids.size() + extra_keys.size()
	while _box.get_child_count() > total:
		var c := _box.get_child(_box.get_child_count() - 1)
		_box.remove_child(c)
		c.queue_free()
	while _box.get_child_count() < total:
		var row := HBoxContainer.new()
		var tex := TextureRect.new()
		tex.custom_minimum_size = Vector2(28, 28)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(tex)
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 4)
		row.add_child(label)
		_box.add_child(row)
	for i in ids.size():
		var a : Dictionary = se.active[ids[i]]
		var e : StatusEffect = a.effect
		var row := _box.get_child(i)
		(row.get_child(0) as TextureRect).texture = e.icon
		var t := float(a.remaining)
		var text := e.display_name
		if t > 0.0:
			text += "  %d:%02d" % [int(t) / 60, int(t) % 60]
		(row.get_child(1) as Label).text = text
		row.modulate = Color(1, 1, 1, 1.0 if se.is_effective(ids[i]) else 0.45)
	for j in extra_keys.size():
		var x : Array = se.extras[extra_keys[j]]
		var row := _box.get_child(ids.size() + j)
		(row.get_child(0) as TextureRect).texture = x[0]
		(row.get_child(1) as Label).text = x[1]
		row.modulate = Color(1, 1, 1, float(x[2]))
