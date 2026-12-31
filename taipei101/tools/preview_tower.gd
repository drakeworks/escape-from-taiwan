extends Node3D
## Minimal preview: sky, sun, ground and the tower shell (used for stage-1 inspection).
func _ready() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -40, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 1500
	add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(3000, 3000)
	ground.mesh = pm
	ground.material_override = T101Materials.get_material("paving")
	add_child(ground)
	ground.visible = false
	var tower := T101TowerExterior.new()
	add_child(tower)
	print("TOWER STATS ", tower.stats)
	var podium := T101PodiumExterior.new()
	add_child(podium)
	var site := T101SiteBuilder.new()
	add_child(site)
	print("SITE STATS ", site.stats)
	var nb := T101NeighboursBuilder.new()
	add_child(nb)
	print("NEIGHBOURS ", nb.building_count)
