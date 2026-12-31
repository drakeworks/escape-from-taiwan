extends MissionObjective
class_name CollectItemsObjective
## Carry [member goal] of an item (WP-039), or of any item of a [member category] (WP-040: "drinks",
## "meals"). Progress follows the inventory count (dropping items lowers it).

@export var item_id : StringName
## EFTItemData category (water, food, medical…); used when [member item_id] is empty.
@export var category : StringName


func _init() -> void:
	kind = Kind.MANUAL


func create_watcher(mm: Node, mission_id: StringName) -> RefCounted:
	return _Watcher.new(mm, mission_id, self)


class _Watcher extends ObjectiveWatcher:
	var _inv : Resource

	func start(_late: bool) -> void:
		on_player(mm.player())

	func on_player(player: Node) -> void:
		var inv : Resource = player.get("inventory_data") if player else null
		if inv == null or inv == _inv:
			_count()
			return
		_inv = inv
		listen(inv.inventory_updated, func(_i): _count())
		_count()

	func _count() -> void:
		var o := objective as CollectItemsObjective
		set_progress(mm.count_item(o.item_id) if o.item_id != &"" else mm.count_category(o.category))
