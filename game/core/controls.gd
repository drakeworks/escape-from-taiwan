class_name EFTControls
extends RefCounted
## The Escape from Taiwan control scheme as data (WP-002). documentation/project/CONTROLS.md describes it
## for people; tools/qa/tests/test_eft_input.gd checks the InputMap against it.

## Gameplay actions: each needs a keyboard/mouse and a gamepad binding (unless in GAMEPAD_VIA_MENU), and
## no two gameplay actions may share a keyboard key or mouse button.
const GAMEPLAY : Array[StringName] = [
	&"forward", &"back", &"left", &"right", &"jump", &"crouch", &"sprint",
	&"action_primary", &"action_secondary", &"reload", &"melee", &"throw",
	&"interact", &"interact2", &"power_use", &"power_cycle", &"flashlight",
	&"inventory", &"map", &"journal", &"objective_marker", &"menu",
	&"quickslot_1", &"quickslot_2", &"quickslot_3", &"quickslot_4",
]

## Menu and inventory screens only; may share keys with gameplay actions (different context).
const UI : Array[StringName] = [
	&"ui_next_tab", &"ui_prev_tab", &"inventory_move_item", &"inventory_use_item", &"inventory_drop_item",
]

## Camera extras (orbit zoom, free look); used in free roam or as optional comfort features.
const CAMERA : Array[StringName] = [&"free_look", &"zoom_in", &"zoom_out"]

## Developer keys: keyboard only, F-keys, N, or (WP-233, for a Mac's laptop, whose F keys are something else) the key left of 1 and B; never on a gameplay key.
const DEV : Array[StringName] = [
	&"dev_noclip", &"dev_teleport", &"dev_loot_reroll", &"dev_god_mode", &"dev_noise_overlay", &"dev_console", &"dev_overlay", &"dev_menu", &"dev_report", &"camera_toggle", &"t101_time_next", &"t101_time_cycle", &"t101_skip",
]

## Gamepad buttons deliberately shared by two gameplay actions. The context or a tap/hold rule decides
## which one fires; the package that implements the later action must implement that rule.
const GAMEPAD_SHARED := [
	[&"interact", &"reload", "X: interact when something is targeted, otherwise reload (COGITO default)"],
	[&"interact2", &"flashlight", "Y: pick up/carry when something is targeted, otherwise flashlight (flashlight WP)"],
	[&"power_use", &"power_cycle", "LB: tap casts the power, hold opens the power wheel (WP-105)"],
	[&"inventory", &"map", "Back: tap opens the inventory, hold opens the map"],
]

## Gameplay actions with no direct gamepad button, reached through a menu (WP-157, KI-037): journal through the
## pause menu's Journal button (each press turns the page, as J does); objective_marker through Options > Controls.
const GAMEPAD_VIA_MENU : Array[StringName] = [&"journal", &"objective_marker"]
