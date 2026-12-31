class_name T101Access
extends Node
## Getting up Taipei 101 in story mode (WP-049, D-079):
## - power: every lift is dead until the building generator in B2 is fuelled (a fuel can) and started;
## - keycards: the sky-lobby shuttles (S1, S2) need a Sky Lobby keycard, the observatory and upper lifts
##   (O1, O2, U1) an Observatory keycard, carried in the inventory;
## - fire stairs: the "Fire stairs" doors of public storeys open in story mode. The west door climbs one
##   storey, the east door goes down one (the stairwell itself is not modelled: you come out at the same
##   door on the next storey). Debris blocks the stairwell above 33F and above 57F, so the zones above need
##   the lifts.
## Set up by TaipeiRegion before Taipei 101 builds its floors (the door hooks are read by the builders).
## Saves the power state (provider "t101_access"). WP-157 (KI-025): the building's fill lights follow the power.

signal power_changed(on: bool)

const SAVE_KEY := "t101_access"
const FUEL_ITEM := &"fuel_can"
const SKY_CARD := &"keycard_skylobby"
const OBS_CARD := &"keycard_observatory"
const SKY_LIFTS := ["S1", "S2"]
const OBS_LIFTS := ["O1", "O2", "U1"]
## Storeys whose stairwell up is blocked by debris: [from floor] -> hint.
const BLOCKED_UP := {33: "Collapsed ceiling slabs block the stairwell above 33F.", 57: "Debris fills the stairwell above 57F."}
## The building generator, on the B2 parking level by the plant rooms.
const GENERATOR_POS := Vector3(-138.0, 0.0, -77.0)
const GENERATOR_FLOOR := -2

var power := false
## It has coughed and stopped by itself (WP-215, the green bag on it is out of date): the cord starts it again, no fuel needed.
var stalled := false
var generator : StaticBody3D
var _label : Label3D


func _enter_tree() -> void:
	add_to_group(&"t101_access")
	T101Elevators.access_gate = gate
	T101Fit.door_handlers["Fire stairs"] = {"prompt": stair_prompt, "press": use_stairs}


func _ready() -> void:
	_build_generator()
	T101Fit.set_lights(get_tree(), power)   # WP-157 (KI-025): dark until the generator runs
	CogitoSceneManager.register_save_provider(self)


func _exit_tree() -> void:
	if T101Elevators.access_gate == gate:
		T101Elevators.access_gate = Callable()
	T101Fit.door_handlers.erase("Fire stairs")
	CogitoSceneManager.unregister_save_provider(self)
	T101Fit.lights_on = true   # the showcase and tests after this are lit


static func find(tree: SceneTree) -> T101Access:
	return tree.get_first_node_in_group(&"t101_access") as T101Access


#region Lifts
## Why [param lift] refuses a player call to [param f] ("" = it goes).
func gate(lift: T101Elevator, _f: int) -> String:
	if !power:
		_offer_power_mission()
		return "The lift is dead: the building has no power. Fuel and start the generator on parking level B2."
	var id : String = lift.shaft.get("id", "")
	if id in SKY_LIFTS and !_has(SKY_CARD):
		return "The shuttle's reader blinks red. It needs a Sky Lobby keycard."
	if id in OBS_LIFTS and !_has(OBS_CARD):
		return "The observatory lift needs an Observatory keycard."
	return ""


## WP-138: the first dead lift turns "restore the power" into a tracked mission (marker on the B2
## generator), unless the "Radio on 89F" mission already has that step.
func _offer_power_mission() -> void:
	if !is_inside_tree() or MissionManager.definition(&"t101_power") == null:
		return
	var radio_step := MissionManager.is_active(&"t101_radio") and !MissionManager.is_objective_done(&"t101_radio", &"power")
	if !radio_step and MissionManager.status(&"t101_power") == MissionManager.Status.AVAILABLE:
		MissionManager.start(&"t101_power")


func set_power(on: bool) -> void:
	if power == on:
		return
	power = on
	_sync()
	power_changed.emit(on)
#endregion


#region Fire stairs
## Up through the west door (lower tangent offset), down through the east one.
static func stair_goes_up(pos: Vector3) -> bool:
	var t := T101LiftPlan.face_tangent(T101LiftPlan.FACE_NORTH)
	return absf(pos.dot(t) - float(T101LiftPlan.SLOT_OFFSETS[0])) < 0.6


static func stair_target(pos: Vector3) -> int:
	var f := T101Spec.floor_at_height(pos.y + 0.3)
	var g := f + (1 if stair_goes_up(pos) else -1)
	if g == 0:
		g = 1 if f < 0 else -1
	return g


func stair_prompt(pos: Vector3, _n: Vector3) -> String:
	return "Fire stairs: %s to %s" % ["up" if stair_goes_up(pos) else "down", T101Spec.floor_label(stair_target(pos))]


## Why the stairs from [param f] to [param g] are impassable ("" = open).
func stairs_blocked(f: int, g: int) -> String:
	if g > f and BLOCKED_UP.has(f):
		return BLOCKED_UP[f]
	if g < f and BLOCKED_UP.has(g):
		return BLOCKED_UP[g]
	if g < 1 or !T101Spec.is_valid_floor(g) or g > 88:
		return "The stairwell is sealed here."
	if !T101Spec.is_playable(g):   # WP-138: sealed storeys
		return "The stairwell door to %dF is welded shut." % g
	return ""


