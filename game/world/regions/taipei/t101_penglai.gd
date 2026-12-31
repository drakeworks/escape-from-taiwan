class_name T101Penglai
## Taipei 101's 33rd floor (WP-232): Penglai Biomedical's offices, where Zhen comes for Dr. Lin's doses in Act 1. It was any company's rows of desks (another name over the door)
## with a refrigerator in the corridor. Dr. Lin says where things are ("My notes are in the lab behind reception. The doses are in the cold room"), and so they are:
## - east, before the lifts: the reception, what they say of themselves on a white wall;
## - north: the laboratory behind glass; at its west end, off the corridor, the cold room, its door left open;
## - south-east: the office of the man who signs, the payment records on his desk;
## - west and south: desks, meeting rooms and the pantry of the usual floor ([T101Offices]), left in a hurry.
## Set as [member T101TowerFloor.special_fits] by [TaipeiRegion]; made on a worker's thread like any floor (no scene here).

const FLOOR := 33
const NAME := "蓬萊生技  Penglai Biomedical"
## In the floor's own metres, x and z.
const LAB := Rect2(-6.0, -24.4, 27.0, 10.4)
const COLD := Rect2(-14.6, -24.4, 8.6, 7.4)
const BOSS := Rect2(13.6, 14.2, 9.0, 9.4)
const LAB_DOORS := [17.0, -3.6]            # x of their middles, 1.8 m wide
const COLD_DOOR := Vector3(-11.6, 0.0, -17.0)
const COLD_FRIDGE := Vector3(-11.25, 0.0, -22.30)       # the doses (T101FloorLoot)
const RECORDS := Vector3(18.55, 0.80, 19.9)           # the payment records, on the desk
const DESK := Vector3(18.2, 0.0, 20.0)


static func fit(ctx: Dictionary) -> void:
	T101Offices._prep(ctx)
	var kit : MeshKit = ctx.kit
	var plan := {"variant": "open_plan", "tenant": NAME, "detail": true}
	ctx["plan"] = plan
	var y : float = ctx.y
	kit.set_material("lab_wall", StreetKit.wall_material("indoor_lab", y + float(ctx.h), ctx.h, y))
	kit.set_material("lab_floor", StreetKit.room_tiles(Color(0.70, 0.72, 0.71), 0.6, Color(0.52, 0.54, 0.53), 0.25, 0.55, 0.002))
	var C := T101Spec.CORE_HALF
	var lobby := Rect2(C, -C - T101Offices.CORRIDOR, T101Offices.LOBBY_DEPTH, 2.0 * (C + T101Offices.CORRIDOR))
	T101Offices._lift_lobby(ctx, plan, lobby, false)
	var reserved : Array = [lobby, LAB.grow(1.6), COLD.grow(1.6), BOSS.grow(1.2), Rect2(15.4, -14.0, 10.0, 28.0), Rect2(-24.6, -24.6, 10.0, 11.0)]
	_reception(ctx)
	_lab(ctx)
	_cold_room(ctx)
	_boss(ctx)
	reserved.append_array(T101Offices._meeting_rooms(ctx))
	reserved.append(T101Offices._pantry(ctx))
	T101Offices._workstations(ctx, reserved, plan)
	_left_in_a_hurry(ctx)


