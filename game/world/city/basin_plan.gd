class_name BasinPlan
extends Resource
## WP-232: what [BasinCity] draws, made ahead by tools/assets/city/basin_rows.gd: [member rows]: "id near|pair" of a row and its slice of the circle -> where every
## copy stands (a MultiMesh's own buffer); [member hills]: the mountains.

@export var rows := {}
@export var hills : ArrayMesh

## What burns at night: a MultiMesh's buffer (4 x 3 of its place, its colour, and in the last number: under 2 steady, from 2 on blinking).
@export var lights := PackedFloat32Array()
