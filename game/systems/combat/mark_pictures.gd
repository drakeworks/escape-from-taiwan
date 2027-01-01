class_name MarkPictures
extends Node
## WP-240: the pictures of every mark a fight leaves (bullet holes, blood, scorched ground) stay with the renderer as long as the region is there. Godot keeps
## the decals' pictures on one sheet and makes the whole sheet anew when one joins that no decal uses at the moment: the first shot, the first blood and every
## new fire held the picture for 60 ms.

var _keep : Array[RID] = []
var _pictures : Array[Texture2D] = []


func _ready() -> void:
	for what : StringName in ImpactFx.PICTURES:
		for k in (ImpactFx.PICTURES[what] as Array).size():
			_hold(ImpactFx.texture(what, k))
	_hold(load(ImpactFx.FX + "wet.png"), RenderingServer.DECAL_TEXTURE_ORM)
	_hold(FireArea.round_patch(FireArea.SCORCH))
	_hold(FireArea.round_patch(FireArea.EMBERS), RenderingServer.DECAL_TEXTURE_EMISSION)


func _hold(t: Texture2D, as_ := RenderingServer.DECAL_TEXTURE_ALBEDO) -> void:
	var d := RenderingServer.decal_create()
	RenderingServer.decal_set_texture(d, as_, t.get_rid())
	_keep.append(d)
	_pictures.append(t)


func count() -> int:
	return _keep.size()


func _exit_tree() -> void:
	for d in _keep:
		RenderingServer.free_rid(d)
	_keep.clear()
	_pictures.clear()
