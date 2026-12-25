shader_type spatial;
render_mode specular_disabled;
// Skin, and a face drawn on it. UV is the face laid flat: how far round from the nose, and how high. Every feature is a
// formula, so it is as sharp close up as far away, and every measure of it can be chosen.
#include "res://shaders/soft.gdshaderinc"
uniform vec3 skin = vec3(0.95, 0.78, 0.63);
uniform float ears = 1.0; // hair may lie over them
uniform float her = 0.0; // a woman's face: a finer nose
uniform float ghost = 0.0; // a plain figure for the shop, without a face
// What the clothes hide: up to where on the arm, up to where on the leg, the trunk from and to, and the feet.
uniform vec2 sleeve = vec2(0.0);
uniform vec2 leg = vec2(0.0);
uniform vec2 leg2 = vec2(0.0); // under socks and shoes
uniform vec2 trunk = vec2(0.0);
uniform bool pit = false; // the sides up under the arms, inside a sleeve
uniform float glove = 0.0;
// Eyes: half width, half height, how almond shaped, tilt. Then distance, height, size of the iris, heaviness of the lid.
uniform vec4 eye = vec4(0.0405, 0.0265, 0.62, 0.10);
uniform vec4 eye_at = vec4(0.0745, 0.024, 0.0215, 0.10);
uniform float eye_low = 0.30; // how deep the lower lid hangs below the line between the corners, as a share of the upper
uniform vec3 iris = vec3(0.36, 0.23, 0.13);
uniform vec3 iris2 = vec3(-1.0);
uniform int pupil = 0;
uniform float lash = 0.35;
uniform vec3 shadow_tone = vec3(0.6, 0.3, 0.5);
uniform float shadow = 0.0;
uniform float liner = 0.0;
// Brows: height, length, thickness, arch. Then slope, taper, where they begin, how loose the hairs are.
uniform vec4 brow = vec4(0.083, 0.068, 0.0088, 0.012);
uniform vec4 brow_at = vec4(-0.004, 0.60, 0.034, 0.4);
uniform vec3 brow_tone = vec3(0.3, 0.18, 0.1);
// Mouth: half width, upper lip, lower lip, height.
uniform vec4 mouth = vec4(0.047, 0.0085, 0.0118, -0.101);
uniform vec3 lip_tone = vec3(0.8, 0.3, 0.35);
uniform float lipstick = 0.0;
uniform float nose_z = -0.038;
uniform float nose_w = 1.0;
uniform vec3 blush_tone = vec3(0.95, 0.44, 0.45);
uniform float blush = 0.35;
uniform float freckles = 0.0;
uniform float mole = 0.0;
uniform float age = 0.0;
uniform float stubble = 0.0;
uniform vec3 beard_tone = vec3(0.3, 0.2, 0.1);
uniform sampler2D paint : source_color, filter_linear_mipmap, repeat_disable, hint_default_transparent;
uniform float painted = 0.0;
// The feeling right now.
uniform float lid = 0.0;
uniform float wink = 0.0;
uniform vec2 look = vec2(0.0);
uniform vec4 feel = vec4(0.5, 0.0, 0.0, 0.0); // smile, open, crooked, pout
uniform vec4 lift = vec4(0.0); // brows: inner left, outer left, inner right, outer right
uniform float squint = 0.0;
uniform float wide = 0.0;
uniform float tears = 0.0;
uniform float fringe = 0.0; // hair throws shade on the forehead
uniform vec3 worn_to = vec3(-9.0); // where sleeves, trouser legs and the neck of the cloth stop: shade just beyond them
uniform float behind = 0.0; // a shirt under a jacket steps back from the camera, and the chest does so before it
varying flat int part;
void vertex() {
	part = int(UV2.x + 0.5);
	if (behind > 0.0 && part == 0) {
		float under_shirt = 1.0 - smoothstep(1.045, 1.085, UV.y);
		VERTEX -= normalize((inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 1.0, 0.0)).xyz) * behind * under_shirt;
	}
}
float cover(float d, float soft) {
	return 1.0 - smoothstep(-soft, soft, d);
}
// A stroke that begins broad, sags a little and ends in a point.
float spike(vec2 d, vec2 way, float sag, float wide_) {
	float t = clamp(dot(d, way) / dot(way, way), 0.0, 1.0);
	d += normalize(vec2(-way.y, way.x)) * sag * 4.0 * (t - t * t);
	return length(d - way * t) - wide_ * (1.0 - t * 0.98);
}
// Where the edge of the upper lid is at x, also while the eye closes.
float edge_at(float x, float open) {
	float k = 1.0 - x * x;
	return eye.y * mix(-pow(k, 0.62) * eye_low * (1.0 + 0.34 * x) * 0.80 - 0.05 * pow(k, eye.z), pow(k, eye.z), open);
}
vec3 eye_drawn(vec3 c, vec2 p, float aa) {
	float s = p.x < 0.0 ? -1.0 : 1.0;
	// The head is narrower than its chart, so round things are drawn a little wider here.
	vec2 e = vec2((p.x * s - eye_at.x) * 0.90, p.y - eye_at.y);
	if (abs(e.x) > 0.095 || abs(e.y) > 0.080) return c;
	float ca = cos(eye.w);
	float sa = sin(eye.w);
	e = vec2(ca * e.x + sa * e.y, -sa * e.x + ca * e.y);
	vec2 q = e / eye.xy;
	float open = 1.0 - max(lid, s > 0.0 ? wink : 0.0);
	float x = clamp(q.x, -1.0, 1.0);
	float bow = pow(max(0.0, 1.0 - x * x), eye.z);
	float top = bow * (1.0 + 0.06 * x + 0.16 * wide);
	float low = -pow(max(0.0, 1.0 - x * x), 0.62) * eye_low * (1.0 + 0.34 * x);
	low = mix(low, top, clamp(squint, 0.0, 0.9) * 0.55);
	// A heavy lid lies flat over the eye.
	float heavy = min(top, 1.0 - 2.0 * eye_at.w + 0.35 * (top - 1.0 + 2.0 * eye_at.w));
	top = mix(low * 0.80 - 0.05 * bow, heavy, open);
	low = min(low, top);
	float inside_x = abs(q.x) - 1.0;
	float up = (q.y - top) * eye.y;
	float down = (low - q.y) * eye.y;
	// The hollow round the eye is warmer and darker, most of all towards the nose and under the brow.
	float ring = length((e - vec2(-0.010, 0.026)) / vec2(0.066, 0.040));
	c = mix(c, c * vec3(0.88, 0.70, 0.60), (1.0 - smoothstep(0.35, 1.05, ring)) * 0.30);
	float corner = length((e - vec2(-eye.x * 1.14, 0.012)) / vec2(0.017, 0.034));
	c = mix(c, c * vec3(0.80, 0.64, 0.58), (1.0 - smoothstep(0.1, 1.0, corner)) * 0.34 * (1.0 - 0.35 * her));
	// The lid itself catches a little light above the lashes.
	float lidzone = smoothstep(0.030, 0.012, up) * smoothstep(-0.004, 0.0, up) * smoothstep(1.20, 0.80, abs(q.x));
	c = mix(c, c * vec3(1.10, 1.07, 1.05), lidzone * smoothstep(0.002, 0.010, up) * 0.50 * open);
	float dusted = smoothstep(0.042, 0.006, up) * smoothstep(-0.004, 0.0, up) * smoothstep(1.35, 0.80, abs(q.x - 0.10));
	c = mix(c, mix(c, linear(shadow_tone) * mix(1.0, 0.72, smoothstep(0.2, 1.0, q.x)), 0.86), dusted * shadow);
	// The fold above the lid begins over the inner corner and runs into the lashes.
	float fold = q.y - top - 0.60 * pow(max(0.0, 0.5 - 0.5 * q.x), 1.37) * mix(0.75, 1.0, open);
	c = mix(c, c * vec3(0.64, 0.36, 0.25), cover(abs(fold) * eye.y - 0.0006, aa + 0.0010) * smoothstep(-1.06, -0.92, q.x) * smoothstep(0.55, 0.0, q.x) * 0.78);
	c = mix(c, c * vec3(0.84, 0.66, 0.58), smoothstep(0.0, 0.004, fold * eye.y) * smoothstep(0.016, 0.003, fold * eye.y) * smoothstep(1.1, 0.5, abs(q.x)) * 0.26);
	float under = q.y - low + 0.30 - 0.12 * x * x;
	c = mix(c, c * vec3(0.76, 0.57, 0.52), cover(abs(under) * eye.y - 0.0006, aa + 0.0030) * smoothstep(0.95, 0.3, abs(q.x)) * (0.12 + 0.60 * age + 0.3 * squint));
	float ball = cover(max(max(up, down), inside_x * eye.x), aa);
	if (ball > 0.0) {
		// The iris hangs midway between the lids.
		vec2 g = (e - vec2(look.x * s * 0.0140, look.y * 0.0080 + eye.y * (1.0 - eye_low) * 0.5 * (1.0 - 0.55 * eye_at.w * 2.0))) / eye_at.z;
		float r = length(g);
		float k = aa / eye_at.z;
		vec3 white = mix(vec3(1.16, 1.15, 1.14), vec3(0.94, 0.93, 0.97), smoothstep(0.10, 1.05, q.y));
		white *= mix(vec3(1.0), vec3(0.90, 0.85, 0.85), smoothstep(0.66, 1.0, abs(q.x)));
		vec3 tone = linear((iris2.r >= 0.0 && s < 0.0) ? iris2 : iris);
		// Lit from above the light gathers in the lower half of the iris, with a dark ring outside.
		vec3 disc = mix(tone * 1.38 + 0.015, tone * 0.30, smoothstep(-0.60, 0.85, g.y));
		float a = atan(g.y, g.x);
		disc *= 0.88 + 0.22 * grain(vec2(a * 9.0 + 40.0, r * 2.2)) * smoothstep(0.35, 0.70, r);
		disc = mix(disc, disc * 1.35 + tone * 0.18, smoothstep(0.62, 0.48, r) * 0.55);
		disc = mix(disc, tone * 0.20, smoothstep(0.84, 0.97, r));
		float hole = pupil == 1 ? length(g * vec2(2.6, 0.95)) : pupil == 2 ? min(length(g - vec2(0.13, 0.05)), min(length(g + vec2(0.13, -0.05)), length(vec2(g.x * 1.1, g.y + 0.14)) * 1.02)) * 1.35 : r;
		disc = mix(vec3(0.010, 0.008, 0.012), disc, smoothstep(0.40, 0.40 + max(0.07, k), hole));
		vec3 ball_tone = mix(disc, white, smoothstep(1.0 - k, 1.0 + k, r));
		// The lid and the lashes throw a small shadow; two lights make the eye wet.
		ball_tone *= mix(vec3(0.60, 0.57, 0.60), vec3(1.0), smoothstep(0.0, 0.0080, -up));
		float key = 1.0 - smoothstep(0.27 - k, 0.33 + k, length(g - vec2(-0.26 * s, 0.38)));
		float fill = 1.0 - smoothstep(0.09 - k, 0.09 + k, length(g - vec2(0.36 * s, -0.36)));
		ball_tone = mix(ball_tone, vec3(1.45), key * step(up, 0.0));
		ball_tone = mix(ball_tone, vec3(1.1, 1.15, 1.2), fill * 0.60);
		ball_tone += vec3(0.25, 0.32, 0.40) * tears * smoothstep(0.006, 0.0, abs(down + 0.0022));
		c = mix(c, ball_tone, ball);
	}
	// Lash line: thin at the nose, thick at the temple.
	bool fan = lash > 1.5;
	float dress = max(fan ? 0.55 : lash - 0.35, liner);
	float rim = mix(0.0009, 0.0021 + 0.0034 * dress, smoothstep(-1.0, 0.25 + 0.3 * dress, q.x));
	float line = max(abs(up - rim * 0.7) - rim, (abs(q.x) - 1.0) * eye.x);
	// Lashes are a few broad points that sweep out past the corner and up, one over the other, and they grow into the line.
	vec2 far_ = vec2(eye.x, 0.0);
	float shut = mix(-0.7, 1.0, open);
	if (fan) {
		// A fan of single lashes, each with its own bend, longest over the outer half.
		float all_ = 1.0;
		for (int i = 0; i < 10; i++) {
			float k = float(i) / 9.0;
			float root_ = mix(-0.52, 0.99, k);
			float far = mix(0.0110, 0.0240, smoothstep(0.0, 0.75, k)) * (i % 2 == 0 ? 1.0 : 0.80);
			float turn = mix(-0.05, 1.12, k);
			all_ = min(all_, spike(e - vec2(eye.x * root_, edge_at(root_, open) + 0.0012), vec2(sin(turn), cos(turn) * shut) * far, 0.0016, 0.0030));
		}
		line = min(line, max(all_, q.x > 1.0 ? -1.0 : -up * shut));
	} else if (dress > 0.0) {
		float big = clamp(0.45 + dress * 0.60, 0.5, 1.05);
		// They stand on the edge of the lid and never lie over the eye itself.
		float over_eye = q.x > 1.0 ? -1.0 : -up;
		float points = spike(e - vec2(eye.x * 0.86, edge_at(0.86, open) + 0.0030 * shut), vec2(0.0225, 0.0040 * shut) * mix(0.9, 1.15, liner) * big, 0.0026 * shut, 0.0068 * big * mix(0.72, 1.0, open));
		if (lash > 0.5) points = min(points, spike(e - vec2(eye.x * 0.62, edge_at(0.62, open) + 0.0040 * shut), vec2(0.0310, 0.0016 * shut) * big, 0.0036 * shut, 0.0066 * big * mix(0.72, 1.0, open)));
		if (lash > 1.0) points = min(points, spike(e - vec2(eye.x * 0.96, 0.0020), vec2(0.0170, -0.0004) * big, 0.0018, 0.0050 * big));
		line = min(line, max(points, over_eye));
	}
	vec3 ink = mix(vec3(0.012, 0.009, 0.010), linear(brow_tone) * 0.05, 0.25);
	c = mix(c, ink, cover(line, aa));
	// The lower lid is drawn along its outer half, and ends in a small point of its own when the lashes are long.
	float beneath = max(abs(down + 0.0003) - mix(0.0004, 0.0010 + 0.0010 * dress, smoothstep(-0.7, 0.6, q.x)), (abs(q.x) - 1.0) * eye.x);
	if (dress > 0.3) beneath = min(beneath, spike(e - vec2(eye.x * 0.80, eye.y * low), vec2(0.0165, 0.0050), 0.0016, 0.0019));
	c = mix(c, ink, cover(beneath, aa + 0.0002) * (0.62 + 0.38 * min(1.0, dress * 2.0)) * smoothstep(-1.05, -0.2, q.x) * open);
	return c;
}
vec3 brow_drawn(vec3 c, vec2 p, float aa) {
	float s = p.x < 0.0 ? -1.0 : 1.0;
	float x = p.x * s;
	float t = (x - brow_at.z) / brow.y;
	vec2 raise = s > 0.0 ? lift.xy : lift.zw;
	float k = clamp(t, 0.0, 1.0);
	float mid = brow.x + brow_at.x * k + brow.w * (1.0 - pow(abs(k - 0.46) / 0.54, 2.0)) + mix(raise.x, raise.y, smoothstep(0.0, 1.0, k));
	float thick = brow.z * mix(0.82, 1.0, smoothstep(0.0, 0.25, k)) * mix(1.0, 1.0 - brow_at.y, smoothstep(0.35, 1.0, k));
	float hair = (grain(vec2((x + (p.y - mid) * 0.7) * 520.0, (p.y - x * 0.3) * 60.0)) - 0.5) * brow_at.w * 0.6;
	float ends = max(-t, t - 1.0) * brow.y;
	float d = length(vec2(max(0.0, ends + thick * 0.4), p.y - mid)) - thick + hair * 0.0042;
	vec2 lie = vec2((p.y - mid) * 0.90 - (x - brow_at.z) * 0.30, x + (p.y - mid) * 0.9);
	vec3 tone = linear(brow_tone) * (0.88 + 0.24 * smoothstep(0.30, 0.90, grain(vec2(lie.x * 560.0 + 30.0, lie.y * 60.0))) - 0.22 * smoothstep(-0.1, -1.0, (p.y - mid) / max(thick, 0.001)));
	c = mix(c, c * vec3(0.80, 0.66, 0.62), cover(d + 0.002 - 0.004, 0.006) * 0.34);
	return mix(c, tone, cover(d, aa + 0.0003 + 0.0005 * smoothstep(0.16, 0.0, t)) * 0.97);
}
vec3 mouth_drawn(vec3 c, vec2 p, float aa) {
	float smile = feel.x;
	float jaw = feel.y;
	float w = mouth.x * (0.80 + 0.30 * abs(smile) + 0.10 * max(0.0, smile)) * (1.0 - 0.42 * feel.w) * (1.0 - 0.10 * jaw * (1.0 - smile));
	float x = (p.x + feel.z * 0.010) / w;
	float y = p.y - mouth.w - feel.z * 0.007 * x - 0.004 * max(0.0, smile);
	if (abs(x) > 1.6 || abs(y) > 0.075) return c;
	float in_ = max(0.0, 1.0 - x * x);
	float mid = (0.0125 * smile + 0.0120 * max(0.0, smile - 0.55)) * (x * x - 0.45) - 0.0012 * exp(-x * x * 30.0);
	float full = 1.0 - 0.10 * clamp(smile, 0.0, 0.6) - 0.62 * max(0.0, smile - 0.6) + 0.35 * feel.w;
	// The upper lip has two soft peaks and runs out thin, the lower one is full and even almost out to the corners.
	float ax_ = min(1.0, abs(x));
	float bow = pow(smoothstep(0.0, 1.0, (1.0 - ax_) / 0.86) * 0.45 + 0.55 * min(1.0, (1.0 - ax_) / 0.74), 1.15) * (1.0 - 0.10 * exp(-x * x * 60.0));
	float pad = 1.0 - pow(ax_, 3.2);
	float gap_top = mid + jaw * mix(0.0085, 0.0150, clamp(feel.w, 0.0, 1.0)) * pow(in_, 0.6) * (1.0 - 0.75 * max(0.0, smile));
	float gap_low = mid - jaw * mix(0.036, 0.034, smile) * pow(in_, mix(0.50, 0.62, max(0.0, smile)));
	// A narrow mouth has narrow lips: pursed they never reach the nose or the chin.
	float over = gap_top + min(mouth.y * full, w * 0.57) * bow;
	float below = gap_low - min(mouth.z * full, w * 0.50) * pad;
	vec3 rose = mix(c * vec3(0.84, 0.49, 0.46), linear(lip_tone), lipstick);
	float lips = cover(max(max(y - over, below - y), (abs(x) - 1.0) * w), aa + 0.0010 * (1.0 - lipstick));
	// The upper lip turns away from the light and is darkest where the lips meet.
	vec3 upper = rose * mix(mix(vec3(0.62, 0.55, 0.52), vec3(0.50, 0.42, 0.44), lipstick), mix(vec3(0.96, 0.93, 0.90), vec3(0.88, 0.84, 0.84), lipstick), smoothstep(gap_top, over, y));
	vec3 lower = rose * mix(mix(vec3(0.96, 0.98, 0.98), vec3(0.92), lipstick), mix(vec3(1.12, 1.26, 1.28), vec3(1.16, 1.18, 1.16), lipstick), smoothstep(below, below + mouth.z * 0.45, y));
	vec3 l = mix(upper, lower, step(y, (gap_top + gap_low) * 0.5));
	l += (0.050 + 0.09 * lipstick) * exp(-pow((y - gap_low + mouth.z * 0.40 * full) / (mouth.z * 0.20), 2.0) - pow((abs(x) - 0.17) / 0.110, 2.0)) * smoothstep(0.02, 0.5, max(c.r, c.g));
	c = mix(c, l, lips);
	float hole = max(max(y - gap_top, gap_low - y), (abs(x) - 0.99) * w);
	if (jaw > 0.02) {
		vec3 deep = mix(vec3(0.20, 0.030, 0.035), vec3(0.075, 0.010, 0.016), smoothstep(gap_low, gap_top, y));
		vec2 tongue = vec2(x * w / 0.026, (y - gap_low - 0.002) / (0.0145 * jaw + 0.001));
		deep = mix(deep, mix(vec3(0.74, 0.22, 0.24), vec3(0.88, 0.36, 0.36), smoothstep(1.0, 0.2, tongue.y)), cover((length(tongue) - 1.0) * 0.010, aa + 0.0008));
		float show = smoothstep(0.10, 0.38, smile) * smoothstep(0.10, 0.32, jaw);
		float bite = gap_top - (0.0085 + 0.004 * smile) * smoothstep(0.0, 0.5, jaw) * pow(in_, 0.45);
		vec3 teeth = vec3(0.965, 0.95, 0.925) * mix(0.80, 1.0, smoothstep(0.0, 0.003, gap_top - y)) * (1.0 - 0.10 * smoothstep(0.35, 0.95, abs(x)));
		teeth *= 1.0 - 0.10 * cover(abs(fract(x * w / 0.0105) - 0.5) * 0.0105 - 0.0001, 0.0009) * step(0.0001, show);
		deep = mix(deep, teeth, cover(bite - y, aa) * show);
		c = mix(c, deep, cover(hole, aa));
	}
	float line = abs(y - (jaw > 0.02 ? gap_top : mid)) - 0.00060 * mix(0.4, 1.0, pow(in_, 0.3));
	c = mix(c, c * vec3(0.36, 0.17, 0.16), cover(max(line, (abs(x) - 1.03) * w), aa + 0.0006) * 0.86 * (1.0 - smoothstep(0.15, 0.5, jaw) * 0.6));
	// Dimples where the smile ends, and the shade under the lower lip.
	float dimple = length(vec2((abs(x) - 1.05) * w, y - mid) / vec2(0.0042, 0.0056));
	c = mix(c, c * vec3(0.66, 0.48, 0.46), (1.0 - smoothstep(0.2, 1.3, dimple)) * (0.04 + 0.26 * max(0.0, smile)));
	float dip = length(vec2(p.x / 0.032, (y - below + 0.0070) / 0.0068));
	return mix(c, c * vec3(0.84, 0.74, 0.72), (1.0 - smoothstep(0.2, 1.3, dip)) * 0.42);
}
void fragment() {
	if (part == 5 && ears < 0.5) discard;
	vec3 base = linear(skin) * 0.95;
	if (ghost < 0.5) {
		if (part == 1 && UV2.y < sleeve.y && UV2.y >= sleeve.x - 0.001 && sleeve.y > 0.0) discard;
		if (part == 2 && UV2.y < leg.y && UV2.y >= leg.x - 0.001 && leg.y > 0.0) discard;
		if (part == 2 && UV2.y < leg2.y && UV2.y >= leg2.x && leg2.y > 0.0) discard;
		if (part == 0 && UV.y < trunk.y && UV.y > trunk.x) discard;
		if (pit && part == 0 && UV.y > 0.80 && UV.y < 1.02 && abs(mod(UV.x, 0.5) - 0.25) < 0.075) discard;
		if (glove > 0.5 && part == 1 && UV2.y > 0.96) discard;
	}
	vec3 c = base;
	float dark = 1.0 - smoothstep(0.12, 0.55, dot(base, vec3(0.3, 0.59, 0.11)));
	vec3 warm = base * mix(vec3(1.02, 0.66, 0.58), vec3(1.22, 0.76, 0.66), dark);
	if (part == 1) {
		// Knuckles and fingertips.
		c = mix(c, warm, smoothstep(1.05, 1.32, UV2.y) * 0.45);
	} else if (part == 5) {
		c = mix(c, warm, 0.34);
	} else if (part == 4 && ghost < 0.5) {
		vec2 p = UV;
		float aa = clamp(length(fwidth(p)) * 0.55, 0.0004, 0.006);
		if (abs(p.x) < 0.30 && p.y > -0.23 && p.y < 0.20) {
			float ax = abs(p.x);
			float cheek = exp(-pow((ax - 0.146) / 0.046, 2.0) - pow((p.y + 0.060 + (ax - 0.146) * -0.30) / 0.036, 2.0));
			c = mix(c, mix(warm, linear(blush_tone), smoothstep(0.10, 1.0, blush) * 0.8), clamp(cheek * (0.14 + blush * 0.72), 0.0, 0.72));
			// The nose. Light falls down the bridge and gathers on the tip, both sides of it turn away into a warm shade, and
			// the wings and the openings below are drawn clearly, as they are what makes it a nose.
			float down_ = p.y - nose_z;
			float nx = ax / nose_w;
			float along = smoothstep(eye_at.y + 0.055, eye_at.y + 0.010, p.y) * smoothstep(-0.012, 0.010, down_);
			float flank = exp(-pow((nx - mix(0.0205, 0.0300, smoothstep(0.030, 0.085, down_))) / 0.0088, 2.0));
			c = mix(c, c * vec3(0.80, 0.68, 0.62), flank * along * mix(0.46, 0.24, her));
			float ridge = exp(-pow(p.x / 0.0100, 2.0)) * smoothstep(0.110, 0.060, down_) * smoothstep(-0.004, 0.012, down_);
			// Where the bridge swells into the tip it must not turn dark.
			NORMAL = normalize(mix(NORMAL, VIEW, 0.60 * exp(-pow(p.x / 0.020, 2.0)) * smoothstep(0.004, 0.022, down_) * smoothstep(0.085, 0.055, down_)));
			float ball = smoothstep(1.25, 0.70, length(vec2(p.x / (0.0125 * nose_w), (down_ - 0.0050) / 0.0072)));
			c = mix(c, c * vec3(1.10, 1.14, 1.20), clamp(ridge * 0.36 + ball * 0.75, 0.0, 1.0));
			// Round the wing and in behind it.
			vec2 wing = vec2(nx - 0.0240, (down_ + 0.0085) * 0.95) / 0.0128;
			float bend = length(wing);
			c = mix(c, c * vec3(0.70, 0.47, 0.35), exp(-pow((bend - 1.08) / 0.17, 2.0)) * smoothstep(-0.05, 0.70, wing.x) * smoothstep(1.0, 0.05, wing.y) * 0.74);
			// Underneath: a shade from wing to wing, two openings, and the shadow on the lip.
			float beneath = down_ + 0.0215 - 0.0070 * smoothstep(0.004, 0.026, nx);
			c = mix(c, c * vec3(0.74, 0.52, 0.40), smoothstep(0.0072, -0.0010, beneath) * smoothstep(-0.0080, -0.0016, beneath) * smoothstep(0.034, 0.020, nx) * 0.72);
			vec2 h_ = vec2(nx - 0.0170, down_ + 0.0168);
			h_ = vec2(h_.x * 0.90 + h_.y * 0.44, h_.y * 0.90 - h_.x * 0.44);
			h_.y += 26.0 * h_.x * h_.x;
			c = mix(c, c * vec3(0.44, 0.22, 0.15), (1.0 - smoothstep(0.55, 1.15, length(h_ / vec2(0.0092, 0.0031)))) * 0.90);
			// The hollow down to the lip.
			c = mix(c, c * vec3(0.84, 0.70, 0.66), exp(-pow(p.x / 0.0052, 2.0)) * smoothstep(-0.026, -0.034, down_) * smoothstep(mouth.w + 0.010, mouth.w + 0.020, p.y) * 0.40);
			if (freckles > 0.01) {
				vec2 g = p * 118.0;
				vec2 id = floor(g);
				vec2 d = fract(g) - 0.5 - (vec2(hash21(id), hash21(id + 7.0)) - 0.5) * 0.55;
				float on = step(1.0 - 0.62 * exp(-pow((ax - 0.062) / 0.062, 2.0) - pow((p.y + 0.052) / 0.026, 2.0)), hash21(id + 3.0));
				c = mix(c, c * vec3(0.66, 0.42, 0.30), on * (1.0 - smoothstep(0.12, 0.30, length(d) / (0.6 + 0.6 * hash21(id + 5.0)))) * 0.80 * freckles);
			}
			if (mole > 0.5) {
				vec2 at = mole < 1.5 ? vec2(0.072, -0.086) : mole < 2.5 ? vec2(-0.112, -0.046) : vec2(-0.046, -0.158);
				c = mix(c, c * vec3(0.30, 0.18, 0.14), cover(length(p - at) - 0.0036, aa + 0.0006) * 0.9);
			}
			if (age > 0.01) {
				// The fold from the wing of the nose bends round the corner of the mouth, soft on the side of the cheek.
				float fall = clamp((nose_z + 0.006 - p.y) / 0.062, 0.0, 1.0);
				float fold = ax - (0.036 + 0.046 * pow(fall, 0.62));
				float lines = max(cover(abs(fold) - 0.0002, 0.0026) * 0.55, smoothstep(-0.0005, 0.001, fold) * smoothstep(0.016, 0.001, fold) * 0.30) * smoothstep(0.04, 0.30, fall) * smoothstep(1.0, 0.62, fall);
				for (int i = 0; i < 3; i++) {
					float z = 0.118 + 0.017 * float(i) + 0.004 * cos(p.x * 24.0 + float(i));
					lines = max(lines, cover(abs(p.y - z) - 0.0004, 0.0020) * smoothstep(0.105, 0.05, ax) * 0.75);
					vec2 crow = vec2(ax - 0.142, p.y - eye_at.y - 0.010 + 0.0095 * float(i));
					lines = max(lines, cover(abs(crow.y - crow.x * (0.30 - 0.32 * float(i))) - 0.0004, 0.0016) * smoothstep(0.0, 0.004, crow.x) * smoothstep(0.024, 0.010, crow.x));
				}
				c = mix(c, c * vec3(0.62, 0.46, 0.43), lines * 0.75 * age);
			}
			if (stubble > 0.01) {
				float edge = clamp(-0.118 + (ax - 0.105) * 0.62, -0.118, -0.078) + 0.075 * smoothstep(0.165, 0.200, ax);
				float jawline = clamp(smoothstep(0.078, 0.096, ax + clamp(-(p.y + 0.02), 0.0, 0.2) * 0.95) + smoothstep(-0.106, -0.120, p.y), 0.0, 1.0) * smoothstep(edge + 0.012, edge - 0.010, p.y);
				float lip_ = 1.0 - smoothstep(0.75, 1.2, length(vec2(p.x / 0.074, (p.y + 0.0865 + p.x * p.x * 3.4) / 0.0125)));
				float away = smoothstep(1.0, 1.35, length(vec2(p.x / 0.068, (p.y + 0.115) / 0.026)));
				float hairs = 0.52 + 0.48 * grain(vec2(p.x * 700.0, p.y * 420.0));
				c = mix(c, mix(c * 0.62, linear(beard_tone), 0.62), clamp(jawline * away + lip_, 0.0, 1.0) * hairs * stubble);
			}
			if (painted > 0.5) {
				vec2 at = vec2(p.x / 0.51 + 0.5, 0.5 - (p.y + 0.024) / 0.46);
				vec4 art = texture(paint, at);
				c = mix(c, art.rgb, art.a * 0.93);
			}
			c = mouth_drawn(c, p, aa);
			c = eye_drawn(c, p, aa);
			c = brow_drawn(c, p, aa);
		}
	}
	float ao = COLOR.g;
	if (part == 4) {
		// Hair lies over the forehead and the temples, and it is a little darker there.
		float ax = abs(UV.x);
		ao *= 1.0 - fringe * 0.42 * max(smoothstep(0.085, 0.165, UV.y), smoothstep(0.150, 0.235, ax) * smoothstep(-0.14, -0.02, UV.y));
	} else if (part == 1 && worn_to.x > 0.0) ao *= mix(0.42, 1.0, smoothstep(0.0, 0.085, UV2.y - worn_to.x));
	else if (part == 2 && worn_to.y > 0.0) ao *= mix(0.42, 1.0, smoothstep(0.0, 0.090, UV2.y - worn_to.y));
	if (ghost > 0.5) c = vec3(0.95, 0.96, 1.0);
	ALBEDO = ghost > 0.5 ? rounded(c, NORMAL, VIEW, INV_VIEW_MATRIX, ao) : fleshed(c, NORMAL, VIEW, INV_VIEW_MATRIX, ao);
	ROUGHNESS = 1.0;
	// A dark skin shines in its own colour, not in grey.
	gloss = vec3(0.030 * smoothstep(-0.02, 0.45, max(c.r, max(c.g, c.b))), 14.0, 1.0 - ghost);
}
