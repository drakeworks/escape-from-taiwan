class_name CarrySettings
extends Resource
## Carry weight rules for the player (WP-012). The limit is [member base_limit_kg] + the equipment
## carry bonus (backpack, WP-013).
## - normal: up to [member burdened_at] x limit;
## - burdened: speeds x [member burdened_speed], stamina drains x [member burdened_stamina_drain];
## - over-encumbered: above the limit; speeds x [member over_speed], no sprinting;
## - hard limit: pickups that would exceed [member hard_limit_factor] x limit are refused.

@export var base_limit_kg := 20.0
@export_range(0.0, 1.0) var burdened_at := 0.7
@export var burdened_speed := 0.85
@export var burdened_stamina_drain := 1.5
@export var over_speed := 0.6
@export var hard_limit_factor := 1.5
## Weight assumed for items without EFTItemData (COGITO demo items).
@export var default_item_weight_kg := 0.5
