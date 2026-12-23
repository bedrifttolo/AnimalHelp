shader_type canvas_item;
// Sky with soft clouds that drift slowly, behind the opening picture.
uniform vec4 high : source_color = vec4(0.35, 0.70, 0.92, 1.0);
uniform vec4 low : source_color = vec4(0.86, 0.95, 0.98, 1.0);
uniform vec4 cloud : source_color = vec4(1.0, 0.99, 0.96, 1.0);
uniform float pace = 0.008;
uniform float wide = 1.78;
float dice(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float soft(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dice(i), dice(i + vec2(1, 0)), f.x), mix(dice(i + vec2(0, 1)), dice(i + vec2(1, 1)), f.x), f.y);
}
float puff(vec2 p) {
	float v = 0.0, a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * soft(p); p = p * 2.1 + 3.7; a *= 0.5; }
	return v;
}
void fragment() {
	vec2 p = vec2(UV.x * wide, UV.y);
	vec3 c = mix(high.rgb, low.rgb, smoothstep(0.0, 0.55, UV.y));
	vec2 q = vec2(p.x + TIME * pace, p.y * 2.3) * 2.6;
	float d = puff(q), under = puff(q + vec2(0.02, -0.16));
	float a = smoothstep(0.50, 0.66, d);
	c = mix(c, mix(cloud.rgb * 0.90, cloud.rgb, smoothstep(-0.05, 0.10, d - under + 0.03)), a * 0.92);
	COLOR = vec4(c, 1.0);
}
