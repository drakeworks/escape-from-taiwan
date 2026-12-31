# Scene audit (WP-193 stage 1)

Generated 2026-12-23T14:25:50 by `tools/qa/visual/scene_audit.gd`. Allowed findings matched an entry in `scene_audit_allow.json` (reason given) and are listed in report.json under `allowed`.

Self-test: **PASS** (34/34 expectations, renderer X11, MultiMesh readable true).

## Findings per category (allowed in brackets)

| region | floating | buried | overlap | coplanar | inverted | texel_density | invisible_collision | missing_material |
|---|---|---|---|---|---|---|---|---|
| taipei | 9 (0) | 10 (50) | 392 (6) | 82 (11) | 18 (0) | 47 (24) | 2 (64) | 14 (0) |
| songshan | 3 (0) | 1 (0) | 0 (0) | 9 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) |
| keelung | 1 (0) | 0 (0) | 0 (5) | 8 (0) | 0 (0) | 9 (16) | 1 (0) | 0 (0) |
| tamsui | 1 (0) | 0 (0) | 0 (2) | 7 (0) | 0 (0) | 5 (8) | 0 (0) | 0 (0) |
| new_taipei | 2 (0) | 0 (0) | 0 (1) | 22 (0) | 0 (0) | 8 (8) | 0 (0) | 0 (0) |

## What was examined

### taipei

Renderer `X11`, MultiMesh readable: true. Timings (ms): {"collect":404,"coplanar":49359,"floating_buried":4339,"inverted":61,"invisible_collision":1448,"missing_material":38,"overlap":156,"texel_density":51,"units":122}.

- settled after 4207 ms at 12546 nodes
- Taipei 101 floor streamer: loaded at street level ["T:1", "P:1"]; audited ["T:1", "P:1", "P:-1", "P:2", "P:3", "P:4", "P:5", "T:-1", "T:2", "T:3", "T:4", "T:5", "T:35", "T:89", "T:91", "K:-2", "K:-3"]

| count | value |
|---|---|
| buried_skipped_flat_vertical (posters, bands on walls) | 105 |
| buried_skipped_taller_than_3m (spans floors: escalators, shells) | 2897 |
| collision_shapes_indexed | 9195 |
| coplanar_axis_faces_examined | 3192886 |
| coplanar_hidden_area_m2 (contact faces against an opposite surface) | 40562.25 |
| coplanar_overlapping_node_pairs | 202 |
| coplanar_plane_groups_compared | 94857 |
| coplanar_skipped_unseen (faces a solid, or faces down onto nothing) | 51 |
| far_lod_skipped | 399 |
| floating_skipped_attached_to_wall | 8184 |
| floating_skipped_hung_from_above | 89 |
| floating_skipped_rests_on_mesh_without_collider | 282 |
| floating_skipped_touches_other_mesh | 182 |
| inverted_meshes_examined | 530 |
| inverted_mirrored_nodes_ok (Godot flips culling for mirrored nodes) | 6 |
| inverted_triangles_sampled | 149322 |
| invisible_shapes_examined | 9185 |
| invisible_shapes_not_blocking_player | 6 |
| label3d_examined | 627 |
| large_meshes_not_props | 1288 |
| material_surfaces_examined | 3937 |
| material_textures_examined | 805 |
| mesh_instances_examined | 843 |
| meshes_empty_skipped | 4 |
| meshes_hidden_skipped | 136 |
| multimesh_instances_examined | 22426 |
| multimesh_nodes_examined | 1248 |
| overlap_box_only_no_triangle_contact | 224 |
| overlap_pairs_tested | 1268 |
| overlap_solid_units | 6343 |
| player_collision_mask | 43 |
| prop_units_meshinstance | 452 |
| prop_units_multimesh | 21204 |
| rays_cast | 157822 |
| skipped_subtrees (characters, player, UI, weather; see allow file) | 19 |
| support_units_checked | 21656 |
| texel_region_median_px_per_m (area-weighted) | 38.4 |
| texel_surfaces_examined | 183 |
| texel_triplanar_skipped | 805 |

### songshan

Renderer `X11`, MultiMesh readable: true. Timings (ms): {"collect":10,"coplanar":185,"floating_buried":72,"inverted":2,"invisible_collision":16,"missing_material":2,"overlap":1,"texel_density":1,"units":1}.

- settled after 2850 ms at 1473 nodes
- no streamer: the whole region is instanced at once

| count | value |
|---|---|
| buried_skipped_taller_than_3m (spans floors: escalators, shells) | 2 |
| collision_shapes_indexed | 66 |
| coplanar_axis_faces_examined | 18507 |
| coplanar_hidden_area_m2 (contact faces against an opposite surface) | 2271.94 |
| coplanar_overlapping_node_pairs | 12 |
| coplanar_plane_groups_compared | 564 |
| far_lod_skipped | 15 |
| inverted_meshes_examined | 37 |
| inverted_triangles_sampled | 9492 |
| invisible_shapes_examined | 66 |
| label3d_examined | 34 |
| large_meshes_not_props | 7 |
| material_surfaces_examined | 203 |
| material_textures_examined | 26 |
| mesh_instances_examined | 38 |
| multimesh_instances_examined | 240 |
| multimesh_nodes_examined | 37 |
| overlap_pairs_tested | 1 |
| overlap_solid_units | 60 |
| player_collision_mask | 11 |
| prop_units_meshinstance | 18 |
| prop_units_multimesh | 240 |
| rays_cast | 1506 |
| skipped_subtrees (characters, player, UI, weather; see allow file) | 5 |
| support_units_checked | 258 |
| texel_region_median_px_per_m (area-weighted) | 38.4 |
| texel_surfaces_examined | 2 |
| texel_triplanar_skipped | 12 |

### keelung

Renderer `X11`, MultiMesh readable: true. Timings (ms): {"collect":28,"coplanar":478,"floating_buried":328,"inverted":7,"invisible_collision":23,"missing_material":4,"overlap":6,"texel_density":4,"units":7}.

- settled after 2900 ms at 2011 nodes
- no streamer: the whole region is instanced at once

| count | value |
|---|---|
| buried_skipped_flat_vertical (posters, bands on walls) | 13 |
| buried_skipped_taller_than_3m (spans floors: escalators, shells) | 3 |
| collision_shapes_indexed | 126 |
| coplanar_axis_faces_examined | 43462 |
| coplanar_hidden_area_m2 (contact faces against an opposite surface) | 1732.75 |
| coplanar_overlapping_node_pairs | 44 |
| coplanar_plane_groups_compared | 1087 |
| coplanar_skipped_unseen (faces a solid, or faces down onto nothing) | 3 |
| far_lod_skipped | 11 |
| floating_skipped_attached_to_wall | 51 |
| floating_skipped_rests_on_mesh_without_collider | 159 |
| floating_skipped_touches_other_mesh | 108 |
| inverted_meshes_examined | 89 |
| inverted_mirrored_nodes_ok (Godot flips culling for mirrored nodes) | 4 |
| inverted_triangles_sampled | 28274 |
| invisible_shapes_examined | 120 |
| invisible_shapes_not_blocking_player | 4 |
| label3d_examined | 95 |
| large_meshes_not_props | 6 |
| material_surfaces_examined | 374 |
| material_textures_examined | 110 |
| mesh_instances_examined | 119 |
| meshes_empty_skipped | 1 |
| meshes_hidden_skipped | 6 |
| multimesh_instances_examined | 661 |
| multimesh_nodes_examined | 40 |
| overlap_box_only_no_triangle_contact | 26 |
| overlap_pairs_tested | 33 |
| overlap_solid_units | 85 |
| player_collision_mask | 11 |
| prop_units_meshinstance | 75 |
| prop_units_multimesh | 661 |
| rays_cast | 5825 |
| skipped_subtrees (characters, player, UI, weather; see allow file) | 7 |
| support_units_checked | 736 |
| texel_region_median_px_per_m (area-weighted) | 64 |
| texel_surfaces_examined | 34 |
| texel_triplanar_skipped | 39 |

