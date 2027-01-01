class_name FreeRoamController
extends Node
## Free-roam debug mode for a level (decision D-024, WP-104). Added by the region when
## GameMode.is_free_roam(). Gives the player:
## - every camera mode (first person, orbit, shoulder; V cycles);
## - invulnerability (health attributes locked);
## - noclip flight (dev_noclip, N): WASD + mouse, jump up, crouch down, sprint = fast;
## - loot reroll (dev_loot_reroll, F9): empties every loot container and rolls it again on its next search;
## - a teleport panel (dev_teleport, F2) listing TaipeiPOIs, streaming Taipei 101 floors before moving;
## - a help line on screen. Time of day keys (F6, F7) come from the Taipei 101 lighting.
## Saving is disabled by GameMode.

const NOCLIP_SPEED := 12.0
const NOCLIP_FAST := 60.0

var player : PlayerController
var noclip := false
var _panel_layer : CanvasLayer
var _panel : PanelContainer
var _help : Label


func setup(p: PlayerController) -> void:
	player = p
	name = "FreeRoam"
	var cc := player.get_node_or_null("CameraController") as PlayerCameraController
	if cc:
		cc.enabled_modes = [PlayerCameraController.CameraMode.FIRST_PERSON,
			PlayerCameraController.CameraMode.THIRD_PERSON, PlayerCameraController.CameraMode.ORBIT]
	set_invulnerable(true)
	Torch.give.call_deferred(p)      # (WP-246)
	_build_ui()


func set_invulnerable(on: bool) -> void:
	for a in player.find_children("*", "CogitoHealthAttribute", true, false):
		(a as CogitoAttribute).locked = on
		if on:
			(a as CogitoAttribute).set_attribute((a as CogitoAttribute).value_max, (a as CogitoAttribute).value_max)


func is_invulnerable() -> bool:
	for a in player.find_children("*", "CogitoHealthAttribute", true, false):
		if !(a as CogitoAttribute).locked:
			return false
	return true


func set_noclip(on: bool) -> void:
	noclip = on
	player.set_physics_process(!on)
	player.velocity = Vector3.ZERO
	_update_help()


func teleport(poi: Dictionary) -> void:
	for st in get_tree().get_nodes_in_group(&"t101_streamer"):
		(st as T101FloorStreamer).load_now(poi.get("keys", []))
	player.velocity = Vector3.ZERO
	player.global_position = poi.pos
	var look : Vector3 = poi.get("look", poi.pos + Vector3.FORWARD)
	var flat := Vector3(look.x, poi.pos.y, look.z)
	if flat.distance_to(poi.pos) > 0.01:
		player.look_at(flat, Vector3.UP)
	player.head.rotation.x = 0.0
	player.neck.rotation = Vector3.ZERO
	show_panel(false)


func teleport_to(id: String) -> bool:
	var poi := TaipeiPOIs.get_poi(id)
	if poi.is_empty():
		return false
	teleport(poi)
	return true


func _process(delta: float) -> void:
	if !noclip or !is_instance_valid(player) or get_tree().paused or player.is_showing_ui:
		return
	var input := Input.get_vector("left", "right", "forward", "back")
	var basis := player.camera.global_transform.basis if player.camera else player.global_transform.basis
	var dir := basis * Vector3(input.x, 0, input.y)
	if Input.is_action_pressed("jump"):
		dir += Vector3.UP
	if Input.is_action_pressed("crouch"):
		dir += Vector3.DOWN
	if dir.length() > 1.0:
		dir = dir.normalized()
	var speed := NOCLIP_FAST if Input.is_action_pressed("sprint") else NOCLIP_SPEED
	player.global_position += dir * speed * delta


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed("dev_noclip") and !player.is_showing_ui:
		set_noclip(!noclip)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("dev_loot_reroll") and !player.is_showing_ui:
		var n := LootContainer.reroll_all(get_tree())
		if player.player_interaction_component:
			player.player_interaction_component.send_hint(null, "Loot rerolled in %d containers." % n)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("dev_teleport"):
		show_panel(!_panel_layer.visible)
		get_viewport().set_input_as_handled()
	elif _panel_layer.visible and event.is_action_pressed("ui_cancel"):
		show_panel(false)
		get_viewport().set_input_as_handled()


func show_panel(on: bool) -> void:
	if !_panel_layer or _panel_layer.visible == on:
		return
	_panel_layer.visible = on
	player.is_showing_ui = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED
	if on:
		var first := _panel.find_child("POI_*", true, false) as Button
		if first:
			first.grab_focus()


func is_panel_open() -> bool:
	return _panel_layer != null and _panel_layer.visible


func _build_ui() -> void:
	var help_layer := CanvasLayer.new()
	help_layer.name = "FreeRoamHelp"
	help_layer.layer = 6
	help_layer.add_to_group(PlayerHudManager.LAYERS)
	add_child(help_layer)
	_help = Label.new()
	_help.name = "HelpLabel"
	_help.anchor_top = 1.0      # between the quick slots and what he holds (WP-248: it lay over them)
	_help.anchor_right = 1.0
	_help.anchor_bottom = 1.0
	_help.offset_left = 310.0
	_help.offset_right = -150.0
	_help.offset_bottom = -6.0
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_help.add_theme_font_size_override("font_size", 14)
	_help.add_theme_color_override("font_outline_color", Color.BLACK)
	_help.add_theme_constant_override("outline_size", 4)
	help_layer.add_child(_help)
	_update_help()

	_panel_layer = CanvasLayer.new()
	_panel_layer.name = "TeleportPanel"
	_panel_layer.layer = 7
	_panel_layer.visible = false
	add_child(_panel_layer)
	_panel = PanelContainer.new()
	_panel.position = Vector2(24, 80)
	_panel_layer.add_child(_panel)
	var box := VBoxContainer.new()
	_panel.add_child(box)
	var title := Label.new()
	title.text = "Teleport (%s / Esc to close)" % InputLabels.key(&"dev_teleport")
	box.add_child(title)
	for poi in TaipeiPOIs.all():
		var b := Button.new()
		b.name = "POI_" + String(poi.id)
		b.text = poi.label
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(teleport.bind(poi))
		box.add_child(b)


func _update_help() -> void:
	if _help:
		_help.text = "FREE ROAM  –  %s   (no enemies, invulnerable, saving off)" % InputLabels.hint([
			[&"dev_noclip", "noclip [%s]" % ("on" if noclip else "off")], [&"dev_teleport", "teleport"], [&"dev_loot_reroll", "reroll loot"],
			[&"camera_toggle", "camera"], [&"t101_time_next", "time"], [&"t101_time_cycle", "day/night"]])
