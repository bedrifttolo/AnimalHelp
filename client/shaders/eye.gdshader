shader_type spatial;
render_mode specular_disabled;
// Iris, pupil, two lights and both lids, drawn from the UV of a small bowl. The lids take the colour of the coat.
#include "res://shaders/soft.gdshaderinc"
uniform vec4 iris : source_color = vec4(0.35, 0.2, 0.12, 1.0);
uniform vec4 skin : source_color = vec4(0.8, 0.6, 0.4, 1.0);
uniform vec4 mark : source_color = vec4(0.4, 0.3, 0.2, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform float slit = 0.0;
uniform float lid = 0.0;
uniform float smile = 0.0;
uniform vec2 look = vec2(0.0);
uniform float focus = 0.0;
// Old eyes turn a little milky.
uniform float haze = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	vec2 q = p - look * 0.16;
	float r = length(q);
	float a = atan(q.y, q.x);
	float w = fwidth(p.y) + 0.004;
	// Lighter below, where the light falls through, with fine rays and a dark rim.
	vec3 deep = iris.rgb * 0.52;
	vec3 lit = min(iris.rgb * 1.75 + vec3(0.05, 0.03, 0.01), vec3(1.0));
	vec3 c = mix(lit, deep, smoothstep(-0.70, 0.62, q.y));
	c *= 0.90 + 0.10 * sin(a * 23.0) * smoothstep(0.30, 0.75, r) + 0.05 * sin(a * 41.0 + 2.0) * smoothstep(0.45, 0.8, r);
	c = mix(c, iris.rgb * 0.20, smoothstep(0.72, 0.90, r));
	c = mix(c, vec3(0.022, 0.014, 0.014), smoothstep(0.88, 0.96, r));
	float pupil = mix(r / 0.50, length(q / vec2(0.30, 0.66)), slit) / (1.0 + 0.24 * focus);
	c = mix(vec3(0.008, 0.006, 0.009), c, smoothstep(0.92, 1.06, pupil));
	c = mix(c, vec3(0.34, 0.42, 0.50), haze * (1.0 - smoothstep(0.55, 1.0, r)) * 0.55);
	// Shade from the upper lid, sky on the cornea, one large light and a small one opposite.
	c *= mix(0.42, 1.0, 1.0 - smoothstep(0.30, 0.98, p.y + 0.10));
	c += vec3(0.10, 0.14, 0.20) * (1.0 - smoothstep(0.10, 0.62, length((p - vec2(0.10, 0.50)) * vec2(0.9, 1.3)))) * 0.55;
	c = mix(c, vec3(1.0), 1.0 - smoothstep(0.170, 0.215, length((p - vec2(-0.27, 0.34)) * vec2(1.0, 0.92))));
	c = mix(c, vec3(0.92), (1.0 - smoothstep(0.070, 0.105, length(p - vec2(0.29, -0.30)))) * 0.8);
	c = mix(c, vec3(0.022, 0.014, 0.014), smoothstep(0.93, 0.99, length(p)));
	// The upper lid comes down in an arc; the lower one lifts when the animal is content.
	float top = mix(1.15, -0.42, lid) - p.x * p.x * mix(0.25, -0.30, lid);
	float low = mix(-1.3, -0.40, max(smile, lid * 0.75)) - p.x * p.x * mix(0.3, 0.28, smile);
	low = mix(low, top + 0.08, smoothstep(0.55, 1.0, lid));
	float shut = max(smoothstep(-w, w, p.y - top), smoothstep(-w, w, low - p.y));
	float lash = max(1.0 - smoothstep(0.05, 0.12, abs(p.y - top)), (1.0 - smoothstep(0.03, 0.09, abs(p.y - low))) * 0.8);
	// COLOR.g and COLOR.b say how much of the dark and of the light colour lies round the eye.
	vec2 k = smoothstep(vec2(0.13), vec2(0.56), COLOR.gb);
	k /= max(1.0, k.x + k.y);
	vec3 fur = mix(skin.rgb * (1.0 - k.x - k.y) + mark.rgb * k.x + pale.rgb * k.y, vec3(0.03, 0.018, 0.018), 0.12 + 0.10 * p.y);
	fur = fur * 1.10 / (1.0 + 0.46 * fur) * mix(0.80, 1.05, smoothstep(-0.6, 0.8, p.y));
	// The lids of the old are as grey as the fur around them.
	fur = mix(fur, vec3(dot(fur, vec3(0.3, 0.59, 0.11))) * 0.75 + 0.17, haze * 0.75);
	c = mix(c, fur, shut);
	c = mix(c, vec3(0.030, 0.018, 0.018), lash * step(0.02, max(lid, smile)));
	ALBEDO = c * mix(0.94, 1.0, shut);
	// The eye catches light in every weather.
	EMISSION = c * 0.26 * (1.0 - shut);
	ROUGHNESS = 1.0;
	gloss = vec3(0.10 * (1.0 - shut), 60.0, 0.0);
}