### tamsui

Renderer `X11`, MultiMesh readable: true. Timings (ms): {"collect":14,"coplanar":367,"floating_buried":204,"inverted":5,"invisible_collision":12,"missing_material":2,"overlap":4,"texel_density":2,"units":2}.

- settled after 2949 ms at 1660 nodes
- no streamer: the whole region is instanced at once

| count | value |
|---|---|
| buried_skipped_flat_vertical (posters, bands on walls) | 9 |
| buried_skipped_taller_than_3m (spans floors: escalators, shells) | 3 |
| collision_shapes_indexed | 82 |
| coplanar_axis_faces_examined | 45577 |
| coplanar_hidden_area_m2 (contact faces against an opposite surface) | 628.2 |
| coplanar_overlapping_node_pairs | 13 |
| coplanar_plane_groups_compared | 1343 |
| coplanar_skipped_unseen (faces a solid, or faces down onto nothing) | 1 |
| far_lod_skipped | 3 |
| floating_skipped_attached_to_wall | 30 |
| floating_skipped_rests_on_mesh_without_collider | 82 |
| floating_skipped_touches_other_mesh | 52 |
| inverted_meshes_examined | 62 |
| inverted_mirrored_nodes_ok (Godot flips culling for mirrored nodes) | 4 |
| inverted_triangles_sampled | 19828 |
| invisible_shapes_examined | 77 |
| invisible_shapes_not_blocking_player | 2 |
| label3d_examined | 48 |
| large_meshes_not_props | 6 |
| material_surfaces_examined | 272 |
| material_textures_examined | 43 |
| mesh_instances_examined | 73 |
| meshes_empty_skipped | 1 |
| meshes_hidden_skipped | 3 |
| multimesh_instances_examined | 371 |
| multimesh_nodes_examined | 26 |
| overlap_box_only_no_triangle_contact | 19 |
| overlap_pairs_tested | 21 |
| overlap_solid_units | 58 |
| player_collision_mask | 11 |
| prop_units_meshinstance | 42 |
| prop_units_multimesh | 371 |
| rays_cast | 3227 |
| skipped_subtrees (characters, player, UI, weather; see allow file) | 6 |
| support_units_checked | 413 |
| texel_region_median_px_per_m (area-weighted) | 64 |
| texel_surfaces_examined | 18 |
| texel_triplanar_skipped | 13 |

### new_taipei

Renderer `X11`, MultiMesh readable: true. Timings (ms): {"collect":33,"coplanar":1574,"floating_buried":452,"inverted":12,"invisible_collision":16,"missing_material":4,"overlap":1,"texel_density":3,"units":7}.

- settled after 2965 ms at 2055 nodes
- no streamer: the whole region is instanced at once

| count | value |
|---|---|
| buried_skipped_flat_vertical (posters, bands on walls) | 9 |
| buried_skipped_taller_than_3m (spans floors: escalators, shells) | 4 |
| collision_shapes_indexed | 145 |
| coplanar_axis_faces_examined | 121815 |
| coplanar_hidden_area_m2 (contact faces against an opposite surface) | 1225.75 |
| coplanar_overlapping_node_pairs | 73 |
| coplanar_plane_groups_compared | 3688 |
| coplanar_skipped_unseen (faces a solid, or faces down onto nothing) | 1 |
| far_lod_skipped | 11 |
| floating_skipped_attached_to_wall | 30 |
| floating_skipped_rests_on_mesh_without_collider | 73 |
| floating_skipped_touches_other_mesh | 65 |
| inverted_meshes_examined | 72 |
| inverted_mirrored_nodes_ok (Godot flips culling for mirrored nodes) | 4 |
| inverted_triangles_sampled | 48771 |
| invisible_shapes_examined | 140 |
| invisible_shapes_not_blocking_player | 2 |
| label3d_examined | 96 |
| large_meshes_not_props | 14 |
| material_surfaces_examined | 590 |
| material_textures_examined | 124 |
| mesh_instances_examined | 166 |
| meshes_empty_skipped | 1 |
| meshes_hidden_skipped | 3 |
| multimesh_instances_examined | 512 |
| multimesh_nodes_examined | 41 |
| overlap_box_only_no_triangle_contact | 8 |
| overlap_pairs_tested | 12 |
| overlap_solid_units | 115 |
| player_collision_mask | 11 |
| prop_units_meshinstance | 89 |
| prop_units_multimesh | 512 |
| rays_cast | 4302 |
| skipped_subtrees (characters, player, UI, weather; see allow file) | 6 |
| support_units_checked | 601 |
| texel_region_median_px_per_m (area-weighted) | 38.4 |
| texel_surfaces_examined | 25 |
| texel_triplanar_skipped | 50 |

## Findings (top 25 per category and region)

### taipei

#### floating (9)

