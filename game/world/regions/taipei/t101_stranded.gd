class_name T101Stranded
## The visitors who were on top of Taipei 101 when the lifts stopped (KI-092): what they left on 88F, 89F and 101F. A queue for a lift that never came, a first-aid
## corner, a camp of blankets and tents, a wall of messages, their dead laid out apart. The floors themselves are the tower's (T101UpperFloors); this lies on them in
## the game only, in Taipei 101's own frame (x, z from its axis).
## [constant KEEP] holds what stays free: the lifts, the stairs, the fire stairs' doors, the guard's radio, the ways between them (test_eft_t101_stranded checks it).

## [part, x, z, turn in degrees, stops the player, its colour]
const THINGS := {
	88: [
		# The queue before the lift down.
		["mrt_belt", -3.1, 15.4, 90.0, true], ["mrt_belt", -3.1, 18.1, 90.0, true], ["mrt_belt", 0.3, 15.4, 90.0, true], ["mrt_belt", 0.3, 18.1, 90.0, true],
		["suitcase_red", 0.9, 14.6, 74.0, true], ["litter_case", 1.4, 16.2, 200.0, false], ["bags", 1.6, 18.4, 30.0, true], ["litter_paper", -1.4, 18.9, 20.0, false],
		["trolley_field", 3.8, 17.4, 12.0, true], ["boxes_home", -5.4, 18.0, 8.0, true], ["megaphone", -4.7, 15.95, 40.0, false],
		# First aid, south-east.
		["treat_table", 14.2, 13.1, 0.0, true], ["iv_stand", 15.6, 12.9, 30.0, true], ["gurney", 17.2, 13.4, 14.0, true], ["med_cart", 12.7, 15.4, 90.0, true],
		["up_medical", 18.5, 15.8, -90.0, true], ["mattress", 14.7, 17.2, 88.0, true, Color(0.62, 0.66, 0.68)], ["mattress", 16.4, 17.4, 95.0, true, Color(0.40, 0.48, 0.56)],
		["iv_stand", 15.55, 18.1, 200.0, true], ["wheelchair", 12.7, 18.2, 140.0, true], ["litter_bag", 18.6, 18.0, 0.0, true], ["litter_bag", 18.1, 18.6, 80.0, true],
		["litter_paper", 13.9, 15.2, 50.0, false], ["oxygen_bottle", 13.0, 13.3, 0.0, true],
		# The camp, south-west.
		["tent_dome", -16.9, 17.2, 160.0, true, Color(0.10, 0.28, 0.50)], ["tent_dome", -13.8, 17.5, 200.0, true, Color(0.46, 0.20, 0.08)],
		["mattress", -18.0, 13.6, 90.0, true, Color(0.42, 0.36, 0.30)], ["mattress", -13.4, 13.0, 4.0, true, Color(0.36, 0.44, 0.34)], ["camp_stove", -15.6, 14.6, 20.0, true],
		["water_jugs", -12.6, 15.2, 80.0, true], ["clothes_heap", -16.9, 13.0, 40.0, false], ["shoes_rows", -15.3, 15.9, 180.0, false], ["lantern_camp", -16.4, 15.4, 0.0, false],
		["boxes_home", -18.9, 15.9, 90.0, true], ["stools", -14.4, 14.6, 30.0, true], ["blanket_fold", -14.6, 13.1, 12.0, false, Color(0.40, 0.18, 0.14)],
		# Their dead, laid out apart, north-east; no one sat with them long.
		["body_bag", 14.0, -16.4, 2.0, true], ["body_bag", 15.2, -16.5, -3.0, true], ["body_bag", 16.4, -16.4, 1.0, true], ["shroud", 17.7, -16.5, 88.0, true], ["shroud", 12.9, -16.4, 92.0, true],
		["mrt_belt", 14.2, -14.4, 0.0, true], ["mrt_belt", 16.9, -14.4, 0.0, true], ["lantern_camp", 15.6, -15.0, 0.0, false], ["bags", 18.4, -13.2, 100.0, true],
		["chair_wood", 12.8, -13.4, 210.0, true], ["blanket_fold", 13.5, -14.9, 5.0, false, Color(0.70, 0.70, 0.66)],
		# Waiting, north-west: a table for cards, seats pushed together to sleep on.
		["table_set", -14.0, -14.2, 24.0, true], ["tw_bench", -16.8, -17.0, 8.0, true, Color(0.40, 0.19, 0.10)], ["tw_bench", -16.7, -16.2, 7.0, true, Color(0.40, 0.19, 0.10)], ["blanket_lie", -16.5, -16.6, 8.0, false, Color(0.24, 0.32, 0.42)],
		["litter_case", -18.4, -14.0, 70.0, false], ["litter_bag", -13.2, -17.6, 10.0, true], ["litter_box", -17.9, -12.8, 200.0, false], ["suitcase_red", -14.8, -17.6, 20.0, true],
		# The arms: seats and plants, the coin machines for souvenirs.
		["mall_pouf", 15.6, -1.2, 0.0, true, Color(0.40, 0.19, 0.10)], ["mall_pouf", 16.9, -0.2, 0.0, true, Color(0.20, 0.37, 0.38)], ["mall_pouf", 15.8, 1.0, 0.0, true, Color(0.40, 0.19, 0.10)],
		["mall_planter", 17.4, 1.5, 20.0, true], ["st_kiosk", 14.6, -7.6, -30.0, true], ["st_kiosk", 14.9, 7.8, -140.0, true], ["litter_paper", 16.0, 5.0, 110.0, false],
		["mall_planter", -14.3, 6.0, 0.0, true], ["mall_pouf", -14.6, -2.2, 0.0, true, Color(0.40, 0.19, 0.10)], ["mall_pouf", -15.5, -1.2, 0.0, true, Color(0.20, 0.37, 0.38)],
		["mall_planter", -14.4, -8.6, 50.0, true], ["mall_planter", 7.6, 17.6, 50.0, true], ["litter_box", -14.6, 3.2, 40.0, false],
	],
	89: [
		# Where most of them slept, north-east.
		["mattress", 13.4, -13.2, 90.0, true, Color(0.42, 0.36, 0.30)], ["mattress", 15.0, -13.3, 86.0, true, Color(0.40, 0.48, 0.56)], ["mattress", 16.6, -13.2, 92.0, true, Color(0.36, 0.44, 0.34)],
		["mattress", 13.5, -16.9, 91.0, true, Color(0.62, 0.66, 0.68)], ["mattress", 15.1, -16.8, 87.0, true, Color(0.50, 0.26, 0.20)], ["tent_dome", 17.2, -16.8, 230.0, true, Color(0.40, 0.42, 0.12)],
		["clothes_heap", 14.2, -15.1, 60.0, false], ["bags", 12.4, -15.2, 80.0, true], ["blanket_fold", 16.0, -15.2, 20.0, false, Color(0.28, 0.32, 0.24)], ["lantern_camp", 15.3, -15.2, 0.0, false],
		["shoes_rows", 17.9, -14.7, 90.0, false], ["suitcase_red", 18.1, -12.7, 40.0, true], ["plush_pine", 14.3, -13.0, 30.0, false],
		# One kitchen for all, north.
		["camp_kitchen", 0.0, -17.6, 0.0, true], ["table_set", -3.2, -16.6, 10.0, true], ["table_set", 3.4, -16.4, 70.0, true], ["supply_box", 5.9, -17.2, 200.0, true],
		["water_barrel", -5.5, -17.8, 0.0, true], ["water_barrel", -6.2, -17.4, 0.0, true], ["box_meals", 6.8, -16.6, 30.0, false], ["litter_bag", 7.6, -18.0, 0.0, true], ["litter_bag", 7.0, -18.2, 70.0, true],
		["crates", -7.3, -17.9, 5.0, true], ["litter_box", 1.9, -15.4, 60.0, false],
		# By the wall of messages, south-west.
		["school_desk", -12.6, 17.9, 160.0, true], ["lantern_camp", -14.6, 14.3, 0.0, false], ["lantern_camp", -13.7, 15.4, 0.0, false], ["note_sheet", -14.2, 14.9, 30.0, false],
		["note_sheet", -13.6, 14.7, 110.0, false], ["mall_pouf", -12.7, 13.4, 0.0, true, Color(0.40, 0.19, 0.10)], ["litter_paper", -15.6, 13.4, 200.0, false], ["mall_planter", -17.7, 12.9, 0.0, true],
		# What the guard gathered behind his post, south-east.
		["crates", 16.4, 16.9, 40.0, true], ["boxes_home", 17.6, 14.9, -82.0, true], ["water_barrel", 15.1, 17.7, 0.0, true], ["trolley_field", 17.5, 12.2, 80.0, true],
		["genset_petrol", 13.6, 17.6, 170.0, true], ["jerrycans", 12.4, 17.8, 10.0, true],
		# The arms.
		["mall_pouf", 16.0, -6.6, 0.0, true, Color(0.20, 0.37, 0.38)], ["mall_pouf", 17.2, -5.7, 0.0, true, Color(0.40, 0.19, 0.10)], ["mall_planter", 14.9, -7.9, 30.0, true],
		["st_kiosk", 14.4, -3.4, -90.0, true], ["litter_case", 16.4, -2.2, 130.0, false], ["litter_bag", 14.0, 11.0, 30.0, true],
		["bags", 1.7, 17.6, 200.0, true], ["suitcase_red", 0.4, 17.9, 100.0, true], ["litter_paper", -0.9, 16.9, 80.0, false], ["mall_planter", 5.6, 17.8, 70.0, true], ["mall_planter", -7.4, 17.7, 10.0, true],
		["litter_paper", -13.9, 8.4, 80.0, false], ["mall_planter", -15.2, 6.9, 40.0, true],
	],
	101: [
		["tent_dome", 8.3, -8.0, 235.0, true, Color(0.46, 0.20, 0.08)], ["mattress", 5.3, -8.7, 2.0, true, Color(0.40, 0.48, 0.56)], ["clothes_heap", 6.3, -7.6, 100.0, false],
		["water_jugs", 2.9, -9.0, 10.0, true], ["blanket_fold", 3.9, -7.9, 30.0, false, Color(0.28, 0.32, 0.24)], ["lantern_camp", 6.9, -8.9, 0.0, false], ["litter_bag", 1.6, -9.3, 0.0, true],
		["mattress", 8.3, 5.9, 86.0, true, Color(0.42, 0.36, 0.30)], ["boxes_home", 5.6, 8.9, 0.0, true], ["litter_case", 6.4, 7.0, 150.0, false], ["up_medical", 3.2, 8.9, 180.0, true],
		["litter_bag", 8.9, 8.6, 60.0, true], ["litter_paper", 4.2, 7.0, 10.0, false],
		["table_set", -2.0, -1.4, 15.0, true], ["mall_pouf", -3.6, 0.9, 0.0, true, Color(0.40, 0.19, 0.10)], ["litter_box", -3.3, -3.2, 70.0, false], ["litter_paper", -4.9, 4.9, 60.0, false],
		["bags", -6.7, 8.8, 100.0, true],
	],
}
## What stays free on each floor.
const KEEP := {
	88: [Rect2(-2.75, 11.25, 2.85, 8.7), Rect2(-20.4, 3.0, 3.4, 5.0), Rect2(-11.0, -14.6, 22.0, 3.3), Rect2(11.3, -11.0, 2.4, 22.0), Rect2(-13.6, -11.0, 2.3, 22.0), Rect2(2.8, 7.4, 2.4, 2.6)],
	89: [Rect2(-1.0, 11.25, 11.0, 3.4), Rect2(10.6, 10.0, 3.0, 5.0), Rect2(-20.4, -5.6, 3.2, 2.2), Rect2(-11.0, -14.6, 22.0, 3.3), Rect2(-13.0, -11.0, 1.7, 22.0), Rect2(11.3, -11.0, 1.2, 12.0)],
	101: [Rect2(-8.0, 3.2, 8.8, 2.9), Rect2(-6.3, -4.6, 1.6, 10.0), Rect2(0.8, 3.2, 5.0, 2.8), Rect2(-9.6, -9.0, 2.6, 2.0)],
}
const MESSAGES := Vector2(-15.4, 15.6)      # the middle of the wall of messages on 89F; it looks at those who come from the lift


