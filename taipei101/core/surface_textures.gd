class_name SurfaceTextures
## Photo-textured materials (WP-132, D-094) from res://assets/Textures/<Id>/<Id>_<Color|NormalGL|Roughness>.jpg:
## CC0 ambientCG assets uploaded by the user, plus the generated 二丁掛 tiles (tools/textures/make_erdinggua.py).
## Materials use world-space triplanar mapping, so they tile the same on MeshKit geometry, primitives and
## imported meshes whatever their UVs; facades use district_facade.gdshader (grime per storey).

const DIR := "res://assets/Textures/"
const FACADE_SHADER := "res://taipei101/materials/district_facade.gdshader"


static func path(id: String, kind: String) -> String:
	return DIR + id + "/" + id + "_" + kind + ".jpg"


static func tex(id: String, kind: String) -> Texture2D:
	var p := path(id, kind)
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


## Triplanar StandardMaterial3D: one texture repeat per [param size] metres. [param tint] multiplies the
## colour map; [param rough] multiplies the roughness map (the weather lowers it for wet streets).
static func standard(id: String, size: float, tint := Color.WHITE, rough := 1.0, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = id
	m.albedo_color = tint
	m.albedo_texture = tex(id, "Color")
	var nrm := tex(id, "NormalGL")
	if nrm:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 1.0
	var r := tex(id, "Roughness")
	m.roughness = rough
	if r:
		m.roughness_texture = r
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 4.0
	m.uv1_scale = Vector3.ONE / size
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


## An even sheen instead of the photo's: [param rough] all over, its relief at [param relief] (WP-198: concrete ceilings
## shone like foil and terrazzo floors looked wet in patches under a lamp or a window).
static func even(m: StandardMaterial3D, rough: float, relief: float) -> StandardMaterial3D:
	m.roughness_texture = null
	m.roughness = rough
	m.normal_enabled = relief > 0.0 and m.normal_texture != null
	m.normal_scale = relief
	return m


## District facade: [param wall_id] tiled every [param size] m on walls, [param roof_id] on upward faces,
## water-streak grime from [param grime_id].
static func facade(wall_id: String, size: float, tint := Color.WHITE, grime_strength := 0.55, roof_id := "Concrete035",
		grime_id := "Leaking012C", rough_scale := 1.0, normal_strength := 1.0, wash := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.resource_name = wall_id
	m.shader = load(FACADE_SHADER)
	m.set_shader_parameter("wall_albedo", tex(wall_id, "Color"))
	m.set_shader_parameter("wall_normal", tex(wall_id, "NormalGL"))
	m.set_shader_parameter("wall_rough", tex(wall_id, "Roughness"))
	m.set_shader_parameter("roof_albedo", tex(roof_id, "Color"))
	m.set_shader_parameter("roof_normal", tex(roof_id, "NormalGL"))
	m.set_shader_parameter("grime", tex(grime_id, "Color"))
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("wall_size", size)
	m.set_shader_parameter("grime_strength", grime_strength)
	m.set_shader_parameter("rough_scale", rough_scale)
	m.set_shader_parameter("normal_strength", normal_strength)
	m.set_shader_parameter("wash", wash)
	return m


## Interior keys that take a texture: key -> [texture id, metres per repeat, tint].
const INTERIOR := {
	"plaster": ["Plaster001", 2.5, Color(1.0, 0.98, 0.94)],
	"plaster_dirty": ["Plaster007", 2.5, Color(0.92, 0.9, 0.85)],
	"concrete": ["Concrete034", 3.0, Color(0.74, 0.74, 0.72)],
	"terrazzo": ["Terrazzo001", 1.5, Color(0.9, 0.88, 0.84)],
	"tile": ["Tiles139", 1.6, Color(1.0, 1.0, 1.0)],
}
## Texture id -> [roughness, relief]: the surfaces given an even sheen (see even()).
const EVEN := {"Concrete034": [0.92, 0.45], "Concrete035": [0.92, 0.5], "Terrazzo001": [0.45, 0.0]}
static var _interior_cache := {}


## Replaces the flat interior materials that have a texture (WP-132). Shared between interiors.
static func upgrade_interior(mats: Dictionary) -> void:
	for k in INTERIOR:
		if !mats.has(k):
			continue
		if !_interior_cache.has(k):
			var spec : Array = INTERIOR[k]
			if !ResourceLoader.exists(path(String(spec[0]), "Color")):
				continue   # textures missing: keep the flat colour
			_interior_cache[k] = standard(String(spec[0]), float(spec[1]), spec[2])
			if EVEN.has(String(spec[0])):
				even(_interior_cache[k], EVEN[spec[0]][0], EVEN[spec[0]][1])
		mats[k] = _interior_cache[k]
