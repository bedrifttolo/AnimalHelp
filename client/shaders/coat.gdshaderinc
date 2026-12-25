// Rest space keeps individual patches aligned from the roots to the tips.
vec3 soil(vec3 colour, vec3 p) {
	float grain = cloud(p * 65.0);
	float streak = cloud(p * vec3(15.0, 10.0, 19.0));
	float splash = 0.60 * streak + 0.25 * cloud(p * 32.0) + 0.15 * grain;
	// Thick on paws and belly, splashes up the sides, and the colour of the coat still shows on the back and the face.
	float reach = splash + dirt * 0.36 - max(0.0, p.y - 0.09) * 0.88;
	float stain = smoothstep(0.54, 0.79, reach);
	float flecks = smoothstep(0.71, 0.83, grain) * smoothstep(0.41, 0.70, reach);
	vec3 mud = mix(vec3(0.096, 0.048, 0.028), vec3(0.34, 0.18, 0.08), grain);
	return mix(colour, mud * (0.65 + 0.50 * streak), smoothstep(0.0, 0.23, dirt) * max(flecks, stain) * 0.91);
}

// The soft edge picks up sky light, while downward-facing tufts keep warm shadows.
vec3 velvet(vec3 colour, float edge, float up, float length_factor, float damp) {
	vec3 sky = vec3(0.064, 0.080, 0.102);
	vec3 sheen = (sky + colour * 0.35) * (0.48 + 0.52 * up);
	return colour * mix(vec3(0.89,0.83,0.84), vec3(1.05,1.035,1.01), up)
		+ sheen * edge * (0.78 + 0.50 * length_factor) * (1.0 - 0.85 * damp);
}
