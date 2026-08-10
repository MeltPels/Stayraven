## Optional one-off authoring tool: run this inside the Godot editor
## (select this file, then Editor Script > Run in the FileSystem dock, or
## File > Run) to bake the procedural POC blob out to a real
## res://resources/maps/poc_map.tres via Godot's own resource serializer.
## Once that file exists, HexGridView loads it instead of generating the
## map at runtime, and you can hand-edit individual tiles in the Inspector.
@tool
extends EditorScript

const SAVE_PATH := "res://resources/maps/poc_map.tres"

func _run() -> void:
	var grid := HexMapGenerator.generate_blob(
		HexMapGenerator.DEFAULT_RADIUS,
		HexMapGenerator.DEFAULT_HEX_SIZE,
		HexMapGenerator.default_obstacles()
	)

	if not DirAccess.dir_exists_absolute("res://resources/maps"):
		DirAccess.make_dir_recursive_absolute("res://resources/maps")

	var err := ResourceSaver.save(grid, SAVE_PATH)
	if err == OK:
		print("Saved POC map to %s (%d tiles)" % [SAVE_PATH, grid.tiles.size()])
	else:
		push_error("Failed to save POC map: error %d" % err)
