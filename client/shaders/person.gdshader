shader_type spatial;
render_mode diffuse_burley, specular_disabled;
// People: one mesh. Vertex alpha tells which limb a point belongs to, so arms, legs and head can turn on their own.
uniform sampler2D brush : repeat_enable, filter_linear_mipmap;
uniform vec4 left_arm = vec4(0.0);
uniform vec4 right_arm = vec4(0.0);
uniform vec2 legs = vec2(0.0);
uniform vec3 head = vec3(0.0);
uniform vec3 body = vec3(0.0);
varying vec3 spot;
varying vec3 side;
mat3 rot(vec3 e) {
	vec3 s = sin(e);
	vec3 c = cos(e);
	mat3 x = mat3(vec3(1, 0, 0), vec3(0, c.x, s.x), vec3(0, -s.x, c.x));
	mat3 y = mat3(vec3(c.y, 0, -s.y), vec3(0, 1, 0), vec3(s.y, 0, c.y));
	mat3 z = mat3(vec3(c.z, s.z, 0), vec3(-s.z, c.z, 0), vec3(0, 0, 1));
	return y * x * z;
}
void vertex() {
	float part = COLOR.a;
	vec3 p = VERTEX;
	mat3 turn = mat3(1.0);
	vec3 pivot = vec3(0.0);
	bool leg = false;
	if (part < 0.13) {
		pivot = vec3(0.11, 0.6, 0.0);
		turn = rot(vec3(-legs.x, 0.0, 0.0));
		leg = true;
	} else if (part < 0.3) {
		pivot = vec3(-0.11, 0.6, 0.0);
		turn = rot(vec3(-legs.y, 0.0, 0.0));
		leg = true;
	} else if (part < 0.5) {
		pivot = vec3(0.21, 1.0, 0.0);
		turn = rot(left_arm.xyz);
	} else if (part < 0.7) {
		pivot = vec3(-0.21, 1.0, 0.0);
		turn = rot(right_arm.xyz);
	} else if (part < 0.9) {
		pivot = vec3(0.0, 1.08, 0.0);
		turn = rot(head);
	}
	p = turn * (p - pivot) + pivot;
	vec3 n = turn * NORMAL;
	if (leg) {
		// Kneeling folds the legs in under the body.
		p.y = max(p.y, body.y * 0.0 + 0.0);
		p.y = mix(p.y, p.y * 0.42, body.y);
		p.z -= body.y * 0.16 * (1.0 - p.y);
	} else {
		mat3 lean = rot(vec3(body.x, 0.0, body.z));
		p = lean * (p - vec3(0.0, 0.55, 0.0)) + vec3(0.0, 0.55 - body.y * 0.32, 0.0);
		n = lean * n;
	}
	VERTEX = p;
	NORMAL = n;
	spot = p;
	side = normalize(mat3(MODEL_MATRIX) * n);
}
vec3 tone(vec3 c) {
	return OUTPUT_IS_SRGB ? mix(c * 12.92, 1.055 * pow(max(c, vec3(0.0)), vec3(0.41667)) - 0.055, step(0.0031308, c)) : c;
}
void fragment() {
	float n = texture(brush, spot.xy * 0.8).r;
	vec3 c = COLOR.rgb * (0.92 + n * 0.16);
	c *= mix(vec3(0.92, 0.94, 1.03), vec3(1.05, 1.02, 0.96), side.y * 0.5 + 0.5);
	ALBEDO = tone(c);
	ROUGHNESS = 0.9;
}
