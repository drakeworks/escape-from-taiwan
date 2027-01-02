extends Control
class_name PlayerHudManager
## Genre-neutral player HUD: crosshair, interaction prompts, hints, attribute bars, damage overlay and
## death screen. Listens to the player and its PlayerInteractionComponent through signals only.
##
## Modules extend this class to add their own UI (see modules/inventory/ui/inventory_player_hud.gd).

@onready var damage_overlay = $DamageOverlay
@onready var crosshair: Control = get_node_or_null("Crosshair")

## Reference to the Node that has the PlayerController script.
@export var player : Node

var hurt_tween : Tween
var device_id : int = -1
var interaction_texture : Texture2D

## Used to reset icons etc, useful to have.
@export var empty_texture : Texture2D
## The hint icon that displays when no other icon is passed.
@export var default_hint_icon : Texture2D
## PackedScene/Prefab for Interaction Prompts
@export var prompt_component : PackedScene
@onready var prompt_area: Control = $PromptArea
## PackedScene/Prefab for Hints
@export var hint_component : PackedScene
@onready var hint_area: Control = $HintArea
## Reference to PackedScene that gets instantiated for each player attribute.
@export var ui_attribute_prefab : PackedScene
@onready var ui_attribute_area : VBoxContainer = $MarginContainer_BottomUI/PlayerAttributes/MarginContainer/VBoxContainer
@onready var ui_attribute_panel : Control = $MarginContainer_BottomUI/PlayerAttributes
## Hide the crosshair while an interface (readable, inventory…) is open.
@export var hide_crosshair_with_ui : bool = true
## Show the built-in death screen (one "restart" button). Games with their own death flow turn it off.
@export var show_death_screen : bool = true


func _ready():
	if player == null:
		push_warning("PlayerHudManager: no player assigned.")
		return
	# Connect to signal that detects change of input device
	InputHelper.device_changed.connect(_on_input_device_change)
	# Calling this function once to set proper input icons
	_on_input_device_change(InputHelper.device,InputHelper.device_index)

	_setup_attribute_ui()

	$DeathScreen.hide()
	damage_overlay.modulate = Color.TRANSPARENT

	var pic : PlayerInteractionComponent = player.player_interaction_component
	pic.interactive_object_detected.connect(set_interaction_prompts)
	pic.nothing_detected.connect(delete_interaction_prompts)
	pic.started_carrying.connect(set_drop_prompt)
	pic.hint_prompt.connect(_on_set_hint_prompt)
	player.toggled_interface.connect(_on_external_ui_toggle)
	player.player_state_loaded.connect(_on_player_state_load)


func _setup_attribute_ui() -> void:
	for attribute in player.player_attributes:
		var spawned_attribute_ui = ui_attribute_prefab.instantiate()
		ui_attribute_area.add_child(spawned_attribute_ui)
		if attribute.has_signal("damage_taken"):
			attribute.damage_taken.connect(_on_player_damage_taken)
		if attribute.has_signal("death"):
			attribute.death.connect(_on_player_death)
		spawned_attribute_ui.initiate_attribute_ui(attribute)
	# No attributes, no panel.
	ui_attribute_panel.visible = !player.player_attributes.is_empty()


## Extension point: called after a save was loaded into the player.
func _on_player_state_load():
	pass


## Extension point: called when the active input device changes ("keyboard" or a joypad name).
func _on_input_device_change(_device, _device_index):
	pass


### Interaction Prompt UI:
func set_interaction_prompts(passed_interaction_nodes : Array[Node]):
	for node in passed_interaction_nodes:
		if !node.is_disabled and node.interaction_text != "":      # (a key with nothing said of it, in the driver's seat: WP-252)
			var instanced_prompt = prompt_component.instantiate()
			prompt_area.add_child(instanced_prompt)
			instanced_prompt.set_prompt(node.interaction_text, node.input_map_action)


func delete_interaction_prompts():
	var current_prompts = prompt_area.get_children()
	if current_prompts:
		for prompt in current_prompts:
			prompt.discard_prompt()


