class_name TraderDefinition
extends Resource
## A trader (WP-078 stage 2, D-133): who they are, what they start with, what they want and how they price.
## Barter, no money: an item's worth is its trade value in NT$ (EFTItemData.value). A trader sells at
## [member sell_markup] x value, pays [member buy_rate] x value, and [member wanted_rate] x value for what it
## wants ([member wanted_ids], [member wanted_categories]). Items worth nothing, and quest items, are not traded.

@export var id : StringName
## The faction the trader belongs to (WP-055): no trade while it is hostile; each trade adds a little standing
## (FactionDefinition.trade_gain, up to trade_cap). Empty: no faction.
@export var faction : StringName = &""
@export var display_name := "Trader"
## One line under the name in the trade menu.
@export var note := ""
## Starting stock: item id -> count. A trader keeps what it buys and sells it on.
@export var stock := {}
@export var sell_markup := 1.25
@export var buy_rate := 0.6
@export var wanted_rate := 1.0
@export var wanted_ids : Array[StringName] = []
@export var wanted_categories : Array[StringName] = []
