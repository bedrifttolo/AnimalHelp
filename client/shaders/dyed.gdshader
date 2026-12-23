shader_type spatial;
render_mode specular_disabled;
// Clothes and hair of the player's own character. The picture says how much of each colour a point has: red for the
// first, green for the second, blue for buttons and soles that never change. Same soft light as other people.
uniform sampler2D paint : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 one = vec3(0.8);
uniform vec3 two = vec3(0.8);
uniform vec3 three = vec3(1.0);
vec3 linear(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}
void fragment() {
	// The masks were painted with a colour of 0.8.
	vec3 m = texture(paint, UV).rgb;
	vec3 c = linear(clamp((m.r * one + m.g * two) * 1.25 + m.b * three, 0.0, 1.0));
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + edge * 0.22);
	ROUGHNESS = 1.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.40) / 1.40, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * soft * mix(0.55, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
}
