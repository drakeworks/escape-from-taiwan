class_name T101Materials
## Material library for the Taipei 101 level.
##
## Every material lives as a .tres file in res://taipei101/materials/ so it can be replaced with a
## hand-made or photo-textured material without touching code (keep the file name). Missing files are
## generated procedurally on first use (see [method generate_all], run by tools/t101_build_materials).

const DIR := "res://taipei101/materials/"

static var _cache : Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func get_material(name: String) -> Material:
	if _cache.has(name):
		return _cache[name]
	var path := DIR + name + ".tres"
	var mat : Material = null
	if ResourceLoader.exists(path):
		mat = load(path)
	if mat == null:
		mat = create(name)
	_cache[name] = mat
	return mat


## Applies the library to a MeshKit for every key it will use.
static func apply(kit: MeshKit, keys: Array) -> void:
	for k in keys:
		kit.set_material(k, get_material(k))


static func _noise_tex(freq: float, seed_: int, size := 256, seamless := true, as_normal := false, bump := 1.0) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.frequency = freq
	n.seed = seed_
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = size
	t.height = size
	t.seamless = seamless
	t.noise = n
	if as_normal:
		t.as_normal_map = true
		t.bump_strength = bump
	return t


static func _std(albedo: Color, rough: float, metal := 0.0, noise_freq := 0.0, noise_seed := 0, uv := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.roughness = rough
	m.metallic = metal
	if noise_freq > 0.0:
		m.albedo_color = Color.WHITE
		m.albedo_texture = _baked_noise(albedo, noise_freq, noise_seed)
		m.uv1_scale = Vector3(uv, uv, uv)
	return m


## Bakes a seamless colour-variation texture into an ImageTexture (no async generation, works in every
## renderer and is stored inside the .tres).
static func _baked_noise(albedo: Color, freq: float, seed_: int, size := 128) -> ImageTexture:
	var n := FastNoiseLite.new()
	n.frequency = freq
	n.seed = seed_
	n.fractal_octaves = 4
	var gray := n.get_seamless_image(size, size)
	var img := Image.create(size, size, true, Image.FORMAT_RGB8)
	var dark := albedo.darkened(0.14)
	var light := albedo.lightened(0.08)
	for y in size:
		for x in size:
			img.set_pixel(x, y, dark.lerp(light, gray.get_pixel(x, y).r))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Procedural definition of every named material (used when no .tres exists).
static func create(name: String) -> Material:
	match name:
		"facade_glass":
			var sm := ShaderMaterial.new()
			sm.shader = load(DIR + "t101_facade_glass.gdshader")
			return sm
		"facade_glass_top":
			var sm := ShaderMaterial.new()
			sm.shader = load(DIR + "t101_facade_glass.gdshader")
			sm.set_shader_parameter("lit_fraction", 0.0)
			return sm
		"spandrel":       return _std(Color(0.2, 0.29, 0.3), 0.32, 0.7)
		"frame_metal":    return _std(Color(0.62, 0.66, 0.68), 0.3, 0.85)
		"structure":      return _std(Color(0.55, 0.57, 0.58), 0.55, 0.4)
		"ornament_gold":  return _std(Color(0.93, 0.74, 0.35), 0.22, 1.0)
		"ornament_bronze": return _std(Color(0.55, 0.42, 0.28), 0.35, 0.9)
		"stone_beige":    return _std(Color(0.78, 0.72, 0.62), 0.6, 0.0, 0.05, 11, 0.5)
		"stone_grey":     return _std(Color(0.6, 0.6, 0.6), 0.65, 0.0, 0.05, 12, 0.5)
		"granite_dark":   return _std(Color(0.22, 0.22, 0.24), 0.35, 0.0, 0.3, 13, 0.5)
		"marble_floor":   return _std(Color(0.86, 0.82, 0.75), 0.12, 0.0, 0.08, 14, 0.25)
		# Photo textures (WP-132, D-094; CC0 ambientCG, uploaded by the user): see SurfaceTextures.
		"paving":         return SurfaceTextures.standard("PavingStones136", 1.6, Color(0.9, 0.88, 0.84))
		"paving_dark":    return SurfaceTextures.standard("PavingStones152", 1.4, Color(0.92, 0.9, 0.88))
		"asphalt":        return SurfaceTextures.standard("Road013A", 4.0, Color(0.95, 0.95, 0.95))
		"road_marking":   return _paint(Color(0.80, 0.79, 0.74))
		"road_marking_yellow": return _paint(Color(0.86, 0.64, 0.14))
		"curb":           return _std(Color(0.7, 0.7, 0.68), 0.7)
		"concrete":       return SurfaceTextures.even(SurfaceTextures.standard("Concrete034", 3.0, Color(0.68, 0.67, 0.65)), 0.92, 0.45)
		"concrete_dark":  return SurfaceTextures.even(SurfaceTextures.standard("Concrete035", 3.0, Color(0.78, 0.78, 0.76)), 0.92, 0.5)
		"parking_floor":  return SurfaceTextures.even(SurfaceTextures.standard("Concrete034", 4.0, Color(0.6, 0.6, 0.58)), 0.7, 0.2)   # WP-198: its noise picture looked like water
		"grass":          return _std(Color(0.28, 0.45, 0.18), 0.95, 0.0, 0.2, 21, 0.3)
		"soil":           return _std(Color(0.3, 0.22, 0.15), 0.95)
		"foliage":        return _std(Color(0.2, 0.42, 0.18), 0.85, 0.0, 0.3, 22, 1.0)
		"foliage_dark":   return _std(Color(0.12, 0.3, 0.12), 0.85)
		"bark":           return _std(Color(0.3, 0.22, 0.16), 0.9)
		"ceiling":        return _glow(_std(Color(0.92, 0.92, 0.9), 0.8), 0.18)   # E: stands in for bounce light
		"wall_plaster":   return _std(Color(0.88, 0.86, 0.82), 0.8)
		"wall_panel_wood": return _std(Color(0.52, 0.36, 0.22), 0.45, 0.0, 0.5, 23, 1.0)
		"carpet_grey":    return _std(Color(0.35, 0.36, 0.38), 0.95, 0.0, 0.8, 24, 2.0)
		"carpet_blue":    return _std(Color(0.18, 0.24, 0.36), 0.95, 0.0, 0.8, 25, 2.0)
		"wood_light":     return _std(Color(0.72, 0.56, 0.38), 0.5)
		"wood_dark":      return _std(Color(0.32, 0.2, 0.12), 0.45)
		"fabric_dark":    return _std(Color(0.2, 0.2, 0.22), 0.9)
		"fabric_red":     return _std(Color(0.55, 0.12, 0.12), 0.9)
		"leather_tan":    return _std(Color(0.55, 0.38, 0.24), 0.6)
		"chrome":         return _std(Color(0.85, 0.86, 0.88), 0.12, 1.0)
		"steel_brushed":  return SurfaceTextures.standard("Metal009", 1.0, Color(0.9, 0.9, 0.92), 0.8, 0.9)
		"black_metal":    return _std(Color(0.08, 0.08, 0.09), 0.45, 0.6)
		"white_paint":    return _std(Color(0.94, 0.94, 0.93), 0.6)
		"yellow_paint":   return _std(Color(0.95, 0.75, 0.1), 0.6)
		"rubber":         return _std(Color(0.05, 0.05, 0.05), 0.9)
		"neighbour_glass_blue": return _city(Color(0.22, 0.32, 0.42), 0.7, 0.15, Vector2(0.9, 0.78))
		"neighbour_glass_silver": return _city(Color(0.55, 0.6, 0.64), 0.7, 0.15, Vector2(0.9, 0.78))
		"neighbour_glass_green": return _city(Color(0.2, 0.36, 0.32), 0.7, 0.15, Vector2(0.9, 0.78))
		"neighbour_stone": return _city(Color(0.56, 0.53, 0.48), 0.0, 0.7, Vector2(0.55, 0.5))
		"neighbour_concrete": return _city(Color(0.46, 0.46, 0.45), 0.0, 0.8, Vector2(0.62, 0.55))
		"neighbour_tile_red": return _std(Color(0.55, 0.24, 0.18), 0.7)
		"glass_clear":    return _glass_clear()
		"water":          return _water()
		"emissive_warm":  return _emissive(Color(1.0, 0.85, 0.6), 2.5)
		"emissive_cool":  return _emissive(Color(0.85, 0.92, 1.0), 2.5)
		"screen":
			var m := _emissive(Color(0.22, 0.32, 0.46), 0.9)
			m.albedo_color = Color(0.04, 0.05, 0.07)
			m.roughness = 0.15
			return m
		"emissive_white": return _emissive(Color(1, 1, 1), 3.0)
		"emissive_sign_red": return _emissive(Color(1.0, 0.25, 0.2), 3.0)
		"emissive_sign_green": return _emissive(Color(0.2, 1.0, 0.45), 3.0)
		"emissive_sign_blue": return _emissive(Color(0.3, 0.6, 1.0), 3.0)
		"emissive_amber": return _emissive(Color(1.0, 0.6, 0.1), 3.0)
		"facade_light":   return _emissive(Color(1.0, 0.95, 0.8), 0.0)  # driven by T101Lighting at night
		"car_paint_white": return _std(Color(0.9, 0.9, 0.9), 0.25, 0.4)
		"car_paint_yellow": return _std(Color(0.95, 0.75, 0.05), 0.25, 0.4)
		"car_paint_red":  return _std(Color(0.6, 0.06, 0.06), 0.25, 0.4)
		"car_paint_blue": return _std(Color(0.08, 0.18, 0.45), 0.25, 0.4)
		"car_paint_black": return _std(Color(0.05, 0.05, 0.06), 0.25, 0.4)
		"car_paint_silver": return _std(Color(0.6, 0.62, 0.64), 0.25, 0.6)
		"car_glass":      return _std(Color(0.06, 0.08, 0.1), 0.1, 0.5)
		"skin_neutral":   return _std(Color(0.7, 0.62, 0.55), 0.7)
		"cloth_mid":      return _std(Color(0.3, 0.33, 0.4), 0.9)
		# Xinyi South facades and street materials (WP-132, D-094).
		# Normal strength kept low: fine grout lines and plaster bumps shimmer at a distance otherwise.
		"xs_tile_red":    return SurfaceTextures.facade("ErDingGua_Red", 1.14, Color.WHITE, 0.55, "Concrete035", "Leaking012C", 1.0, 0.4)
		"xs_tile_cream":  return SurfaceTextures.facade("ErDingGua_Cream", 1.14, Color.WHITE, 0.55, "Concrete035", "Leaking012C", 1.0, 0.35)
		"xs_mosaic":      return SurfaceTextures.facade("Tiles019", 1.0, Color.WHITE, 0.45, "Concrete035", "Leaking012C", 1.0, 0.5, 0.4)
		"xs_plaster":     return SurfaceTextures.facade("Plaster001", 2.5, Color(0.96, 0.94, 0.9), 0.7, "Concrete035", "Leaking012C", 1.0, 0.2)
		"corrugated_red": return SurfaceTextures.standard("CorrugatedSteel002", 2.0, Color.WHITE, 1.0, 0.4)
		"corrugated_blue": return SurfaceTextures.standard("CorrugatedSteel007A", 2.0, Color.WHITE, 1.0, 0.4)
		"corrugated_grey": return SurfaceTextures.standard("CorrugatedSteel005", 2.0, Color.WHITE, 1.0, 0.6)
		"terrazzo":       return SurfaceTextures.even(SurfaceTextures.standard("Terrazzo001", 1.5, Color(0.9, 0.88, 0.84)), 0.45, 0.0)
		"arcade_tiles":   return SurfaceTextures.standard("Tiles139", 1.6)
	push_warning("T101Materials: unknown material '%s', using grey." % name)
	return _std(Color(0.5, 0.5, 0.5), 0.8)


## Generic city facade with a window grid that lights up at night (t101_city_facade.gdshader).
static func _city(c: Color, metal: float, rough: float, win: Vector2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + "t101_city_facade.gdshader")
	m.set_shader_parameter("base_color", c)
	m.set_shader_parameter("base_metallic", metal)
	m.set_shader_parameter("base_roughness", rough)
	m.set_shader_parameter("window_size", win)
	return m


static func _glass_simple(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.8
	m.roughness = 0.1
	return m


static func _glass_clear() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(DIR + "t101_glass_clear.gdshader")
	return m


static func _water() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.12, 0.25, 0.3)
	m.metallic = 0.6
	m.roughness = 0.05
	m.normal_enabled = true
	m.normal_texture = _noise_tex(0.05, 31, 256, true, true, 4.0)
	m.uv1_scale = Vector3(0.3, 0.3, 0.3)
	return m


## Adds a faint self-illumination (interior ceilings would otherwise rely on GI the renderer doesn't run).
static func _glow(m: StandardMaterial3D, energy: float) -> StandardMaterial3D:
	m.emission_enabled = true
	m.emission = Color(1.0, 0.98, 0.94)
	m.emission_energy_multiplier = energy
	return m


## Paint on a road, worn and dirty (WP-229).
static func _paint(c: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/street/walls/road_paint.gdshader")
	m.set_shader_parameter("grime", load("res://assets/street/walls/grime.png"))
	m.set_shader_parameter("paint", c)
	return m


static func _emissive(c: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


const ALL := ["facade_glass", "facade_glass_top", "spandrel", "frame_metal", "structure", "ornament_gold",
	"ornament_bronze", "stone_beige", "stone_grey", "granite_dark", "marble_floor", "paving", "paving_dark",
	"asphalt", "road_marking", "road_marking_yellow", "curb", "concrete", "concrete_dark", "parking_floor",
	"grass", "soil", "foliage", "foliage_dark", "bark", "ceiling", "wall_plaster", "wall_panel_wood",
	"carpet_grey", "carpet_blue", "wood_light", "wood_dark", "fabric_dark", "fabric_red", "leather_tan",
	"chrome", "steel_brushed", "black_metal", "white_paint", "yellow_paint", "rubber",
	"neighbour_glass_blue", "neighbour_glass_silver", "neighbour_glass_green", "neighbour_stone",
	"neighbour_concrete", "neighbour_tile_red", "glass_clear", "water", "emissive_warm", "emissive_cool", "screen",
	"emissive_white", "emissive_sign_red", "emissive_sign_green", "emissive_sign_blue", "emissive_amber",
	"facade_light", "car_paint_white", "car_paint_yellow", "car_paint_red", "car_paint_blue",
	"car_paint_black", "car_paint_silver", "car_glass", "skin_neutral", "cloth_mid",
	"xs_tile_red", "xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red", "corrugated_blue", "corrugated_grey",
	"terrazzo", "arcade_tiles"]
## Keys whose definition became a photo texture in WP-132 (their old .tres files were regenerated).
const TEXTURED := ["paving", "paving_dark", "asphalt", "concrete", "concrete_dark", "steel_brushed", "xs_tile_red",
	"xs_tile_cream", "xs_mosaic", "xs_plaster", "corrugated_red", "corrugated_blue", "corrugated_grey", "terrazzo", "arcade_tiles", "parking_floor"]


## Writes every material to DIR as .tres (skips files that already exist unless [param overwrite]).
static func generate_all(overwrite := false) -> int:
	var written := 0
	for name in ALL:
		var path : String = DIR + name + ".tres"
		if !overwrite and FileAccess.file_exists(path):
			continue
		var m := create(name)
		if ResourceSaver.save(m, path) == OK:
			written += 1
	_cache.clear()
	return written