func set_drop_prompt(_carrying_node):
	delete_interaction_prompts()
	var instanced_prompt = prompt_component.instantiate()
	prompt_area.add_child(instanced_prompt)
	instanced_prompt.set_prompt("Drop", _carrying_node.input_map_action)


#What happens when an external UI is shown (like inventory, readable document, keypad, external inventory)
func _on_external_ui_toggle(is_showing:bool):
	if is_showing:
		player._on_pause_movement()
		player.is_showing_ui = true
		prompt_area.hide()
	else:
		player._on_resume_movement()
		player.is_showing_ui = false
		prompt_area.show()
	if crosshair and hide_crosshair_with_ui:
		crosshair.visible = !is_showing


# Hint System
func _on_set_hint_prompt(passed_int_icon, passed_hint_text):
	var instanced_hint = hint_component.instantiate()
	hint_area.add_child(instanced_hint)
	if get("is_inventory_open") == true:
		instanced_hint.widest = 0.3
	instanced_hint.set_hint(passed_int_icon,passed_hint_text)


# Function that controls damage vignette when damage taken.
func _on_player_damage_taken():
	damage_overlay.modulate = Color.WHITE
	if hurt_tween:
		hurt_tween.kill()
	hurt_tween = create_tween()
	hurt_tween.tween_property(damage_overlay,"modulate", Color.TRANSPARENT, .3)


# Function called when player dies.
func _on_player_death():
	if !show_death_screen:
		return
	player._on_pause_movement()
	$DeathScreen.show()
	$DeathScreen/Panel/BoxContainer/VBoxContainer/RestartButton.grab_focus()


# Button appears on player death.
func _on_restart_button_pressed():
	get_tree().reload_current_scene()


## EFT (WP-248): layers of the HUD that are not this node's children (a mission tracker, a status icon) join this group: they step aside with it.
const LAYERS := &"hud_layer"


## Whether a screen covers the view: the game stands still, the player is in an interface (whoever set the flag), or a page (group "hud_page") or a
## covering layer (group "covers_hud") is open.
static func screen_open(tree: SceneTree, who: Node) -> bool:
	return tree.paused or (is_instance_valid(who) and bool(who.get("is_showing_ui"))) \
		or tree.get_nodes_in_group(&"hud_page").any(func(n): return (n as Control).is_visible_in_tree()) \
		or tree.get_nodes_in_group(&"covers_hud").any(func(n): return bool(n.get("visible")))


func _process(_delta: float) -> void:
	if player and prompt_area:
		_step_aside(screen_open(get_tree(), player))


## (This node stands still while the game is paused: it hears of it here.)
func _notification(what: int) -> void:
	if (what == NOTIFICATION_PAUSED or what == NOTIFICATION_UNPAUSED) and is_node_ready() and is_inside_tree() and player:
		_step_aside(screen_open(get_tree(), player))


## Nothing of the HUD shows through a screen (WP-193: the prompts; WP-240: the messages; WP-248: all of it).
func _step_aside(screen: bool) -> void:
	prompt_area.visible = !screen
	_set_hints_aside(screen)
	ui_attribute_panel.visible = !screen and !player.player_attributes.is_empty()
	if crosshair:
		crosshair.modulate.a = 0.0 if screen else 1.0
	for l in get_tree().get_nodes_in_group(LAYERS):
		if bool(l.get("visible")) == screen:
			l.set("visible", !screen)


# WP-240: messages lay over the open inventory. Those already up wait, unread time and all, until the screen is closed;
# one that comes while the inventory is open (it often answers what was done there) stands in the free corner, bottom right.
var _screen_was := false

func _set_hints_aside(screen: bool) -> void:
	if screen != _screen_was:
		_screen_was = screen
		for h in hint_area.get_children():
			if h.has_method("hold"):
				h.hold(screen)
	var corner : bool = screen and get("is_inventory_open") == true
	if corner:
		var vis := hint_area.get_viewport_rect().size
		hint_area.position = Vector2(vis.x * 0.6, vis.y - hint_area.get_combined_minimum_size().y - 16.0)
	else:
		hint_area.position = Vector2(0.0, 8.0)