static func _reception(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	T101Prints.stand(kit, root, "tw_penglai_wall", Vector3(21.4, y, 0.0), -PI * 0.5, Vector3(5.2, 2.7, 0.3))
	T101Props.stand(kit, root, "office_reception", Vector3(18.9, y, 0.0), -PI * 0.5, Vector3(3.0, 1.1, 0.8))
	T101Props.put(root, "office_chair", Transform3D(Basis(Vector3.UP, 2.2), Vector3(20.1, y, 1.0)), Color(0.13, 0.135, 0.15))
	for s : float in [-1.0, 1.0]:
		T101Props.stand(kit, root, "lobby_sofa", Vector3(21.6, y, s * 6.6), -PI * 0.5, Vector3(2.2, 0.75, 0.86), Color(0.10, 0.27, 0.27))
		T101Props.stand(kit, root, "tea_table", Vector3(20.2, y, s * 6.6), PI * 0.5, Vector3(1.1, 0.42, 0.55))
		T101Props.stand(kit, root, "mall_planter", Vector3(21.6, y, s * 4.3), 0.4 * s, Vector3(0.62, 1.2, 0.62))
		kit.collide = false       # the wall's lamps
		kit.box("steel_brushed", Vector3(20.9, y + float(ctx.ceil_h) - 0.06, s * 1.3), Vector3(0.10, 0.10, 1.6))
		kit.box("emissive_white", Vector3(20.93, y + float(ctx.ceil_h) - 0.115, s * 1.3), Vector3(0.05, 0.012, 1.5))
		kit.collide = true
	kit.collide = false
	kit.ring_cap("deck_stone", T101Plan.rect(Vector2(19.6, 0.0), Vector2(3.9, 9.6)), T101Plan.rect(Vector2(19.6, 0.0), Vector2(3.6, 9.3)), y + 0.010, Vector3.UP)
	kit.cap("lab_floor", T101Plan.rect(Vector2(19.6, 0.0), Vector2(3.6, 9.3)), y + 0.010, Vector3.UP)
	kit.collide = true


## A glass front on a white foot along x at [param z], with doorways at [param doors] (x of their middles), what is behind it named over the first.
static func _glass_front(kit: MeshKit, x0: float, x1: float, z: float, y: float, top: float, doors: Array, half := 0.9) -> void:
	var cuts := doors.duplicate()
	cuts.sort()
	var from := x0
	for d : float in cuts + [INF]:
		var to := minf(d - half, x1)
		if to > from + 0.1:
			kit.wall("lab_wall", Vector2(from, z), Vector2(to, z), y, y + 0.95, 0.12)
			kit.wall("glass_clear", Vector2(from, z), Vector2(to, z), y + 0.95, y + top, 0.03)
			kit.collide = false
			kit.box("steel_brushed", Vector3((from + to) * 0.5, y + 0.965, z), Vector3(to - from, 0.03, 0.16))
			var n := maxi(roundi((to - from) / 2.2), 1)
			for i in n + 1:
				kit.box("steel_brushed", Vector3(from + (to - from) * i / n, y + 0.95 + (top - 0.95) * 0.5, z), Vector3(0.05, top - 0.95, 0.08))
			kit.collide = true
		if d != INF:
			kit.collide = false
			for s : float in [-1.0, 1.0]:
				kit.box("steel_brushed", Vector3(d + s * half, y + top * 0.5, z), Vector3(0.10, top, 0.18))
			kit.box("steel_brushed", Vector3(d, y + 2.32, z), Vector3(half * 2.0, 0.10, 0.18))
			kit.collide = true
			kit.wall("glass_clear", Vector2(d - half, z), Vector2(d + half, z), y + 2.37, y + top, 0.03)
		from = d + half


static func _lab(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var top : float = ctx.ceil_h
	var r := LAB
	_glass_front(kit, r.position.x, r.end.x, r.end.y, y, top, LAB_DOORS)
	kit.wall("lab_wall", Vector2(r.position.x, r.position.y - 0.4), Vector2(r.position.x, r.end.y), y, y + top, 0.14)
	kit.wall("lab_wall", Vector2(r.end.x, r.position.y - 0.2), Vector2(r.end.x, r.end.y), y, y + top, 0.14)
	kit.collide = false
	kit.cap("lab_floor", T101Plan.rect(r.get_center() + Vector2(0, 0.1), Vector2(r.size.x * 0.5 - 0.07, r.size.y * 0.5 - 0.1)), y + 0.010, Vector3.UP)
	kit.collide = true
	T101Fit.label(root, "研發實驗室  Laboratory", Vector3(LAB_DOORS[0], y + 2.52, r.end.y + 0.03), T101Fit.facing(Vector3.BACK), 34, Color(0.05, 0.36, 0.36), 0.004, false)
	T101Fit.label(root, "研發實驗室  Laboratory", Vector3(LAB_DOORS[1], y + 2.52, r.end.y + 0.03), T101Fit.facing(Vector3.BACK), 34, Color(0.05, 0.36, 0.36), 0.004, false)
	for x : float in [0.4, 5.2, 10.2]:
		T101Props.stand(kit, root, "lab_bench", Vector3(x, y, -18.9), PI * 0.5, Vector3(5.0, 0.95, 1.4))
	for i in 3:
		T101Props.stand(kit, root, "fume_hood", Vector3(r.position.x + 0.55, y, -22.4 + i * 1.75), PI * 0.5, Vector3(1.64, 2.6, 0.9))
	T101Props.stand(kit, root, "lab_counter", Vector3(15.0, y, -23.2), 0.0, Vector3(3.0, 0.95, 0.8))
	T101Props.stand(kit, root, "lab_counter", Vector3(18.1, y, -23.2), 0.0, Vector3(3.0, 0.95, 0.8))
	T101Props.stand(kit, root, "server_rack", Vector3(20.35, y, -20.4), -PI * 0.5, Vector3(0.8, 2.0, 1.0))
	T101Props.stand(kit, root, "server_rack", Vector3(20.35, y, -19.55), -PI * 0.5, Vector3(0.8, 2.0, 1.0))
	T101Props.stand(kit, root, "file_cabinets", Vector3(20.6, y, -17.4), -PI * 0.5, Vector3(1.34, 1.6, 0.7))
	# Dr. Lin's corner: her desk by the first door, the board she wrote on, what was in the drawers on the floor.
	T101Props.stand(kit, root, "desk", Vector3(14.6, y, -16.2), PI, Vector3(1.4, 0.76, 0.7))
	T101Props.fallen_chair(root, Vector3(16.1, y + 0.01, -17.9), 0.6)
	T101Props.put(root, "whiteboard", Transform3D(T101Fit.facing(Vector3.LEFT), Vector3(r.end.x - 0.08, y + 1.55, -15.35)))
	T101Props.put(root, "litter_paper", Transform3D(Basis(Vector3.UP, 0.7), Vector3(14.0, y + 0.012, -17.4)))
	T101Props.put(root, "litter_paper", Transform3D(Basis(Vector3.UP, 2.4), Vector3(16.6, y + 0.012, -16.6)))
	T101Props.put(root, "litter_box", Transform3D(Basis(Vector3.UP, 1.1), Vector3(12.9, y + 0.012, -15.6)))
	T101Props.put(root, "dispenser", Transform3D(Basis.IDENTITY, Vector3(15.6, y, r.end.y + 0.35)))


## Two white walls, a ceiling of their own, shelves of what they sell; the door stands open on its red lamp.
static func _cold_room(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var r := COLD
	const HIGH := 2.62
	var d := COLD_DOOR.x
	kit.wall("steel_brushed", Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), y, y + HIGH, 0.16)
	kit.wall("steel_brushed", Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), y, y + HIGH, 0.16)
	kit.wall("lab_wall", Vector2(r.position.x, r.end.y), Vector2(d - 0.78, r.end.y), y, y + HIGH, 0.16)
	kit.wall("lab_wall", Vector2(d + 0.78, r.end.y), Vector2(r.end.x, r.end.y), y, y + HIGH, 0.16)
	kit.wall("lab_wall", Vector2(d - 0.78, r.end.y), Vector2(d + 0.78, r.end.y), y + 2.44, y + HIGH, 0.16)
	kit.collide = false
	kit.box("steel_brushed", Vector3(r.get_center().x, y + HIGH - 0.04, r.get_center().y), Vector3(r.size.x, 0.08, r.size.y))
	kit.box("steel_brushed", Vector3(-T101Spec.MEGACOLUMN_SPACING * 0.5, y + HIGH * 0.5, r.position.y + 0.9), Vector3(2.32, HIGH, 1.72))       # the tower's column comes down through it: clad like the walls
	kit.cap("steel_brushed", T101Plan.rect(r.get_center(), r.size * 0.5 - Vector2(0.08, 0.08)), y + 0.012, Vector3.UP)
	for i in 2:
		kit.box("emissive_cool", Vector3(r.get_center().x + (i * 2 - 1) * 2.0, y + HIGH - 0.09, r.get_center().y), Vector3(1.2, 0.02, 0.16))
	kit.cap("lab_floor", T101Plan.rect(Vector2(-10.3, -15.5), Vector2(4.3, 1.45)), y + 0.010, Vector3.UP)
	kit.collide = true
	T101Props.put(root, "tw_cold_door", Transform3D(Basis.IDENTITY, Vector3(d, y, r.end.y)), Color.WHITE, 0.02)
	kit.solid_box("wall_plaster", Vector3(d - 0.95, y + 1.15, r.end.y + 0.72), Vector3(0.16, 2.3, 1.3))        # the leaf
	for i in 3:
		T101Props.stand(kit, root, "tw_cold_rack", Vector3(r.position.x + 0.42, y, -23.2 + i * 1.75), PI * 0.5, Vector3(1.6, 2.0, 0.5))
		T101Props.stand(kit, root, "tw_cold_rack", Vector3(r.end.x - 0.42, y, -23.2 + i * 1.75), -PI * 0.5, Vector3(1.6, 2.0, 0.5))
	T101Props.stand(kit, root, "cases_pb", Vector3(-9.3, y, -23.2), 0.05, Vector3(1.2, 1.1, 1.0))
	T101Props.put(root, "litter_box", Transform3D(Basis(Vector3.UP, 0.4), Vector3(-10.3, y + 0.02, -18.6)))
	var red := T101Fit.window_light(root, Vector3(d, y + 2.35, r.end.y - 0.9), 0.7, 5.5, Color(1.0, 0.34, 0.26))      # its alarm has a battery: it burns with or without the power
	red.name = "ColdAlarm"
	red.remove_from_group(T101Fit.LIGHT_GROUP)
	red.visible = true
	# What stands before it: coats and gloves; cases that were on their way out.
	T101Props.stand(kit, root, "s_locker", Vector3(-8.2, y, r.end.y + 0.40), 0.0, Vector3(0.5, 1.88, 0.5))
	T101Props.stand(kit, root, "s_locker", Vector3(-7.68, y, r.end.y + 0.40), 0.0, Vector3(0.5, 1.88, 0.5))
	T101Props.put(root, "dispenser", Transform3D(Basis.IDENTITY, Vector3(-9.1, y, r.end.y + 0.32)))
	T101Props.stand(kit, root, "cases_pb", Vector3(-17.0, y, -16.2), 0.25, Vector3(1.2, 1.1, 1.0))
	T101Props.stand(kit, root, "cases_pb", Vector3(-18.6, y, -17.3), -0.1, Vector3(1.2, 1.1, 1.0))
	T101Props.stand(kit, root, "cases_pb", Vector3(-17.2, y, -18.2), 0.0, Vector3(1.2, 1.1, 1.0))
	T101Props.stand(kit, root, "med_cart", Vector3(-15.9, y, -19.9), 1.2, Vector3(1.1, 1.0, 0.56))


static func _boss(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var top : float = ctx.ceil_h
	var r := BOSS
	_glass_front(kit, r.position.x, r.end.x, r.position.y, y, top, [16.0])
	kit.wall("wall_plaster", Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), y, y + top, 0.12)
	kit.wall("wall_plaster", Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y), y, y + top, 0.12)
	T101Fit.label(root, "執行長室  Chief executive", Vector3(16.0, y + 2.52, r.position.y - 0.03), T101Fit.facing(Vector3.FORWARD), 30, Color(0.05, 0.36, 0.36), 0.004, false)
	T101Props.stand(kit, root, "desk_boss", DESK + Vector3(0, y, 0), PI, Vector3(2.0, 0.76, 0.9))
	for i in 3:
		T101Props.stand(kit, root, "bookcase", Vector3(r.end.x - 0.30, y, 16.4 + i * 1.55), -PI * 0.5, Vector3(1.5, 2.2, 0.4))
	T101Props.stand(kit, root, "file_cabinets", Vector3(r.position.x + 0.40, y, 21.6), PI * 0.5, Vector3(1.34, 1.6, 0.7))
	T101Props.stand(kit, root, "sofa", Vector3(r.position.x + 0.62, y, 18.0), PI * 0.5, Vector3(2.1, 0.8, 0.82), Color(0.09, 0.09, 0.095))
	T101Props.stand(kit, root, "tea_table", Vector3(r.position.x + 1.9, y, 18.0), PI * 0.5, Vector3(1.1, 0.42, 0.55))
	T101Props.put(root, "office_plant", Transform3D(Basis(Vector3.UP, 0.8), Vector3(r.end.x - 0.8, y, r.position.y + 0.8)))
	T101Props.put(root, "litter_paper", Transform3D(Basis(Vector3.UP, 1.9), Vector3(16.9, y + 0.012, 21.6)))
	T101Props.put(root, "pictures", Transform3D(T101Fit.facing(Vector3.RIGHT), Vector3(r.position.x + 0.07, y + 1.75, 18.0)))


