class_name SideFlat
extends RefCounted
## One lived-in room in a house that is otherwise only its front (WP-215: Auntie Fang's fifth floor, the two houses of One Last Song and those after them).
## The house builds its walls; this lines them, lays the floor, hangs the ceiling and the window panes, and furnishes it with HomeKit: places are u, v from
## the room's corner [member room].position (u along x, v along z). Its things are drawn when somebody is near (RoomSet).

var home : HomeKit
var room : Rect2
var y0 := 0.0
var high := 2.8
var shell := MeshKit.new()
var furn := MeshKit.new()
var deco := MeshKit.new()
var lights : Array[Node3D] = []


## A room over [param r] whose floor is at [param y], [param h] high; [param which]: its paint and colours; [param seed_] its things' wear.
func _init(r: Rect2, y: float, h: float, which: int, seed_ := 7) -> void:
	room = r
	y0 = y
	high = h
	var mats := {}
	for m : Array in [["concrete", Color(0.55, 0.55, 0.53), 0.95], ["wood", Color(0.46, 0.32, 0.2), 0.7], ["white", Color(0.92, 0.92, 0.9), 0.4], ["metal", Color(0.5, 0.52, 0.54), 0.5],
			["dark", Color(0.12, 0.12, 0.13), 0.5], ["fabric", Color(0.3, 0.4, 0.36), 0.95], ["plank", Color(0.5, 0.4, 0.28), 0.9], ["rail_wood", Color(0.30, 0.19, 0.12), 0.6]]:
		var s := StandardMaterial3D.new()
		s.albedo_color = m[1]
		s.roughness = m[2]
		mats[m[0]] = s
	var pane := StandardMaterial3D.new()
	pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.albedo_color = Color(0.62, 0.70, 0.74, 0.22)
	pane.roughness = 0.08
	mats["window"] = pane
	for k : MeshKit in [shell, furn, deco]:
		for n in mats:
			k.set_material(n, mats[n])
	HomeKit.clothe([shell, furn, deco], y, h + 0.25, y)
	deco.collide = false
	home = HomeKit.new(furn, deco, seed_)
	home.begin(Vector3(r.position.x, y, r.position.y), 1.0, r.size.x, r.size.y, h, which)


## Its walls in its paint with [param openings] ([side "n" "s" "e" "w", from, to (world x or z), y from, y to]), the floor of [param floor_key], the ceiling.
func line(openings: Array, floor_key := "tile_living", paint := "") -> void:
	var key := paint if paint != "" else home.paint
	StreetKit.line_room(deco, key, room, y0, y0 + high, openings)
	home.plate(floor_key, 0.0, 0.0, room.size.x, room.size.y)
	home.plate(home.paint, 0.0, 0.0, room.size.x, room.size.y, high - 0.012)


## A window in the wall [param side] from [param a] to [param b], [param w0] to [param w1] over the floor: its frame, and curtains drawn back.
func window(side: String, a: float, b: float, w0: float, w1: float, curtained := true) -> void:
	var n : Vector3 = {"n": Vector3(0, 0, 1), "s": Vector3(0, 0, -1), "w": Vector3(1, 0, 0), "e": Vector3(-1, 0, 0)}[side]
	var c := Vector3((a + b) * 0.5, y0 + w0, 0.0)
	match side:
		"n": c.z = room.position.y + 0.012
		"s": c.z = room.end.y - 0.012
		"w": c = Vector3(room.position.x + 0.012, y0 + w0, (a + b) * 0.5)
		"e": c = Vector3(room.end.x - 0.012, y0 + w0, (a + b) * 0.5)
	var turn := Basis(Vector3.UP, atan2(n.x, n.z))
	home.street.part("win_frame", Transform3D(turn * Basis.from_scale(Vector3((b - a) / 2.0, (w1 - w0) / 1.6, 0.35)), c), Color.WHITE, -0.2)
	if curtained:
		home.street.part("curtains_home", Transform3D(turn, c + n * 0.02), HomeKit.CURTAINS[home.pick_ % HomeKit.CURTAINS.size()], -0.2)


func lamp(u: float, v: float, energy := 1.0, reach := 6.5, colour := Color(1.0, 0.80, 0.55)) -> OmniLight3D:
	home.lamp(u, v)
	return light(u, v, high - 0.35, energy, reach, colour)


func light(u: float, v: float, y: float, energy := 1.0, reach := 6.5, colour := Color(1.0, 0.80, 0.55)) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = colour
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = false
	l.position = home.at_(u, v, y)
	lights.append(l)
	return l


func at(u: float, v: float, y := 0.0) -> Vector3:
	return home.at_(u, v, y)


func has(p: Vector3, more := 0.0) -> bool:
	return room.grow(more).has_point(Vector2(p.x, p.z)) and p.y > y0 - 0.6 and p.y < y0 + high


## Draws it all: what one walks on and bumps into under [param solid] (part of its navigation), the rest under [param parent].
func finish(solid: Node3D, parent: Node3D, base: String) -> void:
	home.finish(parent, base + "Things")
	shell.build_into(solid, base + "Shell", true, 1)
	furn.build_into(solid, base + "Furniture", true, 1)
	deco.build_into(parent, base + "Detail", false)
	for l in lights:
		parent.add_child(l)
