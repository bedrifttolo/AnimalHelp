shader_type spatial;
render_mode specular_disabled;
// Iris, pupil, two lights and both lids, drawn from the UV of a small bowl.
uniform vec4 iris : source_color = vec4(0.35, 0.2, 0.12, 1.0);
uniform vec4 skin : source_color = vec4(0.8, 0.6, 0.4, 1.0);
uniform float slit = 0.0;
uniform float lid = 0.0;
uniform float smile = 0.0;
uniform vec2 look = vec2(0.0);
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	vec2 q = p - look * 0.16;
	float r = length(q);
	vec3 c = mix(iris.rgb * 1.55 + 0.03, iris.rgb * 0.62, smoothstep(-0.75, 0.7, q.y));
	c *= 0.86 + 0.14 * sin(atan(q.y, q.x) * 23.0) * smoothstep(0.35, 0.8, r);
	c = mix(c, iris.rgb * 0.18, smoothstep(0.70, 0.86, r));
	c = mix(c, vec3(0.05, 0.03, 0.03), smoothstep(0.86, 0.93, r));
	float pupil = mix(r / 0.56, length(q / vec2(0.27, 0.66)), slit);
	c = mix(vec3(0.012, 0.01, 0.014), c, smoothstep(0.90, 1.06, pupil));
	c = mix(c, vec3(1.0), 1.0 - smoothstep(0.17, 0.22, length(p - vec2(-0.27, 0.36))));
	c = mix(c, vec3(0.9), (1.0 - smoothstep(0.07, 0.11, length(p - vec2(0.27, -0.30)))) * 0.75);
	c *= mix(0.55, 1.0, smoothstep(0.98, 0.45, p.y + 0.12));
	c = mix(c, vec3(0.05, 0.03, 0.03), smoothstep(0.93, 0.99, length(p)));
	// Upper lid comes down in an arc; the lower one lifts when the animal is content.
	float top = mix(1.15, -0.42, lid) - p.x * p.x * mix(0.25, -0.30, lid);
	float low = mix(-1.3, -0.40, max(smile, lid * 0.75)) - p.x * p.x * mix(0.3, 0.28, smile);
	float shut = max(smoothstep(-0.03, 0.03, p.y - top), smoothstep(-0.03, 0.03, low - p.y));
	float lash = max(1.0 - smoothstep(0.05, 0.12, abs(p.y - top)), (1.0 - smoothstep(0.03, 0.09, abs(p.y - low))) * 0.8);
	c = mix(c, skin.rgb * (0.80 + 0.12 * p.y), shut);
	c = mix(c, vec3(0.07, 0.04, 0.04), lash * step(0.02, max(lid, smile)));
	ALBEDO = c;
	EMISSION = c * 0.16 * (1.0 - shut);
	ROUGHNESS = 0.4;
}