## The desks as they were left: chairs over, boxes half packed, paper where the draught took it.
static func _left_in_a_hurry(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for v : Array in [[-15.2, -3.0], [-14.2, 11.6], [-20.9, 15.0], [-9.0, 17.6], [6.5, 14.0], [12.9, -13.4], [19.4, 11.6], [17.4, -3.6], [22.6, -11.2], [-13.8, -9.8], [-22.8, -2.4], [4.4, 18.4]]:
		T101Props.put(root, "litter_paper", Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(v[0], y + 0.012, v[1])))
	for v : Array in [[-13.9, 1.0, 0.4], [9.2, 13.8, 2.0], [16.8, 9.6, 1.1]]:
		T101Props.put(root, "litter_box", Transform3D(Basis(Vector3.UP, v[2]), Vector3(v[0], y + 0.012, v[1])))
	for v : Array in [[-13.7, 5.2, 0.3], [11.9, 13.9, 1.2]]:
		T101Props.fallen_chair(root, Vector3(v[0], y, v[1]), v[2] * 3.0)
	T101Props.stand(kit, root, "boxes_home", Vector3(17.2, y, 12.2), 0.0, Vector3(2.1, 0.7, 0.8))
	T101Props.stand(kit, root, "office_copier", Vector3(-13.6, y, 13.7), 2.3, Vector3(0.9, 1.1, 0.7))
	T101Props.put(root, "noticeboard", Transform3D(T101Fit.facing(Vector3.LEFT), Vector3(-T101Spec.CORE_HALF - 0.012, y + 1.55, -4.6)))
	T101Props.put(root, "noticeboard", Transform3D(T101Fit.facing(Vector3.BACK), Vector3(7.6, y + 1.55, T101Spec.CORE_HALF + 0.012)))
