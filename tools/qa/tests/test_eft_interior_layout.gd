extends "res://tools/qa/test_case.gd"
## WP-136: furniture layout in the district's interiors (the safehouse, the apartment block, the
## commercial building). Every furniture piece (the interiors' furniture and detail kits, and the props:
## containers, the bed, the workbench, the chest) must
## - not sink into a wall by more than 1.5 cm (clipping), and
## - keep every doorway clear: 0.9 m on both sides of the opening, and the door leaf's swing.
## Walls and boxes come from MeshKit.box_log (InteriorKit.wall tags its boxes "wall").

const REGION := "res://game/world/regions/taipei/taipei_region.tscn"
const CLIP := 0.015
const PASSAGE := 0.9


func run() -> void:
	GameMode.set_mode(GameMode.Mode.STORY)
	CogitoSceneManager.start_new_game(REGION)
	await wait_for_scene("TaipeiRegion", 60.0)
	await frames(20)
	var region := get_tree().current_scene
	var builder := region.find_child("Builder", true, false) as XinyiSouthBuilder
	var facades : Array[AABB] = []
	for e in builder._kit.box_log:
		var bb : AABB = e[1]
		if bb.size.y > 1.5 and minf(bb.size.x, bb.size.z) <= 0.4:
			facades.append(bb)
	for cls in ["SafehouseInterior", "ApartmentInterior", "CommercialInterior"]:
		var interiors := region.find_children("*", cls, true, false)
		if interiors.is_empty():
			check(false, "%s is built" % cls)
			continue
		var it := interiors[0] as Node3D
		var r := audit(it, facades)
		for line in r.clips + r.blocks:
			print("DIAG %s %s" % [cls, line])
		check(r.walls > 10 and r.pieces > 10 and r.doors >= 1, "%s: %d walls, %d furniture pieces, %d doors and %d doorways audited" % [cls, r.walls, r.pieces, r.doors, r.openings])
		check(r.clips.is_empty(), "%s: no furniture sinks into a wall (%d found%s)" % [cls, r.clips.size(), (": " + str(r.clips.slice(0, 3))) if r.clips.size() else ""])
		check(r.blocks.is_empty(), "%s: every doorway and door swing is clear (%d blocked%s)" % [cls, r.blocks.size(), (": " + str(r.blocks.slice(0, 3))) if r.blocks.size() else ""])


