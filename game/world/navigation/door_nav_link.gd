extends NavigationLink3D
class_name DoorNavLink
## Navigation through a door (WP-036, closes KI-030). The navmesh is baked with doors closed and door
## openings are narrower than the agent clearance, so each door gets a link from one side to the other
## that is enabled only while the door is open (infected path through open doors, never through closed
## ones). Added next to the door (not under it: the door leaf rotates).

const REACH := 0.9   # metres from the door plane to each end
## Navigation layer of links through closed breakable doors (chasing infected only, WP-010).
const BREAK_LAYER := 2

var door : Node3D


## Adds links for every CogitoDoor under [param root]; returns how many.
static func attach_all(root: Node) -> int:
	var n := 0
	for d in root.find_children("*", "CogitoDoor", true, false):
		if attach(d as Node3D):
			n += 1
	return n


static func attach(d: Node3D) -> DoorNavLink:
	var width := 1.0
	for c in d.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
			width = ((c as CollisionShape3D).shape as BoxShape3D).size.z + 0.04
			break
	# The closed pose: hinge at the door's origin, leaf along local +Z, normal along local X.
	var closed := Basis(Vector3.UP, deg_to_rad(float(d.get("closed_rotation_deg"))))
	var pb := (d.get_parent() as Node3D).global_transform.basis if d.get_parent() is Node3D else Basis()
	var b := pb * closed
	var hinge := d.global_position
	var center := hinge + b.z.normalized() * width * 0.5
	var normal := b.x.normalized()
	var link := DoorNavLink.new()
	link.name = "%s_NavLink" % d.name
	link.door = d
	link.bidirectional = true
	d.get_parent().add_child(link)
	link.global_position = center
	link.start_position = link.to_local(center + normal * REACH)
	link.end_position = link.to_local(center - normal * REACH)
	link._update()
	d.door_state_changed.connect(func(_o): link._update())
	d.object_state_updated.connect(func(_t): link._update())   # also fires when a save restores the door
	return link


## Open (or broken) door: on the normal layer, every agent paths through. Closed breakable survival door
## (WP-010): only on BREAK_LAYER, which chasing infected add to their agent, so a chase leads to the door
## (and they break it) while wanderers never walk into closed doors. Closed unbreakable door: no link.
func _update() -> void:
	if !is_instance_valid(door):
		return
	var open := bool(door.get("is_open"))
	var breakable_closed : bool = !open and door is SurvivalDoor and (door as SurvivalDoor).breakable
	enabled = open or breakable_closed
	navigation_layers = 1 if open else BREAK_LAYER
