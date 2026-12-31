class_name PhysicsLayers
## Named physics layers (see Project Settings > Layer Names > 3D Physics). Use these instead of magic numbers.
## Layers 1 and 2 are COGITO's originals; 3-5 are added by the framework and unused by COGITO content.

const ENVIRONMENT := 1   ## Static world geometry, terrain.
const INTERACTABLES := 2 ## Objects the interaction raycast should hit (COGITO convention).
const PLAYER := 3
const AI := 4
const TRIGGERS := 5      ## Areas (zones, transitions).


## Bit value of a 1-based layer number, for collision_layer / collision_mask.
static func bit(layer: int) -> int:
	return 1 << (layer - 1)


static func mask(layers: Array[int]) -> int:
	var m := 0
	for l in layers:
		m |= bit(l)
	return m
