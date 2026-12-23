shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// One flag out of the sheet, waving from its pole. UV.x is 0 at the pole.
uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 cell = vec2(0.0);
uniform vec2 cells = vec2(16.0);
uniform float still = 0.0;
varying float fold;
void vertex() {
	float t = still > 0.5 ? 0.6 : TIME;
	float own = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 4.0), vec2(12.9, 78.2))) * 437.5) * 6.0;
	float u = UV.x;
	float a = u * 6.4 - t * 3.2 + own + UV.y * 0.7;
	VERTEX.z += sin(a) * 0.13 * u;
	VERTEX.y -= u * u * 0.10 - sin(a * 0.6) * 0.02 * u;
	fold = cos(a) * u;
}
void fragment() {
	vec2 inside = clamp(UV, vec2(0.012), vec2(0.988));
	vec3 c = texture(sheet, (cell + inside) / cells).rgb;
	ALBEDO = c * (0.93 + 0.13 * fold);
	// A little light through the cloth keeps the shaded side readable.
	EMISSION = c * 0.14;
	ROUGHNESS = 0.9;
}
