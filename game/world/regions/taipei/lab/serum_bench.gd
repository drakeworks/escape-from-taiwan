class_name SerumBench
extends StaticBody3D
## The serum bench (WP-109, D-206): a centrifuge and a fume-hood rig on a Lab A bench in the Nangang lab, the one
## place where Zhen can refine his powers (PowerUpgrades) and file the research notes he finds. Using it opens
## the SerumBenchMenu.

signal object_state_updated(interaction_text: String)

var interaction_text := "Use the serum bench"
var interaction_nodes : Array[Node] = []
var menu : SerumBenchMenu


## Builds the bench's rig on [param parent] at [param at] (the bench top).
static func place(parent: Node3D, at: Vector3) -> SerumBench:
	var b := SerumBench.new()
	b.name = "SerumBench"
	b.position = at
	b.collision_layer = 3
	var mi := StreetKit.single("serum_rig", Color.WHITE, -0.1)
	b.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.7, 0.26, 0.45)
	cs.shape = bs
	cs.position = Vector3(0.1, 0.13, 0)
	b.add_child(cs)
	b.add_child(load("res://framework/interaction/components/BasicInteraction.tscn").instantiate())
	parent.add_child(b)
	return b


func _ready() -> void:
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)


func interact(pic) -> void:
	var player : Node = pic.get_parent() if pic else null
	var caster := player.get_node_or_null(^"PowerCaster") as PowerCaster if player else null
	if caster == null:
		return
	open_menu(caster, player.get("inventory_data"))


func open_menu(caster: PowerCaster, inv: InventoryPD) -> SerumBenchMenu:
	if menu == null:
		menu = SerumBenchMenu.new()
		add_child(menu)
	menu.caster = caster
	menu.inventory = inv
	menu.open()
	return menu
