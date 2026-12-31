extends CogitoAttribute

@export var stamina_regen_speed : float = 1
@export var run_exhaustion_speed : float = 1
@export var jump_exhaustion : float = 1
@export var regenerate_after : float = 2
@export var auto_regenerate : bool = true
## Scales regeneration (games apply penalties here, e.g. EFT hunger/thirst halves it).
var regen_multiplier : float = 1.0
## Further named multipliers from other systems (source -> factor), so they do not overwrite each other
## (EFT infection, WP-031). The effective rate is regen_multiplier times all of these.
var regen_modifiers : Dictionary = {}

var regen_timer : Timer
var stamina_regen_wait : float
var is_regenerating : bool
var player : Node3D


func _ready() -> void:
	value_current = value_start
	player = get_parent()
	
	regen_timer = Timer.new()
	regen_timer.wait_time = regenerate_after
	add_child(regen_timer)
	regen_timer.timeout.connect(_on_regen_timer_timeout)


func effective_regen_multiplier() -> float:
	var m := regen_multiplier
	for k in regen_modifiers:
		m *= float(regen_modifiers[k])
	return m


func _process(delta):
	if is_regenerating:
		add(stamina_regen_speed * effective_regen_multiplier() * delta)
		if value_current >= value_max:
			is_regenerating = false
	
	# Decreases stamina during sprinting
	if player.is_sprinting and player.current_speed > player.WALKING_SPEED and player.velocity.length() > 0.1:
		regen_timer.stop()
		is_regenerating = false
		subtract(run_exhaustion_speed * delta)
		
	if !is_regenerating and regen_timer.is_stopped() and value_current < value_max and !player.is_sprinting:
		regen_timer.start()


func _on_regen_timer_timeout():
	if !is_regenerating:
		is_regenerating = true
