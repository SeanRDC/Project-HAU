// Pixel foliage cards: alpha-cut leaves and grass that sway gently, cast
// matching shadows and let low sun glow through from behind. Cards are lit as
// if they were part of a round volume around `center`, so a crown of crossed
// leaf clusters shades like a 3D canopy from every camera angle (lit on the sun
// side, darker underneath) instead of like flat cut-outs.
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform sampler2D leaves : source_color, filter_nearest_mipmap, repeat_disable;
uniform float sway = 0.045;
uniform float phase = 0.0;
// The volume's middle. Grass puts it far below, so its normals point up like the lawn.
uniform vec3 center = vec3(0.0, -1000.0, 0.0);
uniform float roundness = 0.75;
// Plants made of many small clusters in one MultiMesh (world.gd _clusters): how far each cluster
// shades as its own round clump inside the crown (0: the crown only), lit on top and dark
// underneath in steps; their crown's middle is an offset in the instance's custom data (w 1).
uniform float lumps = 0.0;
// A card turned this far edge-on (|card . view|) starts to fade, and is gone.
uniform vec2 edge_fade = vec2(0.3, 0.1);
// The wind (atmosphere.gd): 1 on a still day, up to about 3.6 on a windy one.
global uniform float wind;

// World position per pixel: the round normal must be worked out per pixel, or
// crossing cards interpolate different normals and meet with a visible seam.
varying vec3 world_position;
varying vec3 clump;
varying vec3 middle;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float reach = 1.0 - UV.y;
	float gust = max(wind, 1.0);
	float t = TIME * (1.1 + 0.5 * (gust - 1.0)) + phase + world.x * 0.31 + world.z * 0.17;
	// Along the card's own x: a card baked into a merged mesh (world.gd merge_static) keeps
	// it in its vertex colour, marked by alpha 0.5; an unbaked one has none (white).
	vec3 along = COLOR.a < 0.75 ? COLOR.rgb * 2.0 - 1.0 : vec3(1.0, 0.0, 0.0);
	VERTEX += along * (sin(t) + 0.6 * (gust - 1.0)) * sway * gust * reach;
	VERTEX.y += cos(t * 0.73) * sway * 0.35 * reach;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	clump = MODEL_MATRIX[3].xyz;
	middle = INSTANCE_CUSTOM.w > 0.5 ? clump + INSTANCE_CUSTOM.xyz : center;
	// A card so far edge-on that fragment() would fade every leaf on it under the scissor (0.4 is
	// reached 43 % of the way up the fade) is folded to a point here, so it costs nothing to draw.
	// (Orthographic views only: the game's and the sun's. The free cam sees each corner differently.)
	vec3 facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if (PROJECTION_MATRIX[3][3] > 0.5 && abs(dot(facing, INV_VIEW_MATRIX[2].xyz)) < mix(edge_fade.y, edge_fade.x, 0.42)) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	vec4 leaf = texture(leaves, UV);
	ALBEDO = leaf.rgb;
	vec3 card = FRONT_FACING ? NORMAL : -NORMAL;
	// A card seen edge-on would draw as a thin straight line of leaves through the
	// crown; the crossed cards around it already fill that view, so it fades out.
	ALPHA = leaf.a * smoothstep(edge_fade.y, edge_fade.x, abs(dot(card, VIEW)));
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	vec3 crown = normalize(world_position - middle);
	if (lumps > 0.0) {
		vec3 own = normalize(world_position - clump + vec3(0.0, 0.001, 0.0));
		ALBEDO *= 1.0 + lumps * (0.12 * step(0.3, own.y) - 0.24 * step(own.y, -0.15) - 0.16 * step(own.y, -0.55));
		crown = normalize(crown + own * lumps * 0.9);
	}
	vec3 round_normal = (VIEW_MATRIX * vec4(crown, 0.0)).xyz;
	NORMAL = normalize(mix(card, round_normal, roundness));
	BACKLIGHT = leaf.rgb * 0.45;
}
