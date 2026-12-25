shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
// One soft square for every tile where the thing in the hand has room.
void fragment() {
	vec2 p = abs(UV - .5) - vec2(.36);
	float d = length(max(p, vec2(0.0))) + min(max(p.x, p.y), 0.0) - .07;
	ALBEDO = vec3(.46, .92, .30);
	ALPHA = .38 * (1.0 - smoothstep(-.02, .02, d));
}
