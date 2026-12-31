// What rain and damp leave on pale walls (campus_kit.gd stains): black runs down from an edge, mould climbing up from a
// wall's foot, blotches over a flat top. Multiplied over the wall in a few hard steps on the sprites' texel grid, so it
// keeps the wall's own light. UV is in metres along the edge and away from it; the vertex colour carries a strip's
// strength, its kind (0 runs, 0.5 damp, 1 blotches) and how far it reaches (eighths).
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D clouds : filter_linear, repeat_enable; // 128 x 128 random values, one to a unit of noise()
uniform vec3 grime : source_color = vec3(0.47, 0.48, 0.43);

varying vec3 how;

void vertex() {
	how = COLOR.rgb;
	// (a hand's breadth towards the camera, so that it lies on its wall from every side)
	vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	at.z += 0.03;
	POSITION = PROJECTION_MATRIX * at;
}

float noise(vec2 p) {
	vec2 f = fract(p);
	return textureLod(clouds, (floor(p) + f * f * (3.0 - 2.0 * f) + 0.5) / 128.0, 0.0).r;
}

void fragment() {
	vec2 cell = floor(UV * 23.2);
	vec2 p = cell / 23.2;
	float reach = how.b * 8.0;
	float dark;
	if (how.g < 0.25) {
		float crowd = noise(vec2(p.x * 0.9, 3.5)) * 0.6 + noise(vec2(p.x * 3.7, 11.5)) * 0.4;
		float own = texelFetch(clouds, ivec2(int(cell.x) & 127, 40), 0).r;
		float runs = step(0.42, texelFetch(clouds, ivec2(int(cell.x) & 127, 77), 0).r);
		float length_m = reach * smoothstep(0.2, 0.85, crowd) * (0.25 + 0.75 * own);
		dark = runs * clamp(1.1 - p.y / max(length_m, 0.02), 0.0, 1.0);
		dark = max(dark, 0.8 * clamp(1.0 - p.y / (0.05 + reach * 0.22 * crowd), 0.0, 1.0));
	} else if (how.g < 0.75) {
		float high = reach * (0.2 + 0.9 * noise(vec2(p.x * 1.3, 23.5)) * (0.5 + noise(vec2(p.x * 5.0, 61.5))));
		dark = clamp(1.15 - p.y / high, 0.0, 1.0) * (0.55 + 0.75 * noise(p * 7.0));
	} else {
		float cloud = noise(p * 0.8) * 0.5 + noise(p * 2.6 + 9.0) * 0.32 + noise(p * 8.0 + 3.0) * 0.18;
		dark = smoothstep(0.42, 0.74, cloud);
	}
	dark = floor(clamp(dark, 0.0, 1.0) * 4.0 + 0.5) / 4.0;
	ALBEDO = mix(vec3(1.0), grime, dark * how.r);
}
