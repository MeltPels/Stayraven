## Procedurally builds the POC's hand-tunable hex map: a hex-radius "blob"
## with a handful of obstacle tiles to path around. This is a stand-in for
## true hand-authoring; once a saved res://resources/maps/poc_map.tres
## exists (see tools/generate_poc_map.gd), HexGridView prefers that instead.
class_name HexMapGenerator
extends RefCounted

const DEFAULT_RADIUS := 6
const DEFAULT_HEX_SIZE := 1.0

static func generate_blob(radius: int, hex_size: float, obstacles: Array[Vector2i]) -> HexGridData:
	var grid := HexGridData.new()
	grid.hex_size = hex_size

	var tiles: Array[HexTileData] = []
	for q in range(-radius, radius + 1):
		var r_min := max(-radius, -q - radius)
		var r_max := min(radius, -q + radius)
		for r in range(r_min, r_max + 1):
			var coord := Vector2i(q, r)
			var tile := HexTileData.new()
			tile.coord = coord
			tile.walkable = not obstacles.has(coord)
			tile.terrain_type = "grass"
			tiles.append(tile)

	grid.tiles = tiles
	return grid

## A short wall plus a couple of freestanding rocks, positioned so every
## obstacle can still be routed around within the default radius-6 blob.
static func default_obstacles() -> Array[Vector2i]:
	var obstacles: Array[Vector2i] = []
	for r in range(-3, 1):
		obstacles.append(Vector2i(1, r))
	obstacles.append(Vector2i(-2, 2))
	obstacles.append(Vector2i(-2, 3))
	obstacles.append(Vector2i(3, -4))
	return obstacles
