shader_type spatial;
render_mode specular_disabled;
// A soap bubble seen up close: white, a cool lower side, a bright rim and a small highlight.
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 n = NORMAL;
	float spark = smoothstep(0.93, 0.97, dot(n, normalize(vec3(-0.45, 0.62, 0.65))));
	ALBEDO = mix(vec3(0.80, 0.92, 0.99), vec3(1.0), clamp(n.y * 0.5 + 0.55, 0.0, 1.0));
	ALBEDO = mix(ALBEDO, vec3(0.90, 0.88, 1.0), rim * 0.5);
	EMISSION = vec3(spark * 0.5 + rim * 0.10);
	ROUGHNESS = 0.4;
}
