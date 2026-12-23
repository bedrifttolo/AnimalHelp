shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// Vertex colours carry paint and baked shade. A soft brush pattern keeps large faces alive.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform float sway = 0.0;
// Leaves and flowers on houses carry a mark in the fourth number and move a little by themselves.
uniform float breeze = 0.0;
uniform vec4 glow : source_color = vec4(0.0);
// Nature of the island: other foliage, snow on what faces up, lit windows at night.
uniform vec3 leaf_a : source_color = vec3(0.37, 0.58, 0.25);
uniform vec3 leaf_b : source_color = vec3(0.37, 0.58, 0.25);
uniform float strength = 0.0;
uniform float high = 0.0;
uniform float snow = 0.0;
uniform float night = 0.0;
// A player's own paint. The instance says which colour; zero is the coat the house came with.
uniform vec4 wall_paint[12] : source_color;
uniform vec4 roof_paint[12] : source_color;
// The same for the one piece that is being moved.
uniform vec2 coat = vec2(0.0);
varying flat vec2 chosen;
varying float own;
varying vec3 spot;
varying vec3 side;
// Towards the afternoon sun, the same as in village_kit.gd.
const vec3 SUN = vec3(-0.591, 0.743, 0.314);
void vertex() {
	chosen = INSTANCE_CUSTOM.xy + coat;
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	spot = w.xyz;
	own = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 4.0), vec2(12.9, 78.2))) * 437.5);
	side = normalize(mat3(MODEL_MATRIX) * NORMAL);
	if (breeze > 0.0 && COLOR.a > 0.985 && COLOR.a < 0.995) {
		float puff = sin(TIME * 2.1 + w.x * 1.7 + w.z * 1.3) + 0.4 * sin(TIME * 4.3 + w.x * 5.0);
		VERTEX.x += puff * 0.016 * breeze;
		VERTEX.z += puff * 0.009 * breeze;
	}
	if (sway > 0.0) {
		float gust = sin(TIME * 1.38 + w.x * .61 + w.z * .4);
		float flutter = sin(TIME * 3.1 + w.z * 1.9 + own * 4.);
		float bend = sway * max(VERTEX.y, 0.) * mix(.112, .022, smoothstep(.12, .92, VERTEX.y));
		VERTEX.x += (gust + .27 * flutter) * bend;
		VERTEX.z += (.35 * gust - .15 * flutter) * bend;
	}
}
// The simple renderer wants display colours here; the other two want linear ones.
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
// Colours set from the game arrive in display values there, so they are brought back first.
vec3 paint(vec3 c) {
	return OUTPUT_IS_SRGB ? pow((c + 0.055) / 1.055, vec3(2.4)) : c;
}
void fragment() {
	vec3 a = abs(side);
	vec2 uv = a.y > 0.6 ? spot.xz : (a.x > a.z ? spot.zy : spot.xy);
	float n = texture(brush, uv * 0.42).r * 0.6 + texture(brush, uv * vec2(1.9, 0.7)).r * 0.4;
	vec3 base = COLOR.rgb;
	bool wall = COLOR.a > 0.5 && COLOR.a < 0.985;
	// Brass and gold in the models have one colour of their own.
	float metal = step(0.22, base.r) * step(base.r * 0.46, base.g) * step(base.g, base.r * 0.565) * step(base.b, base.r * 0.12);
	// Painted parts keep their own light and shade: alpha tells which part it is and how bright it was.
	if (COLOR.a < 0.985 && chosen.x + chosen.y > 0.5) {
		int pick = int((wall ? chosen.x : chosen.y) + 0.5);
		if (pick > 0) {
			float bright = (COLOR.a - (wall ? 0.52 : 0.02)) / 0.44;
			float shade = dot(base, vec3(0.3, 0.59, 0.11)) / max(bright * bright, 0.004);
			base = paint(wall ? wall_paint[pick].rgb : roof_paint[pick].rgb) * clamp(shade, 0.2, 1.35);
			// A copper roof has a dull sheen, a golden one shines.
			metal = wall ? 0.0 : (pick == 11 ? 0.9 : (pick == 10 ? 0.25 : 0.0));
		}
	}
	vec3 c = base * (0.86 + n * 0.3);
	// Fronts stand in the shade. Light from the ground keeps their colour warm and clear.
	if (wall) c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.12) * mix(vec3(1.42, 1.30, 1.10), vec3(1.0), smoothstep(0.0, 0.6, dot(side, SUN)));
	float green = step(base.r * 1.12, base.g) * step(base.b * 1.55, base.g) * strength;
	green *= mix(1.0, smoothstep(0.7, 1.15, spot.y), high);
	c = mix(c, mix(paint(leaf_a), paint(leaf_b), own) * clamp(c.g / 0.27, 0.35, 1.5), green);
	float cover = snow * smoothstep(0.45, 0.75, side.y + (n - 0.5) * 0.5);
	// On a roof the snow lies in patches, so its colour still shows.
	if (COLOR.a < 0.5) cover *= mix(0.15, 1.0, smoothstep(0.50, 0.62, texture(brush, spot.xz * 0.23).r));
	c = mix(c, vec3(0.86, 0.91, 0.96) * (0.9 + n * 0.16), cover);
	// Warm light from above, cooler underneath, like gouache.
	c *= mix(vec3(0.90, 0.93, 1.04), vec3(1.06, 1.03, 0.95), side.y * 0.5 + 0.5);
	if (metal > 0.0) {
		vec3 back = reflect(normalize(spot - CAMERA_POSITION_WORLD), normalize(side + (n - 0.5) * 0.35));
		vec3 sheen = c * mix(vec3(0.62, 0.52, 0.42), vec3(1.30, 1.36, 1.7), smoothstep(-0.25, 0.85, back.y));
		sheen += vec3(1.0, 0.86, 0.52) * pow(max(dot(back, SUN), 0.0), 10.0) * 0.75;
		c = mix(c, sheen, metal * (1.0 - cover));
	}
	ALBEDO = mix(tone(c), glow.rgb, glow.a);
	float lamp = step(0.28, base.r) * step(base.r * 0.57, base.g) * step(base.g, base.r * 0.82) * step(base.b, base.r * 0.20);
	EMISSION = glow.rgb * glow.a * 0.25 + tone(vec3(1.0, 0.62, 0.20)) * lamp * night * 1.2;
	ROUGHNESS = 0.92;
}
