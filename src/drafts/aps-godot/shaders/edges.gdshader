// Screen-space pixel edges and cloud shadows, drawn once over the 3D world.
// Silhouettes against farther surfaces get a soft dark line; convex creases
// (box corners, slab lips, sills) get a faint highlight. Cloud shadows drift over
// everything by day.
// Multiplying keeps the lighting, fog and glow underneath intact.
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D normal_tex : hint_normal_roughness_texture, filter_nearest;
uniform float strength = 1.0;
// Lines and cloud shadows go out between these two depths, where the ground goes into the haze.
uniform vec2 haze = vec2(1e5, 2e5);
uniform float line_dark = 0.32;
uniform float crease_light = 0.16;
uniform float depth_gap = 0.45;
// Cloud shadows: darkness (0 at night), the direction towards the sun, the drift (m/s).
uniform float clouds = 0.0;
uniform float open_air = 1.0; // 0 inside a building
uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec2 wind = vec2(1.1, 0.45);
// The clouds' cover, three octaves of soft noise drawn once over CLOUD_TILE decks (aps.gd _cloud_cover).
uniform sampler2D cloud_cover : filter_linear, repeat_enable;
const float CLOUD_TILE = 16.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

vec3 view_position(vec2 uv, mat4 inv_projection) {
	float raw = texture(depth_tex, uv).r;
	vec4 view = inv_projection * vec4(uv * 2.0 - 1.0, raw, 1.0);
	return view.xyz / view.w;
}

// (Only the depth: neither x nor y counts towards it, so it needs four of the matrix's numbers.)
float view_depth(vec2 uv, mat4 inv_projection) {
	float raw = texture(depth_tex, uv).r;
	return -(inv_projection[2][2] * raw + inv_projection[3][2]) / (inv_projection[2][3] * raw + inv_projection[3][3]);
}

vec3 view_normal(vec2 uv) {
	return normalize(texture(normal_tex, uv).xyz * 2.0 - 1.0);
}

void fragment() {
	vec2 texel = 1.0 / VIEWPORT_SIZE;
	float raw = texture(depth_tex, SCREEN_UV).r;
	float factor = 1.0;
	// Reversed Z: 0 is the sky, which never gets lines.
	if (raw > 0.0) {
		vec3 view = view_position(SCREEN_UV, INV_PROJECTION_MATRIX);
		float depth = -view.z;
		vec3 normal = view_normal(SCREEN_UV);
		if (strength > 0.0) {
			vec2 offsets[4] = vec2[](vec2(0.0, -1.0), vec2(0.0, 1.0), vec2(-1.0, 0.0), vec2(1.0, 0.0));
			float silhouette = 0.0;
			float crease = 0.0;
			for (int i = 0; i < 4; i++) {
				vec2 uv = SCREEN_UV + offsets[i] * texel;
				float other = view_depth(uv, INV_PROJECTION_MATRIX);
				// Allow for surfaces seen at a grazing angle before calling it an edge.
				float slack = depth_gap + depth * 0.004;
				silhouette += clamp((depth - other - slack) * 2.0, 0.0, 1.0);
				vec3 n = view_normal(uv);
				float bend = 1.0 - dot(normal, n);
				// Only the nearer side of a crease is lit, so each crease lights one pixel.
				float nearer = step(depth, other + 0.02);
				crease += smoothstep(0.25, 0.6, bend) * nearer;
			}
			silhouette = clamp(silhouette, 0.0, 1.0);
			crease = clamp(crease, 0.0, 1.0) * (1.0 - silhouette);
			factor = mix(1.0, 1.0 - line_dark, silhouette * strength);
			factor *= 1.0 + crease_light * crease * strength;
		}
		vec3 world = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;
		// Clouds: follow the ray towards the sun up to a cloud deck, two hard steps.
		if (clouds * open_air > 0.0) {
			float rise = (70.0 - world.y) / max(sun_dir.y, 0.25);
			vec2 deck = (world.xz + sun_dir.xz * rise + wind * TIME) / 48.0;
			float cover = textureLod(cloud_cover, deck / CLOUD_TILE, 0.0).r;
			factor *= 1.0 - clouds * (0.1 * step(0.55, cover) + 0.09 * step(0.62, cover));
		}
	}
	if (raw > 0.0) {
		factor = mix(factor, 1.0, smoothstep(haze.x, haze.y, view_depth(SCREEN_UV, INV_PROJECTION_MATRIX)));
	}
	ALBEDO = vec3(factor);
}
