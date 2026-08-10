## Spawns a flat placeholder mesh per tile from a HexGridData. Purely a
## renderer -- all walkability/pathing logic lives on HexGridData itself.
class_name HexGridView
extends Node3D

const SAVED_MAP_PATH := "res://resources/maps/poc_map.tres"

@export var walkable_color: Color = Color(0.29, 0.55, 0.31)
@export var obstacle_color: Color = Color(0.55, 0.16, 0.16)
@export var tile_height: float = 0.15

var grid_data: HexGridData

func _ready() -> void:
	if grid_data == null:
		if ResourceLoader.exists(SAVED_MAP_PATH):
			grid_data = load(SAVED_MAP_PATH) as HexGridData
		else:
			grid_data = HexMapGenerator.generate_blob(
				HexMapGenerator.DEFAULT_RADIUS,
				HexMapGenerator.DEFAULT_HEX_SIZE,
				HexMapGenerator.default_obstacles()
			)
	_build_tiles()

func _build_tiles() -> void:
	for tile in grid_data.tiles:
		_spawn_tile(tile)

func _spawn_tile(tile: HexTileData) -> void:
	var world_pos := HexMath.axial_to_world(tile.coord, grid_data.hex_size)

	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	# CylinderMesh's hexagonal cross-section already has vertices on the
	# +/-X axis by default, which matches our flat-top axial layout (flat
	# edges face +/-Z) -- no extra Y rotation needed.
	cylinder.top_radius = grid_data.hex_size * 0.95
	cylinder.bottom_radius = grid_data.hex_size * 0.95
	cylinder.height = tile_height
	cylinder.radial_segments = 6
	mesh_instance.mesh = cylinder

	var material := StandardMaterial3D.new()
	material.albedo_color = walkable_color if tile.walkable else obstacle_color
	mesh_instance.material_override = material

	mesh_instance.position = world_pos - Vector3(0.0, tile_height * 0.5, 0.0)
	add_child(mesh_instance)
