class_name PrologueJob
extends StaticBody3D
## WP-258: something to do in the last shift: a place in the shop that Zhen can use, marked in the tracker. Nothing can be done with it before it is
## offered or after it is done. One press does it; with [member seconds] the press starts work that takes so long, with a bar on the screen: it stops when he
## walks away and goes on from there when he comes back.

signal object_state_updated(interaction_text: String)
signal work_started
## Every frame of the work; 1 is the end of it.
signal worked(fraction: float)
signal work_stopped
signal done

## Metres he may be from it while he works, along the floor.
const REACH := 2.6

## The key its marker has in the mission's steps.
var key : StringName
var words := "Use"
var marker_offset := Vector3(0, 0.5, 0)
var seconds := 0.0
## Under the bar while he works (EFTSearchProgress).
var bar_text := ""
var interaction_text := ""
var interaction_nodes : Array[Node] = []
var offered := false
var finished := false
var busy := false
var _t := 0.0


## At [param at] under [param parent]; what he looks at is a box of [param size] round [param mid]. It stops nobody (the layer of people, which only the look
## minds): the thing itself does.
static func make(parent: Node3D, job_name: String, job_key: StringName, job_words: String, at: Vector3, size: Vector3, mid := Vector3.ZERO) -> PrologueJob:
	var j := PrologueJob.new()
	j.name = job_name
	j.key = job_key
	j.words = job_words
	j.collision_layer = 4
	j.collision_mask = 0
	j.add_shape(size, mid)
	parent.add_child(j)
	j.position = at
	return j


func add_shape(size: Vector3, mid: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = mid
	add_child(cs)


func _ready() -> void:
	add_to_group(&"interactable")
	for c in get_children():
		if c is CollisionShape3D:
			(c as CollisionShape3D).disabled = !offered


func offer() -> void:
	if offered or finished:
		return
	offered = true
	var i := (load("res://framework/interaction/components/BasicInteraction.tscn") as PackedScene).instantiate()
	add_child(i)
	interaction_nodes.append(i)
	var t := ObjectiveTarget.new()
	t.name = "Marker"
	t.target_id = key
	t.marker_offset = marker_offset
	add_child(t)
	_say(words)
	_solid(true)


## Not to be done any more, or not now ([method offer] again).
func withdraw() -> void:
	stop()
	if !offered:
		return
	offered = false
	for i in interaction_nodes:
		i.queue_free()
	interaction_nodes.clear()
	var t := get_node_or_null(^"Marker")
	if t:
		t.name = "Gone"
		t.queue_free()
	_say("")
	_solid(false)


func interact(_pic) -> void:
	if !offered or busy:
		return
	if seconds <= 0.0:
		finish()
		return
	busy = true
	_quiet(true)
	work_started.emit()


func stop() -> void:
	if !busy:
		return
	busy = false
	get_tree().call_group("eft_search_ui", "on_search_ended", self, false)
	work_stopped.emit()
	_quiet(false)


## Done, by him or by the story.
func finish() -> void:
	if finished:
		return
	finished = true
	if busy:
		busy = false
		get_tree().call_group("eft_search_ui", "on_search_ended", self, true)
	withdraw()
	done.emit()


func _physics_process(delta: float) -> void:
	if !busy:
		return
	var p := StoryKit.player(get_tree())
	var d := p.global_position - global_position if p else Vector3.INF
	if Vector2(d.x, d.z).length() > REACH:
		stop()
		return
	_t += delta
	var f := clampf(_t / (0.05 if StorySequence.fast else seconds), 0.0, 1.0)
	get_tree().call_group("eft_search_ui", "on_search_progress", self, f)
	worked.emit(f)
	if f >= 1.0:
		finish()


## No key named on the screen while he is at it.
func _quiet(on: bool) -> void:
	for i in interaction_nodes:
		(i as InteractionComponent).is_disabled = on
	var p := StoryKit.player(get_tree())
	var pic = p.get("player_interaction_component") if p else null
	if pic and pic.get("interactable") == self:
		pic.interactive_object_exit()


func _say(t: String) -> void:
	interaction_text = t
	object_state_updated.emit(t)


func _solid(on: bool) -> void:
	for c in get_children():
		if c is CollisionShape3D:
			(c as CollisionShape3D).set_deferred("disabled", !on)
