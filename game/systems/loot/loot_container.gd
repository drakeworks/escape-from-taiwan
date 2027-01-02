class_name LootContainer
extends "res://modules/inventory/external_inventory.gd"
## Lootable container (WP-015, D-034), built on COGITO's external inventory container.
## - The first interaction starts a search ([member search_time] seconds, shown on the HUD, cancelled if
##   the player walks away). When it completes, the loot table is rolled into the container and the
##   inventory opens. Later interactions open it directly.
## - Rolls are deterministic: seed = container id + the save's loot salt + reroll count.
## - Saved in place (group "save_object_state"); unsearched containers save only their position and
##   flags, so many untouched containers cost almost nothing in the save.

signal search_started(container)
signal search_progress(container, fraction: float)
signal search_finished(container)
signal search_cancelled(container)
## Emitted when a search starts with [member noise_radius] > 0; the noise also goes to the NoiseSystem
## (WP-017, type SEARCH), where NoiseListeners hear it.
signal noise_emitted(position: Vector3, radius: float)

const SALT_KEY := "loot_salt"
## The looks (street parts, WP-208) and the enamel each may have; which one, the container's id says.
const LOOKS := {
	&"s_drawer_unit": [Color(0.60, 0.60, 0.57), Color(0.50, 0.53, 0.55), Color(0.70, 0.67, 0.59), Color(0.38, 0.44, 0.42)],
	&"s_cabinet": [Color(0.78, 0.78, 0.74), Color(0.62, 0.70, 0.64), Color(0.76, 0.71, 0.58), Color(0.58, 0.60, 0.60)],
	&"s_fridge": [Color(0.82, 0.82, 0.79), Color(0.80, 0.77, 0.68), Color(0.60, 0.62, 0.62), Color(0.58, 0.68, 0.62)],
	&"s_locker": [Color(0.44, 0.53, 0.47), Color(0.52, 0.57, 0.62), Color(0.66, 0.63, 0.55), Color(0.55, 0.56, 0.55)],
	&"s_shelf": [Color(0.66, 0.66, 0.62), Color(0.70, 0.63, 0.50), Color(0.42, 0.48, 0.46), Color(0.55, 0.58, 0.62)],
	&"s_bag": [Color(0.10, 0.14, 0.26), Color(0.30, 0.08, 0.08), Color(0.24, 0.25, 0.15), Color(0.09, 0.09, 0.10), Color(0.42, 0.33, 0.22)]}

@export_group("Loot")
@export var loot_table : LootTable
## Stable id for the seed; empty = the node's path in the current scene.
@export var container_id : String = ""
@export var slots : int = 8
@export var search_time : float = 2.0
## Searching is cancelled when the player is further away than this.
@export var search_cancel_distance : float = 2.75
## 0 = silent.
@export var noise_radius : float = 0.0
## Scales the table's number of picks (store area loot weights, WP-033).
@export var roll_scale : float = 1.0
## Item tag -> weight multiplier (brand food focus, WP-033).
@export var tag_weights : Dictionary = {}
## Items always added on the first search, before the roll (keys placed in a level, WP-034).
@export var guaranteed_items : Array[StringName] = []
## What it looks like: a street part of the box's size ([constant LOOKS]); empty: the scene's own meshes.
@export var look := &""
## Player storage (safehouse, WP-035): opens without a search, never rolls loot, ignores rerolls.
@export var persistent_storage := false

var searched := false
var reroll_count := 0
var is_searching := false
var _elapsed := 0.0
var _searcher : Node3D


func _ready() -> void:
	super()
	remove_from_group("Persist")
	add_to_group("save_object_state")
	if persistent_storage:
		searched = true
		loot_table = null
		add_to_group("player_storage")
	else:
		add_to_group("loot_container")
	if inventory_data == null or inventory_data.inventory_slots.is_empty():
		inventory_data = InventoryPD.new()
		inventory_data.inventory_slots.resize(slots)
	set_process(false)
	_update_text()
	if look != &"":
		_dress()


## Shows [member look], near and far, in the enamel its id picks.
func _dress() -> void:
	var tints : Array = LOOKS.get(look, [Color.WHITE])
	var h := absi(hash(get_container_id()))
	var body := Node3D.new()
	body.name = "Body"
	for far in 2:
		var mi := StreetKit.single(String(look) + ("_far" if far else ""), tints[h % tints.size()], -0.05 - 0.35 * float((h / 7) % 10) / 10.0)   # below 0: kept indoors
		mi.name = "Far" if far else "Near"
		mi.visibility_range_begin = 9.0 if far else 0.0
		mi.visibility_range_end = 70.0 if far else 9.0
		if far:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		body.add_child(mi)
	add_child(body)


