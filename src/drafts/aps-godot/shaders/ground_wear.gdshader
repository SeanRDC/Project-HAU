// Wear on paving, drawn as a second pass over it (world.gd worn()): broad darker and paler
// patches where people walk and water dries, and small stains, in hard steps on the sprites'
// texel grid like hand-placed pixel shading. World-mapped, so it never repeats with the
// paving's own texture. Multiplied, so any paving keeps its hue; only faces looking up.
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_back, fog_disabled, shadows_disabled;

uniform float strength = 1.0;

varying vec3 world;
varying float level;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	level = normalize(mat3(MODEL_MATRIX) * NORMAL).y;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float factor = 1.0;
	if (level > 0.7) {
		vec2 p = floor(world.xz * 23.2) / 23.2;
		float broad = noise(p * 0.42) * 0.6 + noise(p * 1.1 + 13.0) * 0.27 + noise(p * 3.7 + 5.0) * 0.13;
		float stain = noise(p * 1.7 + 41.0) * 0.75 + noise(p * 6.0 + 3.0) * 0.25;
		factor -= 0.07 * step(0.54, broad) + 0.08 * step(0.65, broad);
		factor -= 0.07 * step(0.74, stain) + 0.08 * step(0.81, stain);
		factor += 0.05 * step(broad, 0.38);
		factor = mix(1.0, factor, strength);
	}
	ALBEDO = vec3(factor);
}
