shader_type spatial;
render_mode specular_disabled;
// A human eye drawn from the UV of a small bowl: white, iris, pupil, two lights, upper lid with lashes.
uniform vec4 iris : source_color = vec4(0.35, 0.2, 0.12, 1.0);
uniform vec4 skin : source_color = vec4(0.9, 0.7, 0.55, 1.0);
uniform float lid = 0.0;
uniform float smile = 0.0;
uniform float lash = 0.0;
uniform vec2 look = vec2(0.0);
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	vec2 q = (p - vec2(0.0, 0.02) - look * 0.30) / 0.66;
	float r = length(q);
	vec3 white = mix(vec3(0.80, 0.80, 0.84), vec3(0.97, 0.965, 0.95), smoothstep(0.75, -0.2, p.y)) * mix(0.82, 1.0, smoothstep(1.0, 0.5, length(p)));
	vec3 c = mix(iris.rgb * 1.75 + 0.04, iris.rgb * 0.60, smoothstep(-0.8, 0.7, q.y));
	c *= 0.86 + 0.14 * sin(atan(q.y, q.x) * 21.0) * smoothstep(0.4, 0.8, r);
	c = mix(c, iris.rgb * 0.22, smoothstep(0.74, 0.90, r));
	c = mix(vec3(0.012, 0.01, 0.014), c, smoothstep(0.46, 0.54, r));
	c = mix(c, white, smoothstep(0.95, 1.02, r));
	c = mix(c, vec3(1.0), 1.0 - smoothstep(0.23, 0.29, length(q - vec2(-0.32, 0.40))));
	c = mix(c, vec3(0.92), (1.0 - smoothstep(0.09, 0.14, length(q - vec2(0.34, -0.36)))) * 0.7);
	float top = mix(0.80, -0.62, lid) - p.x * p.x * mix(0.52, -0.25, lid);
	float low = mix(-0.98, -0.62, smile * 0.8) + p.x * p.x * mix(0.30, 0.05, smile) - lid * 0.02;
	c *= mix(0.62, 1.0, smoothstep(0.02, 0.40, top - p.y));
	float shut = max(smoothstep(-0.02, 0.02, p.y - top), smoothstep(-0.02, 0.02, low - p.y));
	c = mix(c, skin.rgb * mix(0.86, 0.96, smoothstep(0.0, 0.5, p.y - top)), shut);
	float thick = 0.055 + 0.06 * lash + 0.03 * abs(p.x);
	c = mix(c, vec3(0.10, 0.06, 0.05), 1.0 - smoothstep(thick, thick + 0.05, abs(p.y - top)));
	ALBEDO = c;
	EMISSION = c * 0.10 * (1.0 - shut);
	ROUGHNESS = 0.35;
}
