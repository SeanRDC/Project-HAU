// A foaming jet of water (campus_kit.gd jets()): white froth in flat tones and hard-edged cells that climb
// the column and fall back down its outside, its outline ragged; `drops` draws only the specks thrown off
// round it. The instance's custom data: its phase and its height in metres.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform float drops = 0.0;

varying vec2 cell_size;
varying float phase;

void vertex() {
	phase = INSTANCE_CUSTOM.x;
	cell_size = vec2(16.0, max(INSTANCE_CUSTOM.y, 0.2) * 24.0);
	// The jet breathes: its head bobs up and down a little.
	VERTEX.y *= 1.0 + 0.05 * sin(TIME * 5.3 + phase * 9.0) + 0.03 * sin(TIME * 8.7 + phase * 5.0);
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
	float t = floor(TIME * 12.0) / 12.0;
	vec2 cell = floor(UV * cell_size);
	float rising = noise(cell * vec2(0.55, 0.32) + vec2(phase * 17.0, -t * 9.0));
	float falling = noise(cell * vec2(0.8, 0.5) + vec2(phase * 31.0, t * 6.0));
	float froth = mix(rising, falling, 0.45);
	float facing = abs(dot(normalize(NORMAL), VIEW));
	if (drops > 0.5) {
		// Single specks, fewer towards the top.
		ALPHA = step(0.93 + 0.04 * UV.y, hash(cell + vec2(floor(phase * 50.0), -floor(t * 12.0) * 1.0 + floor(cell.y * 0.0))));
	} else {
		// The rim is eaten away, more so at the top.
		ALPHA = step(0.3 + 0.35 * UV.y, facing * 0.75 + froth * 0.55);
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 colour = froth > 0.36 ? vec3(0.95, 0.985, 1.0) : vec3(0.7, 0.83, 0.88);
	colour = froth < 0.24 ? vec3(0.52, 0.7, 0.76) : colour;
	ALBEDO = drops > 0.5 ? vec3(0.9, 0.96, 1.0) : colour;
	EMISSION = ALBEDO * 0.16;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.5));
}