func use_stairs(pos: Vector3, n: Vector3) -> void:
	var f := T101Spec.floor_at_height(pos.y + 0.3)
	var g := stair_target(pos)
	var p := get_tree().get_first_node_in_group(&"Player") as Node3D
	var why := stairs_blocked(f, g)
	if why != "":
		_hint(p, why)
		return
	var streamer := get_tree().get_first_node_in_group(&"t101_streamer") as T101FloorStreamer
	if streamer:
		streamer.load_now(["T:%d" % g])
	var dy := T101Spec.elevation(g) - T101Spec.elevation(f)
	var out := pos + Vector3(0, dy, 0) + n * 1.0 + Vector3(0, 0.95, 0)
	if p:
		p.global_position = out
		if p is CharacterBody3D:
			(p as CharacterBody3D).velocity = Vector3.ZERO
		p.look_at(out + n * 3.0, Vector3.UP)
		p.rotation.x = 0.0
		p.rotation.z = 0.0
	NoiseSystem.emit_noise(out, 6.0, 0.4, NoiseEvent.Type.FOOTSTEP, p)
	_hint(p, "You climb the fire stairs to %s." % T101Spec.floor_label(g) if g > f else "You go down the fire stairs to %s." % T101Spec.floor_label(g))
#endregion


#region Generator
func _build_generator() -> void:
	generator = StaticBody3D.new()
	generator.name = "BuildingGenerator"
	generator.set_script(load("res://game/world/regions/taipei/t101_generator.gd"))
	generator.set("access", self)
	generator.position = GENERATOR_POS + Vector3(0, T101Spec.elevation(GENERATOR_FLOOR), 0)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.6, 1.3, 1.0)
	cs.shape = bs
	cs.position.y = 0.65
	generator.add_child(cs)
	var mi := StreetKit.single("genset", Color.WHITE, -0.3)
	mi.scale = Vector3(0.67, 0.81, 0.83)
	generator.add_child(mi)
	_label = Label3D.new()
	_label.font_size = 48
	_label.pixel_size = 0.004
	_label.position = Vector3(0, 1.6, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	generator.add_child(_label)
	# "Radio on 89F" (WP-050) counts starting it. The marker sits one level down so that a plain interaction
	# (dry, no fuel) does not count: generator_interact reports the start itself (WP-126).
	var holder := Node3D.new()
	holder.name = "Objective"
	var target := ObjectiveTarget.new()
	target.target_id = &"t101_generator"
	holder.add_child(target)
	generator.add_child(holder)
	generator.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	add_child(generator)
	_sync()


func generator_interact(pic) -> void:
	if power:
		_hint_pic(pic, "The generator thunders on. The lifts have power.")
		return
	var inv = _inv(pic)
	if stalled:
		stalled = false
		set_power(true)
		NoiseSystem.emit_noise(generator.global_position, 35.0, 1.0, NoiseEvent.Type.ALARM, pic.get_parent() if pic else null)
		_hint_pic(pic, "You pull the cord. It thinks about it, and runs: the lifts have power again.")
	elif inv and StorePower._take(inv, FUEL_ITEM):
		set_power(true)
		MissionManager.report(&"interacted", &"t101_generator", 1, {"object": generator})
		NoiseSystem.emit_noise(generator.global_position, 35.0, 1.0, NoiseEvent.Type.ALARM, pic.get_parent() if pic else null)
		_hint_pic(pic, "You pour in the fuel and pull the cord. The building generator roars: the lifts have power.")
	else:
		_hint_pic(pic, "The building generator is dry. It needs a fuel can: try the boots of the cars parked down here.")


func generator_text() -> String:
	return "Building generator: running" if power else "Building generator: it has stopped. Pull the cord" if stalled else "Building generator: fuel and start"


## It coughs, and stops.
func stall() -> void:
	if !power:
		return
	stalled = true
	set_power(false)


func _sync() -> void:
	if is_inside_tree():
		T101Fit.set_lights(get_tree(), power)
	if _label:
		_label.text = "GENERATOR\n" + ("RUNNING" if power else "OFF")
	if generator:
		generator.call("sync")
#endregion


#region Helpers and save
func _has(id: StringName) -> bool:
	var p := get_tree().get_first_node_in_group(&"Player")
	var inv = p.get("inventory_data") if p else null
	if inv == null:
		return false
	for s in inv.inventory_slots:
		if s and EFTItemData.of(s.inventory_item) and EFTItemData.of(s.inventory_item).id == id:
			return true
	return false


static func _inv(pic):
	var p = pic.get_parent() if pic else null
	return p.get("inventory_data") if p else null


func _hint(p: Node, text: String) -> void:
	_hint_pic(p.get("player_interaction_component") if p else null, text)


func _hint_pic(pic, text: String) -> void:
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, text)


func get_save_key() -> String:
	return SAVE_KEY


func get_save_priority() -> int:
	return 0


func get_save_data() -> Variant:
	return {"power": power, "stalled": stalled}


func apply_save_data(data: Variant) -> void:
	if data is Dictionary:
		stalled = bool(data.get("stalled", false))
		set_power(bool(data.get("power", false)))
		_sync()
#endregion
