class_name StoreAppliance
extends StaticBody3D
## Store appliance (WP-033): microwave, coffee machine, kiosk, ATM. The microwave and the coffee machine
## work through the store's StorePower (WP-115); the kiosk is WP-116, the ATM WP-119 (StoreATM).

signal used(appliance: StoreAppliance)
## Read by COGITO's BasicInteraction for the prompt text.
signal object_state_updated(interaction_text: String)

@export var appliance_name := "Appliance"
@export var kind : StringName = &"appliance"
var store : Node
## The store's StorePower (WP-115), set when it is attached.
var power : StorePower
var interaction_text := ""
var interaction_nodes : Array[Node] = []


func _ready() -> void:
	add_to_group("interactable")
	add_to_group("store_appliance")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	interaction_text = appliance_name
	object_state_updated.emit(interaction_text)


func interact(player_interaction_component) -> void:
	used.emit(self)
	if power and power.use_appliance(self, player_interaction_component):
		return
	var powered : bool = store != null and store.power_on
	if player_interaction_component:
		player_interaction_component.send_hint(null, ("%s: not working yet." % appliance_name) if powered else ("%s: no power." % appliance_name))


## Prompt text with its state (WP-115): a meal waiting in the microwave, coffee left.
func sync() -> void:
	interaction_text = appliance_name
	if power:
		if kind == &"microwave" and power.microwave_ready != &"":
			interaction_text = "Microwave: take the hot meal"
		elif kind == &"microwave" and power.microwave_item != &"":
			interaction_text = "Microwave: heating"
		elif kind == &"coffee":
			interaction_text = "Coffee machine (coffee / hot water)"
		elif kind == &"atm":
			interaction_text = StoreATM.prompt(power)
	object_state_updated.emit(interaction_text)
