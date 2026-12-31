class_name Workbench
extends StaticBody3D
## Safehouse workbench (WP-045, D-071): opens the crafting menu. Recipes draw on the player's inventory
## and the safehouse storage (chest and fridge); crafting takes the recipe's time at the bench and
## makes noise (hammering).

signal object_state_updated(interaction_text: String)
signal crafted(recipe: RecipeDefinition)

var interaction_text := "Workbench (craft)"
var interaction_nodes : Array[Node] = []
## Player storage containers used as sources (set by SafehouseInterior).
var storages : Array = []
var menu : CraftingMenu


func _ready() -> void:
	add_to_group("interactable")
	for c in get_children():
		if c is InteractionComponent:
			interaction_nodes.append(c)
	object_state_updated.emit(interaction_text)


func interact(pic) -> void:
	if menu == null:
		menu = CraftingMenu.new()
		menu.bench = self
		add_child(menu)
	menu.open(pic)


func storage_inventories() -> Array:
	return storages.filter(func(c): return is_instance_valid(c)).map(func(c): return (c as LootContainer).inventory_data)


## Crafts now (the menu calls this after the work time; tests call it directly).
func craft(r: RecipeDefinition, player_inv: InventoryPD) -> bool:
	if !Crafting.craft(r, player_inv, storage_inventories()):
		return false
	Skills.gain(&"crafting", Skills.XP.craft)   # WP-090
	if r.noise_radius > 0.0:
		NoiseSystem.emit_noise(global_position, r.noise_radius * (0.5 if SafehouseUpgrades.screened() else 1.0), 0.5, NoiseEvent.Type.IMPACT, self)
	crafted.emit(r)
	return true
