// Everything that is worn. The shape carries a chart in metres, so a print keeps its size on every garment; colours,
// print and the kind of cloth are chosen here, and one shape becomes many clothes. Creases, seams and stitches are
// raised here too, and the creases at the elbow and the knee grow deeper when the joint bends.
#include "res://shaders/soft.gdshaderinc"
// Cloth under other cloth steps back a little from the camera, so it never shines through the one above.
uniform float behind = 0.0;
uniform vec3 one = vec3(0.3, 0.6, 0.6);
uniform vec3 two = vec3(1.0);
uniform vec3 trim = vec3(1.0);
uniform vec3 three = vec3(0.9, 0.75, 0.3);
uniform vec3 inner = vec3(0.95, 0.94, 0.92);
uniform vec3 metal = vec3(0.86, 0.70, 0.36);
// 0 cotton, 1 knit, 2 rib, 3 denim, 4 corduroy, 5 leather, 6 nylon, 7 fleece, 8 satin, 9 sequins, 10 velvet, 11 tulle, 12 rubber
uniform int fabric = 0;
uniform int fabric2 = 0;
// The print: red is the second colour, green white, blue ink, black nothing. full: a picture in its own colours.
uniform sampler2D print : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_transparent;
uniform int printed = 0; // 0 none, 1 all over, 2 on the chest, 3 round the lower edge, 4 on the back and small in front
uniform float full = 0.0;
uniform vec4 place = vec4(0.20, 0.20, 0.0, 0.925); // width, height, middle
uniform vec2 sleeve = vec2(0.0); // hidden under a jacket
uniform vec2 trunk = vec2(0.0);
uniform vec2 leg = vec2(0.0); // trousers inside a boot
uniform float above = 0.0; // laces and the like under a trouser leg
uniform int glass = 0; // the third layer is a lens: 1 clear, 2 dark, 3 tinted
uniform float slim = 0.0; // pressed in under another layer
uniform float spread = 0.0; // what hangs around the neck lies outside a coat
uniform bool flank = false; // the sides of a shirt under a jacket with sleeves
uniform sampler2D fold_torso : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D fold_arm : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D fold_leg : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float creases = 0.0; // how much the cloth creases: 0 is something hard
uniform vec4 bent = vec4(0.0); // left and right elbow, left and right knee
uniform vec3 ends = vec3(-9.0); // where the hem, the sleeves and the legs stop
uniform float under = 9.0; // the hem of what hangs over this, which throws a little shade
uniform vec3 sway = vec3(0.0); // loose cloth trails behind when the body moves
uniform vec2 loose = vec2(0.6, 0.0); // hangs free below this height, down to this one
varying flat float layer;
varying float side_;
void vertex() {
	side_ = VERTEX.x;
	layer = floor(COLOR.r * 8.0 + 0.3);
	VERTEX -= NORMAL * slim;
	VERTEX.xz += normalize(vec2(VERTEX.x * 0.6, VERTEX.z) + 1e-5) * spread;
	float hang = smoothstep(loose.x, loose.y, VERTEX.y) * step(loose.y, loose.x - 0.01);
	VERTEX += sway * hang * hang;
	VERTEX.y += dot(sway.xz, sway.xz) * hang * 0.8;
	if (behind > 0.0) {
		VERTEX -= normalize((inverse(MODELVIEW_MATRIX) * vec4(0.0, 0.0, 1.0, 0.0)).xyz) * behind;
	}
}
float knitted(vec2 p) {
	vec2 q = p * vec2(90.0, 75.0);
	float x = abs(fract(q.x) - 0.5) * 2.0;
	float y = abs(fract(q.y + x * 0.45) - 0.5) * 2.0;
	return y * (1.0 - x * x * x) * 0.0011;
}
// Ropes of wool up and down, with a row of diamonds between them.
float cabled(vec2 p) {
	float x = mod(p.x + 0.0625, 0.125) - 0.0625;
	float rope = 0.0;
	float r = (abs(x) - 0.040) / 0.0125;
	if (abs(r) < 1.0) {
		float w = r * sign(x);
		rope = (1.0 - r * r) * (0.55 + 0.45 * abs(sin(p.y * 74.0 + w * 1.25))) * 0.0044;
	}
	float d = abs(abs(x) - 0.021 * abs(sin(p.y * 38.0)));
	return max(rope, smoothstep(0.0052, 0.0, d) * 0.0026 * step(abs(x), 0.026));
}
// A seam lies a little lower than the cloth.
void seam(float d, float w, float px, inout float dark, inout float slope) {
	float seen = 1.0 - smoothstep(w * 0.7, w * 2.6, px);
	float g = exp(-d * d / (w * w));
	slope += d / w * g * 0.85 * seen;
	dark *= 1.0 - 0.34 * g * mix(0.45, 1.0, seen);
}
float stitches(float d, float run, float px) {
	float line = 1.0 - smoothstep(0.0009, 0.0009 + px * 1.2, abs(d));
	return line * mix(0.55, smoothstep(0.42, 0.34, abs(fract(run / 0.0090) - 0.5)), 1.0 - smoothstep(0.0012, 0.0034, px));
}
void fragment() {
	int l = int(layer + 0.5);
	int part = int(UV2.x + 0.5);
	if (sleeve.y > 0.0 && part == 1 && UV2.y > sleeve.x && UV2.y < sleeve.y) discard;
	if (above > 0.0 && part == 3 && UV.y > above) discard;
	if (leg.y > 0.0 && part == 2 && UV2.y > leg.x && UV2.y < leg.y) discard;
	if (flank && part == 0 && UV.y > 0.64 && UV.y < 1.02 && abs(mod(UV.x, 0.5) - 0.25) < 0.075) discard;
	if (trunk.y > 0.0 && (part == 0 || part == 2) && UV.y > trunk.x && UV.y < trunk.y) discard;
	vec3 c = linear(l == 0 ? one : l == 1 ? trim : l == 2 ? metal : l == 3 ? inner : three);
	int f = l == 0 ? fabric : l == 1 ? fabric2 : 0;
	vec2 p = UV;
	float px = max(length(dFdx(p)), length(dFdy(p)));
	vec2 slope = vec2(0.0);
	float dark = 1.0;
	bool on_body = part < 3;
	// ------------------------------------------------ creases
	float inside = 0.5;
	if (creases > 0.0 && l < 2 && on_body) {
		vec3 fold;
		float much = creases * (l == 1 ? 0.45 : 1.0);
		if (part == 0) {
			fold = texture(fold_torso, vec2(p.x + 0.5, 1.0 - p.y / 1.15)).rgb;
			if (ends.x < 0.0) much *= smoothstep(0.560, 0.640, p.y);
		} else if (part == 1) {
			fold = texture(fold_arm, vec2(p.x / 0.4 + 0.5, UV2.y)).rgb;
			float joint = exp(-pow((UV2.y - 0.52) / 0.16, 2.0));
			much *= mix(1.0, 0.55 + 1.25 * (side_ > 0.0 ? bent.x : bent.y), joint);
		} else {
			fold = texture(fold_leg, vec2(p.x / 0.6 + 0.5, UV2.y)).rgb;
			much *= smoothstep(0.02, 0.15, UV2.y);
			float joint = exp(-pow((UV2.y - 0.48) / 0.15, 2.0));
			much *= mix(1.0, 0.60 + 1.20 * (side_ > 0.0 ? bent.z : bent.w), joint);
		}
		slope += (fold.rg - 0.5) * 2.4 * much;
		inside = mix(0.5, fold.b, clamp(much, 0.0, 1.3));
	}
	// ------------------------------------------------ the print follows the cloth down into the creases
	if (l == 0 && printed > 0) {
		vec4 m = vec4(0.0);
		if (printed == 1) m = texture(print, vec2(p.x, -p.y) / place.xy);
		else if (part == 0 || part == 3) {
			vec2 q = vec2((p.x - place.z) / place.x + 0.5, (place.w - p.y) / place.y + 0.5);
			if (printed == 3) q.x = p.x / place.x;
			if (printed == 4) q.x = (abs(p.x) - 0.5) / place.x * -sign(p.x) + 0.5;
			if ((printed == 3 || (q.x > 0.0 && q.x < 1.0)) && q.y > 0.0 && q.y < 1.0) m = textureGrad(print, q, dFdx(p) / place.xy, dFdy(p) / place.xy);
		}
		if (full > 0.5) c = mix(c, linear(m.rgb), step(0.5, m.a));
		else {
			// Black in the picture is where there is no print.
			float on = clamp(m.r + m.g + m.b, 0.0, 1.0);
			c = c * (1.0 - on) + linear(two) * m.r + vec3(0.86, 0.85, 0.82) * m.g + vec3(0.030, 0.027, 0.034) * m.b;
		}
	}
	// ------------------------------------------------ the kind of cloth
	float seen = 1.0 - smoothstep(0.0012, 0.0042, px);
	vec2 g = vec2(0.006, 12.0);
	float ao = COLOR.g;
	if (f == 1) {
		bool rope = printed == 0;
		float h = knitted(p) + (rope ? cabled(p) : 0.0);
		float e = 0.0008;
		slope += vec2(knitted(p + vec2(e, 0.0)) + (rope ? cabled(p + vec2(e, 0.0)) : 0.0) - h, knitted(p + vec2(0.0, e)) + (rope ? cabled(p + vec2(0.0, e)) : 0.0) - h) / e * 0.42 * seen;
		c *= mix(0.94, 0.74 + 130.0 * min(h, 0.0030), seen * 0.85);
		g = vec2(0.0, 10.0);
	} else if (f == 2) {
		float w = p.x * 560.0;
		slope.x += cos(w) * 0.42 * seen;
		c *= mix(0.95, 0.80 + 0.26 * (sin(w) * 0.5 + 0.5), seen);
		g = vec2(0.0, 10.0);
	} else if (f == 3) {
		// Denim: a diagonal weave, washed out where legs and seams rub.
		float w = sin((p.x + p.y) * 1500.0) * 0.5 + 0.5;
		float cloud = grain(p * 22.0) * 0.6 + grain(p * vec2(240.0, 50.0)) * 0.4;
		float rub = part == 2 ? exp(-pow(p.x / 0.085, 2.0)) * (exp(-pow((UV2.y - 0.26) / 0.20, 2.0)) + 0.75 * exp(-pow((UV2.y - 0.52) / 0.09, 2.0))) * smoothstep(0.0, 0.16, UV2.y) : 0.0;
		rub += smoothstep(0.55, 0.85, inside) * 0.55;
		float grey = dot(c, vec3(0.30, 0.55, 0.15));
		c = mix(c, vec3(grey) * vec3(0.92, 1.0, 1.10) + 0.04, 0.14);
		c = mix(c, c * 1.45 + vec3(0.085, 0.095, 0.105), clamp(rub * 0.62 + (cloud - 0.5) * 0.24, 0.0, 1.0));
		c *= mix(1.0, 0.88 + 0.22 * w, seen);
	} else if (f == 4) {
		float w = p.x * 820.0;
		slope.x += cos(w) * 0.55 * seen;
		c *= mix(0.95, 0.76 + 0.34 * (sin(w) * 0.5 + 0.5), seen);
	} else if (f == 5) {
		float k = grain(p * 120.0) * 0.6 + grain(p * 41.0) * 0.4;
		c *= 0.90 + 0.18 * k;
		g = vec2(0.075, 26.0);
	} else if (f == 6) {
		c *= 0.95 + 0.10 * grain(p * vec2(60.0, 20.0));
		g = vec2(0.042, 18.0);
	} else if (f == 7) {
		float k = grain(p * 210.0) * 0.55 + grain(p * 78.0) * 0.45;
		c *= mix(1.0, 0.80 + 0.38 * k, seen);
		g = vec2(0.0, 10.0);
	} else if (f == 8) {
		g = vec2(0.10, 11.0);
		c *= 0.93 + 0.14 * grain(p * vec2(30.0, 7.0));
	} else if (f == 9) {
		vec2 q = p * 105.0;
		q.x += step(1.0, mod(floor(q.y), 2.0)) * 0.5;
		vec2 id = floor(q);
		float r = length(fract(q) - vec2(0.5, 0.62));
		float tilt = hash21(id);
		vec3 n = normalize(NORMAL + (vec3(tilt, hash21(id + 9.0), 0.5) - 0.5) * 0.9);
		float flash = pow(max(0.0, dot(reflect(-VIEW, n), normalize(vec3(-0.4, 0.75, 0.6)))), 9.0);
		c *= mix(1.0, (0.62 + 0.55 * tilt) * smoothstep(0.62, 0.40, r), seen);
		c += (c * 1.6 + 0.25) * flash * 0.9;
		g = vec2(0.10, 40.0);
	} else if (f == 10) {
		float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		c = c * 0.72 + c * rim * rim * 1.5;
		g = vec2(0.0, 10.0);
	} else if (f == 11) {
		if (hash21(floor(FRAGCOORD.xy)) > 0.80 + 0.2 * ao) discard;
		c = mix(c, vec3(1.0), 0.10) * (0.90 + 0.10 * sin(p.x * 900.0));
	} else if (f == 12) {
		g = vec2(0.09, 36.0);
	} else {
		float w = grain(p * 640.0);
		c *= mix(1.0, 0.95 + 0.10 * w, seen);
	}
	// ------------------------------------------------ seams, and the stitches along the hem
	if (creases > 0.0 && l == 0 && on_body) {
		float edge = part == 0 ? p.y - ends.x : part == 1 ? (ends.y - UV2.y) * 0.41 : (ends.z - UV2.y) * 0.526;
		float s = 0.0;
		float along = 0.0;
		if (part == 0) {
			seam(abs(p.x) - 0.25, 0.0020, px, dark, s);
			slope.x += s * sign(p.x);
		} else if (part == 1) {
			seam((UV2.y - 0.075) * 0.41, 0.0024, px, dark, s);
			slope.y -= s;
			seam(0.2 - abs(p.x), 0.0020, px, dark, along);
			slope.x -= along * sign(p.x);
		} else {
			seam(abs(p.x) - 0.15, 0.0022, px, dark, s);
			slope.x += s * sign(p.x);
		}
		if (f != 1 && f != 2 && f != 7) {
			// The cloth is folded in at the end and sewn down.
			float turned = 0.0;
			seam(edge - 0.0200, 0.0016, px, dark, turned);
			slope.y += turned;
			vec3 thread = f == 3 ? mix(c * 1.25, vec3(0.50, 0.27, 0.09), 0.72) : c * 0.70;
			c = mix(c, thread, (stitches(edge - 0.0170, p.x, px) + stitches(edge - 0.0135, p.x + 0.004, px) * float(f == 3)) * 0.72);
		}
		if (f == 3 && (part == 0 || part == 2)) {
			// Pockets, a yoke behind and the fly.
			vec3 thread = mix(c * 1.25, vec3(0.50, 0.27, 0.09), 0.72);
			float z = p.y;
			float ax = abs(p.x);
			float d = 9.0;
			if (part == 0 && ax < 0.25) d = abs(length((vec2(ax, z) - vec2(0.205, 0.728)) / vec2(1.0, 1.0)) - 0.075) + step(ax, 0.128) * 9.0;
			if (part == 0 && ax > 0.27) d = min(abs(z - 0.695 - (0.5 - ax) * -0.12), 9.0);
			float fly = part == 0 ? abs(ax - 0.0) : 9.0;
			float dip = 0.0;
			if (d < 0.02) seam(d, 0.0022, px, dark, dip);
			if (fly < 0.02 && z < 0.74) seam(fly, 0.0022, px, dark, dip);
			float sewn = stitches(d - 0.0045, p.x + z, px) + (z < 0.74 && z > 0.62 && part == 0 ? stitches(p.x - 0.026, z, px) : 0.0);
			c = mix(c, thread, clamp(sewn, 0.0, 1.0) * 0.72);
		}
		dark *= mix(0.80, 1.0, smoothstep(0.0, 0.010, edge));
	}
	// What hangs over throws its shade.
	if (under < 5.0 && part != 1) dark *= mix(0.46, 1.0, smoothstep(0.0, 0.050, under - p.y));
	dark *= mix(0.62, 1.0, smoothstep(0.10, 0.50, inside)) * mix(1.0, 1.10, smoothstep(0.55, 0.85, inside));
	if (l == 2) {
		// Metal takes the room's light: bright above, a dark line at the horizon.
		vec3 r = reflect(-VIEW, NORMAL);
		c *= 0.55 + 0.75 * smoothstep(-0.15, 0.7, r.y) + 0.8 * smoothstep(0.75, 0.95, r.y) - 0.25 * exp(-pow(r.y * 7.0, 2.0));
		g = vec2(0.16, 50.0);
	}
	if (l == 4 && glass > 0) {
		// A lens: a slanting streak of light, and for sunglasses a tone that fades downwards.
		vec3 n = NORMAL;
		float slant = VERTEX.x * 0.8 + VERTEX.y;
		float glint = smoothstep(0.35, 0.65, sin(slant * 55.0) * 0.5 + 0.5) * smoothstep(0.55, 0.9, sin(slant * 17.0 + 1.0) * 0.5 + 0.5);
		if (glass == 1) {
			// Clear glass is only seen where it catches the light, and that is a thin veil.
			if (abs(fract(slant * 5.5) - 0.5) > 0.014) discard;
			c = vec3(0.96, 0.99, 1.0);
		} else {
			c = c * mix(0.55, 1.25, smoothstep(-0.6, 0.6, -n.y)) + vec3(0.10, 0.12, 0.15) * glint;
			g = vec2(0.20, 60.0);
		}
	}
	if (!FRONT_FACING) c *= 0.40;
	NORMAL = raised(NORMAL, VERTEX, UV, slope);
	ALBEDO = rounded(c * dark, NORMAL, VIEW, INV_VIEW_MATRIX, clamp(ao * 1.10, 0.0, 1.0));
	ROUGHNESS = 1.0;
	gloss = vec3(g * vec2(dark, 1.0), 0.0);
}
