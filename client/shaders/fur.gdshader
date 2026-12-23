shader_type spatial;
render_mode specular_schlick_ggx;
// A painted coat with soft light: hair scatters, so shade never ends in a hard edge and the outline glows a little.
// CUSTOM0 is where each point sits when the animal stands still. Mud, water and clothes are painted by that place,
// so they follow every movement.
uniform vec3 coat_tone = vec3(1.0);
uniform sampler2D coat : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float fluff = 0.0;
uniform vec4 glow : source_color = vec4(0.0);
uniform float dirt = 0.0;
uniform float wet = 0.0;
uniform float foam = 0.0;
uniform float swell = 0.0;
// Clothes: two colours, a pattern and the part of the body they cover (back z, front z, lowest y, sleeve y).
uniform vec3 cloth_a = vec3(0.0);
uniform vec3 cloth_b = vec3(0.0);
uniform float cloth = 0.0;
uniform int pattern = 0;
uniform vec4 part = vec4(-1.0, 1.0, 0.0, 0.0);
uniform vec3 neck = vec3(0.0, 1.0, 1.0);
uniform vec3 lean = vec3(0.0, 0.5, 0.8);
// Curled tails rest above the back and stay outside the clothes.
uniform float roof = 9.0;
varying vec3 at;
float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float cloud(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
// Positive inside the garment, in metres to its nearest hem.
float inside(vec3 p) {
	float front = dot(neck - p, lean);
	float low = p.z > part.y - 0.10 ? part.w : part.z;
	return min(min(min(p.z - part.x, front), p.y - low), p.z < part.y - 0.08 ? roof - p.y : 1.0);
}
void vertex() {
	at = CUSTOM0.xyz;
	float on = cloth * smoothstep(0.0, 0.012, inside(at));
	VERTEX += NORMAL * (0.014 * on + swell * (1.0 - on));
}
void fragment() {
	vec3 c = texture(coat, UV).rgb * coat_tone;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	c += (c * 0.45 + 0.045) * edge * (0.75 + 0.5 * fluff) * (1.0 - wet * 0.8);
	c *= mix(1.0, 0.66, wet);
	// Mud climbs from the paws and settles in patches.
	float splash = cloud(at * 17.0) * 0.6 + cloud(at * 43.0) * 0.4;
	float mud = smoothstep(0.62, 0.70, splash + dirt * 0.48 - at.y * 0.34) * step(0.01, dirt);
	c = mix(c, mix(vec3(0.24, 0.135, 0.07), vec3(0.36, 0.22, 0.12), cloud(at * 60.0)), mud * 0.88);
	float suds = smoothstep(0.46, 0.60, cloud(at * 11.0) * 0.72 + cloud(at * 27.0) * 0.28 + foam * 0.62 - 0.32) * step(0.01, foam);
	c = mix(c, vec3(0.93, 0.97, 1.0) * (0.86 + 0.14 * cloud(at * 90.0)), suds);
	ROUGHNESS = mix(1.0, 0.34, max(wet, 0.0) * (1.0 - suds));
	SPECULAR = mix(0.0, 0.55, wet);
	if (cloth > 0.5) {
		float d = inside(at);
		if (d > 0.0) {
			vec3 k = cloth_a;
			float m = 0.0;
			if (pattern == 1) m = step(0.5, fract(at.z * 11.0));
			else if (pattern == 2) m = step(0.72, max(step(0.7, fract(at.z * 13.0)), step(0.7, fract(at.y * 13.0))));
			else if (pattern == 3) { vec2 q = fract(vec2(at.z, at.y + step(0.5, fract(at.z * 6.0)) * 0.06) * 12.0) - 0.5; m = step(length(q), 0.24); }
			else if (pattern == 4) m = step(0.5, fract(at.y * 26.0)) * step(abs(fract(at.z * 9.0) - 0.5), 0.3);
			else if (pattern == 5) m = step(abs(at.x), 0.018) + step(abs(at.z - mix(part.x, part.y, 0.55)), 0.016);
			else if (pattern == 6) m = 1.0 - smoothstep(0.0, 0.006, abs(fract(at.z * 9.0) - 0.5) / 9.0);
			k = mix(k, cloth_b, clamp(m, 0.0, 1.0));
			// Knitted threads up close, a seam and a hem.
			float thread = 0.5 + 0.5 * sin(at.y * 900.0 + sin(at.z * 700.0) * 1.4);
			k *= 0.90 + 0.12 * thread;
			k = mix(k, cloth_b, 1.0 - step(0.016, d));
			k *= 0.72 + 0.28 * smoothstep(0.0, 0.009, d);
			c = k + k * edge * 0.25;
			ROUGHNESS = 0.95;
			SPECULAR = 0.1;
		}
	}
	ALBEDO = mix(c, glow.rgb, glow.a);
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.42) / 1.42, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * soft * mix(0.55, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
	if (SPECULAR_AMOUNT > 0.05) {
		float h = max(0.0, dot(NORMAL, normalize(LIGHT + VIEW)));
		SPECULAR_LIGHT += pow(h, 34.0) * (1.0 - ROUGHNESS) * 0.42 * LIGHT_COLOR * ATTENUATION;
	}
}
