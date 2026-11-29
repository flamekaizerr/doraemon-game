// Forward+ full-screen depth and normal outline. It is rendered once from the
// active camera, so it cannot darken individual ground or road meshes.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform vec4 line_color : source_color = vec4(0.137, 0.110, 0.157, 1.0); // #231c28
uniform float line_width : hint_range(0.5, 4.0, 0.25) = 1.75;
uniform float depth_sensitivity : hint_range(0.5, 3.0, 0.05) = 1.35;
uniform float minimum_depth_jump : hint_range(0.05, 1.0, 0.05) = 0.30;
uniform float depth_distance_scale : hint_range(0.0, 0.01, 0.0001) = 0.0015;
uniform float normal_sensitivity : hint_range(0.01, 0.75, 0.01) = 0.12;
uniform float max_distance : hint_range(50.0, 300.0, 5.0) = 145.0;


void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}


bool is_sky(float raw_depth) {
	// Godot 4.7's Forward+ renderer uses reverse-Z, where the far clear value
	// is zero. Keeping this check on the centre sample prevents sky outlines.
	return raw_depth <= 0.00001;
}


vec3 view_position(vec2 uv, float raw_depth, mat4 inverse_projection) {
	vec4 reconstructed_position = inverse_projection * vec4(uv * 2.0 - 1.0, raw_depth, 1.0);
	return reconstructed_position.xyz / reconstructed_position.w;
}


float view_depth(vec2 uv, mat4 inverse_projection) {
	float raw_depth = texture(depth_texture, uv).x;
	if (is_sky(raw_depth)) {
		return max_distance * 2.0;
	}
	return abs(view_position(uv, raw_depth, inverse_projection).z);
}


vec3 scene_normal(vec2 uv) {
	return normalize(texture(normal_roughness_texture, uv).xyz * 2.0 - 1.0);
}


bool is_matching_upward_surface(vec3 first_normal, vec3 second_normal, vec3 view_up) {
	// Flat terrain, roads, parks, lots, and rivers share a near-upward normal.
	// Perspective can make two adjacent samples appear far apart in depth even
	// when their physical slab step is only centimetres, so no depth-derived
	// line is meaningful for this matched, horizontal pair.
	return (
		dot(first_normal, view_up) > 0.82
		&& dot(second_normal, view_up) > 0.82
		&& dot(first_normal, second_normal) > 0.96
	);
}


void fragment() {
	vec2 texel = line_width / VIEWPORT_SIZE;
	float raw_center_depth = texture(depth_texture, SCREEN_UV).x;
	if (is_sky(raw_center_depth)) {
		ALPHA = 0.0;
	} else {
		vec3 center_view_position = view_position(SCREEN_UV, raw_center_depth, INV_PROJECTION_MATRIX);
		float center_depth = view_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
		float left_depth = view_depth(SCREEN_UV - vec2(texel.x, 0.0), INV_PROJECTION_MATRIX);
		float right_depth = view_depth(SCREEN_UV + vec2(texel.x, 0.0), INV_PROJECTION_MATRIX);
		float up_depth = view_depth(SCREEN_UV - vec2(0.0, texel.y), INV_PROJECTION_MATRIX);
		float down_depth = view_depth(SCREEN_UV + vec2(0.0, texel.y), INV_PROJECTION_MATRIX);
		vec3 center_normal = scene_normal(SCREEN_UV);
		vec3 left_normal = scene_normal(SCREEN_UV - vec2(texel.x, 0.0));
		vec3 right_normal = scene_normal(SCREEN_UV + vec2(texel.x, 0.0));
		vec3 up_normal = scene_normal(SCREEN_UV - vec2(0.0, texel.y));
		vec3 down_normal = scene_normal(SCREEN_UV + vec2(0.0, texel.y));
		vec3 view_up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
		float left_jump = abs(center_depth - left_depth);
		float right_jump = abs(center_depth - right_depth);
		float up_jump = abs(center_depth - up_depth);
		float down_jump = abs(center_depth - down_depth);
		float left_allowed = 1.0;
		float right_allowed = 1.0;
		float up_allowed = 1.0;
		float down_allowed = 1.0;
		if (is_matching_upward_surface(center_normal, left_normal, view_up)) {
			left_allowed = 0.0;
		}
		if (is_matching_upward_surface(center_normal, right_normal, view_up)) {
			right_allowed = 0.0;
		}
		if (is_matching_upward_surface(center_normal, up_normal, view_up)) {
			up_allowed = 0.0;
		}
		if (is_matching_upward_surface(center_normal, down_normal, view_up)) {
			down_allowed = 0.0;
		}
		float depth_delta = max(max(left_jump * left_allowed, right_jump * right_allowed), max(up_jump * up_allowed, down_jump * down_allowed));
		float depth_threshold = minimum_depth_jump + depth_distance_scale * center_depth * center_depth;
		float view_facing = abs(dot(center_normal, normalize(-center_view_position)));
		// A ground plane near the horizon changes depth rapidly between pixels,
		// despite being smooth. Only allow depth edges on sufficiently front-facing
		// surfaces, and require a jump that grows with distance.
		float grazing_suppression = smoothstep(0.12, 0.35, view_facing);
		float depth_edge = smoothstep(depth_threshold, depth_threshold * depth_sensitivity, depth_delta) * grazing_suppression;

		float normal_left = (1.0 - dot(center_normal, left_normal)) * left_allowed;
		float normal_right = (1.0 - dot(center_normal, right_normal)) * right_allowed;
		float normal_up = (1.0 - dot(center_normal, up_normal)) * up_allowed;
		float normal_down = (1.0 - dot(center_normal, down_normal)) * down_allowed;
		float normal_delta = max(max(normal_left, normal_right), max(normal_up, normal_down));
		// Avoid outlining centimetre-thick road, park, river, and lot slabs. Real
		// creases retain their normal edge once their depth step clears this gate.
		float normal_depth_gate = smoothstep(depth_threshold * 0.35, depth_threshold, depth_delta);
		float normal_edge = smoothstep(normal_sensitivity * 0.5, normal_sensitivity, normal_delta) * normal_depth_gate;
		float distance_fade = 1.0 - smoothstep(max_distance * 0.48, max_distance, center_depth);

		ALBEDO = line_color.rgb;
		ALPHA = max(depth_edge, normal_edge) * distance_fade;
	}
}
