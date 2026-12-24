# Making a game character with stylekit

Status: **on trial**. It comes from one character that was rejected and one that was approved (player of
project-rogue-extraction). Update it with what the next character teaches, and drop this line once one has
gone through every step without surprises.

What made the difference was not the code: the rejected character was rigged, animated and wired into the
game before anyone had judged its shape. **Get each step approved by the user before starting the next.**

| Step | Do | Approved when |
|---|---|---|
| 1. Brief | Ask for a reference image. Without one, write the brief: height, build, clothes, 3 features that read from the game camera. Set the triangle budget from how many are on screen at once | the user agrees with the brief |
| 2. Clay | Static model, no colour, arms away from the body, with fingers if they'll be seen | the user likes the shape, from the review sheet |
| 3. Face | Mouth, eyelids and shape keys, still in clay. Only if the face shows in the game | every expression reads at a glance |
| 4. Colour | Palette roles, then textures such as camouflage | it reads from the game camera |
| 5. Rig | Skeleton, weights, clips; hands on props with IK | poses reviewed at several moments of each clip |
| 6. Game | Export, `.import`, animation tree, tests | seen in the real window, not only in Blender |

Numbers and colours of a given game (budget, proportions, palette) belong in that project, not here.

## Reviewing

- Render sheets, look at them yourself and fix what is wrong before showing them. Always include front,
  three quarters, side, back, close-ups (face, hands, hip) and **the game camera**.
- `scripts/preview.py` in `$HOME/Projetos/project-rogue-extraction` builds these sheets for any model function (clay,
  wire, colour, expressions, poses); `scripts/screenshots.gd` does it inside Godot. Copy them to a new
  project and change the cameras.
- Next to the sheet, give the triangle count and your own criticism, not only what went well.

## Shape

- Loft hand-placed rings (`scripts/sculpt.py` in the same project) instead of stacking boxes and tubes. Parts that
  join, such as hips and legs, are one surface; parts glued on top look glued on.
- Garments are shells with thickness, open where the real one opens. Layers need a clear gap, or the lower one
  pokes through once it bends.
- Stylise for the camera: head, hands and feet larger than real, clear silhouette, thick limbs. A realistic
  build looks thin from above.
- Break the symmetry a little (hair, noise on cloth), never on the middle line of the face.
- A mouth that opens needs a cavity and teeth, or it looks toothless.

## Traps

- `mathutils.noise.noise_vector` is seeded by the clock. Build the vector from three `noise.noise` calls.
- Check that builds repeat with starts **a few seconds apart**; started together, they hide clock seeds.
- Create vertex layers (weights, face regions) before the first shape: adding one invalidates references.
- Export rigged models with `export_apply=False`, or the shape keys are lost.
- Godot, physics at 60 Hz: on a faster screen the character shakes unless physics interpolation is on and the
  camera follows `get_global_transform_interpolated()`. Turn interpolation off on what animations move, and
  call `reset_physics_interpolation()` after a teleport.
