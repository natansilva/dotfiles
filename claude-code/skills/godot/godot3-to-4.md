# Godot 3 → 4 renames

Sources: the official "Upgrading from Godot 3 to Godot 4" page
(docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.html)
and the class reference. The GDScript syntax rows were checked against the
Godot 4.7.2 parser (2026-12). For a whole project, use
`godot --convert-3to4` (or `--validate-conversion-3to4` to preview).

## GDScript syntax

| Godot 3 | Godot 4 |
| --- | --- |
| `tool` | `@tool` |
| `export var x = 1` | `@export var x := 1` |
| `onready var n = $N` | `@onready var n := $N` |
| `var x setget set_x, get_x` | `var x: set = set_x, get = get_x` or inline `set(value):` / `get:` blocks |
| `yield(obj, "sig")` | `await obj.sig` |
| `connect("sig", self, "fn")` | `sig.connect(fn)` |
| `emit_signal("sig", a)` | `sig.emit(a)` (string form still works) |
| `funcref(obj, "fn")` | `obj.fn` (Callable); `fn.bind(args)` |
| `rand_range(a, b)` | `randf_range(a, b)` / `randi_range(a, b)` |
| `PoolStringArray`, `PoolVector2Array`, ... | `PackedStringArray`, `PackedVector2Array`, ... |
| `Engine.editor_hint` | `Engine.is_editor_hint()` |
| `Thread.start(self, "fn", args)` | `thread.start(fn.bind(args))`; `is_active()` → `is_started()` (`is_alive()` means still running) |
| `ResourceSaver.save(path, res)` | `ResourceSaver.save(res, path)` |
| `File` / `Directory` | `FileAccess` / `DirAccess` (static API) |
| `OS.get_screen_size()` and window functions | `DisplayServer` (e.g. `DisplayServer.screen_get_size()`) |
| `Color.palegreen` | `Color.PALE_GREEN` |
| `.shader` / `hint_color`, `hint_albedo` | `.gdshader` / `source_color` |
| Tween node | `create_tween()` + tweeners |
| `randomize()` needed | seeded automatically on start |

## Nodes and classes

| Godot 3 | Godot 4 |
| --- | --- |
| `Spatial` | `Node3D` |
| `KinematicBody` / `KinematicBody2D` | `CharacterBody3D` / `CharacterBody2D` |
| `Sprite` / `AnimatedSprite` | `Sprite2D` / `AnimatedSprite2D` |
| `Position2D` / `Position3D` | `Marker2D` / `Marker3D` |
| `Viewport` (as child node) / `ViewportContainer` | `SubViewport` / `SubViewportContainer` |
| `VisualServer` | `RenderingServer` |
| `Particles` / `Particles2D` / `ParticlesMaterial` | `GPUParticles3D` / `GPUParticles2D` / `ParticleProcessMaterial` |
| `SpatialMaterial` | `StandardMaterial3D` |
| `CubeMesh` | `BoxMesh` |
| `Light2D` | `PointLight2D` |
| `GIProbe` / `BakedLightmap` | `VoxelGI` / `LightmapGI` |
| `Navigation2DServer` | `NavigationServer2D` |
| `YSort` | `Node2D` with `y_sort_enabled` |
| `ToolButton` | `Button` with `flat = true` |
| `TextureProgress` | `TextureProgressBar` |
| `VideoPlayer` | `VideoStreamPlayer` |
| `StreamTexture` | `CompressedTexture2D` |
| `OpenSimplexNoise` | `FastNoiseLite` |
| `ShortCut` | `Shortcut` |
| `ClippedCamera` | `SpringArm3D` with a `Camera3D` child |

## Methods and properties

| Godot 3 | Godot 4 |
| --- | --- |
| `PackedScene.instance()` | `instantiate()` |
| `move_and_slide(vel, up)` | set `velocity` (and `up_direction`), then `move_and_slide()` |
| `get_tree().change_scene(path)` | `change_scene_to_file(path)` |
| `CanvasItem.update()` | `queue_redraw()` |
| `Array.empty()` / `remove(i)` / `invert()` | `is_empty()` / `remove_at(i)` / `reverse()` |
| `Array.slice(begin, end)` (end inclusive) | `end` exclusive |
| `TileMap.world_to_map()` / `map_to_world()` | `local_to_map()` / `map_to_local()` (from 4.3, `TileMap` is deprecated: use one `TileMapLayer` node per layer) |
| `Node.filename` | `scene_file_path` |
| `Control.margin_*` | `offset_*` |
| `Control.set_tooltip()` / `get_stylebox()` | `set_tooltip_text()` / `get_theme_stylebox()` |
| `Label.percent_visible` | `visible_ratio` |
| `RectangleShape2D.extents` | `size` (full size, not half) |
| `BaseButton.group` | `button_group` |
| `InputEventWithModifiers.shift/control/alt/meta` | `shift_pressed` / `ctrl_pressed` / `alt_pressed` / `meta_pressed` |
| `call_group()` (deferred) | immediate; use `call_group_flags(SceneTree.GROUP_CALL_DEFERRED, ...)` for deferred |