static func register(on := true) -> void:
	for f : int in THINGS:
		if on:
			T101TowerFloor.special_fits[f] = fit
		else:
			T101TowerFloor.special_fits.erase(f)


static func fit(ctx: Dictionary) -> void:
	T101UpperFloors.build_observatory(ctx)
	for t : Array in THINGS[ctx.f]:
		_lay(ctx, t)
	match ctx.f:
		88:
			_board(ctx, Vector3(-4.7, ctx.y, 14.9), 0.0, "電梯停用\nLift out of service\n\n請在此排隊，保持安靜\nQueue here. Keep quiet.\n\n老人、小孩優先\nOld and young first")
			_curtain(ctx, Vector2(15.4, 11.9), 0.0)
			_curtain(ctx, Vector2(12.0, 16.9), 90.0)
			_board(ctx, Vector3(19.0, ctx.y, -14.2), 200.0, "請勿靠近\nPlease keep away\n\n姓名寫在袋上\nNames are on the bags")
		89:
			_messages(ctx)


## Its solid box in the part's own frame.
static func box_of(part: String) -> AABB:
	return StreetKit.part_mesh(part).get_aabb()


static func _lay(ctx: Dictionary, t: Array) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(t[3]))
	var p := Vector3(t[1], float(ctx.y) + 0.014, t[2])      # on the carpet and the stone alike
	if t[0] == "blanket_lie":
		p.y += 0.52
	T101Props.put(ctx.root, t[0], Transform3D(b, p), t[5] if t.size() > 5 else Color(0.30, 0.34, 0.36), 0.30)
	if t[4]:
		var box := box_of(t[0])
		var high := maxf(box.end.y, 0.1)
		(ctx.kit as MeshKit).solid_box("wall_plaster", p + b * Vector3(box.get_center().x, high * 0.5, box.get_center().z), Vector3(box.size.x, high, box.size.z), b)


