shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, shadows_disabled;
// Lays every model flat along the sun, seen from above. Drawn once each time the island changes.
uniform vec2 slant = vec2(0.82, -0.366);
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 p = w.xz + slant * max(w.y, 0.0);
	vec2 uv = (p - vec2(-60.0, -66.0)) / 100.0;
	POSITION = vec4(uv.x * 2.0 - 1.0, uv.y * 2.0 - 1.0, 0.5, 1.0);
}
void fragment() { ALBEDO = vec3(0.0); }
