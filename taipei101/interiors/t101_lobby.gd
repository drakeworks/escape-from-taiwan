class_name T101Lobby
## 1F office lobby (V: office lobby on the ground floor with entrances from the east plaza and Xinyi Rd;
## E: layout). Security gates in front of the east lift bank, reception, directory, seating.

static func build(ctx: Dictionary) -> void:
	var kit : MeshKit = ctx.kit
	var root : Node3D = ctx.root
	var y : float = ctx.y
	var C := T101Spec.CORE_HALF
	var hw : float = ctx.hw
	# Security gate line in front of the east bank (lanes of 0.9 m between glass-topped cabinets).
	var gx := C + 5.5
	var z := -C + 0.5
	while z < C - 0.5:
		T101Props.stand(kit, root, "lobby_gate", Vector3(gx, y, z), 0.0, Vector3(1.4, 1.0, 0.22))
		z += 1.15
	T101Fit.label(root, "Office lifts  |  Security check", Vector3(gx, y + 2.4, 0), T101Fit.facing(Vector3.RIGHT), 40, Color(0.9, 0.9, 0.9))
	# Bank signs above the east core face.
	T101Fit.label(root, "LOW ZONE  6F - 33F   L1-L4", Vector3(C + 0.05, y + 3.4, -3.4), T101Fit.facing(Vector3.RIGHT), 52, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "SKY LOBBY 35F  S1     SKY LOBBY 59F  S2", Vector3(C + 0.05, y + 3.4, 6.8), T101Fit.facing(Vector3.RIGHT), 40, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "Mid zone 36F-57F: change at Sky Lobby 35F\nHigh zone 60F-84F: change at Sky Lobby 59F", Vector3(C + 0.05, y + 4.2, 0),
		T101Fit.facing(Vector3.RIGHT), 30, Color(0.8, 0.82, 0.85))
	# Reception desk near the east entrance.
	var rd := Vector3(hw - 9.0, y, -11.0)
	T101Props.stand(kit, root, "lobby_desk", rd, PI * 0.5, Vector3(6.0, 1.15, 1.0))
	for dz : float in [-1.8, 0.0, 1.8]:
		T101Props.put(root, "office_chair", Transform3D(Basis(Vector3.UP, PI * 0.5 + dz * 0.2), rd + Vector3(-1.1, 0, dz)), Color(0.05, 0.055, 0.065))
	# Directory board by the east doors.
	var dp := Vector3(hw - 6.0, y, 9.0)
	kit.box("black_metal", dp + Vector3(0, 1.3, 0), Vector3(0.15, 2.6, 2.2))
	T101Fit.label(root, "DIRECTORY\n\n1F  Lobby  Mall\n5F  Observatory tickets\n6F-33F  Offices (low)\n35F  Sky Lobby\n36F  Conference\n37F-57F  Offices (mid)\n59F-60F  Sky Lobby\n61F-84F  Offices (high)\n85F-86F  Restaurants\n88F-89F  Observatory\n91F  Outdoor deck\n101F  Skyline 460",
		dp + Vector3(0.08, 1.4, 0), T101Fit.facing(Vector3.RIGHT), 26, Color(0.95, 0.95, 0.95), 0.0035)
	# Seating and planters along the glass.
	for i in 4:
		var bz := -14.0 + i * 9.0
		T101Props.stand(kit, root, "lobby_sofa", Vector3(hw - 3.4, y, bz), -PI * 0.5, Vector3(2.2, 0.75, 0.86), Color(0.30, 0.15, 0.08))
		T101Props.stand(kit, root, "mall_planter", Vector3(hw - 3.5, y, bz + 2.6), 0.0, Vector3(0.62, 1.2, 0.62))
	# South side: restaurant lift and signs.
	# WP-240: whoever comes in from the plaza saw a wall and no word of the lifts, which are round its corners.
	T101Fit.label(root, "LIFTS  L1-L4  S1-S2   >", Vector3(5.1, y + 2.6, C + 0.05), T101Fit.facing(Vector3.BACK), 130, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "<   MALL LIFTS  P1-P2", Vector3(-5.1, y + 2.6, C + 0.05), T101Fit.facing(Vector3.BACK), 130, Color(0.95, 0.85, 0.6))
	T101Fit.label(root, "RESTAURANTS 85F - 86F   R1", Vector3(5.1, y + 3.3, C + 0.05), T101Fit.facing(Vector3.BACK), 90, Color(0.95, 0.85, 0.6))
	for i in 3:
		T101Props.stand(kit, root, "lobby_sofa", Vector3(-10.0 + i * 10.0, y, hw - 3.9), PI, Vector3(2.2, 0.75, 0.86), Color(0.30, 0.15, 0.08))
	# West arm: way to the mall.
	T101Fit.label(root, "<  TAIPEI 101 MALL\nObservatory tickets 5F: lifts P1-P2 or mall escalators", Vector3(-C - 0.05, y + 3.2, 0),
		T101Fit.facing(Vector3.LEFT), 40, Color(0.95, 0.85, 0.6))
	# Double-height feel: warm fills.
	for p in [Vector3(hw - 8.0, y + 4.5, 0), Vector3(0, y + 4.5, hw - 8.0), Vector3(0, y + 4.5, -hw + 8.0)]:
		T101Fit.fill_light(root, p, 0.9, 16.0, Color(1.0, 0.9, 0.75))
	var r := C + 3.0
	T101Walkers.create(root, [T101Walkers.rect_loop(Rect2(-r, -r, 2.0 * r, 2.0 * r), y), T101Walkers.rect_loop(Rect2(-r - 6.0, -r - 6.0, 2.0 * r + 12.0, 2.0 * r + 12.0), y)], 7.0, 11)
