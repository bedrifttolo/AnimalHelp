shader_type spatial;
render_mode specular_disabled;
// Skin of the player's own character. What the picture hides in its alpha are freckles, shown only when chosen.
uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float freckles = 0.0;
void fragment() {
	vec4 p = texture(paint, UV);
	vec3 c = mix(p.rgb, p.rgb * vec3(0.52, 0.26, 0.17), (1.0 - p.a) * freckles);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + edge * 0.22);
	ROUGHNESS = 1.0;
}
void light() {
	float n = dot(NORMAL, LIGHT);
	float soft = clamp((n + 0.40) / 1.40, 0.0, 1.0);
	DIFFUSE_LIGHT += soft * soft * mix(0.55, 1.0, ATTENUATION) * LIGHT_COLOR / PI;
}
