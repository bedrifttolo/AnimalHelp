shader_type spatial;
render_mode specular_disabled;
// One of several thin layers around an animal seen up close. Together they become single hairs.
uniform vec3 coat_tone = vec3(1.0);
uniform sampler2D coat : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float layer = 0.0;
uniform float size = 0.02;
uniform float dense = 190.0;
uniform float dirt = 0.0;
uniform float wet = 0.0;
uniform float foam = 0.0;
// 0 natural, 1 teddy, 2 lion, 3 curls, 4 mohawk
uniform int cut = 0;
uniform vec4 face = vec4(0.0, 0.6, 0.4, 0.15);
uniform vec3 neck = vec3(0.0, 1.0, 1.0);
uniform vec3 lean = vec3(0.0, 0.5, 0.8);
uniform float cloth = 0.0;
uniform vec4 part = vec4(-1.0, 1.0, 0.0, 0.0);
uniform float knee = 0.1;
varying vec3 at;
varying float len;
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float cloud(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float suds(vec3 p) {
	return smoothstep(0.46, 0.58, cloud(p * 11.0) * 0.72 + cloud(p * 27.0) * 0.28 + foam * 0.62 - 0.32) * step(0.01, foam);
}
uniform float roof = 9.0;
float inside(vec3 p) {
	float front = dot(neck - p, lean);
	float low = p.z > part.y - 0.10 ? part.w : part.z;
	return min(min(min(p.z - part.x, front), p.y - low), p.z < part.y - 0.08 ? roof - p.y : 1.0);
}
void vertex() {
	at = CUSTOM0.xyz;
	// Short on the face and the paws, longest on the chest, back and tail.
	vec3 nose = vec3(face.x, face.y - face.w * 0.15, face.z + face.w * 0.75);
	len = smoothstep(face.w * 0.98, face.w * 1.75, distance(at, nose));
	len *= mix(0.25, 1.0, smoothstep(knee * 0.3, knee * 1.5, at.y));
	float mane = smoothstep(-0.16, 0.0, dot(at - neck, lean)) * (1.0 - smoothstep(face.w * 0.9, face.w * 1.9, max(0.0, at.z - face.z)));
	if (cut == 1) len = mix(len, 1.0, 0.55) * 1.15;
	if (cut == 2) len *= mix(0.05, 3.3, mane);
	if (cut == 4) len = mix(len * 0.10, 5.2, smoothstep(0.040, 0.014, abs(at.x)) * smoothstep(neck.y - 0.16, neck.y + 0.02, at.y) * step(at.z, face.z + face.w * 0.5));
	if (cloth > 0.5) len *= 1.0 - step(0.0, inside(at));
	len *= size;
	vec3 out_ = NORMAL * len * layer;
	// Hair falls. Long hair falls more, and curls wind on the way out.
	float fall = layer * layer * len;
	out_.y -= fall * (0.4 + 3.4 * len) * (1.0 + wet);
	if (cut == 3) out_ += vec3(sin(at.y * 90.0 + layer * 7.0), cos(at.z * 90.0 + layer * 7.0), sin(at.x * 90.0 + layer * 7.0)) * 0.013 * layer;
	float soap = suds(at);
	VERTEX += mix(out_ * mix(1.0, 0.45, wet), NORMAL * layer * (0.012 + 0.036 * cloud(at * 21.0)), soap);
	len = max(len, soap * 0.03);
}
void fragment() {
	if (len < 0.0014) discard;
	vec2 p = UV * dense * mix(1.0, 0.7, wet);
	if (cut == 3) p += 0.7 * vec2(sin(UV.y * dense * 0.5 + layer * 5.0), cos(UV.x * dense * 0.5 + layer * 5.0));
	vec2 id = floor(p);
	vec2 q = fract(p) - 0.5 + (vec2(hash(id + 3.1), hash(id + 7.7)) - 0.5) * 0.5;
	float high = 0.42 + 0.58 * hash(id);
	float slim = 0.60 * (1.0 - layer / high);
	float soap = suds(at);
	if (soap > 0.5) {
		if (layer > 0.55 + 0.55 * cloud(at * 40.0)) discard;
	} else if (layer > high || length(q) > slim) discard;
	vec3 c = texture(coat, UV).rgb * coat_tone;
	float shade = mix(0.70, 1.10, layer) * (0.90 + 0.2 * hash(id + 19.0));
	c *= shade * mix(1.0, 0.7, wet);
	c = mix(c, vec3(0.30, 0.18, 0.10), clamp(dirt * 1.3 - at.y * 0.9 - hash(id + 4.0) * 0.5, 0.0, 0.8));
	c = mix(c, mix(vec3(0.72, 0.86, 0.95), vec3(0.99, 1.0, 1.0), smoothstep(0.1, 0.9, layer * 0.5 + cloud(at * 34.0) * 0.6)), step(0.5, soap));
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.42) / 1.42, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * soft * mix(0.55, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
}
