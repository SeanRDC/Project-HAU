// A flag flying from its pole (campus_kit.gd flag()): waves run out along it, growing from the hoist to
// the fly, stronger in the wind, and it hangs a little; lit by the folds. UV.x is 0 at the pole.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform sampler2D picture : source_color, filter_nearest_mipmap, repeat_disable;
uniform float length_m = 1.8;
global uniform float wind;

void vertex() {
	float blow = clamp(wind, 1.0, 3.6);
	float t = TIME * (2.6 + 1.2 * blow);
	float s = UV.x;
	float wave = sin(s * 7.5 - t + UV.y * 1.1) * 0.13 + sin(s * 13.0 - t * 1.45) * 0.045;
	float slope = (cos(s * 7.5 - t + UV.y * 1.1) * 0.13 * 7.5 + cos(s * 13.0 - t * 1.45) * 0.045 * 13.0) / length_m;
	float grown = smoothstep(0.0, 0.45, s);
	VERTEX.z += wave * grown;
	// (on a still day it droops, in the wind it stands out)
	VERTEX.y -= s * s * mix(0.42, 0.06, (blow - 1.0) / 2.6) * length_m * 0.6;
	VERTEX.x *= mix(0.86, 0.98, (blow - 1.0) / 2.6);
	NORMAL = normalize(vec3(-slope * grown, 0.0, 1.0));
}

void fragment() {
	ALBEDO = texture(picture, UV).rgb;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	BACKLIGHT = ALBEDO * 0.35;
}
