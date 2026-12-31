extends "res://tools/qa/test_case.gd"
## QA_TIMEOUT: 1800
## WP-231: whether bodies touch the floor. For every person of the catalog and every clip he has: the lowest place of his skin over the clip (metres from the floor he stands
## on), counted on his lightest model. A foot that carries is at 0; below: he sinks in; above all along: he floats. Prints GROUND <who> <clip> <lowest> <highest low> <at its end>.
## GROUND_OUT=<file.json>: writes them there too.

func lowest(verts: PackedVector3Array, bones: PackedInt32Array, weights: PackedFloat32Array, per: int, pose: Array[Transform3D]) -> float:
	var low := 1e9
	for i in verts.size():
		var y := 0.0
		for k in per:
			var w := weights[i * per + k]
			if w > 0.001:
				var t := pose[bones[i * per + k]]
				var v := verts[i]
				y += w * (t.basis.x.y * v.x + t.basis.y.y * v.y + t.basis.z.y * v.z + t.origin.y)
		low = minf(low, y)
	return low


func run() -> void:
	var cat : AssetCatalog = load("res://game/assets/asset_catalog.tres")
	var only := Array(OS.get_environment("GROUND_ONLY").split(",", false))
	var out := {}
	for id : String in cat.entries:
		if !id.begins_with("character.") or (!only.is_empty() and !only.has(id.trim_prefix("character."))):
			continue
		var h := (load("res://game/characters/humanoid/humanoid_visual.tscn") as PackedScene).instantiate() as HumanoidVisual
		h.catalog_id = StringName(id)
		add_child(h)
		await frames(1)
		var sk := h.skeleton()
		if sk == null or h.animation_player == null:
			h.queue_free()
			continue
		var best : MeshInstance3D = null
		for mi : MeshInstance3D in h.model.find_children("*", "MeshInstance3D", true, false):
			if mi.skin and mi.mesh and (best == null or mi.mesh.surface_get_array_len(0) < best.mesh.surface_get_array_len(0)) and mi.mesh.surface_get_array_len(0) > 400:
				best = mi
		var a := best.mesh.surface_get_arrays(0)
		var verts : PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones : PackedInt32Array = a[Mesh.ARRAY_BONES]
		var weights : PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / verts.size()
		var row := {}
		for logical : String in h.entry().clips:
			var clip := h.clip_name(StringName(logical))
			if !h.animation_player.has_animation(clip) or row.has(logical):
				continue
			var len_ := h.animation_player.get_animation(clip).length
			var lows := []
			for i in 9:
				h.animation_player.play(clip, 0.0)
				h.animation_player.seek(len_ * minf(i / 8.0, 0.999), true)
				var pose : Array[Transform3D] = []
				for b in best.skin.get_bind_count():
					var bi := best.skin.get_bind_bone(b)
					if bi < 0:
						bi = sk.find_bone(best.skin.get_bind_name(b))
					pose.append(sk.global_transform * sk.get_bone_global_pose(bi) * best.skin.get_bind_pose(b))
				lows.append(lowest(verts, bones, weights, per, pose) - h.global_position.y)
			row[logical] = [lows.min(), lows.max(), lows[-1]]
		out[id.trim_prefix("character.")] = row
		var line := "GROUND %-16s" % id.trim_prefix("character.")
		for l : String in row:
			line += " %s %+.3f/%+.3f/%+.3f" % [l, row[l][0], row[l][1], row[l][2]]
		print(line)
		h.queue_free()
		await frames(1)
	var f := OS.get_environment("GROUND_OUT")
	if f != "":
		FileAccess.open(f, FileAccess.WRITE).store_string(JSON.stringify(out, " "))
	check(!out.is_empty(), "%d people looked at" % out.size())
