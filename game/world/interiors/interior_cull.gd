class_name InteriorCull
## WP-190 (D-258, KI-054): what stands inside a building (fixtures, goods, furniture, detail) is drawn only within
## [param distance] m: through a shop window from across Xinyi South it is a few pixels, but it cost a draw call
## a surface (the two stores and two interiors: 390 draw calls at Taipei 101's east plaza, 150 m away). The
## building's own walls ("Shell"), its signs (Label3D) and its lights are left alone.


## Sets the draw distance of every mesh below [param root] that is not part of a "Shell" (and not a Label3D).
## Returns how many it set.
static var enabled := true   # tools compare with it off


static func apply(root: Node, distance := 80.0) -> int:
	if !enabled:
		return 0
	var n := 0
	for c in root.get_children():
		if String(c.name) == "Shell":
			continue
		n += _cull(c, distance)
	return n


static func _cull(node: Node, distance: float) -> int:
	var n := 0
	if (node is MeshInstance3D or node is MultiMeshInstance3D) and !(node is Label3D):
		var g := node as GeometryInstance3D
		if !String(g.name).begins_with("Awning"):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # the sun does not reach it (0249, KI-078)
		if g.visibility_range_end <= 0.0 or g.visibility_range_end > distance:
			g.visibility_range_end = distance
			RangeFade.mark(g, 4.0)
			n += 1
	for c in node.get_children():
		if String(c.name) != "Shell":
			n += _cull(c, distance)
	return n
