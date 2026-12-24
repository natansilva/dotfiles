---
name: blender
description: "Guidance for Blender Python (bpy) work: scripts, add-ons/extensions, headless batch jobs, and exporting assets to Godot (glTF, import hints). Use when writing or fixing bpy code, a blender_manifest.toml or bl_info add-on, a script run with `blender --background`, or when preparing models/animations for a Godot project. Do NOT use for Godot-side code (use the godot skill) or for non-Blender 3D tools."
---

# Blender — version-aware bpy scripting and the Blender → Godot pipeline

The bpy API breaks often (2.80, 4.0, 4.1, 5.0 all removed APIs). Code from
memory frequently targets the wrong version. Pin the version first, then write.

## 1. Detect the target version

- Find the binary: `command -v blender`, else
  `flatpak run org.blender.Blender`. Do not assume it exists. If none is
  found, ask the user which version they target.
- `blender --version` → first line.
- Add-on code: a `blender_manifest.toml` means an extension (4.2+); only
  `bl_info` means a legacy add-on. Keep whichever the project already uses
  unless the user asks to migrate.

Before using any API you are not sure still exists in that version, check
[reference.md](reference.md) (version breaks). If it isn't covered there,
delegate a docs lookup to `athena` instead of guessing.

## 2. Scripting practice

- Prefer the data API (`bpy.data`, object/mesh properties) over `bpy.ops`.
  Operators depend on context (active object, area, mode) and fail in
  `--background`.
- When an operator is unavoidable, use `with context.temp_override(...)`
  (3.2+). Passing a context dict to an operator was removed in 4.0.
- Add-ons: symmetric `register()` / `unregister()`; register classes in
  order, unregister in reverse.
- Use `@` for matrix multiplication (2.80+), never `*`.
- Deterministic builds: never iterate a `set` of bmesh elements (its order
  follows memory addresses, so it changes between processes) and never seed
  randomness from sums taken in loop order. Iterate lists, or sort by
  position, and derive seeds from stable data (e.g. rounded positions).
  `mathutils.noise.noise_vector` is seeded by the clock; `noise.noise` isn't.

## 3. Run headless

```bash
blender --background --factory-startup --disable-autoexec ["file.blend"] \
  --python-exit-code 1 --python "script.py" -- --my-arg value
```

Flags are processed in order:
- `--python-exit-code 1` must come **before** `--python`; placed after, an
  exception still exits 0 (default), hiding the failure.
- The .blend must come before `--python`, or the script runs on the empty
  startup scene.
- `--factory-startup` ignores the user's startup.blend/prefs for
  reproducibility. `--disable-autoexec` keeps scripts embedded in the
  .blend (drivers, startup scripts) from running.
- Arguments after `--` are left for the script:
  `sys.argv[sys.argv.index("--") + 1:]`.

If no Blender binary is available, say the script was not executed; do not
claim it works.

## 4. Exporting to Godot

- Prefer glTF binary: `bpy.ops.export_scene.gltf(filepath=..., export_format="GLB", export_apply=True)`.
  `export_apply` (apply modifiers) defaults to False; `export_yup` (default
  True) already converts Blender Z-up to Godot Y-up — don't rotate by hand.
- Apply scale/rotation on objects before export (Ctrl+A or
  `bpy.ops.object.transform_apply`) to avoid scaled collision shapes in Godot.
- Godot reads node-name suffixes to build collision, navmesh, etc. (`-col`,
  `-colonly`, `-noimp`, `-loop`, ...). Full list in
  [reference.md](reference.md#godot-4-import-hints).
- Godot 4 can import `.blend` directly (needs Blender 3.0+, path set in
  Editor Settings → Filesystem → Import → Blender). Every collaborator then
  needs Blender installed, so prefer exported `.glb` unless the project
  already uses `.blend` files.

## 5. Recipes: the user's low-poly styles (blender-stylekit)

**Characters and creatures**: follow [characters.md](characters.md), step by step, with the user's
approval between steps.

When building game assets for this user (low poly for their Godot games), use their package
`stylekit` from the repo `$HOME/Projetos/blender-stylekit` (read its README.md and
CLAUDE.md first) instead of writing mesh code from scratch. The chosen styles are **atlas**
(palette texture of flat cells, tones by normal) and **toon** (3-band cel shading + inverted
hull outline).

- Importing: the package is installed with uv into Blender's user modules folder
  (`uv pip install --target ~/.config/blender/5.3/scripts/modules $HOME/Projetos/blender-stylekit`),
  so scripts just `import stylekit`. This covers the open Blender (the Blender MCP) and
  `blender -b --python`. After editing the package, run the same command again, then
  `importlib.reload` the changed modules in an open Blender (or restart it). Never symlink
  the package into that folder: `uv pip install --target` writes through the link.
  `--factory-startup` leaves that folder off `sys.path`, so in the headless command of
  section 3 add
  `--python-expr 'import os, sys; sys.path.append(os.path.expandvars("$HOME/.config/blender/5.3/scripts/modules"))'`
  before `--python`.
- Recipe: `Palette(base, toned)` → style `Atlas(...)` or `Toon(...)` →
  `MeshBuilder(palette, **style.mb_kwargs)` → primitives (`box`/`tube`/`claw`...) with palette
  role names → `style.finish(mb, name)`. Tag face parts with `mb.tag()` for
  `add_expressions`; colour faces made directly in `mb.bm` with `mb.paint()`; mark small pieces `fine=True`; thin the outline with `outline_scale()`.
- Rigged characters: `stylekit.sculpt` (surfaces), `stylekit.skin` (weights while modelling), `stylekit.rig`
  (armature, IK, actions) and `export_rigged_glb`; the README has an example under "Characters".
- Godot: `stylekit.godot.export` (GLB, lights.json, first .import) and `install()`; calibrated
  light conversion lives in `res://stylekit/lights.gd`.
- Lessons that held: model for what the game camera sees (silhouette, top/back reads);
  stylized proportions; keep mouth and eyes visible if the face must emote; close terrain
  meshes (Godot culls back faces).
