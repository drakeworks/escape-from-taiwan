class_name Aim
## Aim rays from the camera centre (WP-007): what the crosshair points at. Hits the world (layer 1) and
## infected hit zones (Area3D on layer 4); never the shooter's own body.

const WORLD_MASK := 1
const HIT_ZONE_MASK := 8

## Returns {from, to, hit (bool), position, normal, collider, distance}. Two rays: world bodies
## (layer 1) and hit-zone areas (layer 4, areas only – the AI bodies on that layer are skipped); the
## nearer hit wins, so a zone in front of a wall is hit and a zone behind one is not.
static func from_camera(camera: Camera3D, max_distance: float, exclude: Array[RID] = []) -> Dictionary:
	var from := camera.global_position
	return cast(camera.get_world_3d().direct_space_state, from, from - camera.global_transform.basis.z * max_distance, exclude)


## The same two-ray test along any segment (WP-019: shots with spread, projectile steps).
static func cast(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, exclude: Array[RID] = []) -> Dictionary:
	var qw := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	qw.exclude = exclude   # assign a full array: exclude returns a copy (D-044 pitfall)
	var rw := space.intersect_ray(qw)
	var qz := PhysicsRayQueryParameters3D.create(from, to, HIT_ZONE_MASK)
	qz.collide_with_areas = true
	qz.collide_with_bodies = false
	var rz := space.intersect_ray(qz)
	var r := rw
	if !rz.is_empty() and (rw.is_empty() or from.distance_to(rz.position) < from.distance_to(rw.position)):
		r = rz
	if r.is_empty():
		return {"from": from, "to": to, "hit": false, "position": to, "normal": Vector3.ZERO, "collider": null, "distance": from.distance_to(to)}
	return {"from": from, "to": to, "hit": true, "position": r.position, "normal": r.normal, "collider": r.collider,
		"distance": from.distance_to(r.position)}