## A ward's curtain hung from the ceiling.
static func _curtain(ctx: Dictionary, at: Vector2, turn: float) -> void:
	T101Props.put(ctx.root, "curtain_ward", Transform3D(Basis(Vector3.UP, deg_to_rad(turn)), Vector3(at.x, float(ctx.y) + float(ctx.ceil_h) - 2.75, at.y)), Color.WHITE, 0.3)


## One of the tower's black boards, written on.
static func _board(ctx: Dictionary, p: Vector3, turn: float, words: String) -> void:
	var b := Basis(Vector3.UP, deg_to_rad(turn))
	T101Props.stand(ctx.kit, ctx.root, "tw_board", p, deg_to_rad(turn), Vector3(1.5, 2.2, 0.34))
	T101Fit.label(ctx.root, words, p + Vector3(0, 1.3, 0) + b.z * 0.07, b, 48, Color(0.86, 0.85, 0.78), 0.0019, false)


## 89F: a partition where they left word for whoever came looking.
static func _messages(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var b := Basis(Vector3.UP, PI * 0.75)
	var p := Vector3(MESSAGES.x, ctx.y, MESSAGES.y)
	kit.box("deck_panel", p + Vector3(0, 1.25, 0), Vector3(4.6, 2.5, 0.16), b)
	kit.collide = false
	kit.box("ornament_bronze", p + Vector3(0, 2.52, 0), Vector3(4.64, 0.04, 0.20), b)
	kit.collide = true
	var face := b.z * 0.082
	T101Props.put(ctx.root, "letters_wall", Transform3D(b, p + face - b.x * 0.95 + Vector3(0, 1.38, 0)), Color.WHITE, 0.2)
	T101Props.put(ctx.root, "noticeboard", Transform3D(b, p + face + b.x * 1.25 + Vector3(0, 1.42, 0)), Color.WHITE, 0.2)
	T101Fit.label(ctx.root, "留言牆  Messages", p + face + b.z * 0.01 + Vector3(0, 2.28, 0), b, 44, Color(0.90, 0.86, 0.74), 0.004, false)
