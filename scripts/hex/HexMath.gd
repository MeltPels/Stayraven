## Stateless axial hex-grid math for a flat-top layout.
## Shared by runtime code and (later) any editor tooling that needs to place
## tiles under the mouse, so it must not depend on scene state.
class_name HexMath
extends RefCounted

const SQRT3 := 1.7320508075688772

## The six axial neighbor offsets, independent of orientation.
const AXIAL_DIRECTIONS = [
	Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1),
	Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1),
]

## Hex distance between two axial coordinates.
static func axial_distance(a: Vector2i, b: Vector2i) -> int:
	var dq := a.x - b.x
	var dr := a.y - b.y
	return int((abs(dq) + abs(dq + dr) + abs(dr)) / 2.0)

## Axial coord -> world position (X/Z plane, Y up), flat-top orientation.
static func axial_to_world(coord: Vector2i, hex_size: float) -> Vector3:
	var x := hex_size * (1.5 * coord.x)
	var z := hex_size * (SQRT3 * 0.5 * coord.x + SQRT3 * coord.y)
	return Vector3(x, 0.0, z)

## World position -> nearest axial coord (used for click picking).
static func world_to_axial(world_pos: Vector3, hex_size: float) -> Vector2i:
	var q := (2.0 / 3.0 * world_pos.x) / hex_size
	var r := (-1.0 / 3.0 * world_pos.x + SQRT3 / 3.0 * world_pos.z) / hex_size
	return _cube_round(q, r)

## Rounds fractional cube coordinates to the nearest valid hex.
static func _cube_round(q: float, r: float) -> Vector2i:
	var x := q
	var z := r
	var y := -x - z

	var rx := round(x)
	var ry := round(y)
	var rz := round(z)

	var x_diff := abs(rx - x)
	var y_diff := abs(ry - y)
	var z_diff := abs(rz - z)

	if x_diff > y_diff and x_diff > z_diff:
		rx = -ry - rz
	elif y_diff > z_diff:
		ry = -rx - rz
	else:
		rz = -rx - ry

	return Vector2i(int(rx), int(rz))

## The six axial coords adjacent to the given one.
static func get_neighbors(coord: Vector2i) -> Array[Vector2i]:
	var neighbors: Array[Vector2i] = []
	for dir in AXIAL_DIRECTIONS:
		neighbors.append(coord + dir)
	return neighbors
