// Reusable three-band lighting for the neighbourhood's low-poly art pass.
shader_type spatial;
render_mode diffuse_burley;

uniform vec4 base_color : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_albedo_texture = false;
uniform float texture_tile_size : hint_range(0.5, 32.0, 0.25) = 4.0;
uniform vec3 texture_mean = vec3(0.991, 0.890, 0.745);
// The plaster source is intentionally dark and warm; compensate after mean
// normalisation so its rendered hue remains close to the authored wall colour.
uniform float texture_gain : hint_range(0.4, 1.6, 0.01) = 1.0;
uniform float shade_steps : hint_range(2.0, 5.0, 1.0) = 3.0;
uniform float ambient_floor : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float material_roughness : hint_range(0.0, 1.0, 0.01) = 0.9;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 albedo = base_color.rgb;
	if (use_albedo_texture) {
		vec3 weights = abs(normalize(world_normal));
		weights /= weights.x + weights.y + weights.z;
		vec3 x_projection = texture(albedo_texture, world_position.zy / texture_tile_size).rgb;
		vec3 y_projection = texture(albedo_texture, world_position.xz / texture_tile_size).rgb;
		vec3 z_projection = texture(albedo_texture, world_position.xy / texture_tile_size).rgb;
		vec3 texture_variation = x_projection * weights.x + y_projection * weights.y + z_projection * weights.z;
		albedo *= clamp(texture_variation / max(texture_mean, vec3(0.05)), vec3(0.80), vec3(1.12)) * texture_gain;
	}
	ALBEDO = albedo;
	ROUGHNESS = material_roughness;
	SPECULAR = 0.12;
}

void light() {
	float n_dot_l = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float band = min(floor(n_dot_l * shade_steps), shade_steps - 1.0) / (shade_steps - 1.0);
	band = max(band, ambient_floor);
	DIFFUSE_LIGHT += LIGHT_COLOR * band * ATTENUATION / PI;
}
