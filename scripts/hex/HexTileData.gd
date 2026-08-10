## One hex tile's persisted data. This is the format a future world-editor
## plugin would read and write directly (via ResourceSaver), so keep it
## limited to actual tile data, not view/render state.
class_name HexTileData
extends Resource

@export var coord: Vector2i = Vector2i.ZERO
@export var walkable: bool = true
@export var terrain_type: String = "grass"
@export var movement_cost: float = 1.0
@export var elevation: float = 0.0
