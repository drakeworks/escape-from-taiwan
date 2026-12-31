## Scene audit (WP-193 stage 1)

`tools/qa/visual/scene_audit.gd` loads each region, waits until its procedural build settles, and checks the 3D
content for faults a player would see, without drawing a frame. It writes `report.json` (every finding with node
path, position, reason and a severity value; allowed findings separately) and `report.md` (counts and the top 25 per
category and region) to the output folder, plus `region_<name>.json` per region.

### Run

    # full coverage (MultiMesh instances included): virtual display, software Vulkan, render loop off
    for r in taipei songshan keelung tamsui new_taipei; do
      VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json timeout 1500 xvfb-run -a -s "-screen 0 320x240x24" \
        godot --path . --resolution 320x240 res://tools/qa/visual/scene_audit.tscn -- /tmp/scene_audit --only $r
    done
    # then the self-test, which also rebuilds report.json / report.md from the region files
    VK_ICD_FILENAMES=... xvfb-run ... godot --path . --resolution 320x240 res://tools/qa/visual/scene_audit.tscn -- /tmp/scene_audit --selftest

    # headless (no display): same arguments; MultiMesh instances are skipped by the geometric checks
    timeout 1500 godot --headless --path . res://tools/qa/visual/scene_audit.tscn -- /tmp/scene_audit [--only <region>] [--selftest] [--no-floors]

Taipei's coplanar check needs more than 8 GB since WP-208: run it in quarters (`--within x0,z0,x1,z1 --skip floating,overlap,inverted,texel_density,
invisible_collision,missing_material`, each to a folder of its own) and the rest with `--skip coplanar`.
One region per process: Taipei peaked at about 2.5 GB (before WP-208) and runs in about 90 s; the other regions take 10-20 s each.
Godot 4.2's headless renderer keeps no MultiMesh buffer (every instance transform reads back as identity), and most
props (cars, scooters, litter, trees, lamps, bollards) are MultiMesh, so use the xvfb form for real audits. The tool
sets `RenderingServer.render_loop_enabled = false`, so lavapipe draws nothing and costs nothing.

Taipei 101's interiors stream by floor; the tool forces the mall (P:-1..P:5, T:-1..T:5), five office storeys, the
91F observatory and two parking levels (`TAIPEI_FLOORS`) on top of what loads at street level. The other regions
have no streamer and are audited whole.

### Checks

| category | what | main thresholds |
|---|---|---|
| floating | props (a small MeshInstance3D, its small parent assembly, or a MultiMesh instance) whose AABB bottom is above the nearest collider under all five footprint rays, and that touch no wall or ceiling collider and no other mesh | gap > 0.15 m |
| buried | props whose bottom is inside the ground under their centre (point query, up ray for trimesh ground) | sunk > 25% of height and > 5 cm; props over 3 m tall and flat wall posters skipped |
| overlap | solid props (with their own collider) whose oriented boxes overlap, confirmed by each one's triangles passing through the other's inner 80% box | > 30% of the smaller box |
| coplanar | axis-aligned triangles of different nodes (or of different materials in one node) within 2 mm, same facing, overlapping in area; contact faces (a third surface faces the other way on that plane), faces whose front is inside a collider, and down faces over nothing are not counted | > 0.01 m2 per node pair |
| inverted | sampled triangles whose winding disagrees with their vertex normals; MultiMesh instances with mirrored transforms (Godot flips culling per node, not per instance) | > 20% of a surface's samples |
| texel_density | texels per metre of albedo-textured, non-triplanar surfaces against the region's area-weighted median; collapsed UVs (palette textures up to 128x128 excepted) | ratio > 4 either way |
| invisible_collision | static colliders on the player's collision mask with no visible triangle inside them (columns of 3 m; a neighbour's surface lying flat against a face does not count), or on a hidden node | any empty column |
| missing_material | surfaces with no material (default grey), ShaderMaterial without shader, textures with no image, empty Label3D, Label3D characters missing from its font | any |

`report.json` → `regions.<r>.counts` shows how much each check examined (meshes, MultiMesh instances, prop units,
rays, collider shapes, faces, triangles), so a zero is a real zero.

### Allow file

`scene_audit_allow.json`: `skip_subtrees` (player, UI, infected, weather) are not audited; `allow` entries move a
finding (by category, optional subtype and region, and a path substring) to the report's `allowed` list with the
reason. Allowed findings stay in the report. Add an entry only with a reason a reviewer can check.

### Self-test

`--selftest` builds a fixture in code: a ground slab, clean crates, a floating crate, a half-buried crate, two
crates through each other, a poster exactly on a wall and one 1 cm proud, a quad wound against its normals and a
correct one, a box textured 20x denser than its neighbours, a collider with no mesh, a 9 m wall drawn for 3 m, a
boundary wall (allowed), a box with no material, a texture with no image, an empty label, a label in CJK with the
default font, a lamp hung in the air (allowed), and MultiMesh crates (one floating, one resting, one through a
crate). Each check must report its plant and none of its controls; it exits 1 otherwise.
