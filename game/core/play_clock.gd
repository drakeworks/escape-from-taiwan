class_name PlayClock
extends Node
## The game's own clock (WP-243, KI-121), an autoload ("Clock"): it counts the physics steps that were played, so it
## stands still in a pause and keeps step with everything that moves, however fast or slowly the computer runs.
## Whatever decides a fight is timed with it: noticing, healing, pauses between blows, screams and shots. The computer's
## clock ([method Time.get_ticks_msec]) is for what happens outside the game: menus, the trackpad, "saved 3 minutes ago".

## Begins well above nought, so that "never yet" can be a nought in whoever asks.
static var _sec := 1000.0


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	process_physics_priority = -1000      # before everybody who asks in the same step


func _physics_process(delta: float) -> void:
	_sec += delta


static func seconds() -> float:
	return _sec


static func msec() -> int:
	return int(round(_sec * 1000.0))
