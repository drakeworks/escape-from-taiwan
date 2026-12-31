class_name TrackpadGestures
extends Node
## WP-146 (D-212): a Mac trackpad's scroll and pinch as the mouse wheel's actions. On macOS a two-finger scroll on a
## trackpad arrives as InputEventPanGesture (not wheel clicks) and a pinch as InputEventMagnifyGesture, so the camera's
## zoom_in/zoom_out (bound to the wheel) never fired. Not consumed by the GUI (a list scrolls itself), a vertical pan
## or a pinch is added up and sent on as zoom actions, one per wheel-sized step: up or spread is zoom_in, down or
## pinch is zoom_out. A pause of [constant RESET_MS] starts the count again. Other platforms send wheel events from
## touchpads, so nothing here fires there. Added by InputBindings at start-up.

## The pan delta that counts as one wheel click, and the pinch (factor - 1) that does.
const PAN_STEP := 1.0
const MAG_STEP := 0.12
const RESET_MS := 400

var _pan := 0.0
var _mag := 0.0
var _last := -100000


func _unhandled_input(event: InputEvent) -> void:
	var acts := feed(event, Time.get_ticks_msec())
	for a in acts:
		send(a, get_viewport())


## Adds a gesture to the counts; the zoom actions it makes (none for other events or a sideways pan).
func feed(event: InputEvent, now_ms: int) -> Array[StringName]:
	var out : Array[StringName] = []
	if !(event is InputEventPanGesture or event is InputEventMagnifyGesture):
		return out
	if now_ms - _last > RESET_MS:
		_pan = 0.0
		_mag = 0.0
	_last = now_ms
	if event is InputEventPanGesture:
		var d := (event as InputEventPanGesture).delta
		if absf(d.x) > absf(d.y):
			return out
		_pan += d.y
		while _pan >= PAN_STEP:
			out.append(&"zoom_out")
			_pan -= PAN_STEP
		while _pan <= -PAN_STEP:
			out.append(&"zoom_in")
			_pan += PAN_STEP
	else:
		_mag += (event as InputEventMagnifyGesture).factor - 1.0
		while _mag >= MAG_STEP:
			out.append(&"zoom_in")
			_mag -= MAG_STEP
		while _mag <= -MAG_STEP:
			out.append(&"zoom_out")
			_mag += MAG_STEP
	return out


## One press and release of [param action] into [param vp] (the window the gesture came to), after this event is
## done, like a wheel click: through _input, the GUI and _unhandled_input.
static func send(action: StringName, vp: Viewport) -> void:
	if !InputMap.has_action(action) or vp == null:
		return
	for pressed in [true, false]:
		var a := InputEventAction.new()
		a.action = action
		a.pressed = pressed
		vp.push_input.call_deferred(a)
