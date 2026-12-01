extends MeshInstance3D
class_name WorldGenerator

## Grid resolution. Higher values add detail but cost more to generate.
@export_range(32, 256, 8) var resolution: int = 160
@export_range(40.0, 240.0, 10.0) var world_size: float = 120.0
@export_range(2.0, 40.0, 1.0) var height_scale: float = 20.0

var current_seed: int = 1


func generate_world(seed_value: int) -> void:
	current_seed = seed_value
	# Regeneration should replace the old collision body instead of stacking them.
	if has_node("StaticBody3D"):
		get_node("StaticBody3D").free()
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 5
	noise.fractal_lacunarity = 2.0
	noise.fractal_gain = 0.48
	noise.frequency = 0.018

	var detail := FastNoiseLite.new()
	detail.seed = seed_value + 7919
	detail.noise_type = FastNoiseLite.TYPE_SIMPLEX
	detail.fractal_type = FastNoiseLite.FRACTAL_FBM
	detail.fractal_octaves = 3
	detail.frequency = 0.065

	var temperature_noise := FastNoiseLite.new()
	temperature_noise.seed = seed_value + 104729
	temperature_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	temperature_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	temperature_noise.fractal_octaves = 3
	temperature_noise.frequency = 0.009

	var moisture_noise := FastNoiseLite.new()
	moisture_noise.seed = seed_value + 130363
	moisture_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	moisture_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	moisture_noise.fractal_octaves = 3
	moisture_noise.frequency = 0.012

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(_terrain_material())

	var half_size := world_size * 0.5
	var step_size := world_size / float(resolution - 1)

	for z in range(resolution):
		for x in range(resolution):
			var px := -half_size + float(x) * step_size
			var pz := -half_size + float(z) * step_size
			var broad := noise.get_noise_2d(px, pz)
			var fine := detail.get_noise_2d(px, pz)
			var edge_distance := max(abs(px), abs(pz)) / half_size
			var island_falloff := clamp(1.0 - pow(edge_distance, 3.2), 0.0, 1.0)
			var elevation := (broad * 0.82 + fine * 0.18) * height_scale
			elevation = elevation * island_falloff - 1.5
			var position := Vector3(px, elevation, pz)
			var latitude_cooling := abs(pz) / half_size * 0.42
			var altitude_cooling := max(elevation, 0.0) / height_scale * 0.38
			var local_temperature := 0.72 - latitude_cooling - altitude_cooling
			local_temperature += temperature_noise.get_noise_2d(px, pz) * 0.16
			var local_moisture := 0.5 + moisture_noise.get_noise_2d(px, pz) * 0.5
			surface.set_color(_biome_color(elevation, local_temperature, local_moisture))
			surface.add_vertex(position)

	for z in range(resolution - 1):
		for x in range(resolution - 1):
			var top_left := z * resolution + x
			var top_right := top_left + 1
			var bottom_left := top_left + resolution
			var bottom_right := bottom_left + 1
			surface.add_index(top_left)
			surface.add_index(bottom_left)
			surface.add_index(top_right)
			surface.add_index(top_right)
			surface.add_index(bottom_left)
			surface.add_index(bottom_right)

	surface.generate_normals()
	mesh = surface.commit()
	create_trimesh_collision()


func _terrain_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.96
	return material


func _biome_color(height: float, temperature: float, moisture: float) -> Color:
	# Beaches sit just above the water line.
	if height < -0.6:
		return Color(0.76, 0.69, 0.49)

	# High elevations become rocky, then snowy regardless of lowland climate.
	if height > 14.0:
		return Color(0.88, 0.89, 0.87)
	if height > 9.0:
		if temperature < 0.34:
			return Color(0.78, 0.82, 0.82)
		return Color(0.43, 0.44, 0.41)

	if temperature < 0.22:
		return Color(0.68, 0.73, 0.69)
	if temperature < 0.38:
		if moisture > 0.48:
			return Color(0.20, 0.34, 0.29)
		return Color(0.52, 0.55, 0.48)

	if moisture < 0.24:
		return Color(0.72, 0.59, 0.36)
	if moisture > 0.72:
		return Color(0.13, 0.34, 0.19)
	if moisture > 0.52:
		return Color(0.22, 0.43, 0.25)
	return Color(0.39, 0.51, 0.29)
