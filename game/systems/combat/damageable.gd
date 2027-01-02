class_name Damageable
extends Node
## The damage pipeline (WP-016, D-039). Add as a child named "Damageable" next to a
## [CogitoHealthAttribute]. Every hit goes through [method apply_damage] (or [method deal] for a collider):
## hit-zone multiplier → armour → invulnerability (god mode, locked health, window) → health.
## Death is reported once ([signal died]); damage while dead is ignored.
## On a [CogitoObject] parent it also takes COGITO's [code]damage_received[/code] (wieldables,
## projectiles) as BLUNT damage, so do not add COGITO's HitboxComponent as well (it would apply twice).
## Signal driven, no per-frame work.

signal damaged(info: DamageInfo)
signal died(info: DamageInfo)

## Developer god mode (dev key, debug builds): the player's Damageables ignore all damage.
static var god_mode := false
## Set on the player from the moment a journey fades out (WP-242): nobody can kill him behind a black screen.
const TRAVELLING := &"eft_travelling"

## Empty: the first CogitoHealthAttribute among the parent's children.
@export var health_path : NodePath
## Seconds after a hit during which further hits are ignored (falls and environmental drains still count).
@export var invulnerability_window := 0.0
## Multipliers by damage type name ("bullet": 1.0 ...); missing types use 1.0.
@export var type_multipliers := {}
## Fraction (0..0.9) of protectable damage removed by worn armour; see [member armour_provider].
@export_range(0.0, 0.9) var armour := 0.0

## Optional: Callable(info: DamageInfo) -> float returning the armour fraction for this hit (the
## player's equipment, WP-013). Overrides [member armour] when valid.
var armour_provider : Callable
## Optional: Callable(info: DamageInfo) -> float multiplier applied last (blocking, WP-018; above 1 in a weak moment, WP-250; 0..4).
var damage_filter : Callable
var health : CogitoHealthAttribute
var is_dead := false
var last_info : DamageInfo
var _pending : DamageInfo
var _window_until_ms := 0


func _ready() -> void:
	add_to_group(&"damageable")
	health = (get_node_or_null(health_path) if !health_path.is_empty() else null) as CogitoHealthAttribute
	if health == null:
		for c in get_parent().get_children():
			if c is CogitoHealthAttribute:
				health = c
				break
	if health == null:
		push_warning("Damageable: no CogitoHealthAttribute next to %s" % get_parent().name)
		return
	health.attribute_reached_zero.connect(_on_zero)
	health.attribute_changed.connect(_on_changed)
	var parent := get_parent()
	if parent.has_signal(&"damage_received"):
		parent.damage_received.connect(_on_cogito_damage)
	for c in parent.get_children():
		if c is HitboxComponent:
			push_warning("Damageable: %s also has a HitboxComponent; damage would apply twice" % parent.name)


## The Damageable of [param node] (the node itself or its child "Damageable"), or null.
static func on(node: Node) -> Damageable:
	if node == null:
		return null
	if node is Damageable:
		return node
	var d := node.get_node_or_null(^"Damageable")
	return d as Damageable


## Applies [param info] to whatever [param collider] belongs to: a [HitZone] sets the zone and its
## multiplier; otherwise the collider's own Damageable. Returns the health removed.
static func deal(collider: Node, info: DamageInfo) -> float:
	var hz := HitZone.of(collider)
	var d : Damageable
	if hz:
		info.hit_zone = hz.zone
		info.zone_multiplier = hz.multiplier_for(info.type)
		d = hz.damageable()
	else:
		d = on(collider)
	return d.apply_damage(info) if d else 0.0


func is_invulnerable() -> bool:
	if health == null or health.locked:
		return true
	return (god_mode and get_parent().is_in_group(&"Player")) or get_parent().has_meta(TRAVELLING)


## Health this hit would remove before invulnerability (zone, type and armour applied).
func compute(info: DamageInfo) -> float:
	var a := maxf(info.amount, 0.0) * info.zone_multiplier
	a *= float(type_multipliers.get(DamageInfo.type_name(info.type), 1.0))
	if _protectable(info):
		var frac : float = armour_provider.call(info) if armour_provider.is_valid() else armour
		a *= 1.0 - clampf(frac, 0.0, 0.9)
	if damage_filter.is_valid():
		a *= clampf(float(damage_filter.call(info)), 0.0, 4.0)
	return a


func apply_damage(info: DamageInfo) -> float:
	info.applied = 0.0
	if is_dead or health == null or is_invulnerable():
		return 0.0
	var continuous := DamageInfo.is_continuous(info.type)
	var now := PlayClock.msec()
	if !continuous and now < _window_until_ms:
		return 0.0
	var a := minf(compute(info) * _difficulty_factor(), health.value_current)
	if a <= 0.0:
		return 0.0
	if !continuous and invulnerability_window > 0.0:
		_window_until_ms = now + int(invulnerability_window * 1000.0)
	info.applied = a
	last_info = info
	_pending = info
	health.subtract(a)   # may emit attribute_reached_zero → _on_zero → died
	_pending = null
	damaged.emit(info)
	return a


## The difficulty's share of damage (WP-098 stage 2, D-167): the player only.
func _difficulty_factor() -> float:
	if !get_parent() or !get_parent().is_in_group(&"Player"):
		return 1.0
	var acc := get_node_or_null(^"/root/Accessibility")
	return acc.damage_factor() if acc else 1.0


## Brings a dead Damageable back (respawn, WP-042); health is restored by the caller.
func revive() -> void:
	is_dead = false
	_window_until_ms = 0


func _protectable(info: DamageInfo) -> bool:
	if info.type == DamageInfo.Type.FALL or info.type == DamageInfo.Type.ENVIRONMENTAL:
		return false
	return info.hit_zone == &"" or info.hit_zone == HitZone.TORSO


func _on_zero(_n, _c, _m) -> void:
	if is_dead:
		return
	is_dead = true
	# A direct attribute change (not through apply_damage) reports a generic environmental death.
	died.emit(_pending if _pending else DamageInfo.new(0.0, DamageInfo.Type.ENVIRONMENTAL))


func _on_changed(_n, value_current: float, _m, has_increased: bool) -> void:
	# Health restored (loading a save, respawn): alive again.
	if is_dead and has_increased and value_current > 0.0:
		is_dead = false


func _on_cogito_damage(amount: float) -> void:
	apply_damage(DamageInfo.new(amount, DamageInfo.Type.BLUNT))