func get_container_id() -> String:
	if container_id != "":
		return container_id
	var scene := get_tree().current_scene if is_inside_tree() else null
	return String(scene.get_path_to(self)) if scene else String(name)


## Seed for this container's roll in the current save.
func loot_seed() -> int:
	var salt = CogitoSceneManager.get_global(SALT_KEY)
	if salt == null:
		salt = randi()
		CogitoSceneManager.set_global(SALT_KEY, salt)
	return hash("%s|%d|%d" % [get_container_id(), int(salt), reroll_count])


func interact(player_interaction_component) -> void:
	if searched:
		super(player_interaction_component)
		return
	if is_searching:
		return
	_searcher = player_interaction_component.get_parent() if player_interaction_component else null
	is_searching = true
	_elapsed = 0.0
	set_process(true)
	search_started.emit(self)
	get_tree().call_group("eft_search_ui", "on_search_progress", self, 0.0)
	if noise_radius > 0.0:
		noise_emitted.emit(global_position, noise_radius)
		NoiseSystem.emit_noise(global_position, noise_radius, 0.3, NoiseEvent.Type.SEARCH, self)


func _process(delta: float) -> void:
	if !is_searching:
		set_process(false)
		return
	if _searcher and (!is_instance_valid(_searcher) or _searcher.global_position.distance_to(global_position) > search_cancel_distance):
		cancel_search()
		return
	_elapsed += delta
	var f := clampf(_elapsed / maxf(search_time * Skills.time_factor(&"scavenging"), 0.001), 0.0, 1.0)   # WP-090
	search_progress.emit(self, f)
	get_tree().call_group("eft_search_ui", "on_search_progress", self, f)
	if f >= 1.0:
		_finish_search()


func cancel_search() -> void:
	if !is_searching:
		return
	is_searching = false
	set_process(false)
	search_cancelled.emit(self)
	get_tree().call_group("eft_search_ui", "on_search_ended", self, false)


func _finish_search() -> void:
	if is_searching and !searched:
		Skills.gain(&"scavenging", Skills.XP.search)   # WP-090: the first search of a container teaches
	is_searching = false
	set_process(false)
	fill()
	searched = true
	_update_text()
	search_finished.emit(self)
	get_tree().call_group("eft_search_ui", "on_search_ended", self, true)
	toggle_inventory.emit(self)


## Rolls the loot table into the container (called once, when the first search completes).
func fill() -> void:
	for id in guaranteed_items:
		if ItemDatabase.has_item(id):
			inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, 1))
	var rng := RandomNumberGenerator.new()
	rng.seed = loot_seed()
	if GoodFinds.has(get_container_id()):      # (WP-251: whatever the difficulty and the region)
		var luck := RandomNumberGenerator.new()
		luck.seed = loot_seed() + 251
		for pair in GoodFinds.roll(luck):
			inventory_data.pick_up_slot_data(ItemDatabase.make_slot(pair[0], pair[1]))
	if loot_table == null:
		return
	var acc := get_node_or_null(^"/root/Accessibility")
	var diff : float = acc.loot_factor() if acc else 1.0   # the difficulty (WP-098, D-167)
	for pair in loot_table.roll(rng, 0, roll_scale * RegionManager.loot_scale() * diff, tag_weights):   # region scale (WP-062)
		var id : StringName = pair[0]
		var n : int = pair[1]
		var item := ItemDatabase.get_item(id)
		if item == null:
			continue
		var stack := maxi(item.stack_size, 1) if item.is_stackable else 1
		while n > 0:
			var q := mini(n, stack)
			if !inventory_data.pick_up_slot_data(ItemDatabase.make_slot(id, q)):
				break # full: the rest is lost
			n -= q


## Debug: empties the container and makes the next search roll again with a new seed.
func reroll() -> void:
	if persistent_storage:
		return
	cancel_search()
	reroll_count += 1
	searched = false
	for i in inventory_data.inventory_slots.size():
		inventory_data.inventory_slots[i] = null
	inventory_data.force_inventory_update()
	_update_text()


## Debug command (free roam, dev_loot_reroll): rerolls every loot container in the scene.
static func reroll_all(tree: SceneTree) -> int:
	var n := 0
	for c in tree.get_nodes_in_group("loot_container"):
		c.reroll()
		n += 1
	return n


func open() -> void:
	super()


func close() -> void:
	super()
	_update_text()


func _update_text() -> void:
	interaction_text = (text_when_open if is_open else text_when_closed) if searched else "Search"
	object_state_updated.emit(interaction_text)


func set_state() -> void:
	is_open = false
	_update_text()


func save() -> Dictionary:
	var d := {
		"node_path": get_path(),
		"pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z,
		"searched": searched,
		"reroll_count": reroll_count,
	}
	if searched:
		d["inventory_data"] = inventory_data
	return d
