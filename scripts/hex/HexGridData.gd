## A full hex map: the list of tiles plus a runtime lookup cache.
## Persisted as a .tres so a future editor plugin can load/save the same
## resource this game reads.
class_name HexGridData
extends Resource

@export var hex_size: float = 1.0
@export var tiles: Array[HexTileData] = []

var _lookup: Dictionary = {}

func _ensure_lookup() -> void:
	if _lookup.size() != tiles.size():
		_lookup.clear()
		for tile in tiles:
			_lookup[tile.coord] = tile

func get_tile(coord: Vector2i) -> HexTileData:
	_ensure_lookup()
	return _lookup.get(coord, null)

func has_tile(coord: Vector2i) -> bool:
	_ensure_lookup()
	return _lookup.has(coord)

func is_walkable(coord: Vector2i) -> bool:
	var tile := get_tile(coord)
	return tile != null and tile.walkable

func get_walkable_neighbors(coord: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for neighbor in HexMath.get_neighbors(coord):
		if is_walkable(neighbor):
			result.append(neighbor)
	return result

func get_all_walkable_coords() -> Array[Vector2i]:
	_ensure_lookup()
	var result: Array[Vector2i] = []
	for tile in tiles:
		if tile.walkable:
			result.append(tile.coord)
	return result