| subtype | path | position | reason |
|---|---|---|---|
| gap | `ExitWestXinyiRd/@MeshInstance3D@6631` | [-683.25, 4.8, 75] | bottom is 4.80 m above the nearest collider below (Surroundings/Site/Ground_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `ExitEastKeelung/@MeshInstance3D@6636` | [683.25, 4.8, 75] | bottom is 4.80 m above the nearest collider below (Surroundings/Site/Ground_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `ExitNorthSongshan/@MeshInstance3D@6641` | [-520, 4.8, -683.25] | bottom is 4.80 m above the nearest collider below (Surroundings/Site/Ground_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `XinyiSouth/GarbageTruck/@MeshInstance3D@6282` | [-49.3, 2.65, 91.6] | bottom is 2.65 m above the nearest collider below (Surroundings/Site/Ground_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `NightMarket/Navigation/SevenGoLinjiang/Banner1` | [-640.22, 1.06, -2.53] | bottom is 0.91 m above the nearest collider below (NightMarket/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `NightMarket/Navigation/SevenGoLinjiang/Banner0` | [-635.78, 1.06, -2.53] | bottom is 0.91 m above the nearest collider below (NightMarket/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `AnheLanes/ExitShutterChain` | [-554.1, 1, 106.7] | bottom is 0.85 m above the nearest collider below (MrtStation/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `Interiors/Floors/T_1/RadioNote` | [22, 0.89, 6.5] | bottom is 0.74 m above the nearest collider below (Surroundings/Site/Ground_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `Interiors/Floors/T_89/EmergencyRadio` | [12, 382.35, 12] | bottom is 0.35 m above the nearest collider below (Interiors/Floors/T_89/Floor_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |

#### buried (10)

| subtype | path | position | reason |
|---|---|---|---|
| sunk | `Life/Parked_steel_brushed_5_-1#0` | [326.67, 0, -54] | 100% of its 1.55 m height (1.55 m) is below the surface under its centre (inside OutbreakDressing/DressingColliders [shape 286] BoxShape3D) |
| sunk | `OutbreakDressing/LitterBags#4` | [-34.39, 0.15, 53.5] | 89% of its 0.45 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2397] BoxShape3D) |
| sunk | `OutbreakDressing/LitterBags#6` | [-189.5, 0.15, -9.44] | 89% of its 0.45 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2441] BoxShape3D) |
| sunk | `OutbreakDressing/LitterBags#15` | [-136.45, 0.15, 53.5] | 89% of its 0.45 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2379] BoxShape3D) |
| sunk | `OutbreakDressing/LitterBags#26` | [192.62, 0.15, -109.5] | 89% of its 0.45 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 3315] BoxShape3D) |
| sunk | `XinyiSouth/xinyi_rd_gang_stash` | [-100, 0.15, 97.19] | 67% of its 0.60 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2513] BoxShape3D) |
| sunk | `XinyiSouth/Dressing/Rubbish#4` | [-57.78, 0.45, 95.08] | 56% of its 0.58 m height (0.32 m) is below the surface under its centre (OutbreakDressing/DressingColliders [shape 316] BoxShape3D) |
| sunk | `Surroundings/Site/Bollards/Bollards_0_-1_near#1` | [63.5, 0.15, -9] | 44% of its 0.90 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2478] BoxShape3D) |
| sunk | `Surroundings/Site/Bollards/Bollards_0_0_near#3` | [63.5, 0.15, 9] | 44% of its 0.90 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2482] BoxShape3D) |
| sunk | `Surroundings/Site/Bollards/Bollards_0_0_near#0` | [63.5, 0.15, 0] | 44% of its 0.90 m height (0.40 m) is below the surface under its centre (Surroundings/Site/PropColliders [shape 2480] BoxShape3D) |

#### overlap (392)

| subtype | path | position | reason |
|---|---|---|---|
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-3_near#22` / `Surroundings/Site/Trees/Trees_-5_-5_near#17` | [-498.93, 3.97, -555.75] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-5_near#17), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-3_near#16` / `Surroundings/Site/Trees/Trees_-5_-5_near#7` | [-541.07, 3.88, -527.7] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-5_near#7), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_1_near#6` / `Surroundings/Site/Trees/Trees_-2_3_near#7` | [-220.07, 4.02, 429] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-2_3_near#7), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-3_near#14` / `Surroundings/Site/Trees/Trees_-5_-5_near#1` | [-541.07, 3.72, -583.8] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-5_near#1), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-3_near#3` / `Surroundings/Site/Trees/Trees_-5_-6_near#3` | [-568, 3.77, -697.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-6_near#3), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_1_near#14` / `Surroundings/Site/Trees/Trees_-2_3_near#20` | [-189.93, 4.02, 429] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-2_3_near#20), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_1_near#15` / `Surroundings/Site/Trees/Trees_-2_3_near#23` | [-189.93, 3.88, 456.5] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-2_3_near#23), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_2_near#4` / `Surroundings/Site/Trees/Trees_-3_5_near#0` | [-355.5, 3.76, 697.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_5_near#0), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_2_near#5` / `Surroundings/Site/Trees/Trees_-3_5_near#3` | [-327.4, 3.75, 697.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_5_near#3), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_2_near#6` / `Surroundings/Site/Trees/Trees_-3_5_near#6` | [-299.3, 3.72, 697.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_5_near#6), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_0_near#10` / `Surroundings/Site/Trees/Trees_-1_0_near#3` | [-72.78, 3.75, 52.1] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-1_0_near#3), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_0_near#11` / `Surroundings/Site/Trees/Trees_-1_0_near#6` | [-44.22, 4.02, 52.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-1_0_near#6), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-1_near#13` / `Surroundings/Site/Trees/Trees_-5_-1_near#3` | [-568, 3.82, -108.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-1_near#3), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-1_near#10` / `Surroundings/Site/Trees/Trees_-6_-1_near#3` | [-664, 4.02, -108.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-6_-1_near#3), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_0_near#19` / `Surroundings/Site/Trees/Trees_-1_0_near#19` | [-44.22, 4.02, 97.93] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-1_0_near#19), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-1_0_near#20` / `Surroundings/Site/Trees/Trees_-1_0_near#22` | [-15.67, 4.02, 97.93] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-1_0_near#22), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-1_near#4` / `Surroundings/Site/Trees/Trees_-6_-2_near#12` | [-698.93, 3.76, -219.15] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-6_-2_near#12), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_0_near#4` / `Surroundings/Site/Trees/Trees_-3_0_near#0` | [-355.5, 3.71, 52.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_0_near#0), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-2_near#26` / `Surroundings/Site/Trees/Trees_-5_-3_near#25` | [-498.93, 4.02, -247.2] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-3_near#25), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-3_-2_near#24` / `Surroundings/Site/Trees/Trees_-5_-3_near#19` | [-498.93, 3.66, -303.3] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-5_-3_near#19), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_0_near#14` / `Surroundings/Site/Trees/Trees_-3_0_near#16` | [-327.4, 3.87, 97.93] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_0_near#16), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_-2_0_near#15` / `Surroundings/Site/Trees/Trees_-3_0_near#19` | [-299.3, 4.02, 97.93] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_-3_0_near#19), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_2_0_near#5` / `Surroundings/Site/Trees/Trees_5_0_near#5` | [646.92, 3.77, 52.07] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_5_0_near#5), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_0_-2_near#16` / `Surroundings/Site/Trees/Trees_0_-3_near#22` | [95.07, 3.97, -275.25] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_0_-3_near#22), and each one's triangles pass through the other's inner box |
| interpenetrate | `Surroundings/Site/Lamps/Lamps_0_-2_near#17` / `Surroundings/Site/Trees/Trees_0_-3_near#25` | [95.07, 4.02, -247.2] | 100% of the smaller prop's box is inside the other (Surroundings/Site/Trees/Trees_0_-3_near#25), and each one's triangles pass through the other's inner box |

#### coplanar (82)

