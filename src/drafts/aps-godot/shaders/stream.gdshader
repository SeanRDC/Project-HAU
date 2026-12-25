// Thin arcing streams of water (campus_kit.gd streams()): a white thread that breaks into beads as it
// falls, running along the arc. UV.x across the thread, UV.y metres along it; COLOR.r the thread's phase,
// COLOR.g how far along the arc (0 at the nozzle, 1 where it lands).
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, shadows_disabled;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	float t = floor(TIME * 14.0) / 14.0; // (in steps, like drawn frames)
	float run = floor((UV.y - t * 2.6) * 23.2);
	float bead = hash(vec2(run, floor(COLOR.r * 97.0)));
	ALPHA = step(0.12 + 0.5 * COLOR.g * COLOR.g, bead);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = bead > 0.62 ? vec3(0.95, 0.99, 1.0) : vec3(0.68, 0.82, 0.88);
	EMISSION = ALBEDO * 0.16;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
