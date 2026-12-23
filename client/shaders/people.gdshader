shader_type spatial;
render_mode specular_disabled;
// Painted skin, hair and cloth with soft light and a thin bright edge, in the same light as the animals.
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
void fragment() {
	vec3 c = texture(paint, UV).rgb;
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + edge * 0.22);
	ROUGHNESS = 1.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.40) / 1.40, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * soft * mix(0.55, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
}
