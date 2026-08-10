# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Stayraven is an in-development multiplayer RPG (Godot 4, GDScript) inspired by OSRS, D&D, and Ravenloft/Baldur's Gate — not a clone of any of them. Long-term scope: a hex-based world, OSRS-style click-to-move, party recruitment (NPCs and other players), and D&D-style combat (d20 roll to hit, fixed weapon-based damage). All art is intended to be hand-modeled in Blockbench and imported as glTF; the art style is not yet decided, so current visuals are placeholder primitives.

The codebase right now is a single POC slice: **"movement feel first"** — single-player, no combat, no networking, no party system. It proves out click-to-move across a hex grid with pathfinding around obstacles. Everything else in the vision (combat, multiplayer, party system, a dedicated hex-world editor plugin) is future work, not yet started.

## Running the project

There is no CLI build/lint/test tooling — this is a Godot editor project, not a scripted build pipeline.

- Open the repo root as a project in the Godot 4 editor (4.3+; `project.godot` declares the `"4.3", "Forward Plus"` feature set). The main scene is `scenes/world/World.tscn`.
- Run with F5/F6 inside the editor. There is no headless run/test command set up.
- No automated tests exist. Verification is manual/visual (click hexes, watch the character path around obstacles) — see the "Verification" section of the POC plan if present under `~/.claude/plans/` for the checklist this was built against.
- GDScript syntax in this repo has not been executed/verified by an actual Godot instance (the assistant environment has no Godot install available). Read new/edited `.gd` and `.tscn` files carefully for syntax and indentation (GDScript is whitespace-sensitive like Python; this repo uses tabs — do not mix in spaces) rather than assuming they've been runtime-checked.

## Architecture

**Hex grid math (`scripts/hex/HexMath.gd`)** — stateless, static-only utility class. Axial coordinates `(q, r)` as `Vector2i`, flat-top hex orientation. Orientation is fully decoupled from the coordinate system: only `axial_to_world`/`world_to_axial` and tile-mesh rotation depend on it, so flipping to pointed-top later is a one-function change, not a data migration. `world_to_axial` uses cube-coordinate rounding (Red Blob Games' algorithm) to resolve a click position to the nearest hex.

**World data (`scripts/hex/HexTileData.gd`, `HexGridData.gd`)** — `Resource` subclasses, meant to be the actual persisted map format (`.tres`) that a future hex-world-editor plugin would load/save directly via `ResourceSaver`, not just POC scaffolding. `HexGridData` stores `tiles: Array[HexTileData]` plus a runtime-only `Dictionary[Vector2i, HexTileData]` lookup cache rebuilt lazily in `_ensure_lookup()`.

**Map sourcing (`scripts/hex/HexGridView.gd`)** — on `_ready()`, loads `res://resources/maps/poc_map.tres` if it exists, otherwise falls back to procedurally generating a hex-radius blob via `HexMapGenerator.gd`. `scripts/hex/tools/generate_poc_map.gd` is an `@tool` `EditorScript` (run manually from inside the Godot editor, not part of any automated flow) that bakes the procedural blob out to that `.tres` path using Godot's own serializer — this exists specifically because hand-writing a correct `.tres` for ~127 embedded sub-resources by hand was judged too error-prone to do outside the editor.

**Pathfinding (`scripts/hex/HexPathfinder.gd`)** — wraps `AStar2D`, but feeds it *world-space hex-center positions* (not raw axial coords) as each point's position. This is deliberate: `AStar2D`'s heuristic assumes Euclidean distance between point positions is meaningful, and for flat-top hexes the world-space centers are true-to-distance while raw axial coords are not.

**Click-to-move (`scripts/player/PlayerController.gd`)** — state machine (`IDLE`/`MOVING`) driven by mouse clicks. Click picking uses a math-plane intersection (`Plane(Vector3.UP, 0)` against the camera ray) rather than physics raycasts against per-tile colliders — simpler and avoids needing a `StaticBody3D`/`CollisionShape3D` per tile. Mid-walk redirect behavior is intentionally simplified from true OSRS: a new click lets the currently-committed hex step finish (so the character position is only ever "mid-hex" during a single in-flight step), then re-paths from that now-current hex. This avoids ever having to re-path from a non-grid-aligned position.

**Scene wiring (`scripts/world/World.gd`, `scenes/world/World.tscn`)** — `World.gd` sits on the scene root and wires `HexGridView` → `HexPathfinder` → `PlayerController.setup()` → `CameraFollow.target` in `_ready()`. This relies on Godot's bottom-up `_ready()` ordering (children ready before parents), so `HexGridView.grid_data` is guaranteed populated by the time `World._ready()` runs. There are no autoloads/singletons — deliberately deferred until a second scene actually needs shared state (e.g. a future multiplayer lobby).

**Reserved, currently-empty directories**: `addons/` is reserved for the future in-editor hex-world-editor plugin (would operate on the same `HexTileData`/`HexGridData` Resource classes); `assets/` is reserved for future Blockbench glTF exports. Neither should be scaffolded speculatively — only fill them when actually building those features.
