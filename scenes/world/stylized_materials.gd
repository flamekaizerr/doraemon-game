## The only place that composes reusable toon materials.
## Art scenes call this factory instead of re-creating shader parameters.
class_name StylizedMaterials
extends RefCounted

const TOON_SHADER := preload("res://assets/shaders/toon_lit.gdshader")
const PAINTED_PLASTER_TEXTURE := preload("res://assets/textures/painted_plaster_01.png")
const PAINTED_ASPHALT_TEXTURE := preload("res://assets/textures/painted_asphalt_01.png")
const PAINTED_GRASS_TEXTURE := preload("res://assets/textures/painted_grass_01.png")
const PAINTED_ROOF_TEXTURE := preload("res://assets/textures/painted_roof_tile_01.png")
const PAINTED_WOOD_TEXTURE := preload("res://assets/textures/painted_wood_01.png")

static var _toon_material_cache: Dictionary = {}
static var _texture_mean_cache: Dictionary = {}


static func create_painted_wall(color: Color) -> ShaderMaterial:
	return create_toon_material(color, PAINTED_PLASTER_TEXTURE, 4.0, 1.05)


static func create_painted_asphalt(color: Color) -> ShaderMaterial:
	return create_toon_material(color, PAINTED_ASPHALT_TEXTURE, 3.0)


static func create_painted_grass(color: Color) -> ShaderMaterial:
	return create_toon_material(color, PAINTED_GRASS_TEXTURE, 18.0)


static func create_roof_tiles(color: Color) -> ShaderMaterial:
	return create_toon_material(color, PAINTED_ROOF_TEXTURE, 2.4, 0.94)


static func create_painted_wood(color: Color) -> ShaderMaterial:
	return create_toon_material(color, PAINTED_WOOD_TEXTURE, 1.8)


static func create_toon_material(color: Color, texture: Texture2D = null, texture_tile_size := 4.0, texture_gain := 1.0) -> ShaderMaterial:
	var texture_id := texture.get_instance_id() if texture != null else 0
	var cache_key := "%s|%s|%.2f|%.2f" % [color.to_html(true), texture_id, texture_tile_size, texture_gain]
	if _toon_material_cache.has(cache_key):
		return _toon_material_cache[cache_key]

	var material := ShaderMaterial.new()
	material.shader = TOON_SHADER
	material.set_shader_parameter("base_color", color)
	material.set_shader_parameter("use_albedo_texture", texture != null)
	material.set_shader_parameter("texture_tile_size", texture_tile_size)
	material.set_shader_parameter("texture_gain", texture_gain)
	material.set_shader_parameter("texture_mean", _get_texture_mean(texture))
	if texture != null:
		material.set_shader_parameter("albedo_texture", texture)
	_toon_material_cache[cache_key] = material
	return material


static func _get_texture_mean(texture: Texture2D) -> Vector3:
	if texture == null:
		return Vector3(0.55, 0.55, 0.55)
	if texture == PAINTED_PLASTER_TEXTURE:
		return Vector3(0.991, 0.890, 0.745)
	var texture_id := texture.get_instance_id()
	if _texture_mean_cache.has(texture_id):
		return _texture_mean_cache[texture_id]
	var image := texture.get_image()
	if image == null:
		return Vector3(0.55, 0.55, 0.55)
	if image.is_compressed():
		image.decompress()
	var width := image.get_width()
	var height := image.get_height()
	if width <= 0 or height <= 0:
		return Vector3(0.55, 0.55, 0.55)
	var sum := Vector3.ZERO
	var count := 0
	for gy in range(16):
		var py := mini(int((float(gy) + 0.5) / 16.0 * float(height)), height - 1)
		for gx in range(16):
			var px := mini(int((float(gx) + 0.5) / 16.0 * float(width)), width - 1)
			var c := image.get_pixel(px, py)
			sum += Vector3(c.r, c.g, c.b)
			count += 1
	var mean := sum / float(maxi(count, 1))
	_texture_mean_cache[texture_id] = mean
	return mean
