extends Node
class_name UiAudio
## The interface cues (WP-092 stage 4, D-178), on the player: a panel opening and closing (the player's
## toggled_interface: inventory, crafting, containers), a mission starting, an objective done, a mission done or
## failed (MissionManager's signals), and a refusal for a pickup that is too heavy (EFTInventory.pickup_refused).
## Not positional: on the SFX bus. The menus keep their own button sounds.

const DIR := "res://assets/Audio/UI/"
const DB := -6.0
## A burst of the same cue inside this time plays once (a mission done also completes its last objective).
const DEBOUNCE := 0.25

var player : Node
var out : AudioStreamPlayer
var counts := {}
var last_cue : StringName = &""
var _last_at := -10.0
var _inventory : EFTInventoryPD


func _ready() -> void:
	player = get_parent()
	out = AudioStreamPlayer.new()
	out.bus = &"SFX"
	out.volume_db = DB
	add_child(out)
	_bind.call_deferred()


func _bind() -> void:
	if player and player.has_signal(&"toggled_interface"):
		player.toggled_interface.connect(func(showing: bool): cue(&"ui_open" if showing else &"ui_close"))
	bind_inventory(player.get("inventory_data") if player else null)
	var mm := get_node_or_null(^"/root/MissionManager")
	if mm:
		mm.mission_started.connect(func(_id): cue(&"mission_start"))
		mm.objective_completed.connect(func(_id, _o): cue(&"objective"))
		mm.mission_completed.connect(func(_id): cue(&"mission_done", true))
		mm.mission_failed.connect(func(_id, _r): cue(&"mission_failed", true))


## Follows the player's inventory (a load replaces it).
func bind_inventory(inv) -> void:
	if _inventory and _inventory.pickup_refused.is_connected(_on_refused):
		_inventory.pickup_refused.disconnect(_on_refused)
	_inventory = inv as EFTInventoryPD
	if _inventory:
		_inventory.pickup_refused.connect(_on_refused)


func _on_refused(_s, _w, _l) -> void:
	cue(&"refuse")


## Plays a cue. [param wins] cues (a mission's end) replace a cue still in its debounce window.
func cue(name: StringName, wins := false) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_at < DEBOUNCE and !wins:
		return
	_last_at = now
	counts[name] = int(counts.get(name, 0)) + 1
	last_cue = name
	var path := DIR + String(name) + ".ogg"
	if !ResourceLoader.exists(path) or !is_inside_tree():
		return
	out.stream = load(path)
	out.play()
