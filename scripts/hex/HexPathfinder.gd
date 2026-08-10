## Wraps Godot's AStar2D over a HexGridData's walkable tiles.
##
## Points are added using each tile's *world-space* hex-center (x, z) as its
## AStar2D position rather than the raw axial coord: AStar2D's built-in
## heuristic assumes Euclidean distance between point positions is
## meaningful, and for flat-top hexes the world-space centers really are
## laid out at their true distances, whereas raw axial coords are not.
class_name HexPathfinder
extends RefCounted

var _grid_data: HexGridData
var _astar := AStar2D.new()
var _id_to_coord: Dictionary = {}
var _coord_to_id: Dictionary = {}

func _init(grid_data: HexGridData) -> void:
	_grid_data = grid_data
	_build_graph()

func _build_graph() -> void:
	_astar.clear()
	_id_to_coord.clear()
	_coord_to_id.clear()

	var next_id := 0
	for coord in _grid_data.get_all_walkable_coords():
		_coord_to_id[coord] = next_id
		_id_to_coord[next_id] = coord
		next_id += 1

	for coord in _coord_to_id.keys():
		var world_pos := HexMath.axial_to_world(coord, _grid_data.hex_size)
		_astar.add_point(_coord_to_id[coord], Vector2(world_pos.x, world_pos.z))

	for coord in _coord_to_id.keys():
		var id: int = _coord_to_id[coord]
		for neighbor in _grid_data.get_walkable_neighbors(coord):
			if _coord_to_id.has(neighbor):
				var neighbor_id: int = _coord_to_id[neighbor]
				if not _astar.are_points_connected(id, neighbor_id):
					_astar.connect_points(id, neighbor_id)

## Returns the walkable path from from_coord to to_coord, inclusive of both
## endpoints. Empty if either endpoint isn't walkable or no path exists.
func find_path(from_coord: Vector2i, to_coord: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if not _coord_to_id.has(from_coord) or not _coord_to_id.has(to_coord):
		return result

	var from_id: int = _coord_to_id[from_coord]
	var to_id: int = _coord_to_id[to_coord]
	for id in _astar.get_id_path(from_id, to_id):
		result.append(_id_to_coord[id])
	return result