## Returns {walls, pieces, doors, clips: [...], blocks: [...]}.
static func audit(it: Node3D, facades: Array[AABB] = []) -> Dictionary:
	var walls : Array[AABB] = facades.duplicate()
	var openings : Array[AABB] = []
	var pieces := []          # [name, AABB]
	var panels := []          # thin vertical panels (window panes, linings, boards): [name, AABB]
	for kit_name in ["shell", "furn", "deco"]:
		var kit = it.get(kit_name)
		if kit == null:
			continue
		for e in (kit as MeshKit).box_log:
			var tag : String = e[0]
			var bb : AABB = e[1]
			if tag == "wall" or (tag == "" and kit_name == "shell" and bb.size.y > 1.5 and minf(bb.size.x, bb.size.z) <= 0.4):
				walls.append(bb)
			elif tag == "opening":
				openings.append(bb)
			elif tag == "furn" or tag == "deco":
				if bb.size.y < 0.03:
					continue   # floors and rugs
				if bb.size.x < 0.03 or bb.size.z < 0.03:
					if bb.size.y > 0.3 and maxf(bb.size.x, bb.size.z) > 0.3:
						panels.append(["%s panel at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)" % [tag, bb.get_center().x, bb.get_center().y, bb.get_center().z, bb.size.x, bb.size.y, bb.size.z], bb])
					continue
				pieces.append(["%s box at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)" % [tag, bb.get_center().x, bb.position.y, bb.get_center().z, bb.size.x, bb.size.y, bb.size.z], bb])
	var doors := []
	for n in it.find_children("*", "Node3D", true, false):
		if n.get("closed_rotation_deg") != null and n.get("open_rotation_deg") != null:
			doors.append(n)
	for body in it.find_children("*", "CollisionObject3D", true, false):
		if body is Area3D or String(body.name) in ["Shell", "Furniture"] or body.get_parent().name in ["Shell", "Furniture"]:
			continue
		if doors.any(func(d): return d == body or d.is_ancestor_of(body)):
			continue
		var bb := _body_aabb(body as CollisionObject3D)
		if bb.size == Vector3.ZERO or bb.size.y < 0.2:
			continue
		if String(body.name).to_lower().contains("ramp") or String(body.name).to_lower().contains("flight"):
			continue
		pieces.append(["%s at (%.2f, %.2f)" % [body.name, bb.get_center().x, bb.get_center().z], bb])
	var clips := []
	# Containers must open into the room: the point 0.25 m in front of the front face is not in a wall.
	for c in it.find_children("*", "LootContainer", true, false):
		var bb := _body_aabb(c as CollisionObject3D)
		var fwd := (c as Node3D).global_transform.basis.z.normalized()
		var half := absf(fwd.x) * bb.size.x * 0.5 + absf(fwd.z) * bb.size.z * 0.5
		var front := bb.get_center() + fwd * (half + 0.25)
		front.y = bb.position.y + minf(bb.size.y * 0.5, 0.8)
		if walls.any(func(w): return w.has_point(front)):
			clips.append("%s opens towards a wall" % c.name)
	# A thin panel must not pass through a wall (a pane straddling a partition shows on both sides).
	# (A wall crosses the panel's plane: it reaches past the panel on both sides. Linings and boards lying
	# on a wall's face only touch it from one side.)
	for p in panels:
		var pb : AABB = p[1]
		var thin_x := pb.size.x < pb.size.z
		for w in walls:
			var i := pb.intersection(w)
			if i.size.y <= CLIP or (i.size.z if thin_x else i.size.x) <= 0.05:
				continue
			var p_lo := pb.position.x if thin_x else pb.position.z
			var p_hi := pb.end.x if thin_x else pb.end.z
			var w_lo := w.position.x if thin_x else w.position.z
			var w_hi := w.end.x if thin_x else w.end.z
			if w_lo < p_lo - 0.005 and w_hi > p_hi + 0.005:
				clips.append("%s is cut by a wall (%.2f m of it)" % [p[0], i.size.z if thin_x else i.size.x])
				break
	for p in pieces:
		for w in walls:
			var i := (p[1] as AABB).intersection(w)
			if i.size.x > CLIP and i.size.z > CLIP and i.size.y > CLIP:
				clips.append("%s sinks %.2f m into a wall" % [p[0], minf(i.size.x, i.size.z)])
				break
	var blocks := []
	for d in doors:
		var hinge := (d as Node3D).global_position
		var width := 1.0
		for c in d.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
				width = ((c as CollisionShape3D).shape as BoxShape3D).size.z + 0.04
		var dc := Basis(Vector3.UP, deg_to_rad(float(d.closed_rotation_deg))) * Vector3(0, 0, 1)
		var do_ := Basis(Vector3.UP, deg_to_rad(float(d.open_rotation_deg))) * Vector3(0, 0, 1)
		var n := Vector3.UP.cross(dc).normalized()
		var passage := AABB(hinge + Vector3(0, 0.1, 0), Vector3.ZERO)
		for p in [hinge + n * PASSAGE, hinge - n * PASSAGE, hinge + dc * width + n * PASSAGE, hinge + dc * width - n * PASSAGE]:
			passage = passage.expand(p + Vector3(0, 0.1, 0))
		passage = passage.expand(hinge + Vector3(0, 1.9, 0))
		var swing := AABB(hinge + Vector3(0, 0.1, 0), Vector3.ZERO).expand(hinge + dc * width + Vector3(0, 1.9, 0)).expand(hinge + do_ * width + Vector3(0, 0.1, 0))
		passage = passage.grow(-0.04)
		swing = swing.grow(-0.04)
		for p in pieces:
			var bb : AABB = p[1]
			if bb.intersects(passage) or bb.intersects(swing):
				blocks.append("%s blocks door %s at (%.2f, %.2f)" % [p[0], d.name, hinge.x, hinge.z])
	# Doorways without a leaf (wall openings at least 1.8 m high): clear 0.9 m on both sides.
	for o in openings:
		if o.size.y < 1.8:
			continue
		var thin_x := o.size.x < o.size.z
		var g := Vector3(PASSAGE if thin_x else -0.04, -0.1, PASSAGE if !thin_x else -0.04)
		var zone := AABB(o.position - g, o.size + g * 2.0)
		for p in pieces:
			if (p[1] as AABB).intersects(zone) and (p[1] as AABB).position.y < o.position.y + 1.7:
				blocks.append("%s blocks the doorway at (%.2f, %.2f)" % [p[0], o.get_center().x, o.get_center().z])
	return {"walls": walls.size(), "pieces": pieces.size(), "doors": doors.size(), "openings": openings.size(), "clips": clips, "blocks": blocks}


## The body's extent: its collision shapes and its visible meshes (what the player sees).
static func _body_aabb(body: CollisionObject3D) -> AABB:
	var out := AABB()
	var first := true
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh == null or !(mi as MeshInstance3D).visible:
			continue
		var w : AABB = (mi as MeshInstance3D).global_transform * (mi as MeshInstance3D).get_aabb()
		out = w if first else out.merge(w)
		first = false
	for c in body.get_children():
		if !(c is CollisionShape3D) or (c as CollisionShape3D).shape == null:
			continue
		var cs := c as CollisionShape3D
		var local := AABB()
		if cs.shape is BoxShape3D:
			var s := (cs.shape as BoxShape3D).size
			local = AABB(-s * 0.5, s)
		elif cs.shape is CylinderShape3D:
			var cy := cs.shape as CylinderShape3D
			local = AABB(Vector3(-cy.radius, -cy.height * 0.5, -cy.radius), Vector3(cy.radius * 2, cy.height, cy.radius * 2))
		else:
			continue
		var w := cs.global_transform * local
		out = w if first else out.merge(w)
		first = false
	return out
