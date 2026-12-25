shader_type spatial;
render_mode specular_disabled;
// Toys, tools, bowls and all other things that are held, worn or played with. They stand in the same soft light as the
// animals and the people, and smooth things have a small shine. Vertex colours carry paint and baked shade.
#include "res://shaders/soft.gdshaderinc"
uniform float sway = 0.0;
varying vec3 local;
void vertex() {
	local = VERTEX;
	if (sway > 0.0) {
		vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
		float own = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 4.0), vec2(12.9, 78.2))) * 437.5) * 4.0;
		float bend = sway * max(VERTEX.y, 0.) * mix(.112, .022, smoothstep(.12, .92, VERTEX.y));
		VERTEX.x += (sin(TIME * 1.38 + w.x * .61 + w.z * .4) + .27 * sin(TIME * 3.1 + w.z * 1.9 + own)) * bend;
		VERTEX.z += (.35 * sin(TIME * 1.38 + w.x * .61 + w.z * .4) - .15 * sin(TIME * 3.1 + w.z * 1.9 + own)) * bend;
	}
}
void fragment() {
	vec3 c = COLOR.rgb;
	// Brass and gold in the models have one colour of their own.
	float metal = step(0.22, c.r) * step(c.r * 0.46, c.g) * step(c.g, c.r * 0.565) * step(c.b, c.r * 0.12);
	// Clear colours, never grey, and a breath of life on large faces.
	c = max(mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 1.10), vec3(0.0));
	c *= 0.95 + 0.10 * grain(local.xy * 9.0 + local.z * 7.0);
	vec3 look = rounded(c * 1.24, NORMAL, VIEW, INV_VIEW_MATRIX, 1.0);
	if (metal > 0.0) {
		vec3 back = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, NORMAL), 0.0)).xyz;
		look = c * mix(vec3(0.62, 0.52, 0.42), vec3(1.30, 1.36, 1.7), smoothstep(-0.25, 0.85, back.y));
	}
	// The simple renderer wants display colours here; the other two want linear ones.
	ALBEDO = OUTPUT_IS_SRGB ? mix(look * 12.92, 1.055 * pow(max(look, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, look)) : look;
	ROUGHNESS = 1.0;
	gloss = vec3(mix(0.13, 0.55, metal), mix(24.0, 34.0, metal), 0.0);
}
