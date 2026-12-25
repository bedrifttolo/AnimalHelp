shader_type spatial;
render_mode specular_disabled;
// Soft and a little wet. COLOR.r is the shade far back in the mouth, COLOR.g how much of a beard it has to lie over. It lies in the lower jaw, slides out over the lip and hangs.
// UV is its own measure: how far in front of the lip a place is at rest, and how high above the middle of the tongue.
#include "res://shaders/soft.gdshaderinc"
// How long it is at rest, how far it can hang out, and how far out it is now. Then which way the jaw points, and what is up from it.
instance uniform vec3 reach = vec3(0.1, 0.1, 0.0);
instance uniform vec3 way = vec3(0.0, 0.0, 1.0);
instance uniform vec3 upward = vec3(0.0, 1.0, 0.0);
void vertex() {
	float l = max(reach.x, 0.001);
	float d = (1.0 + UV.x / l) * (l + reach.y * reach.z) - l;
	float r = reach.y * 0.26;
	float lift = reach.z * r * 0.55 * smoothstep(-l * 0.75, -l * 0.05, d);
	float most = 1.30 - 0.75 * COLOR.g;
	float turn = clamp(d / r, 0.0, most);
	float past = max(0.0, d - r * most);
	vec3 p = VERTEX - way * UV.x - upward * UV.y;
	p += way * (min(d, 0.0) + r * sin(turn) + past * cos(turn)) + upward * (lift - r * (1.0 - cos(turn)) - past * sin(turn));
	VERTEX = p + (upward * cos(turn) + way * sin(turn)) * UV.y;
	float a = dot(NORMAL, way);
	float b = dot(NORMAL, upward);
	NORMAL += way * (a * cos(turn) + b * sin(turn) - a) + upward * (b * cos(turn) - a * sin(turn) - b);
}
void fragment() {
	vec3 c = mix(vec3(0.26, 0.045, 0.055), vec3(0.80, 0.215, 0.240), smoothstep(0.25, 0.95, COLOR.r));
	ALBEDO = rounded(c, NORMAL, VIEW, INV_VIEW_MATRIX, COLOR.r);
	ROUGHNESS = 1.0;
	gloss = vec3(0.14 * COLOR.r, 30.0, 0.0);
}
