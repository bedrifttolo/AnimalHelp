shader_type canvas_item;
// Darkens the screen and leaves a soft round window around what is being shown.
uniform vec2 size = vec2(1152.0, 648.0);
uniform vec2 at = vec2(0.0);
uniform float radius = 0.0;
uniform float dark = 0.6;
void fragment() {
	float d = distance(UV * size, at);
	float hole = radius > 1.0 ? smoothstep(radius, radius + 46.0, d) : 1.0;
	float ring = radius > 1.0 ? smoothstep(5.0, 1.0, abs(d - radius - 4.0)) : 0.0;
	COLOR = mix(vec4(0.05, 0.10, 0.15, dark * hole), vec4(1.0, 0.93, 0.70, 0.95), ring);
}
