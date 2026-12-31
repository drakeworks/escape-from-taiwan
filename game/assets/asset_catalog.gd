class_name AssetCatalog
extends Resource
## Swappable asset catalog (WP-004, D-010, D-041). Gameplay never loads a model path directly: it asks
## for a logical ID ("character.infected_base", "weapon.baseball_bat") through a wrapper
## ([CatalogVisual], [HumanoidVisual]). Replacing a model = changing one entry here.
## Entry fields:
## - path: scene/model path. Missing or unloadable → a primitive placeholder (never breaks a scene).
## - kind: "character", "arms", "weapon" or "prop" (decides the placeholder and the checks).
## - scale: uniform scale applied to the model (KayKit characters are 2.17 m tall → 1.75 m).
## - sockets: socket name → bone name (characters) or node name (other models). Stable socket names:
##   hand_r, hand_l, head (characters, arms), grip, tip (weapons), muzzle (ranged weapons).
## - clips: logical clip → clip name in the model's AnimationPlayer (characters).
## - clip_choices: logical clip → some clips; each body takes one of them by chance instead of the one in clips (KI-088).
## - hide: mesh node names to hide (props baked into a pack's characters).
## - license: key in assets/LICENSES.md.
## - yaw_deg: turns the model so the wrapper's forward is -Z (Godot convention; glTF characters face +Z).
## - anims: a scene whose AnimationPlayer holds the clips, shared by every model on that skeleton (WP-168: the people's
##   models carry none of their own).
## - held: something in a hand: {path, socket, pos, rot (degrees), scale, name, muzzle (in its own measure)}.
## - clip_speeds: ground speed (m/s) the walk/run clips are authored for (characters, WP-006: playback
##   speed is matched to the real speed to limit foot sliding).

const PATH := "res://game/assets/asset_catalog.tres"
const KINDS := ["character", "arms", "weapon", "prop"]
## Logical clips every character must map (WP-004 scope; crouch and crawl are optional).
const REQUIRED_CLIPS := [&"idle", &"walk", &"run", &"attack_1", &"attack_2", &"hit", &"death_1", &"death_2", &"stagger"]
## Logical clips that loop.
const LOOPING_CLIPS := [&"idle", &"walk", &"run", &"crouch", &"crouch_walk", &"air", &"crawl", &"shamble", &"idle_combat", &"sit", &"talk", &"fold", &"phone", &"kneel", &"aim", &"aim_walk"]
const PLACEHOLDER_META := &"asset_placeholder"

@export var entries : Dictionary = {}

static var _shared : AssetCatalog
static var _clip_libs := {}   # anims path -> AnimationLibrary


static func shared() -> AssetCatalog:
	if _shared == null:
		_shared = load(PATH) as AssetCatalog
	return _shared


static func entry(id: StringName) -> Dictionary:
	var c := shared()
	return c.entries.get(String(id), {}) if c else {}


static func has_id(id: StringName) -> bool:
	return !entry(id).is_empty()


## A new instance of [param id]'s model (scaled), or a placeholder (meta [constant PLACEHOLDER_META]).
## [param fallback_kind] picks the placeholder when the ID itself is unknown.
static func instantiate(id: StringName, fallback_kind := "prop") -> Node3D:
	var e := entry(id)
	var kind : String = e.get("kind", fallback_kind)
	var node : Node3D = null
	var path : String = e.get("path", "")
	if path != "" and ResourceLoader.exists(path):
		var res = load(path)
		if res is PackedScene:
			node = (res as PackedScene).instantiate() as Node3D
	if node == null:
		if !e.is_empty():
			push_warning("AssetCatalog: '%s' (%s) not loadable, using a placeholder" % [id, path])
		node = make_placeholder(kind)
	else:
		for n in e.get("hide", []):
			var m := node.find_child(n, true, false) as Node3D
			if m:
				m.visible = false
		replace_bone_attachments(node)
		if String(e.get("anims", "")) != "":
			_add_clips(node, e.anims)
	node.scale = Vector3.ONE * float(e.get("scale", 1.0))
	node.rotation.y = deg_to_rad(float(e.get("yaw_deg", 0.0)))
	node.name = String(id).replace(".", "_")
	return node


## Gives [param node] an AnimationPlayer with the clips of the scene at [param path] (loaded once, shared).
static func _add_clips(node: Node3D, path: String) -> void:
	if !_clip_libs.has(path):
		var scene := load(path) as PackedScene          # (kept until its copy is gone: KI-099)
		var src := scene.instantiate()
		var from := src.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		_clip_libs[path] = from.get_animation_library(&"")
		src.free()
	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	node.add_child(ap)
	ap.add_animation_library(&"", _clip_libs[path])


