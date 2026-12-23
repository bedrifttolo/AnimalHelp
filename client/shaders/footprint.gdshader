shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Colour and pattern both tell if the place is free: framed dots or crossing stripes.
uniform bool ok = true;
uniform vec2 cells = vec2(4.0);
// The simple renderer wants display colours here; the other two want linear ones.
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
void fragment() {
	vec2 p = UV * cells;
	vec2 q = min(p, cells - p);
	float frame = 1.0 - smoothstep(0.08, 0.12, min(q.x, q.y));
	float dots = 1.0 - smoothstep(0.13, 0.17, length(fract(p) - 0.5));
	float bars = smoothstep(0.42, 0.5, abs(fract((p.x + p.y) * 0.9) - 0.5) * 2.0 - 0.1);
	ALBEDO = tone(ok ? vec3(0.18, 0.72, 0.42) : vec3(0.93, 0.23, 0.12));
	ALPHA = max(frame * 0.95, 0.22 + 0.5 * (ok ? dots : bars));
}
