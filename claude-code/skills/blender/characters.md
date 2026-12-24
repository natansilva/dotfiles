# Making a game character with stylekit

It comes from the characters of project-rogue-extraction: a rejected player, an approved one, and two common
zombies. The second zombie was made end to end from a reference image, following the first, and approved at once.
Update it with what the next character teaches.

What made the difference was not the code: the rejected character was rigged, animated and wired into the
game before anyone had judged its shape. **Get each step approved by the user before starting the next**,
unless they ask to see only the result; then judge every step yourself against the last approved character.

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

- Loft hand-placed rings (`stylekit.sculpt`) instead of stacking boxes and tubes. Parts that
  join, such as hips and legs, are one surface; parts glued on top look glued on.
- Garments are shells with thickness, open where the real one opens. Layers need a clear gap, or the lower one
  pokes through once it bends.
- Stylise for the camera: head, hands and feet larger than real, clear silhouette, thick limbs. A realistic
  build looks thin from above.
- Break the symmetry a little (hair, noise on cloth), never on the middle line of the face.
- A mouth that opens needs a cavity and teeth, or it looks toothless.

- Characters for a horde: delete the faces under other clothes, inside sleeves and at buried ends before cutting
  visible detail (`remove`, `remove_where` and `tube` in `scripts/cloth.py`). The two zombies ended up at about
  2,000 triangles, with the four fingers closing on a single bone.
- Holes in clothes are patches laid on the surface with the same weights (`patch`), not cuts in the mesh. Give them
  irregular outlines and a dark upper edge, or they look like diamonds painted on.
- Colour: wounds and dirt are accents. When they cover the face, it can't be read any more.

## A second character of the same kind

- Share the skeleton, hands, head and trousers in modules (`zombie_body.py`, `zombie_head.py`), and keep the clothes
  in one module per character. After splitting code, compare the GLBs byte by byte with the previous ones.
- Reuse the clips mirrored (the other leg limps), so the two don't move alike side by side.

## Clips

- Build them with `stylekit.rig` (`add_action` keys a pose function, `two_bone_ik` for limbs).
- A run leans the trunk forward, with the hips ahead of the feet and the legs pushing from behind. With the trunk
  upright, the legs seem to run away from it.
- Check by measuring: feet still on the ground during the stance at the authored speed, nothing below the floor (tilting
  the foot sinks the toe), loops that close, hands that don't cross the hat or the body.
- In the game, scale the run clip by the real speed, smoothed. Use a higher limit to start running than to stop:
  in a crowd a single limit flickers between idle and run. Start each clip at a random moment.
- `AnimationPlayer.play()` with a blend time, called on every tick for the same clip, blends it with itself each time.
  And `speed_scale` stays from one clip to the next: set it again when changing.

## Traps

- Exporting with `export_animation_mode="ACTIONS"` includes every action in the file. Between two rigged
  exports call `discard_rig(objects, actions)`, or each GLB carries the previous characters' clips.
- Finishing a mesh guesses the outside of open pieces, and patches may end up inverted, which Godot culls. Turn
  them the right way afterwards (`face_outwards`) and count the back faces that the camera sees.
- `bpy.ops.file.pack_all()` skips images made in memory: pack the atlas itself, or the saved `.blend` opens black.
- More palette roles than fit in the atlas grid make it grow, which moves every UV: rebuild all models together.

- `mathutils.noise.noise_vector` is seeded by the clock. Use `stylekit.sculpt.noise_vector`.
- Check that builds repeat with starts **a few seconds apart**; started together, they hide clock seeds.
- Create vertex layers (`stylekit.skin.Skin`, face regions) before the first shape: adding one invalidates references.
- Export rigged models with `export_rigged_glb`; `export_glb` applies modifiers, which loses the shape keys and the skeleton.
- Godot, physics at 60 Hz: on a faster screen the character shakes unless physics interpolation is on and the
  camera follows `get_global_transform_interpolated()`. Turn interpolation off on what animations move, and
  call `reset_physics_interpolation()` after a teleport.
