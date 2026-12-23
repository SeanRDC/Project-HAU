// A foaming jet of water (campus_kit.gd jets()): white froth in flat tones and hard-edged cells that climbs
// the column, its lumps swelling and running up it, its outline ragged; `drops` draws only the specks
// thrown off round it, falling. The instance's custom data: its phase and its height in metres.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform float drops = 0.0;

varying float phase;
varying float high;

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

void vertex() {
	phase = INSTANCE_CUSTOM.x;
	high = max(INSTANCE_CUSTOM.y, 0.2);
	float t = floor(TIME * 14.0) / 14.0;
	// Lumps of froth running up it, and the whole head bobbing.
	vec2 around = vec2(cos(UV.x * TAU), sin(UV.x * TAU)) * 1.3 + phase * 11.0;
	float lump = noise(vec2(around.x + around.y * 1.7, UV.y * high * 7.0 - t * 6.5 + around.y));
	float fine = noise(vec2(around.x * 3.1 - around.y, UV.y * high * 17.0 - t * 11.0));
	VERTEX.xz *= 0.3 + 0.75 * lump + 0.7 * fine;
	VERTEX.xz += (vec2(noise(vec2(t * 3.0, phase * 7.0)), noise(vec2(t * 3.0 + 9.0, phase * 5.0))) - 0.5) * 0.1 * UV.y;
	VERTEX.y *= 0.95 + 0.12 * noise(vec2(t * 2.6, phase * 13.0));
}

void fragment() {
	float t = floor(TIME * 14.0) / 14.0;
	if (drops > 0.5) {
		// Single specks falling back down, fewer towards the top.
		vec2 cell = floor(UV * vec2(40.0, high * 34.0));
		cell.y += floor(TIME * 14.0) * 1.0;
		ALPHA = step(0.955 + 0.03 * UV.y, hash(cell + floor(phase * 50.0)));
		ALBEDO = vec3(0.93, 0.98, 1.0);
	} else {
		vec2 cell = floor(UV * vec2(26.0, high * 40.0));
		// (strands, taller than wide, and single specks in them)
		float froth = noise(cell * vec2(0.62, 0.2) + vec2(phase * 17.0, -t * 9.0)) * 0.62 + hash(cell + vec2(floor(phase * 31.0), -floor(t * 14.0))) * 0.38;
		float facing = abs(dot(normalize(NORMAL), VIEW));
		ALPHA = step(0.42 + 0.1 * UV.y, facing * 0.62 + froth * 0.6);
		vec3 colour = froth > 0.48 ? vec3(0.98, 1.0, 1.0) : vec3(0.78, 0.88, 0.93);
		ALBEDO = froth < 0.34 ? vec3(0.55, 0.72, 0.79) : colour;
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	EMISSION = ALBEDO * 0.2;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.55));
}
