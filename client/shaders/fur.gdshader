shader_type spatial;
render_mode specular_disabled;
// The coat of a dog or a cat, in the same light as the people. The picture says which areas are dark, light or lines, and
// the colours belong to the single animal. UV2 lies along the hair, in metres. CUSTOM0 is where each point sits when the
// animal stands still: mud, water and clothes are placed by that, so they follow every movement.
#include "res://shaders/soft.gdshaderinc"
uniform sampler2D coat : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D smooth_hair : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D long_hair : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 base = vec3(0.8, 0.6, 0.4);
uniform vec3 mark = vec3(0.5, 0.3, 0.2);
uniform vec3 pale = vec3(1.0, 0.95, 0.85);
// 0 plain, 1 merle, 2 brindle, 3 ticked, 4 silver tips, 5 smoke
uniform int blend = 0;
uniform bool bare = false; // skin without hair
// How long the hair is in metres, how much of it lies in locks, and how it is cut: 0 natural, 1 teddy, 2 lion, 3 curls, 4 mohawk
uniform float size = 0.004;
uniform float shag = 0.0;
uniform int cut = 0;
uniform bool hat = false;
uniform vec4 glow : source_color = vec4(0.0);
uniform float dirt = 0.0;
uniform float open = 0.0;
uniform float wet = 0.0;
uniform float foam = 0.0;
// Clothes: two colours, a pattern and the part of the body they cover (back z, front z, lowest y, sleeve y).
uniform vec3 cloth_a = vec3(0.0);
uniform vec3 cloth_b = vec3(0.0);
uniform float cloth = 0.0;
uniform int pattern = 0;
// The grey of old age: first the snout and the brows, then the cheeks, and a little silver everywhere.
uniform float grey = 0.0;
// The left eye on the resting animal and how large it is, and how far the eyes look outwards.
uniform vec4 eyes = vec4(0.1, 0.8, 0.6, 0.05);
uniform float squint = 0.42;
// The mouth: height at the front, the size of the snout, and where it begins and ends. Then how far the corners go up and how
// much it lifts under the nose, and how high the nose sits.
uniform vec4 lips = vec4(-9.0, 0.1, 1.0, 0.0);
uniform vec4 smile = vec4(0.40, 0.09, 0.0, 0.74); // the last: how far back the line is drawn
uniform vec4 face = vec4(0.0, 0.6, 0.4, 0.15);
uniform vec4 part = vec4(-1.0, 1.0, 0.0, 0.0);
uniform vec3 neck = vec3(0.0, 1.0, 1.0);
uniform vec3 lean = vec3(0.0, 0.5, 0.8);
// Curled tails rest above the back and stay outside the clothes.
uniform float roof = 9.0;
varying vec3 at;
varying float len;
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
#include "res://shaders/coat.gdshaderinc"
vec3 silver(vec3 c, vec3 p) {
	vec3 q = (p - face.xyz) / face.w;
	q.x = abs(q.x);
	float snout = 1.0 - smoothstep(0.45, 0.62 + 0.55 * grey, length((q - vec3(0.0, -0.32, 0.95)) * vec3(1.0, 1.1, 0.8)));
	float brow = (1.0 - smoothstep(0.12, 0.34, length((q - vec3(0.42, 0.44, 0.80)) * vec3(0.8, 1.3, 0.7)))) * 0.85;
	float speck = 0.5 * cloud(p * 70.0) + 0.5 * cloud(p * 31.0);
	float much = max(snout, brow) * smoothstep(0.0, 0.45, grey) * (0.70 + 0.30 * speck);
	float lum = dot(c, vec3(0.3, 0.59, 0.11));
	// The rest of the coat only fades.
	c = mix(c, vec3(0.75 * lum + 0.12), 0.34 * grey * (0.75 + 0.5 * speck));
	return mix(c, vec3(0.62, 0.61, 0.60) + 0.25 * lum, clamp(much, 0.0, 0.92));
}
// Positive inside the garment, in metres to its nearest hem.
float inside(vec3 p) {
	float front = dot(neck - p, lean);
	float low = p.z > part.y - 0.10 ? part.w : part.z;
	return min(min(min(p.z - part.x, front), p.y - low), p.z < part.y - 0.08 ? roof - p.y : 1.0);
}
// Foam lies in round heaps.
float suds(vec3 p) {
	return smoothstep(0.46, 0.56, cloud(p * 11.0) * 0.72 + cloud(p * 27.0) * 0.28 + foam * 0.62 - 0.32) * step(0.01, foam);
}
void vertex() {
	at = CUSTOM0.xyz;
	// Longest on the chest, the back and the tail. A haircut changes where.
	len = COLOR.a;
	float mane = smoothstep(-0.16, 0.0, dot(at - neck, lean)) * (1.0 - smoothstep(face.w * 0.9, face.w * 1.9, max(0.0, at.z - face.z)));
	if (cut == 1) len = mix(len, 1.0, 0.45) * step(0.02, COLOR.a);
	if (cut == 2) len *= mix(0.05, 2.6, mane);
	if (cut == 4) len = mix(len * 0.10, 4.2, smoothstep(0.050, 0.016, abs(at.x)) * smoothstep(neck.y - 0.16, neck.y + 0.02, at.y) * step(at.z, face.z + face.w * 0.5) * step(0.02, COLOR.a));
	if (hat && at.y > face.y && distance(at, face.xyz) < face.w * 2.0) len *= 1.0 - smoothstep(0.24, 0.52, (at.y - face.y) / face.w);
	len *= size;
	float on = cloth * smoothstep(0.0, 0.012, inside(at));
	// Tufts rise a little here and there. The same place always rises as much, so the coat never comes apart at a seam.
	float high = 0.35 + 0.65 * mix(0.5, cloud(at * vec3(34.0, 24.0, 34.0)), shag);
	float tip = len * (0.30 + 0.95 * high) * mix(1.0, 0.30, wet) * (1.0 - on);
	vec3 way = NORMAL * 0.90 + vec3(0.0, -0.40 * high * smoothstep(0.01, 0.05, len), -0.12 * high);
	VERTEX += way * tip + NORMAL * 0.014 * on;
	if (foam > 0.01) VERTEX += NORMAL * suds(at) * (0.010 + 0.034 * cloud(at * 21.0)) * step(0.02, COLOR.a);
}
// Deeper: darker and fuller. Lighter: as if the sun had bleached the tips.
vec3 deeper(vec3 c) {
	return c * mix(vec3(0.50), c / max(0.02, max(c.r, max(c.g, c.b))), 0.55) * 0.92;
}
vec3 paler(vec3 c) {
	return c * 1.42 + vec3(0.040, 0.033, 0.024) * smoothstep(-0.02, 0.20, max(c.r, c.g));
}
// Bright colours give way a little to the sun, and all keep their strength. The outline glows, as hair does against the light.
vec3 furry(vec3 c, vec3 normal, vec3 view, mat4 inv_view, float ao) {
	c = max(vec3(0.0), mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.04));
	c = c * 1.18 / (1.0 + 0.46 * c);
	float side = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
	float up = (inv_view * vec4(normal, 0.0)).y * 0.5 + 0.5;
	vec3 deep = mix(c * c * 0.40 + c * vec3(0.36, 0.31, 0.32), c, smoothstep(0.0, 1.0, ao));
	return deep * mix(vec3(0.82, 0.80, 0.86), vec3(1.06, 1.05, 1.02), up) + (c * 0.42 + vec3(0.020, 0.020, 0.024)) * pow(side, 2.6) * (0.35 + 0.65 * up);
}
// 1 on the line of the mouth and on the small one from there up to the nose.
float smiling(vec3 p) {
	float t = (lips.z - p.z) / (lips.z - lips.w);
	float q = p.x / (0.15 * lips.y);
	float h = lips.x + lips.y * (smile.x * pow(clamp(t, 0.0, 1.2), 2.2) + smile.y * exp(-q * q));
	float px = max(fwidth(p.y), fwidth(p.x));
	float w = mix(0.0034, 0.0010, smoothstep(0.30, 0.78, t));
	float line = (1.0 - smoothstep(w, w + 0.0018 + px * 0.7, abs(p.y - h))) * (1.0 - smoothstep(smile.w - 0.08, smile.w + 0.08, t));
	float cleft = (1.0 - smoothstep(0.0011, 0.0030 + px * 0.7, abs(p.x))) * smoothstep(h - 0.002, h + 0.002, p.y) * (1.0 - smoothstep(smile.z, smile.z + 0.01, p.y)) * (1.0 - smoothstep(0.30, 0.50, t));
	return max(line, cleft * 0.85);
}
void fragment() {
	vec4 area = texture(coat, UV);
	vec3 b = linear(base);
	vec3 m = linear(mark);
	vec3 l = linear(pale);
	vec2 far = fwidth(UV2);
	float near = 1.0 - smoothstep(0.0010, 0.0045, max(far.x, far.y));
	vec4 fine = texture(smooth_hair, UV2 / 0.24);
	vec4 lock_ = texture(long_hair, UV2 / 0.24);
	float locks = shag * smoothstep(0.0, 0.30, COLOR.a) * mix(1.0, 0.85, wet);
	float s = mix(mix(0.5, fine.b, near), lock_.b, locks);
	float hairy = bare ? 0.12 : 1.0;
	if (blend == 1) {
		float spots = smoothstep(0.53, 0.60, cloud(at * 8.5 + 3.0) * 0.8 + cloud(at * 26.0) * 0.2);
		b = mix(b, m, spots);
	} else if (blend == 2) {
		float bars = smoothstep(0.50, 0.75, abs(sin(at.z * 78.0 + at.y * 34.0 + cloud(at * 11.0) * 7.0)));
		b = mix(b, m, bars * 0.72);
	}
	// Where two colours meet, single hairs of one lie over the other.
	vec2 k_ = area.rg + (s - 0.5) * 0.62 * hairy * near * smoothstep(0.0, 0.12, area.rg) * smoothstep(1.0, 0.88, area.rg);
	// Broad brush strokes show from far away, single hairs from close by.
	float stroke = texture(long_hair, UV2 / vec2(0.34, 0.95)).b - 0.5;
	k_ += stroke * 0.42 * hairy * smoothstep(0.04, 0.30, area.rg) * smoothstep(0.96, 0.70, area.rg);
	k_ = smoothstep(vec2(0.13), vec2(0.56), k_);
	k_ /= max(1.0, k_.r + k_.g);
	vec3 c = b * (1.0 - k_.r - k_.g) + m * k_.r + l * k_.g;
	// Several shades in every coat: over the body, and from hair to hair.
	float tone = (area.a - 0.5) * 2.0 * mix(1.0, 0.55, k_.g);
	float hair = clamp((s - 0.5) * 2.0, -1.0, 1.0) * mix(0.75, 1.0, locks) * hairy;
	// Behind the face the coat lies in larger tufts, light at the tips and darker where one tuft goes under the next.
	float body = smoothstep(face.w * 1.05, face.w * 1.55, length(at - face.xyz)) * hairy;
	float tuft = texture(long_hair, UV2 / vec2(0.62, 1.30) + 0.37).b - 0.5 + (cloud(at * vec3(19.0, 19.0, 9.0)) - 0.5) * 0.45;
	float way = clamp(tone * 0.92 + hair * 0.80 + stroke * mix(1.75, 2.30, body) + tuft * 1.55 * body, -1.0, 1.0);
	c = way < 0.0 ? mix(c, deeper(c), -way * mix(0.95, 0.40, k_.g)) : mix(c, paler(c), way * 0.85);
	if (blend == 3) c = mix(c, m, smoothstep(0.62, 0.78, fine.b) * 0.45 * near);
	if (blend == 4) c = mix(c, m, smoothstep(0.25, 0.75, lock_.a) * 0.35 * smoothstep(0.4, 0.7, at.y / max(0.1, neck.y)));
	if (blend == 5) c = mix(l, c, smoothstep(0.18, 0.55, mix(fine.b, lock_.b, locks) + 0.25));
	if (bare) {
		// Skin without hair is never even: rosy patches, and fine folds across the brow, the neck and the legs.
		float patch_ = cloud(at * 13.0) * 0.6 + cloud(at * 31.0) * 0.4;
		c = mix(c, c * vec3(1.05, 0.74, 0.70), smoothstep(0.42, 0.72, patch_) * 0.55);
		float wave = at.y * 120.0 + cloud(at * vec3(9.0, 5.0, 9.0)) * 7.0 + abs(at.x) * 26.0;
		float fold = pow(abs(sin(wave * 0.5)), 14.0) * smoothstep(0.35, 0.62, cloud(at * vec3(16.0, 11.0, 16.0) + 3.0));
		float brow = smoothstep(0.02, 0.10, at.y - eyes.y) * smoothstep(0.17, 0.05, abs(at.x));
		float throat = smoothstep(0.30, 0.06, abs(dot(at - neck, lean)));
		c = mix(c, c * vec3(0.80, 0.60, 0.56), fold * max(brow, throat * 0.8) * 0.75);
	}
	if (grey > 0.01) c = silver(c, at);
	vec3 skin = mix(vec3(0.74, 0.27, 0.24), c, 0.20);
	c = mix(c, skin, COLOR.g * 0.88);
	c = mix(c, mix(vec3(0.022, 0.012, 0.012), c * 0.16, 0.45), max(area.b * 0.86, smiling(at) * 0.90) * (1.0 - COLOR.b));
	// Behind the lips it is red when the mouth is open. A shut mouth is only a dark line.
	c = mix(c, mix(c * 0.16, vec3(0.30, 0.055, 0.060), smoothstep(0.03, 0.16, open)), COLOR.b);
	// A soft dark rim round the eyes, as if drawn with kohl.
	vec3 e_ = vec3(abs(at.x), at.y, at.z) - eyes.xyz;
	vec3 out_ = vec3(sin(squint), 0.0, cos(squint));
	float ring = length((e_ - out_ * dot(e_, out_)) * vec3(1.0, 0.94, 1.0)) / eyes.w;
	float rim = (1.0 - smoothstep(1.03, 1.30, ring + 0.10 * e_.y / eyes.w)) * smoothstep(-0.9, -0.5, dot(e_, out_) / eyes.w) * (1.0 - smoothstep(0.30, 0.75, dot(e_, out_) / eyes.w));
	c = mix(c, mix(vec3(0.020, 0.011, 0.010), c * 0.22, 0.35), rim * 0.88);
	vec2 slope = mix((fine.rg - 0.5) / 1.1 * 0.55 * near, (lock_.rg - 0.5) / 0.62 * 0.80, locks) * hairy * (1.0 - COLOR.b) * (1.0 - 0.8 * COLOR.g);
	float shine = mix(0.030, 0.018, locks);
	float sharp = 12.0;
	c *= mix(1.0, 0.74, wet);
	shine = mix(shine, 0.10, wet);
	sharp = mix(sharp, 38.0, wet);
	if (dirt > 0.01) {
		c = soil(c, at);
		shine *= 1.0 - 0.7 * dirt;
	}
	float ao = COLOR.r;
	if (foam > 0.01) {
		float soap = suds(at);
		c = mix(c, vec3(0.90, 0.95, 0.99) * (0.80 + 0.20 * smoothstep(0.2, 0.8, cloud(at * 60.0))), soap);
		slope *= 1.0 - soap;
		shine = mix(shine, 0.10, soap);
		ao = mix(ao, 1.0, soap * 0.5);
	}
	if (cloth > 0.5) {
		float d = inside(at);
		if (d > 0.0) {
			vec3 k = cloth_a;
			float w = 0.0;
			vec2 e = vec2(fwidth(at.z), fwidth(at.y));
			if (pattern == 1) w = smoothstep(-0.02, 0.02, abs(fract(at.z * 11.0) - 0.5) - 0.25);
			else if (pattern == 2) w = 0.5 * smoothstep(0.30, 0.34, abs(fract(at.z * 13.0) - 0.5)) + 0.5 * smoothstep(0.30, 0.34, abs(fract(at.y * 13.0) - 0.5));
			else if (pattern == 3) { vec2 q = fract(vec2(at.z, at.y + step(0.5, fract(at.z * 6.0)) * 0.06) * 12.0) - 0.5; w = smoothstep(0.26, 0.22, length(q)); }
			else if (pattern == 4) w = step(0.5, fract(at.y * 26.0)) * step(abs(fract(at.z * 9.0) - 0.5), 0.3);
			else if (pattern == 5) w = step(abs(at.x), 0.018) + step(abs(at.z - mix(part.x, part.y, 0.55)), 0.016);
			else if (pattern == 6) w = 1.0 - smoothstep(0.0, 0.006, abs(fract(at.z * 9.0) - 0.5) / 9.0);
			k = mix(k, cloth_b, clamp(w, 0.0, 1.0));
			// Knitted up close, with a ribbed hem and soft folds that follow the body.
			float close_ = 1.0 - smoothstep(0.0012, 0.0045, max(e.x, e.y));
			float hem = 1.0 - smoothstep(0.015, 0.017, d);
			vec2 n = vec2(at.z * 105.0, at.y * 88.0);
			float x = abs(fract(n.x) - 0.5) * 2.0;
			float stitch = abs(fract(n.y + x * 0.45) - 0.5) * 2.0;
			float rib = sin(at.z * 420.0);
			k = mix(k, cloth_b, hem);
			k *= mix(1.0, mix(0.84 + 0.24 * stitch, 0.86 + 0.20 * (rib * 0.5 + 0.5), hem), close_);
			float fold = sin(at.z * 34.0 + cloud(at * 9.0) * 5.0 + at.y * 12.0) * smoothstep(0.03, 0.09, d);
			k *= 1.0 + 0.05 * fold;
			k *= mix(0.62, 1.0, smoothstep(0.0, 0.007, d)) * mix(0.80, 1.0, smoothstep(0.0, 0.005, abs(d - 0.016)));
			c = k;
			slope = vec2(0.0);
			shine = 0.012;
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(0.0, 0.0, 0.10 * cos(at.z * 34.0 + cloud(at * 9.0) * 5.0 + at.y * 12.0), 0.0)).xyz * smoothstep(0.03, 0.09, d));
		}
	}
	if (slope != vec2(0.0)) NORMAL = raised(NORMAL, VERTEX, UV2, slope);
	vec3 wet_in = c * mix(0.35, 1.0, ao);
	c = furry(c, NORMAL, VIEW, INV_VIEW_MATRIX, smoothstep(0.10, 0.95, ao));
	c = mix(c, wet_in, COLOR.b);
	ALBEDO = mix(c, glow.rgb, glow.a);
	ROUGHNESS = 1.0;
	gloss = vec3(shine * smoothstep(0.2, 0.8, ao) * (1.0 - COLOR.b), sharp, 0.0);
}
