extends State
## Survivor runs from the nearest infected when badly hurt (WP-052): to a navmesh point away from it;
## back to the commanded mode once no infected is within 15 m.

var _repath := 0.0


func enter(_previous: StringName, _data: Dictionary) -> void:
	_repath = 0.0


func physics_update(delta: float) -> void:
	var s := target as Survivor
	var inf := s.nearest_infected(15.0)
	if inf == null:
		s.resume()
		return
	_repath -= delta
	if _repath > 0.0:
		return
	_repath = 0.6
	var away := s.global_position - inf.global_position
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3.FORWARD
	var goal := s.global_position + away.normalized() * 10.0
	var map := s.get_world_3d().navigation_map
	s.move_to(NavigationServer3D.map_get_closest_point(map, goal), true)
