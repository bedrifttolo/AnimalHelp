shader_type canvas_item;
// Cuts a picture to a circle with the game's dark rim and a light line inside it.
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float soft = fwidth(r);
	vec4 c = texture(TEXTURE, UV);
	c = mix(c, vec4(1.0, 0.96, 0.85, 1.0), smoothstep(0.86 - soft, 0.86 + soft, r));
	c = mix(c, vec4(0.243, 0.149, 0.094, 1.0), smoothstep(0.93 - soft, 0.93 + soft, r));
	c.a = 1.0 - smoothstep(1.0 - soft * 2.0, 1.0, r);
	COLOR = c;
}
