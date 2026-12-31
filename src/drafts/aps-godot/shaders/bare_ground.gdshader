// One ground showing through another in soft ragged patches (campus_kit.gd bare_ground): earth worn bare under the
// chapel's trees, drifts of drier grass. The texture is world-mapped like the ground round it; the rim breaks up into
// clods and crumbs in a few steps on the sprites' texel grid, and tufts of the lawn stand on inside it.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, depth_draw_never, blend_mix;

uniform sampler2D ground : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float metres = 2.5; // the texture's tile
uniform float strength = 1.0;
uniform sampler2D clouds : filter_linear, repeat_enable; // 128 x 128 random values, one to a unit of noise()

varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Smooth noise, one value to a unit. (One look at a picture of random values: worked out here, the seven of them cost
// a millisecond a frame.)
float noise(vec2 p) {
	vec2 f = fract(p);
	return textureLod(clouds, (floor(p) + f * f * (3.0 - 2.0 * f) + 0.5) / 128.0, 0.0).r;
}

void fragment() {
	vec2 p = floor(world.xz * 23.2) / 23.2;
	float clods = noise(p * 0.8) * 0.5 + noise(p * 2.6 + 17.0) * 0.3 + noise(p * 9.0 + 3.0) * 0.2;
	float here = 1.0 - length((UV - 0.5) * 2.0) + (clods - 0.5) * 1.1;
	float tufts = step(0.68, noise(p * 5.0 + 31.0) * 0.6 + noise(p * 1.3 + 7.0) * 0.4);
	float worn = floor(clamp(here * 2.6, 0.0, 1.0) * 4.0 + 0.5) / 4.0;
	// Trodden ground: paler where it is driest, darker clods.
	float shade = 1.0 + 0.07 * step(0.6, noise(p * 0.9 + 51.0)) - 0.08 * step(0.7, noise(p * 3.1 + 23.0));
	ALBEDO = texture(ground, world.xz / metres).rgb * tint.rgb * shade;
	ALPHA = worn * strength * (1.0 - 0.45 * tufts) * smoothstep(0.0, 0.06, 1.0 - max(abs(UV.x - 0.5), abs(UV.y - 0.5)) * 2.0);
	ROUGHNESS = 1.0;
}
