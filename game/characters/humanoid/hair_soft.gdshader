shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// WP-222: the single hairs and the soft edges, laid over the solid part: see hair.gdshaderinc.
#define SOFT
#include "res://game/characters/humanoid/hair.gdshaderinc"
