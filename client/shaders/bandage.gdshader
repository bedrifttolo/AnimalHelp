shader_type spatial;
render_mode specular_disabled, cull_disabled;
// A cloth wound four times round a leg. UV.x counts the turns up the leg and UV.y goes once round it.
#include "res://shaders/soft.gdshaderinc"
uniform float wound = 1.0;
uniform vec3 tone : source_color = vec3(0.38, 0.80, 0.87);
void fragment() {
	float over = fract(UV.x + UV.y);
	// How far along the cloth this is, so it grows turn by turn as it is wound.
	if (UV.x - over + 1.0 > wound * 5.0) discard;
	// Woven threads, and a little shade where one turn lies over the other.
	float weave = 0.965 + 0.035 * sin(UV.y * 620.0) * sin(over * 60.0);
	vec3 c = tone * weave * mix(0.80, 1.04, smoothstep(0.0, 0.30, over));
	vec3 look = rounded(c * 1.24, NORMAL, VIEW, INV_VIEW_MATRIX, 1.0);
	// The simple renderer wants display colours here; the other two want linear ones.
	ALBEDO = OUTPUT_IS_SRGB ? mix(look * 12.92, 1.055 * pow(max(look, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, look)) : look;
	ROUGHNESS = 1.0;
	gloss = vec3(0.04, 16.0, 0.0);
}
