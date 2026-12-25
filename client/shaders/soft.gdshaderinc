// The light everybody and everything that is held, worn or played with stands in. It wraps softly round. Shade on skin
// turns warm and on cloth a little cool, and nothing is ever so bright that its colour burns out.
vec3 linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}
float hash21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1, 0)), f.x), mix(hash21(i + vec2(0, 1)), hash21(i + vec2(1, 1)), f.x), f.y);
}
// Sun and sky together are nearly twice as strong as white can show. Bright colours give way first.
// Hair is lit through as well: its shade keeps the colour, and white hair stays white.
vec3 combed(vec3 c, vec3 normal, vec3 view, mat4 inv_view) {
	c = c * 1.16 / (1.0 + 0.52 * c);
	float side = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
	float up = (inv_view * vec4(normal, 0.0)).y * 0.5 + 0.5;
	return c * mix(vec3(0.90, 0.84, 0.76), vec3(1.04, 1.04, 1.03), smoothstep(0.05, 0.75, up)) * mix(1.0, 0.80, side * side);
}
vec3 calm(vec3 c) {
	return c * 0.93 / (1.0 + 0.55 * c);
}
vec3 rounded(vec3 c, vec3 normal, vec3 view, mat4 inv_view, float ao) {
	c = calm(c);
	float side = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
	float up = (inv_view * vec4(normal, 0.0)).y * 0.5 + 0.5;
	vec3 deep = mix(c * c * 0.50 + c * vec3(0.30, 0.27, 0.30), c, smoothstep(0.0, 1.0, ao));
	return deep * mix(vec3(0.84, 0.83, 0.90), vec3(1.05, 1.04, 1.0), up) + (vec3(0.010, 0.012, 0.016) + c * 0.14) * side * side * side * (0.35 + 0.65 * up);
}
// Skin lets light through, so its shade is redder and fuller, never grey.
vec3 fleshed(vec3 c, vec3 normal, vec3 view, mat4 inv_view, float ao) {
	c = c * vec3(1.225, 1.165, 1.145) / (1.0 + 0.56 * c);
	float side = 1.0 - clamp(dot(normal, view), 0.0, 1.0);
	float up = (inv_view * vec4(normal, 0.0)).y * 0.5 + 0.5;
	vec3 deep = mix(c * vec3(0.62, 0.38, 0.29), c, smoothstep(0.0, 1.0, ao));
	deep *= mix(vec3(1.14, 0.96, 0.86), vec3(1.05, 1.02, 1.0), smoothstep(0.0, 0.50, up));
	// What faces us is lighter and more golden, and every shade goes towards orange.
	deep *= mix(vec3(1.0), vec3(0.97, 1.085, 1.13), smoothstep(0.42, 0.02, side));
	// The form is painted as well as lit: brightest in the middle, and every edge that turns away is deeper and browner.
	return deep * mix(vec3(1.0), vec3(0.80, 0.60, 0.49), smoothstep(0.08, 0.92, side) * 0.66);
}
// Turns the surface as if it were raised: slope is how steeply it rises along each axis of the chart, both in metres.
vec3 raised(vec3 n, vec3 at, vec2 uv, vec2 slope) {
	vec3 px = dFdx(at);
	vec3 py = dFdy(at);
	vec3 r1 = cross(py, n);
	vec3 r2 = cross(n, px);
	float det = dot(px, r1);
	if (abs(det) < 1e-14) return n;
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	vec3 g = (r1 * (dx.x * slope.x + dx.y * slope.y) + r2 * (dy.x * slope.x + dy.y * slope.y)) / det;
	float l = length(g);
	return normalize(n - g * min(1.0, 1.4 / max(l, 1e-5)));
}
varying vec3 gloss; // how strong the light glances off, how sharply, and whether it is skin
void light() {
	// A face is lit from the front as much as from above, or every chin would be dark.
	float n = dot(normalize(NORMAL * vec3(1.0, 1.0 - 0.50 * gloss.z, 1.0)), LIGHT);
	// Skin is lit further round, so that a chin is never dark.
	float wrap = mix(0.46, 0.85, gloss.z);
	float soft = clamp((n + wrap) / (1.0 + wrap), 0.0, 1.0);
	vec3 shade = mix(vec3(0.97, 0.96, 1.05), vec3(1.26, 0.92, 0.80), gloss.z);
	vec3 turn = mix(shade, vec3(1.0), smoothstep(0.12, 0.72, soft));
	// A face hardly throws shadows on itself: they would be grey patches on the forehead and the cheeks.
	// Where the light only grazes, the form is dark enough already, and a cast shadow would be torn there.
	float cast = mix(1.0, ATTENUATION, smoothstep(0.10, 0.55, n));
	DIFFUSE_LIGHT += soft * mix(1.0, soft, mix(0.66, 0.22, gloss.z)) * turn * mix(mix(0.58, 0.90, gloss.z), 1.0, cast) * LIGHT_COLOR / PI;
	float h = max(0.0, dot(NORMAL, normalize(LIGHT + VIEW)));
	SPECULAR_LIGHT += pow(h, gloss.y) * gloss.x * LIGHT_COLOR * ATTENUATION;
}
