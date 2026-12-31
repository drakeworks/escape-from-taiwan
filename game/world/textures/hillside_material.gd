class_name HillsideMaterial
## WP-191 (D-259), WP-221, WP-225: the woods on the hills at a region's edge (tools/textures/make_hillside.py), 64 m a tile, and from near the floor of the woods
## (hill.gdshader). A mesh may colour its points (StreetKit.hillside: hollows darker, bamboo lighter), so that a whole slope is not one green.

const COLOR := "res://assets/Textures/Hillside/Hillside_Color.jpg"
const NORMAL := "res://assets/Textures/Hillside/Hillside_Normal.jpg"
const FLOOR := "res://assets/Textures/ForestFloor/ForestFloor_Color.jpg"
const FLOOR_NORMAL := "res://assets/Textures/ForestFloor/ForestFloor_Normal.jpg"

static var _mat : ShaderMaterial


static func make() -> ShaderMaterial:
	if _mat:
		return _mat
	_mat = StreetKit.follow(ShaderMaterial.new())
	_mat.shader = load("res://assets/street/walls/hill.gdshader")
	for t : Array in [["woods", COLOR], ["woods_relief", NORMAL], ["floor_", FLOOR], ["floor_relief", FLOOR_NORMAL]]:
		_mat.set_shader_parameter(t[0], load(t[1]))
	return _mat
