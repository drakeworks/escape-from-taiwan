class_name ShaderWarmup
extends Node
## Shader warm-up (WP-139). Godot 4.2 compiles a material's shader the first time something with it is
## drawn, which stalls that frame (a visible hitch when a new street, shop or Taipei 101 storey comes into
## view). At region start this draws every material once, on a tiny quad just in front of the camera,
## behind a full-screen cover, so the compiling happens during loading instead of during play.
##
## Materials come from the whole scene tree (hidden nodes too: pooled infected, closed interiors) and from
## [member extra] (materials of things that are built later, such as the Taipei 101 storeys).

signal finished(count: int)

## Materials to warm besides those found in the tree.
var extra : Array[Material] = []
## Frames to keep the quads on screen (the compile happens in the first).
@export var hold_frames := 3
## Number of distinct materials drawn (set when done).
var count := 0

var _cover : CanvasLayer
## Whole things drawn with them, for what the quad cannot show (a shape's own kind of points makes another compile).
var things : Array[Node3D] = []


## The warm-up every region ends its loading with (WP-240; it was Taipei's alone: whoever loaded a save elsewhere met each halt in play): what is in its tree,
## and what a fight, a fire, a throw or a power brings later. [param more]: the region's own.
static func begin(region: Node, more: Array[Material] = []) -> ShaderWarmup:
	var marks := MarkPictures.new()
	marks.name = "MarkPictures"
	region.add_child(marks)
	var w := ShaderWarmup.new()
	w.name = "ShaderWarmup"
	w.extra.append_array(more)
	w.extra.append_array(ImpactFx.materials())   # the first shot must not stall (WP-206)
	w.extra.append_array(GunFx.materials())
	w.extra.append_array(FireArea.materials())
	w.things.append(BeehiveRack.new())
	region.add_child(w)
	return w


## True while the cover is up (the region is still being prepared).
static func covered(tree: SceneTree) -> bool:
	return tree.get_first_node_in_group(&"shader_warmup") != null


func _ready() -> void:
	add_to_group(&"shader_warmup")
	_cover = CanvasLayer.new()
	_cover.layer = 120
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.025)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.add_child(bg)
	var label := Label.new()
	label.text = "Preparing the city…"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_preset(Control.PRESET_CENTER)
	label.add_theme_color_override(&"font_color", Color(0.75, 0.75, 0.78))
	_cover.add_child(label)
	add_child(_cover)
	_run.call_deferred()


## Every distinct material under [param root] (meshes, multimeshes, particles), hidden nodes included.
static func collect(root: Node, into: Dictionary = {}) -> Dictionary:
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		_add(into, g.material_override)
		_add(into, g.material_overlay)
		var mesh : Mesh = null
		if g is MeshInstance3D:
			var mi := g as MeshInstance3D
			mesh = mi.mesh
			if mesh:
				for i in mesh.get_surface_count():
					_add(into, mi.get_surface_override_material(i))
		elif g is MultiMeshInstance3D:
			var mm := (g as MultiMeshInstance3D).multimesh
			mesh = mm.mesh if mm else null
		elif g is GPUParticles3D:
			var gp := g as GPUParticles3D
			for i in gp.draw_passes:
				var dp := gp.get_draw_pass_mesh(i)
				if dp:
					for s in dp.get_surface_count():
						_add(into, dp.surface_get_material(s))
		elif g is CPUParticles3D:
			mesh = (g as CPUParticles3D).mesh
		if mesh:
			for i in mesh.get_surface_count():
				_add(into, mesh.surface_get_material(i))
	return into


static func _add(into: Dictionary, m: Material) -> void:
	while m:
		into[m.get_instance_id()] = m
		m = m.next_pass


func _run() -> void:
	var mats := collect(get_parent())
	for t in things:
		collect(t, mats)
	for m in extra:
		_add(mats, m)
	count = mats.size()
	var cam := get_viewport().get_camera_3d()
	var holder := Node3D.new()
	holder.name = "WarmupQuads"
	add_child(holder)
	if cam:
		holder.global_transform = cam.global_transform
	var quad := QuadMesh.new()
	quad.size = Vector2(0.004, 0.004)
	var cols := 32
	var i := 0
	for m in mats.values():
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = m
		# A 32-wide grid 0.4 m in front of the camera: all of it inside the view, so every quad is drawn.
		mi.position = Vector3((i % cols - cols * 0.5) * 0.006, floorf(float(i) / cols) * 0.006 - 0.05, -0.4)
		holder.add_child(mi)
		i += 1
	for t in things:
		holder.add_child(t)
		t.position = Vector3(0, -0.6, -4.0)
	for f in hold_frames:
		await get_tree().process_frame
	holder.queue_free()
	FootstepSurfaces.prepare(get_tree())   # (WP-241) the first footstep must not wait for it
	await get_tree().process_frame
	_cover.queue_free()
	finished.emit(count)
	queue_free()
