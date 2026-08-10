## Smoothly follows a target's position at a fixed offset, always looking
## at it. Attach to a rig node with a Camera3D child at local identity.
class_name CameraFollow
extends Node3D

@export var offset: Vector3 = Vector3(6.0, 9.0, 6.0)
@export var follow_speed: float = 4.0

var target: Node3D

func _process(delta: float) -> void:
	if target == null:
		return
	var desired := target.global_position + offset
	global_position = global_position.lerp(desired, clampf(follow_speed * delta, 0.0, 1.0))
	look_at(target.global_position, Vector3.UP)
