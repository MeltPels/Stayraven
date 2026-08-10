## Wires up the POC scene: builds the pathfinder from the loaded/generated
## grid and hands the player its starting hex and camera target.
extends Node3D

@onready var hex_grid_view: HexGridView = $HexGridView
@onready var player: PlayerController = $Player
@onready var camera_follow: CameraFollow = $CameraRig

func _ready() -> void:
	var pathfinder := HexPathfinder.new(hex_grid_view.grid_data)
	player.setup(hex_grid_view, pathfinder, Vector2i.ZERO)
	camera_follow.target = player
