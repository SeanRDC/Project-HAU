// A fountain's or pool's water (campus_kit.gd water()): ripples in a few flat tones on the sprites' texel
// grid, drifting and crossing, a glint of sky on the highest, and churned foam spreading in rings from
// each jet. World-mapped. Lit like everything else, with a little of its own light so it still
// reads in the shade and at night.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec3 deep : source_color = vec3(0.11, 0.29, 0.30);
uniform vec3 light : source_color = vec3(0.37, 0.64, 0.61);
// The jets: world x, z and the churn's radius.
uniform vec3 churn[12];
uniform int churns = 0;

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = floor(world.xz * 23.2) / 23.2;
	float t = floor(TIME * 9.0) / 9.0; // (in steps, like drawn frames)
	// Two crossing sets of ripples, longer across the view than along it.
	float ripple = noise(p * vec2(2.2, 4.6) + vec2(t * 0.5, t * 0.32)) * 0.55 + noise(p * vec2(4.1, 7.8) + vec2(-t * 0.62, t * 0.75)) * 0.45;
	float foam = 0.0;
	for (int i = 0; i < churns; i++) {
		float off = distance(p, churn[i].xy) / churn[i].z;
		// Rings running out from the jet, breaking up as they go.
		float ring = 0.5 + 0.5 * sin(off * 9.0 - t * 7.0);
		float broken = noise(p * 9.0 + vec2(t * 1.7, -t * 1.3));
		foam = max(foam, step(off + broken * 0.75, 1.05));
		ripple += ring * 0.28 * smoothstep(2.6, 0.9, off);
	}
	vec3 colour = mix(deep, light, 0.18);
	colour = ripple > 0.42 ? mix(deep, light, 0.42) : colour;
	colour = ripple > 0.58 ? mix(deep, light, 0.75) : colour;
	colour = ripple > 0.74 ? light * 1.25 : colour;
	colour = mix(colour, vec3(0.86, 0.94, 0.95), foam);
	ALBEDO = colour;
	EMISSION = colour * 0.07;
}
