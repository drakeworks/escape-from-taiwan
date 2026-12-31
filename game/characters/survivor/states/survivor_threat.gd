class_name SurvivorThreat
## Shared threat check for the survivor's calm states (WP-052).

static func check(s: Survivor, sm: StateMachine) -> bool:
	if s.is_dead or GameMode.is_free_roam() or s.story_npc:
		return false
	if s.health_fraction() < Survivor.FLEE_HEALTH and s.nearest_infected(15.0):
		sm.transition_to(&"Flee")
		return true
	var inf := s.nearest_infected(Survivor.FIGHT_RANGE)
	if inf:
		sm.transition_to(&"Fight", {"enemy": inf})
		return true
	return false
