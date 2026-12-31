class_name Turning
## Somebody falls, and what gets up is not them (WP-212): A-Ming in Yonghe, Victor beside his own car. [method fall] drops who was
## talking a moment ago; [method rise] puts an infected with their face where they lie, which gets to its feet and comes for Zhen.
## Both take a node under which the scene lives and return early if it is left.

const WALKER := preload("res://game/characters/infected/walker.tres")


## [param who] sways and goes down. Returns [where they lie, which way they faced], or [] if the scene was left.
static func fall(who: Node3D, pace := 1.0) -> Array:
	var tree := who.get_tree()
	var h := who.get("humanoid") as HumanoidCharacter
	var turn := who.get("facing_node") as Node3D
	var out := [who.global_position, turn.global_rotation.y if turn else who.global_rotation.y]
	if h:
		h.play_action(&"stagger")
	await StoryKit.wait(tree, 0.9 * pace)
	if !is_instance_valid(who) or !who.is_inside_tree():
		return []
	if h:
		h.set_pose(&"")
		h.die()
	return out


## What gets up at [param at] with the looks of [param look], under [param parent]. [param tough]: times a walker's health.
static func rise(parent: Node, node_name: String, look: StringName, at: Vector3, yaw: float, tough := 1.5, pace := 1.0) -> Infected:
	var s : InfectedSettings = WALKER.duplicate()
	s.catalog_id = look
	s.other_looks = [] as Array[StringName]
	s.max_health *= tough
	s.leash_distance = 0.0
	var inf := (load(StoryKit.INFECTED_SCENE) as PackedScene).instantiate() as Infected
	inf.name = node_name
	inf.settings = s
	parent.add_child(inf)
	inf.global_position = at + Vector3(0, 0.03, 0)
	inf.global_rotation.y = yaw
	inf.set_physics_process(false)
	inf.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	inf.perception.set_active(false)
	inf.humanoid.play_action(&"rise")
	_loose(inf, pace)
	return inf


static func _loose(inf: Infected, pace: float) -> void:
	var tree := inf.get_tree()
	await StoryKit.wait(tree, 1.9 * pace)
	if !is_instance_valid(inf) or !inf.is_inside_tree() or inf.is_dead:
		return
	inf.set_physics_process(true)
	inf.state_machine.process_mode = Node.PROCESS_MODE_INHERIT
	inf.perception.set_active(true)
	var p := StoryKit.player(tree)
	if p:
		inf.perception.notice_hit(p.global_position)
