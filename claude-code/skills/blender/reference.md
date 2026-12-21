# Blender reference

Sources: Blender developer-docs release notes
(`projects.blender.org/blender/blender-developer-docs`, `docs/release_notes/<version>/python_api.md`)
and the Godot docs. Researched 2026-12; latest stable then was 5.3, LTS 5.2
(and 4.5). For anything newer, check the release notes for that version.
The 4.0/4.1/5.0 removals, `temp_override`, the glTF defaults and the
CLI ordering were checked against Blender 5.3.1.

## Python API breaks by version

| Version | Removed / changed | Use instead |
| --- | --- | --- |
| 2.80 | `matrix * matrix` | `matrix @ matrix` |
| 2.80 | Scene layers | Collections (`scene.collection`, `bpy.data.collections`) |
| 3.2 | Context dict passed to operators (deprecated) | `with bpy.context.temp_override(...)` |
| 4.0 | Context dict argument to `bpy.ops` removed | `context.temp_override` |
| 4.0 | Bone layers and bone groups | Bone collections (`armature.collections`); `edit_bones.new()` no longer assigns a collection |
| 4.0 | `node_tree.inputs` / `node_tree.outputs` | `node_tree.interface.new_socket(name, in_out='INPUT' or 'OUTPUT', socket_type=...)`, `interface.items_tree` |
| 4.0 | Face Maps | — (removed) |
| 4.0 | Python OBJ/PLY importers/exporters | `bpy.ops.wm.obj_import/obj_export`, `wm.ply_import/ply_export` |
| 4.0 | Principled BSDF socket names (`Specular`, `Emission`, ...) | `Specular IOR Level`, `Emission Color`, ... |
| 4.1 | `Mesh.use_auto_smooth`, `Mesh.auto_smooth_angle` | "Smooth by Angle" modifier, or `sharp_edge` attribute |
| 4.1 | `calc_normals_split()` / `free_normals_split()` | `Mesh.corner_normals` (read-only) |
| 4.2 | `bl_info` is legacy | `blender_manifest.toml` (extension) |
| 4.4 | `*Sequence` types (e.g. `TextSequence`) | `*Strip` (e.g. `TextStrip`) |
| 5.0 | `bgl` module | `gpu` module |
| 5.0 | `Image.bindcode` | `gpu.texture.from_image(image)` |
| 5.0 | `action.fcurves`, `action.groups`, `action.id_root` (legacy Action API) | Layered actions: channelbags |
| 5.0 | Engine id `BLENDER_EEVEE_NEXT` | `BLENDER_EEVEE` |
| 5.0 | Dict-style access to `bpy.props`-defined properties | Attribute access |
| 5.1 | VSE `frame_final_start` / `frame_final_end` | `left_handle` / `right_handle` |
| 5.1 | `sculpt.sample_color` | `paint.sample_color` |
| 5.2 | Geometry Nodes modifier inputs as custom props (`mod["Socket_2"]`) | `modifier.properties.inputs` / `.outputs` |

## blender_manifest.toml (extensions, 4.2+)

Required fields: `schema_version = "1.0.0"`, `id`, `name`, `version`
(semver), `tagline` (≤ 64 chars, no trailing punctuation), `maintainer`,
`type = "add-on"`, `blender_version_min` (≥ `"4.2.0"`),
`license = ["SPDX:GPL-3.0-or-later"]`. Optional fields (`website`, `tags`,
`blender_version_max`, `platforms`, `wheels`, `[permissions]`, `[build]`)
must be omitted, not left empty. Add-ons that touch files or the network
declare it under `[permissions]` and check `bpy.app.online_access`.

## glTF exporter (`bpy.ops.export_scene.gltf`)

Defaults worth knowing: `export_format` GLB, `export_apply=False`,
`use_selection=False`, `use_visible=False`, `use_active_collection=False`,
`export_yup=True`, `export_animations=True`, `export_skins=True`,
`export_morph=True`, `export_cameras=False`, `export_lights=False`,
`export_extras=False` (set True to carry custom properties into Godot
metadata).

## Godot 4 import hints

Source: Godot docs, "Node type customization using name suffixes".
Separator can be `-`, `$` or `_`. Case-sensitivity changed across 4.x
releases; use lowercase to be safe.

| Suffix | Applies to | Effect in Godot |
| --- | --- | --- |
| `-noimp` | any node/animation | Not imported |
| `-col` | mesh | Keeps mesh, adds StaticBody3D with trimesh collision |
| `-convcol` | mesh | Same, convex collision |
| `-colonly` | mesh | Mesh removed, only StaticBody3D trimesh collision |
| `-convcolonly` | mesh | Mesh removed, only convex collision |
| `-occ` | mesh | Keeps mesh, adds Occluder3D |
| `-occonly` | mesh | Mesh becomes Occluder3D |
| `-navmesh` | mesh | Becomes NavigationRegion3D mesh, original removed |
| `-rigid` | mesh | RigidBody3D |
| `-vehicle` / `-wheel` | mesh | VehicleBody3D / VehicleWheel3D |
| `-loop` / `-cycle` | animation (action/NLA name) | Animation loops |
| `-alpha` | material | Alpha transparency |
| `-vcol` | material | Vertex colors as albedo |

Disable with the import options `nodes/use_node_type_suffixes` or
`nodes/use_name_suffixes`.