## WP-175 (KI-048): the imported characters carry their props (weapons, hats, capes) under BoneAttachment3D
## nodes, which log engine errors with Godot 4.2.2's release templates. Each becomes a BoneFollow follower
## with the same name, visibility and children.
static func replace_bone_attachments(root: Node) -> int:
	var n := 0
	for ba in root.find_children("*", "BoneAttachment3D", true, false):
		var sk := ba.get_parent() as Skeleton3D   # glTF puts them directly under the skeleton
		if sk == null or (ba as BoneAttachment3D).use_external_skeleton:
			continue
		var f := BoneFollow.attach(sk, (ba as BoneAttachment3D).bone_name, String(ba.name) + "_follow")
		if f == null:
			continue
		f.visible = (ba as Node3D).visible
		f.owner = ba.owner   # so the props moved under it keep a consistent owner
		for c in ba.get_children():
			var o : Node = c.owner
			c.owner = null   # moved without an owner, then given it back (Godot warns otherwise)
			ba.remove_child(c)
			f.add_child(c)
			c.owner = o
		var nm := ba.name
		sk.remove_child(ba)
		ba.free()
		f.name = nm
		n += 1
	return n


## Primitive placeholder with the kind's sockets as Marker3D children.
static func make_placeholder(kind: String) -> Node3D:
	var root := Node3D.new()
	root.set_meta(PLACEHOLDER_META, true)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.3, 0.8)
	var add := func(mesh: Mesh, pos: Vector3) -> void:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = pos
		root.add_child(mi)
	var marker := func(n: String, pos: Vector3) -> void:
		var m := Marker3D.new()
		m.name = n
		m.position = pos
		root.add_child(m)
	match kind:
		"character":
			var body := CapsuleMesh.new()
			body.radius = 0.25
			body.height = 1.45
			add.call(body, Vector3(0, 0.725, 0))
			var head := SphereMesh.new()
			head.radius = 0.15
			head.height = 0.3
			add.call(head, Vector3(0, 1.6, 0))
			marker.call("head", Vector3(0, 1.6, 0))
			marker.call("hand_r", Vector3(-0.3, 0.9, 0.1))
			marker.call("hand_l", Vector3(0.3, 0.9, 0.1))
		"arms":
			for s in [-1.0, 1.0]:
				var arm := CapsuleMesh.new()
				arm.radius = 0.045
				arm.height = 0.45
				add.call(arm, Vector3(0.2 * s, -0.25, -0.25))
			marker.call("hand_r", Vector3(0.2, -0.22, -0.5))
			marker.call("hand_l", Vector3(-0.2, -0.22, -0.5))
		"weapon":
			var b := BoxMesh.new()
			b.size = Vector3(0.05, 0.05, 0.8)
			add.call(b, Vector3(0, 0, -0.3))
			marker.call("grip", Vector3.ZERO)
			marker.call("tip", Vector3(0, 0, -0.7))
		_:
			var b2 := BoxMesh.new()
			b2.size = Vector3(0.3, 0.3, 0.3)
			add.call(b2, Vector3(0, 0.15, 0))
	return root


## Static checks of the data (paths exist, kinds, required sockets and clips are mapped). Returns errors.
func validate() -> Array[String]:
	var errs : Array[String] = []
	for id in entries:
		var e : Dictionary = entries[id]
		var kind : String = e.get("kind", "")
		if !KINDS.has(kind):
			errs.append("%s: unknown kind '%s'" % [id, kind])
		var path : String = e.get("path", "")
		if path == "" or !ResourceLoader.exists(path):
			errs.append("%s: missing model %s" % [id, path])
		if String(e.get("license", "")) == "":
			errs.append("%s: no licence key" % id)
		var sockets : Dictionary = e.get("sockets", {})
		var need : Array = {"character": ["hand_r", "hand_l", "head"], "arms": ["hand_r", "hand_l"], "weapon": ["grip", "tip"]}.get(kind, [])
		for s in need:
			if !sockets.has(s):
				errs.append("%s: socket %s not mapped" % [id, s])
		if kind == "character":
			var clips : Dictionary = e.get("clips", {})
			for c in REQUIRED_CLIPS:
				if !clips.has(String(c)):
					errs.append("%s: clip %s not mapped" % [id, c])
	return errs
