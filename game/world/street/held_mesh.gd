class_name HeldMesh
extends Mesh
## One surface's arrays kept in the computer's own memory, for SurfaceTool.append_from: an ArrayMesh is read back from the graphics card
## each time, and a district is joined from thousands of parts (KI-078: ten seconds of loading). Never drawn itself.

var arrays : Array = []


func _get_surface_count() -> int:
	return 1


func _surface_get_arrays(_index: int) -> Array:
	return arrays


func _surface_get_primitive_type(_index: int) -> int:
	return Mesh.PRIMITIVE_TRIANGLES
