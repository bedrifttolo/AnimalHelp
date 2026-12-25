shader_type spatial;
render_mode specular_disabled;
// Moist leather. Its place is measured on the resting animal, so the snout can shorten on a little one. COLOR.r: shade in the nostrils.
#include "res://shaders/soft.gdshaderinc"
uniform vec4 tone : source_color;
uniform vec3 centre;
uniform vec3 radius;
varying vec3 local;
void vertex() {
	local = (CUSTOM0.xyz - centre) / radius;
}
void fragment() {
	vec3 c = tone.rgb * mix(0.72, 1.12, smoothstep(-0.8, 0.7, local.y)) + vec3(0.010, 0.009, 0.010);
	float ao = smoothstep(0.15, 0.85, COLOR.r);
	ALBEDO = rounded(c, NORMAL, VIEW, INV_VIEW_MATRIX, 1.0) * mix(0.16, 1.0, ao);
	ROUGHNESS = 1.0;
	gloss = vec3(0.30 * ao, 26.0, 0.0);
}
