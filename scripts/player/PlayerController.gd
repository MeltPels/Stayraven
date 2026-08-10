## OSRS-style click-to-move: click a walkable hex, walk there one hex-step
## at a time. Clicking again mid-walk lets the in-flight step finish (so the
## character is only ever mid-hex during that single step, never when a new
## path is computed), then redirects to the new target.
class_name PlayerController
extends Node3D

enum State { IDLE, MOVING }

@export var move_speed: float = 3.0
@export var arrival_epsilon: float = 0.02

var hex_grid_view: HexGridView
var pathfinder: HexPathfinder
var current_coord: Vector2i = Vector2i.ZERO

var _state: State = State.IDLE
var _path_queue: Array[Vector3] = []
var _coord_queue: Array[Vector2i] = []

func setup(grid_view: HexGridView, path_finder: HexPathfinder, start_coord: Vector2i) -> void:
	hex_grid_view = grid_view
	pathfinder = path_finder
	current_coord = start_coord
	global_position = HexMath.axial_to_world(start_coord, hex_grid_view.grid_data.hex_size)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(event.position)

func _handle_click(screen_pos: Vector2) -> void:
	if hex_grid_view == null or pathfinder == null:
		return

	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return

	var ray_origin := camera.project_ray_origin(screen_pos)
	var ray_dir := camera.project_ray_normal(screen_pos)
	var ground_plane := Plane(Vector3.UP, 0.0)
	var hit = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit == null:
		return

	var target_coord := HexMath.world_to_axial(hit, hex_grid_view.grid_data.hex_size)
	if not hex_grid_view.grid_data.is_walkable(target_coord):
		return

	var mid_walk := _state == State.MOVING and not _coord_queue.is_empty()
	var from_coord: Vector2i = _coord_queue[0] if mid_walk else current_coord

	var path := pathfinder.find_path(from_coord, target_coord)
	if path.is_empty():
		return
	if not mid_walk and path.size() <= 1:
		return  # already standing on the clicked tile

	if mid_walk:
		# Keep the already-committed next step; splice the new path after it.
		var committed_coord: Vector2i = _coord_queue[0]
		var committed_pos: Vector3 = _path_queue[0]
		_coord_queue.clear()
		_coord_queue.append(committed_coord)
		_path_queue.clear()
		_path_queue.append(committed_pos)
		for coord in path.slice(1):
			_coord_queue.append(coord)
			_path_queue.append(HexMath.axial_to_world(coord, hex_grid_view.grid_data.hex_size))
	else:
		_queue_path(path)

func _queue_path(path: Array[Vector2i]) -> void:
	_coord_queue.clear()
	_path_queue.clear()
	for coord in path.slice(1):
		_coord_queue.append(coord)
		_path_queue.append(HexMath.axial_to_world(coord, hex_grid_view.grid_data.hex_size))
	_state = State.MOVING

func _physics_process(delta: float) -> void:
	if _state != State.MOVING or _path_queue.is_empty():
		return

	var target: Vector3 = _path_queue[0]
	var to_target := target - global_position
	to_target.y = 0.0

	if to_target.length() <= arrival_epsilon:
		global_position = Vector3(target.x, global_position.y, target.z)
		current_coord = _coord_queue[0]
		_path_queue.remove_at(0)
		_coord_queue.remove_at(0)
		if _path_queue.is_empty():
			_state = State.IDLE
		return

	var step := to_target.normalized() * move_speed * delta
	if step.length() >= to_target.length():
		global_position += to_target
	else:
		global_position += step
		look_at(global_position + to_target, Vector3.UP)
