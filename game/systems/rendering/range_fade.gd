class_name RangeFade
## WP-190 (D-258): objects with a draw distance fade out over its last metres instead of popping, on the High
## graphics level only (a fading object is drawn in the transparent pass for those metres; Low and Medium keep
## the cheaper pop). Marked objects join the group "range_fade"; GraphicsQuality switches them when the level
## changes. Never measured on a GPU here (KI-004): the owner's Mac run judges the cost.

const GROUP := &"range_fade"
## Off (WP-193, KI-062): on High, objects fading by themselves (FADE_SELF) were not drawn at all on the software
## renderer while their shadows still were: the street trees and lamps vanished from Taipei's outer sidewalks
## (a probe: trees at Medium and Low, none at High), and a minimal scene showed a fading MultiMesh with a begin
## distance never drawn in range. Until a real GPU shows the fade working (the owner's Mac capture), every
## level keeps the plain pop. Set true to try it.
static var enabled := false


## Marks [param g] (a mesh or MultiMesh with a draw distance) to fade over [param margin] m. Its margins are set
## only while fading (with fade off, a margin is hysteresis: which copy shows would depend on where the camera was).
static func mark(g: GeometryInstance3D, margin := 8.0) -> void:
	if g == null or g.visibility_range_end <= 0.0 or g.visibility_range_end_margin > 0.0:
		return   # nothing to fade, or margins of its own (the tower's hysteresis)
	g.set_meta(&"range_fade_margin", margin)
	g.add_to_group(GROUP)
	apply_to(g, _high(g))


static func apply_to(g: GeometryInstance3D, high: bool) -> void:
	high = high and enabled
	var m : float = g.get_meta(&"range_fade_margin", 8.0) if high else 0.0
	g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if high else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	g.visibility_range_end_margin = m
	if g.visibility_range_begin > 0.0:
		g.visibility_range_begin_margin = m


static func apply_all(tree: SceneTree, high: bool) -> void:
	for n in tree.get_nodes_in_group(GROUP):
		apply_to(n as GeometryInstance3D, high)


static var _is_high := false   # as the main thread last found it: Taipei 101's floors are built on another, which may not ask the tree

static func _high(g: Node) -> bool:
	if OS.get_thread_caller_id() != OS.get_main_thread_id():
		return _is_high
	var tree := g.get_tree() if g.is_inside_tree() else Engine.get_main_loop() as SceneTree
	var gq := tree.root.get_node_or_null(^"GraphicsQuality") if tree else null
	_is_high = gq != null and gq.level == &"high"
	return _is_high
