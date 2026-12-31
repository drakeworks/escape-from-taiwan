class_name Survivor
extends AIAgent
## A placeholder human survivor (WP-052, D-081). Neutral name until the story input arrives.
## States: Idle (framework, no wandering), Follow (the player), Wait (holds position), Flee (from the
## nearest infected at low health), Fight (melee against an infected that comes close).
## - Commands: interacting toggles Follow / Wait (a command menu until dialogue, WP-053).
## - Infected target it like the player (Perception.find_target picks the nearest visible human); its
##   body is on the player layer so their attacks reach it. Registered as &"survivor".
## - Free roam applies no pressure: it takes no damage and never fights or flees.
## - Saved in place (save_object_state): position, health, mode, alive.

signal died(survivor: Survivor)
signal mode_changed(mode: StringName)

const FLEE_HEALTH := 0.35
const FIGHT_RANGE := 7.0
const HIT_RANGE := 1.5
const HIT_DAMAGE := 15.0
const HIT_INTERVAL := 1.1

@export var display_name := "Survivor"
## Talking to it (WP-053); null = interacting toggles follow / wait directly.
@export var dialogue : DialogueDefinition = preload("res://game/dialogues/survivor_intro.tres")
## Story extras (WP-071): neither fights nor flees, cannot be hurt, and is not interactable unless it has a
## dialogue. Moved by the story with walk_to().
@export var story_npc := false
## A story companion who fights but cannot be hurt (Uncle Kao, WP-071).
@export var protected := false
## Voice-script character id (voice_cast.csv), so story scenes speak from this body.
@export var voice_character : StringName = &""
## Follow or Wait: what it does when nothing threatens it.
var mode : StringName = &"Wait"
var is_dead := false
var health : CogitoHealthAttribute
var damageable : Damageable
var humanoid : HumanoidCharacter
var state_machine : StateMachine
## Eye point for infected sight checks (Perception reads "camera").
var camera : Node3D
var interaction_text := ""
var interaction_nodes : Array[Node] = []

signal object_state_updated(interaction_text: String)


func _ready() -> void:
	registry_categories = [&"ai", &"survivor"]
	if settings == null:
		settings = load("res://game/characters/survivor/survivor_settings.tres")
	super()
	add_to_group("interactable")
	add_to_group("save_object_state")
	health = $Health
	damageable = $Damageable
	humanoid = $Model/Humanoid
	state_machine = $StateMachine
	damageable.died.connect(_on_died)
	damageable.damaged.connect(_on_damaged)
	damageable.damage_filter = func(_i): return 0.0 if GameMode.is_free_roam() or story_npc or protected else 1.0
	if story_npc:
		remove_from_group("save_object_state")   # the story places it again on load
		if dialogue == null:
			remove_from_group("interactable")
	camera = Node3D.new()
	camera.name = "Eye"
	camera.position = Vector3(0, 1.6, 0)
	add_child(camera)
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	_update_text()


func player() -> Node3D:
	return get_tree().get_first_node_in_group(&"Player") as Node3D


## The nearest living infected within [param r] (or null).
func nearest_infected(r: float) -> Infected:
	var best : Infected = null
	var bd := r
	for e in EntityRegistry.get_entities(&"infected"):
		var inf := e as Infected
		if inf == null or inf.is_dead or !inf.is_inside_tree():
			continue
		var d := inf.global_position.distance_to(global_position)
		if d < bd:
			bd = d
			best = inf
	return best


func health_fraction() -> float:
	return health.value_current / maxf(health.value_max, 1.0)


func set_mode(m: StringName) -> void:
	mode = m
	if !is_dead and current_state() in [&"Idle", &"Follow", &"Wait"]:
		state_machine.transition_to(m, {"target": player()} if m == &"Follow" else {})
	_update_text()
	mode_changed.emit(m)


func current_state() -> StringName:
	return state_machine.get_current_state_name() if state_machine else &""


## Walks (or runs) to [param pos] and stays there (story scenes).
func walk_to(pos: Vector3, run := false) -> void:
	mode = &"Wait"
	if state_machine and current_state() != &"Wait":
		state_machine.transition_to(&"Wait")   # Wait only stops on entry and watches for threats
	move_to(pos, run)


## Back to the commanded behaviour (after fleeing or fighting).
func resume() -> void:
	state_machine.transition_to(mode, {"target": player()} if mode == &"Follow" else {})


func interact(pic) -> void:
	if is_dead:
		return
	if dialogue and DialogueBox.current(get_tree()) == null:
		DialogueBox.open(dialogue, self, pic)
		return
	toggle_mode(pic)


## Follow <-> wait with a spoken hint (the command without dialogue).
func toggle_mode(pic) -> void:
	set_mode(&"Wait" if mode == &"Follow" else &"Follow")
	if pic and pic.has_method("send_hint"):
		pic.send_hint(null, "%s: \"%s\"" % [display_name, "I'll follow you." if mode == &"Follow" else "I'll wait here."])


func _update_text() -> void:
	if is_dead:
		interaction_text = ""
	elif dialogue:
		interaction_text = "Talk to %s" % display_name
	else:
		interaction_text = "%s: wait here" % display_name if mode == &"Follow" else "%s: follow me" % display_name
	object_state_updated.emit(interaction_text)


func _on_damaged(_info: DamageInfo) -> void:
	if !is_dead and !GameMode.is_free_roam() and health_fraction() < FLEE_HEALTH and current_state() != &"Flee":
		state_machine.transition_to(&"Flee")


func _on_died(_info: DamageInfo) -> void:
	if is_dead:
		return
	is_dead = true
	stop()
	state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	humanoid.die()
	collision_layer = 0
	set_in_the_way(false)
	EntityRegistry.unregister(self)
	remove_from_group("interactable")
	_update_text()
	died.emit(self)


#region Save
func save() -> Dictionary:
	return {
		"node_path": get_path(),
		"pos_x": position.x, "pos_y": position.y, "pos_z": position.z,
		"rot_x": rotation.x, "rot_y": rotation.y, "rot_z": rotation.z,
		"saved_mode": String(mode), "saved_health": health.value_current, "saved_dead": is_dead,
	}


var saved_mode := ""
var saved_health := -1.0
var saved_dead := false


func set_state() -> void:
	if saved_health >= 0.0:
		health.set_attribute(saved_health, health.value_max)
	if saved_dead and !is_dead:
		damageable.apply_damage(DamageInfo.new(100000.0, DamageInfo.Type.ENVIRONMENTAL))
	elif saved_mode != "":
		set_mode(StringName(saved_mode))
#endregion
