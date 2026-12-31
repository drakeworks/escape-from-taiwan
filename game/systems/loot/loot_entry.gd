class_name LootEntry
extends Resource
## One line of a LootTable (WP-015): an item (by ItemDatabase id) or a nested table.

## Item id in the ItemDatabase. Ignored when [member table] is set.
@export var item_id : StringName
## Nested table rolled instead of an item.
@export var table : LootTable
## Relative chance of this entry being picked in a roll.
@export var weight : float = 1.0
## Chance (0-1) that a picked entry actually yields anything.
@export_range(0.0, 1.0) var chance : float = 1.0
@export var min_count : int = 1
@export var max_count : int = 1