| subtype | path | position | reason |
|---|---|---|---|
| same_node_different_material | `Interiors/Floors/P_m1/Mall` | [-124.62, -6.29, -42.05] | 140.298 m2 of faces within 2 mm of each other, both facing +Y (surfaces [marble_floor, concrete, ceiling, emissive_white]): z-fighting |
| same_node_different_material | `Interiors/Floors/P_3/Mall` | [-78.47, 17.7, 7.13] | 40.151 m2 of faces within 2 mm of each other, both facing -Y (surfaces [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| different_material | `Interiors/Floors/P_m1/Mall` / `Interiors/Floors/P_1/Mall` | [-129.07, 0, -70.33] | 31.835 m2 of faces within 2 mm of each other, both facing +Y ([marble_floor, concrete, ceiling, emissive_white] vs [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/P_5/Mall` | [-126.93, 30.3, -47.13] | 24.981 m2 of faces within 2 mm of each other, both facing -Y (surfaces [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/P_2/Mall` | [-126.93, 11.4, -47.13] | 24.801 m2 of faces within 2 mm of each other, both facing -Y (surfaces [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/P_4/Mall` | [-126.93, 24, -47.13] | 24.801 m2 of faces within 2 mm of each other, both facing -Y (surfaces [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/P_1/Mall` | [-126.93, 5.1, -47.13] | 24.801 m2 of faces within 2 mm of each other, both facing -Y (surfaces [marble_floor, concrete, glass_clear, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/T_3/Floor` | [4.4, 17.7, 30.95] | 4.846 m2 of faces within 2 mm of each other, both facing +Y (surfaces [marble_floor, concrete, stone_beige, steel_brushed]): z-fighting |
| same_node_different_material | `XinyiSouth/Navigation/ApartmentInterior/Shell` | [-89.4, 11.98, 161.25] | 3.081 m2 of faces within 2 mm of each other, both facing -Z (surfaces [terrazzo, concrete, plaster_dirty, plaster]): z-fighting |
| same_node_different_material | `Exterior/PodiumExterior/Podium` | [-108.13, 3.53, 42] | 3.029 m2 of faces within 2 mm of each other, both facing -Z (surfaces [glass_clear, granite_dark, frame_metal, stone_beige]): z-fighting |
| different_material | `XinyiSouth/Navigation/CommercialInterior/Detail` / `XinyiSouth/Navigation/CommercialInterior/Furniture` | [-86.5, 3.45, 101.83] | 3.014 m2 of faces within 2 mm of each other, both facing -Y ([terrazzo, clinic_wall, plaster, vinyl] vs [metal, wood, counter, white]): z-fighting |
| same_node_different_material | `NangangLab/Detail/Detail` | [421.25, 0.16, -74.34] | 2.860 m2 of faces within 2 mm of each other, both facing +Y (surfaces [road_marking, hazard_yellow, steel_brushed, screen]): z-fighting |
| same_node_different_material | `XinyiSouth/Navigation/SafehouseInterior/Shell` | [-28.2, 8.98, 161.25] | 2.321 m2 of faces within 2 mm of each other, both facing -Z (surfaces [terrazzo, concrete, plaster_dirty, plaster]): z-fighting |
| same_node_different_material | `XinyiSouth/Navigation/Builder/XinyiSouthSolid` | [-19.34, 12.15, 162.01] | 1.778 m2 of faces within 2 mm of each other, both facing -Y (surfaces [xs_tile_cream, concrete, xs_plaster, xs_tile_red]): z-fighting |
| different_material | `RouteDressing/Abandoned_car_paint_white_5_-7#0` / `Life/Parked_steel_brushed_5_-7#2` | [302.59, 1.55, -378.63] | 1.472 m2 of faces within 2 mm of each other, both facing +Y ([mat13] vs [mat15]): z-fighting |
| different_material | `RouteDressing/Abandoned_car_paint_white_5_-10#1` / `Life/Parked_steel_brushed_5_-10#0` | [327.42, 1.55, -593.41] | 1.454 m2 of faces within 2 mm of each other, both facing +Y ([mat13] vs [mat15]): z-fighting |
| same_material | `OutbreakDressing/Abandoned_black_metal_5_4#0` / `Life/Parked_black_metal_5_4#0` | [327.09, 1.71, 259.88] | 1.115 m2 of faces within 2 mm of each other, both facing +Y ([mat14] vs [mat14]): z-fighting |
| different_material | `XinyiSouth/Navigation/CommercialInterior/Detail` / `XinyiSouth/Navigation/CommercialInterior/Shell` | [-85.52, 3.45, 122.67] | 1.056 m2 of faces within 2 mm of each other, both facing -Y ([terrazzo, clinic_wall, plaster, vinyl] vs [terrazzo, concrete, plaster, metal]): z-fighting |
| same_node_different_material | `Interiors/Floors/K_m2/Parking` | [-11.45, -9.89, 1.45] | 0.973 m2 of faces within 2 mm of each other, both facing +Y (surfaces [parking_floor, concrete, concrete_dark, steel_brushed]): z-fighting |
| same_node_different_material | `Interiors/Floors/K_m3/Parking` | [-11.45, -13.49, 1.45] | 0.927 m2 of faces within 2 mm of each other, both facing +Y (surfaces [parking_floor, concrete, concrete_dark, steel_brushed]): z-fighting |
| same_node_different_material | `XinyiSouth/Dressing/DressingMesh` | [-91.33, 2.81, 102.42] | 0.691 m2 of faces within 2 mm of each other, both facing -Z (surfaces [shop_glass, shop_frame, shutter, shutter_rust]): z-fighting |
| same_node_different_material | `MrtStation/Navigation/Geometry/Detail` | [-454.1, -12.88, 67.14] | 0.672 m2 of faces within 2 mm of each other, both facing -Z (surfaces [concrete_dark, yellow_paint, emissive_sign_blue, emissive_white]): z-fighting |
| same_material | `Interiors/Floors/P_2/Escalator_down_-90_6/Body` / `Interiors/Floors/P_2/Escalator_up_-90_6/Body` | [-78.29, 13.6, -11.24] | 0.566 m2 of faces within 2 mm of each other, both facing -Y ([steel_brushed, glass_clear, rubber, yellow_paint] vs [steel_brushed, glass_clear, rubber, yellow_paint]): z-fighting |
| same_material | `Interiors/Floors/P_m1/Escalator_down_-90_-6/Body` / `Interiors/Floors/P_m1/Escalator_up_-90_-6/Body` | [-90.4, -5.31, -11.24] | 0.566 m2 of faces within 2 mm of each other, both facing -Y ([steel_brushed, glass_clear, rubber, yellow_paint] vs [steel_brushed, glass_clear, rubber, yellow_paint]): z-fighting |
| same_material | `Interiors/Floors/P_1/Escalator_down_-90_0/Body` / `Interiors/Floors/P_1/Escalator_up_-90_0/Body` | [-78.29, 7.3, -11.24] | 0.566 m2 of faces within 2 mm of each other, both facing -Y ([steel_brushed, glass_clear, rubber, yellow_paint] vs [steel_brushed, glass_clear, rubber, yellow_paint]): z-fighting |

#### inverted (18)

| subtype | path | position | reason |
|---|---|---|---|
| mirrored_multimesh_instances | `Interiors/Floors/P_1/Escalator_down_-90_0/Steps` | [-79.03, 6.27, -10.65] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_m1/Escalator_up_-90_-6/Steps` | [-90.87, -6.33, -11.8] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_m1/Escalator_down_-90_-6/Steps` | [-78.02, -0.03, -10.65] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_2/Escalator_up_-121_6/Steps` | [-121.87, 6.27, -29.35] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_2/Escalator_down_-121_6/Steps` | [-109.02, 12.57, -28.2] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_2/Escalator_up_-90_6/Steps` | [-90.87, 6.27, -11.8] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_1/Escalator_up_-90_0/Steps` | [-89.88, 0.04, -11.8] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_1/Escalator_down_-121_0/Steps` | [-110.03, 6.27, -28.2] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_1/Escalator_up_-121_0/Steps` | [-120.88, 0.04, -29.35] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_2/Escalator_down_-90_6/Steps` | [-78.02, 12.57, -10.65] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_3/Escalator_up_-121_12/Steps` | [-121.87, 12.57, -29.35] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_3/Escalator_down_-121_12/Steps` | [-109.02, 18.87, -28.2] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_3/Escalator_up_-90_12/Steps` | [-90.87, 12.57, -11.8] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_3/Escalator_down_-90_12/Steps` | [-78.02, 18.87, -10.65] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_4/Escalator_up_-121_18/Steps` | [-121.87, 18.87, -29.35] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_4/Escalator_down_-121_18/Steps` | [-109.02, 25.17, -28.2] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_4/Escalator_up_-90_18/Steps` | [-90.87, 18.87, -11.8] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |
| mirrored_multimesh_instances | `Interiors/Floors/P_4/Escalator_down_-90_18/Steps` | [-78.02, 25.17, -10.65] | 38 of 38 MultiMesh instances have a negative-determinant (mirrored) transform, e.g. #0: Godot flips culling per node, not per instance, so they draw inside out |

#### texel_density (47)

| subtype | path | position | reason |
|---|---|---|---|
| dense | `XinyiSouth/Navigation/FamiWayStore/Poster1` | [-44.1, 1.46, 112.81] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/FamiWayStore/Poster0` | [-44.1, 1.46, 113.51] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/SevenGoStore/Poster0` | [-62.99, 1.46, 102.6] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/SevenGoStore/Poster1` | [-63.69, 1.46, 102.6] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Poster0` | [-635.24, 1.47, -2.38] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Poster1` | [-635.94, 1.47, -2.38] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/FamiWayStore/HoursSign` | [-44.05, 1.68, 108.53] | surface 0: 640 texels/m, 16.7x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/HoursSign` | [-639.67, 1.69, -2.42] | surface 0: 640 texels/m, 16.7x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/SevenGoStore/HoursSign` | [-69.17, 1.68, 102.55] | surface 0: 640 texels/m, 16.7x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/SignFace` | [-638.28, 3.27, -2.76] | surface 0: 610 texels/m, 15.9x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Banner1` | [-640.37, 1.49, -2.53] | surface 0: 580 texels/m, 15.1x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Banner0` | [-635.93, 1.49, -2.53] | surface 0: 580 texels/m, 15.1x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Blade4` | [-641.53, 2.61, -2.97] | surface 0: 569 texels/m, 14.8x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Blade3` | [-641.27, 2.61, -3.12] | surface 0: 569 texels/m, 14.8x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Blade2` | [-634.73, 2.61, -2.98] | surface 0: 569 texels/m, 14.8x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Blade1` | [-634.47, 2.61, -3.13] | surface 0: 569 texels/m, 14.8x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/SevenGoStore/BandLower` | [-69.33, 0.42, 102.45] | surface 0: 405 texels/m, 10.5x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/BandLower` | [-639.25, 0.43, -2.52] | surface 0: 405 texels/m, 10.5x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/SevenGoStore/Band` | [-69.33, 2.86, 100.85] | surface 0: 279 texels/m, 7.3x the region median 38 (texture tiled very small) |
| dense | `NightMarket/Navigation/SevenGoLinjiang/Band` | [-639.25, 3.07, -2.52] | surface 0: 279 texels/m, 7.3x the region median 38 (texture tiled very small) |
| dense | `XinyiSouth/Navigation/FamiWayStore/Band` | [-43.95, 3.06, 108.5] | surface 0: 270 texels/m, 7.0x the region median 38 (texture tiled very small) |
| dense | `Interiors/Floors/P_1/Mall` | [-151.38, 0.01, -48.95] | carpet_grey: 256 texels/m, 6.7x the region median 38 (texture tiled very small) |
| dense | `Interiors/Floors/P_m1/Mall` | [-138.38, -6.29, -42.28] | carpet_grey: 256 texels/m, 6.7x the region median 38 (texture tiled very small) |
| dense | `Interiors/Floors/P_2/Mall` | [-138.38, 6.31, -74.88] | carpet_grey: 256 texels/m, 6.7x the region median 38 (texture tiled very small) |
| dense | `Interiors/Floors/P_3/Mall` | [-138.38, 12.61, -48.95] | carpet_grey: 256 texels/m, 6.7x the region median 38 (texture tiled very small) |

#### invisible_collision (2)

| subtype | path | position | reason |
|---|---|---|---|
| partial | `XinyiSouth/Navigation/Builder/XinyiSouthColliders [shape 0]` | [-68.33, 0.1, 134.58] | BoxShape3D [100, 0.1, 95]: 1 of 36 columns (265.8 m2 of footprint) have no visible triangle: an invisible wall section |
| whole | `XinyiSouth/Car/Boot [shape 0]` | [-22, 1.32, 142.08] | BoxShape3D [1.11, 0.5, 0.3] blocks the player (layer 2) with no visible triangle inside it |

#### missing_material (14)

| subtype | path | position | reason |
|---|---|---|---|
| empty_label | `Interiors/Floors/T_1/Landing_F1_1/@Label3D@7062` | [-1.7, 2.58, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_m1/Landing_F1_-1/@Label3D@8472` | [-1.7, -3.72, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_2/Landing_F1_2/@Label3D@8517` | [-1.7, 8.88, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_3/Landing_F1_3/@Label3D@8578` | [-1.7, 15.18, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_4/Landing_F1_4/@Label3D@8639` | [-1.7, 21.48, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_5/Landing_F1_5/@Label3D@8712` | [-1.7, 27.78, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_35/Landing_F1_35/@Label3D@8762` | [-1.7, 156.15, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/T_89/Landing_F1_89/@Label3D@8797` | [-1.7, 384.58, -11.43] | visible Label3D with no text |
| no_material | `NangangLab/ServerTerminal/@MeshInstance3D@6995` | [416.83, 5.12, -70.4] | surface 0 has no material (mesh, override or surface override): drawn in the engine's default grey |
| empty_label | `Interiors/Floors/T_91/Landing_F1_91/@Label3D@8831` | [-1.7, 394.38, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/K_m2/Landing_F1_-2/@Label3D@8862` | [-1.7, -7.32, -11.43] | visible Label3D with no text |
| empty_label | `Interiors/Floors/K_m3/Landing_F1_-3/@Label3D@8914` | [-1.7, -10.92, -11.43] | visible Label3D with no text |
| no_material | `Surroundings/Site/Ground` | [-134, 2.47, -110.54] | black_metal has no material (mesh, override or surface override): drawn in the engine's default grey |
| no_material | `NangangLab/Generator/@MeshInstance3D@6990` | [446.95, 2.77, -40.22] | surface 0 has no material (mesh, override or surface override): drawn in the engine's default grey |

### songshan

#### floating (3)

| subtype | path | position | reason |
|---|---|---|---|
| gap | `Songshan/ExitDunhuaSouth/@MeshInstance3D@186` | [-40, 4.8, 100.25] | bottom is 4.80 m above the nearest collider below (Songshan/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `Songshan/Navigation/Geometry/ss_lost_bag_2` | [-30, 0.5, 21.99] | bottom is 0.40 m above the nearest collider below (Songshan/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `Songshan/Navigation/Geometry/ss_lost_bag_1` | [-118, 0.5, 6.01] | bottom is 0.40 m above the nearest collider below (Songshan/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |

#### buried (1)

| subtype | path | position | reason |
|---|---|---|---|
| sunk | `Songshan/Navigation/Geometry/ss_car_2` | [-120, 0, 41.01] | 25% of its 0.60 m height (0.15 m) is below the surface under its centre (Songshan/Navigation/Geometry/Furniture_Collision [shape 0] ConcavePolygonShape3D) |

#### coplanar (9)

| subtype | path | position | reason |
|---|---|---|---|
| different_material | `Songshan/Detail/Detail` / `Songshan/Navigation/Geometry/Shell` | [-110.72, 3.2, 28.08] | 4.375 m2 of faces within 2 mm of each other, both facing -Y ([asphalt, concrete, road_marking, road_marking_yellow] vs [grass, terrazzo, concrete, glass_clear]): z-fighting |
| same_node_different_material | `Songshan/Navigation/Geometry/Shell` | [208, 0.93, -6] | 1.205 m2 of faces within 2 mm of each other, both facing +Z (surfaces [grass, terrazzo, concrete, glass_clear]): z-fighting |
| same_node_different_material | `Songshan/@Node3D@177/Body` | [-39.93, 6.4, -45.5] | 0.120 m2 of faces within 2 mm of each other, both facing -Z (surfaces [livery_white, livery_blue, window, metal]): z-fighting |
| same_node_different_material | `Songshan/Airliner/Body` | [-99.93, 6.4, -45.5] | 0.120 m2 of faces within 2 mm of each other, both facing -Z (surfaces [livery_white, livery_blue, window, metal]): z-fighting |
| different_material | `Songshan/Navigation/Geometry/Furniture` / `Songshan/Navigation/Geometry/Shell` | [-140, 5.13, 28.03] | 0.092 m2 of faces within 2 mm of each other, both facing -X ([yellow_paint, steel_brushed, white_paint, black_metal] vs [grass, terrazzo, concrete, glass_clear]): z-fighting |
| same_material | `Songshan/ExitDunhuaSouth/@MeshInstance3D@185` / `Songshan/ExitDunhuaSouth/@MeshInstance3D@184` | [-27.65, 4.67, 100.65] | 0.060 m2 of faces within 2 mm of each other, both facing +Z ([mat5] vs [mat5]): z-fighting |
| same_material | `Songshan/ExitDunhuaSouth/@MeshInstance3D@185` / `Songshan/ExitDunhuaSouth/@MeshInstance3D@183` | [-52.35, 4.67, 100.35] | 0.060 m2 of faces within 2 mm of each other, both facing -Z ([mat5] vs [mat5]): z-fighting |
| same_node_different_material | `Songshan/AmyPlane/@MeshInstance3D@178` | [132.2, 2, -20.57] | 0.053 m2 of faces within 2 mm of each other, both facing +Y (surfaces [white, glass, metal, blue]): z-fighting |
| same_node_different_material | `Songshan/Detail/Detail` | [-150, 0.05, 36.05] | 0.010 m2 of faces within 2 mm of each other, both facing -X (surfaces [asphalt, concrete, road_marking, road_marking_yellow]): z-fighting |

### keelung

#### floating (1)

| subtype | path | position | reason |
|---|---|---|---|
| gap | `Keelung/ExitToTaipei/@MeshInstance3D@374` | [-548.25, 4.8, 0] | bottom is 3.90 m above the nearest collider below (Keelung/Navigation/Geometry/Furniture_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |

#### coplanar (8)

| subtype | path | position | reason |
|---|---|---|---|
| same_material | `Keelung/Detail/Detail` / `Keelung/Navigation/Geometry/Furniture` | [35.27, 4.67, 92.15] | 4.260 m2 of faces within 2 mm of each other, both facing -Z ([asphalt, road_marking, emissive_warm, window] vs [concrete, steel_brushed, car_paint_white, car_glass]): z-fighting |
| different_material | `Keelung/Detail/Detail` / `Keelung/Navigation/Geometry/Shell` | [150, 30.13, 162] | 3.660 m2 of faces within 2 mm of each other, both facing -X ([asphalt, road_marking, emissive_warm, window] vs [paving_dark, corrugated_grey, concrete, hill]): z-fighting |
| same_node_different_material | `Keelung/Navigation/Geometry/FamiWayServiceArea/Shell` | [-480.8, 1.94, 44.1] | 0.255 m2 of faces within 2 mm of each other, both facing -X (surfaces [floor, wall, glass, dark]): z-fighting |
| same_node_different_material | `Keelung/Navigation/Geometry/SevenGoHarbour/Shell` | [24.2, 1.93, 16.13] | 0.255 m2 of faces within 2 mm of each other, both facing -X (surfaces [floor, wall, glass, dark]): z-fighting |
| same_material | `Keelung/Navigation/Geometry/RouteDressing/LitterBoxes#26` / `Keelung/Navigation/Geometry/RouteDressing/LitterBoxes#32` | [87.81, 0.35, 90.82] | 0.118 m2 of faces within 2 mm of each other, both facing +Y ([mat85] vs [mat85]): z-fighting |
| same_material | `Keelung/ExitToTaipei/@MeshInstance3D@373` / `Keelung/ExitToTaipei/@MeshInstance3D@372` | [-548.65, 4.67, 11.35] | 0.060 m2 of faces within 2 mm of each other, both facing -X ([mat14] vs [mat14]): z-fighting |
| same_material | `Keelung/ExitToTaipei/@MeshInstance3D@373` / `Keelung/ExitToTaipei/@MeshInstance3D@371` | [-548.35, 4.67, -11.35] | 0.060 m2 of faces within 2 mm of each other, both facing +X ([mat14] vs [mat14]): z-fighting |
| different_material | `Keelung/Detail/Detail` / `Keelung/Navigation/Geometry/Furniture` | [-330, 0.3, 0.1] | 0.019 m2 of faces within 2 mm of each other, both facing +X ([asphalt, road_marking, emissive_warm, window] vs [concrete, steel_brushed, car_paint_white, car_glass]): z-fighting |

#### texel_density (9)

| subtype | path | position | reason |
|---|---|---|---|
| dense | `Keelung/Navigation/Geometry/FamiWayServiceArea/Poster0` | [-475.99, 1.32, 44.13] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/SevenGoHarbour/Poster1` | [28.31, 1.31, 16.15] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/SevenGoHarbour/Poster0` | [29.01, 1.31, 16.15] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/FamiWayServiceArea/Poster1` | [-476.69, 1.32, 44.13] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/FamiWayServiceArea/HoursSign` | [-483.67, 1.54, 44.08] | surface 0: 640 texels/m, 10.0x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/SevenGoHarbour/HoursSign` | [21.33, 1.53, 16.1] | surface 0: 640 texels/m, 10.0x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/SevenGoHarbour/BandLower` | [23.33, 0.27, 16] | surface 0: 405 texels/m, 6.3x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/SevenGoHarbour/Band` | [23.33, 2.71, 14.4] | surface 0: 279 texels/m, 4.4x the region median 64 (texture tiled very small) |
| dense | `Keelung/Navigation/Geometry/FamiWayServiceArea/Band` | [-481.67, 2.91, 43.98] | surface 0: 270 texels/m, 4.2x the region median 64 (texture tiled very small) |

#### invisible_collision (1)

| subtype | path | position | reason |
|---|---|---|---|
| whole | `Keelung/KeelungCar/Boot [shape 0]` | [-534.08, 1.17, 6] | BoxShape3D [1.11, 0.5, 0.3] blocks the player (layer 2) with no visible triangle inside it |

### tamsui

#### floating (1)

| subtype | path | position | reason |
|---|---|---|---|
| gap | `Tamsui/ExitToYonghe/@MeshInstance3D@245` | [181.25, 4.8, 0] | bottom is 4.80 m above the nearest collider below (Tamsui/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |

#### coplanar (7)

| subtype | path | position | reason |
|---|---|---|---|
| same_material | `Tamsui/Navigation/Geometry/Furniture` / `Tamsui/Navigation/Geometry/Shell` | [-319.13, -0.13, -110.2] | 2.240 m2 of faces within 2 mm of each other, both facing -Z ([black_metal, plaster_2, plaster_3, plaster_4] vs [paving, concrete, concrete_dark, plaster_2]): z-fighting |
| different_material | `Tamsui/Detail/Detail` / `Tamsui/Navigation/Geometry/Furniture` | [57.33, 0.01, -6] | 0.670 m2 of faces within 2 mm of each other, both facing +Z ([asphalt, road_marking_yellow, curb, emissive_warm] vs [black_metal, plaster_2, plaster_3, plaster_4]): z-fighting |
| same_node_different_material | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/Shell` | [142.3, 1.94, -26.1] | 0.260 m2 of faces within 2 mm of each other, both facing +X (surfaces [floor, wall, glass, dark]): z-fighting |
| different_material | `Tamsui/Navigation/Geometry/Furniture` / `Tamsui/Navigation/Geometry/Shell` | [-319.99, -1.07, -88.64] | 0.187 m2 of faces within 2 mm of each other, both facing -X ([black_metal, plaster_2, plaster_3, plaster_4] vs [paving, concrete, concrete_dark, plaster_2]): z-fighting |
| different_material | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/Shell` / `Tamsui/Navigation/Geometry/Shell` | [140, 3.64, -26] | 0.104 m2 of faces within 2 mm of each other, both facing +Z ([floor, wall, glass, dark] vs [paving, concrete, concrete_dark, plaster_2]): z-fighting |
| same_material | `Tamsui/ExitToYonghe/@MeshInstance3D@244` / `Tamsui/ExitToYonghe/@MeshInstance3D@243` | [181.65, 4.67, -5.35] | 0.060 m2 of faces within 2 mm of each other, both facing +X ([mat11] vs [mat11]): z-fighting |
| same_material | `Tamsui/ExitToYonghe/@MeshInstance3D@244` / `Tamsui/ExitToYonghe/@MeshInstance3D@242` | [181.35, 4.67, 5.35] | 0.060 m2 of faces within 2 mm of each other, both facing -X ([mat11] vs [mat11]): z-fighting |

#### texel_density (5)

| subtype | path | position | reason |
|---|---|---|---|
| dense | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/Poster1` | [138.69, 1.32, -26.12] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/Poster0` | [137.99, 1.32, -26.12] | surface 0: 934 texels/m, 14.6x the region median 64 (texture tiled very small) |
| dense | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/HoursSign` | [145.17, 1.54, -26.08] | surface 0: 640 texels/m, 10.0x the region median 64 (texture tiled very small) |
| dense | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/BandLower` | [143, 0.28, -25.98] | surface 0: 405 texels/m, 6.3x the region median 64 (texture tiled very small) |
| dense | `Tamsui/Navigation/Geometry/FamiWayTamsuiStation/Band` | [143, 2.92, -25.98] | surface 0: 279 texels/m, 4.4x the region median 64 (texture tiled very small) |

### new_taipei

#### floating (2)

| subtype | path | position | reason |
|---|---|---|---|
| gap | `Landing/ExitFuheBridge/@MeshInstance3D@155` | [100.25, 9.8, 0] | bottom is 4.80 m above the nearest collider below (Landing/Navigation/Geometry/Shell_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |
| gap | `Landing/ExitTamsui/@MeshInstance3D@160` | [-152, 4.8, 57.25] | bottom is 3.22 m above the nearest collider below (Landing/Navigation/Geometry/YongheGeometry/Furniture_Collision [shape 0] ConcavePolygonShape3D; all 5 footprint rays), touches no wall, ceiling or other mesh |

#### coplanar (22)

| subtype | path | position | reason |
|---|---|---|---|
| same_material | `Landing/ZhongheIndustrial/Detail/Detail` / `Landing/Navigation/Geometry/ZhongheGeometry/Furniture` | [-300.3, 4.53, 9.5] | 4.680 m2 of faces within 2 mm of each other, both facing -X ([asphalt, road_marking, concrete_dark, parking_floor] vs [shed_trim, white_paint, steel_brushed, black_metal]): z-fighting |
| different_material | `Landing/ZhongheIndustrial/Detail/Detail` / `Landing/Navigation/Geometry/ZhongheGeometry/Shell` | [-334, 10.34, -43.8] | 1.771 m2 of faces within 2 mm of each other, both facing -X ([asphalt, road_marking, concrete_dark, parking_floor] vs [paving, shed_white, white_paint, shed_blue]): z-fighting |
| same_material | `Landing/ZhongheSouth/Detail/Detail` / `Landing/Navigation/Geometry/SouthGeometry/Furniture` | [-164.37, 4.05, -95.4] | 1.712 m2 of faces within 2 mm of each other, both facing +Z ([asphalt, road_marking_yellow, emissive_amber, car_glass] vs [black_metal, car_paint_white, car_paint_red, steel_brushed]): z-fighting |
| same_node_different_material | `Landing/ZhongheSouth/Detail/Detail` | [-236, 3.93, -132] | 1.350 m2 of faces within 2 mm of each other, both facing +Z (surfaces [asphalt, road_marking_yellow, emissive_amber, car_glass]): z-fighting |
| same_material | `Landing/ZhongheSouth/Detail/Detail` / `Landing/Navigation/Geometry/SouthGeometry/Shell` | [-281.87, 14.67, -202] | 1.120 m2 of faces within 2 mm of each other, both facing +Z ([asphalt, road_marking_yellow, emissive_amber, car_glass] vs [paving, school_cream, concrete, stone_grey]): z-fighting |
| same_node_different_material | `Landing/YongheTown/Detail/Detail` | [-234.23, 6.5, 66.03] | 1.000 m2 of faces within 2 mm of each other, both facing +Y (surfaces [asphalt, road_marking, road_marking_yellow, paving_dark]): z-fighting |
| different_material | `Landing/Navigation/Geometry/SouthGeometry/Furniture` / `Landing/Navigation/Geometry/SouthGeometry/Shell` | [-164.23, 0.27, -104] | 0.645 m2 of faces within 2 mm of each other, both facing +Z ([black_metal, car_paint_white, car_paint_red, steel_brushed] vs [paving, school_cream, concrete, stone_grey]): z-fighting |
| same_node_different_material | `Landing/Navigation/Geometry/ZhongheGeometry/Furniture` | [-370.83, 0.7, 39.45] | 0.627 m2 of faces within 2 mm of each other, both facing -Z (surfaces [shed_trim, white_paint, steel_brushed, black_metal]): z-fighting |
| different_material | `Landing/Navigation/Geometry/Furniture` / `Landing/Navigation/Geometry/Shell` | [60.03, 3.67, -8] | 0.619 m2 of faces within 2 mm of each other, both facing -Z ([steel_brushed, black_metal, concrete, car_paint_white] vs [paving, concrete_dark, concrete, asphalt]): z-fighting |
| same_node_different_material | `Landing/Navigation/Geometry/SouthGeometry/Furniture` | [-179.08, 2.35, -114.95] | 0.413 m2 of faces within 2 mm of each other, both facing -Z (surfaces [black_metal, car_paint_white, car_paint_red, steel_brushed]): z-fighting |
| different_material | `Landing/ZhongheSouth/Detail/Detail` / `Landing/Navigation/Geometry/SouthGeometry/Shell` | [-287.33, 4, -155.9] | 0.400 m2 of faces within 2 mm of each other, both facing +Y ([asphalt, road_marking_yellow, emissive_amber, car_glass] vs [paving, school_cream, concrete, stone_grey]): z-fighting |
| same_node_different_material | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Shell` | [-283.7, 1.93, -52.3] | 0.255 m2 of faces within 2 mm of each other, both facing -Z (surfaces [floor, wall, glass, dark]): z-fighting |
| same_node_different_material | `Landing/ZhongheIndustrial/Detail/Detail` | [-398.5, 9.68, 40.1] | 0.125 m2 of faces within 2 mm of each other, both facing -X (surfaces [asphalt, road_marking, concrete_dark, parking_floor]): z-fighting |
| same_material | `Landing/Navigation/Geometry/RouteDressing/LitterBoxes#6` / `Landing/Navigation/Geometry/RouteDressing/LitterBoxes#12` | [-7.8, 0.35, -6.89] | 0.116 m2 of faces within 2 mm of each other, both facing +Y ([mat150] vs [mat150]): z-fighting |
| different_material | `Landing/Detail/Detail` / `Landing/Navigation/Geometry/Shell` | [-78.98, 3.2, -70.19] | 0.068 m2 of faces within 2 mm of each other, both facing +Y ([water, asphalt, road_marking, grass] vs [paving, concrete_dark, concrete, asphalt]): z-fighting |
| same_material | `Landing/ExitTamsui/@MeshInstance3D@159` / `Landing/ExitTamsui/@MeshInstance3D@158` | [-146.65, 4.67, 57.65] | 0.060 m2 of faces within 2 mm of each other, both facing +Z ([mat135] vs [mat135]): z-fighting |
| same_material | `Landing/ExitTamsui/@MeshInstance3D@159` / `Landing/ExitTamsui/@MeshInstance3D@157` | [-157.35, 4.67, 57.35] | 0.060 m2 of faces within 2 mm of each other, both facing -Z ([mat135] vs [mat135]): z-fighting |
| same_material | `Landing/ExitFuheBridge/@MeshInstance3D@154` / `Landing/ExitFuheBridge/@MeshInstance3D@153` | [100.65, 9.67, -7.35] | 0.060 m2 of faces within 2 mm of each other, both facing +X ([mat137] vs [mat137]): z-fighting |
| same_material | `Landing/ExitFuheBridge/@MeshInstance3D@154` / `Landing/ExitFuheBridge/@MeshInstance3D@152` | [100.35, 9.67, 7.35] | 0.060 m2 of faces within 2 mm of each other, both facing -X ([mat137] vs [mat137]): z-fighting |
| different_material | `Landing/YongheTown/Detail/Detail` / `Landing/Navigation/Geometry/YongheGeometry/Furniture` | [-233.2, 1.38, -36.94] | 0.038 m2 of faces within 2 mm of each other, both facing +X ([asphalt, road_marking, road_marking_yellow, paving_dark] vs [steel_brushed, wood_light, car_paint_red, white_paint]): z-fighting |
| same_material | `Landing/YongheTown/Detail/Detail` / `Landing/Navigation/Geometry/YongheGeometry/Furniture` | [-186.28, 4, 46.69] | 0.036 m2 of faces within 2 mm of each other, both facing +Y ([asphalt, road_marking, road_marking_yellow, paving_dark] vs [steel_brushed, wood_light, car_paint_red, white_paint]): z-fighting |
| same_material | `Landing/Navigation/Geometry/SouthGeometry/Furniture` / `Landing/Navigation/Geometry/SouthGeometry/Shell` | [-266.45, 16, -202.45] | 0.015 m2 of faces within 2 mm of each other, both facing +Y ([black_metal, car_paint_white, car_paint_red, steel_brushed] vs [paving, school_cream, concrete, stone_grey]): z-fighting |

#### texel_density (8)

| subtype | path | position | reason |
|---|---|---|---|
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Poster1` | [-283.73, 1.31, -48.19] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Poster0` | [-283.73, 1.31, -47.49] | surface 0: 934 texels/m, 24.3x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/HoursSign` | [-283.68, 1.53, -55.17] | surface 0: 640 texels/m, 16.7x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Pylon2` | [-281.38, 5.3, -59.07] | surface 0: 445 texels/m, 11.6x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Pylon1` | [-280.62, 5.3, -58.73] | surface 0: 445 texels/m, 11.6x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Band` | [-283.58, 2.9, -53.83] | surface 0: 270 texels/m, 7.0x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/SignFace` | [-283.34, 3.41, -52.87] | surface 0: 244 texels/m, 6.3x the region median 38 (texture tiled very small) |
| dense | `Landing/Navigation/Geometry/YongheGeometry/FamiWayYongheLot/Awning` | [-282.48, 2.42, -53.73] | surface 0: 191 texels/m, 5.0x the region median 38 (texture tiled very small) |

