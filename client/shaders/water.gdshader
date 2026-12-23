shader_type spatial;
render_mode specular_disabled, shadows_disabled;
// coast.r is 1 on land and falls off across the shallows.
uniform sampler2D coast : filter_linear, repeat_disable;
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform sampler2D shade : filter_linear, repeat_disable, hint_default_transparent;
uniform vec4 area = vec4(-60.0, -88.0, 120.0, 120.0);
uniform float flow = 1.0;
uniform vec3 deep : source_color = vec3(0.21, 0.52, 0.61);
uniform vec3 shallow : source_color = vec3(0.40, 0.75, 0.77);
// Slow bands of light on the water, for the islands with a glowing sky.
uniform vec3 shine : source_color = vec3(0.0);
varying vec3 spot;
void vertex() { spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
// The simple renderer wants display colours here; the other two want linear ones.
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
// Colours set from the game arrive in display values there, so they are brought back first.
vec3 paint(vec3 c) {
	return OUTPUT_IS_SRGB ? pow((c + 0.055) / 1.055, vec3(2.4)) : c;
}
void fragment() {
	vec2 p = spot.xz;
	float t = TIME * flow;
	vec2 uv = (p - area.xy) / area.zw;
	float near = texture(coast, clamp(uv, 0.002, 0.998)).r;
	float a = texture(brush, p * 0.055 + vec2(t * 0.008, t * 0.005)).r;
	float b = texture(brush, p * vec2(0.12, 0.2) - vec2(t * 0.012, t * 0.004)).r;
	vec3 c = mix(paint(deep), paint(shallow), smoothstep(0.02, 0.55, near + (a - 0.5) * 0.16));
	c *= 0.88 + 0.3 * a;
	// Short brush strokes that come and go, never one repeated net.
	float gate = smoothstep(0.52, 0.66, texture(brush, p * 0.021 + vec2(t * 0.006, 0.0)).r);
	float ripple = smoothstep(0.61, 0.66, b) * (1.0 - smoothstep(0.67, 0.73, b));
	c += ripple * (0.25 + gate) * vec3(0.05, 0.10, 0.10);
	float band = sin(p.x * 0.10 + p.y * 0.16 + a * 1.6 + t * 0.22) * 0.5 + 0.5;
	c += paint(shine) * band * band * band * (0.75 + 0.25 * b) * 0.45;
	float wave = near + (b - 0.5) * 0.10 + sin(t * 0.8 + a * 9.0) * 0.02;
	float foam = smoothstep(0.22, 0.26, wave) * (1.0 - smoothstep(0.60, 0.70, near)) * 0.62;
	foam += smoothstep(0.11, 0.13, wave) * (1.0 - smoothstep(0.145, 0.175, wave)) * 0.34;
	c = mix(c, vec3(0.86, 0.95, 0.92), foam);
	vec2 q = (p - vec2(-60.0, -66.0)) / 100.0;
	if (q == clamp(q, 0.0, 1.0)) {
		c *= mix(vec3(1.0), vec3(0.55, 0.68, 0.78), texture(shade, q + (b - 0.5) * 0.004).a);
	}
	ALBEDO = tone(c);
	ROUGHNESS = 1.0;
}
