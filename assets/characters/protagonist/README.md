# Protagonist asset workspace

This folder is reserved for the production player-character source and exports.

Expected layout:
- source/ : editable DCC source project (for example Blender .blend)
- textures/ : PBR texture maps and mobile variants
- exports/glb/ : Godot-ready GLB exports
- exports/fbx/ : optional FBX interchange exports
- reference/ : approved visual references and turnaround sheets

Asset contract:
- 1 unit = 1 metre; character height target 1.78 m.
- Consistent forward axis and documented rest pose.
- Humanoid skeleton with stable bone names, finger bones and facial controls.
- Named animation clips and documented loop/root-motion settings.
- LOD0 target 25K–45K triangles, plus LOD1 and LOD2.
- Keep source files separate from runtime exports.

The generated GLB variants are now committed under `generated/` and the Godot visual script loads LOD0 on non-headless game targets. These are procedural rigged blockout assets, not final photorealistic AAA deliverables.

## Automated Blender asset generator

The repository now includes `tools/generate_protagonist.py` and the GitHub Actions workflow `.github/workflows/protagonist-asset.yml`.

The workflow runs Blender headlessly and produces:
- `HP_Protagonist_LOD0.glb`
- `HP_Protagonist_LOD1.glb`
- `HP_Protagonist_LOD2.glb`

The GLB generator creates a modular character blockout, a humanoid armature, rigidly weighted mesh parts and named animation actions for idle, walk, run, sprint, crouch walk, sneak, jump, fall, landing, turns, backward/strafe movement, climb, sit, interact, damage and death. LOD1/LOD2 are decimated export variants. A successful build reported approximately 27,380 / 15,774 / 7,557 triangles for LOD0 / LOD1 / LOD2 respectively. The LOD0 target range is reached at its lower boundary.

Important quality note: this is a reproducible procedural asset pipeline and a rigged blockout, not a final AAA sculpt. The meshes are modular primitive-derived parts with rigid one-bone weights. The current generator does not create high-resolution skin pores, production retopology, facial blendshapes, realistic cloth simulation, physically authored texture maps or animator-polished motion. LODs are geometric decimation variants and must be visually reviewed. Do not mark the character production-ready until those requirements are fulfilled and real engine/device validation passes.

To build locally with Blender:
```bash
blender --background --factory-startup --python tools/generate_protagonist.py
```

## Current integration

- Runtime asset: `generated/HP_Protagonist_LOD0.glb`
- Alternate geometry: `generated/HP_Protagonist_LOD1.glb`, `generated/HP_Protagonist_LOD2.glb`
- First-person viewmodel: `generated/HP_Protagonist_FP_Arms.glb`
- Godot visual loader and LOD/animation selection: `scripts/protagonist_visual.gd`
- First-person arms are attached to the camera by `scripts/player_controller.gd` and share the locomotion/action animation names.
- Runtime animation names are `HP_Idle`, `HP_Walk`, `HP_Run`, `HP_Sprint`, `HP_Crouch_Walk`, `HP_Sneak`, `HP_Jump`, `HP_Fall`, `HP_Landing`, `HP_Move_Backward`, `HP_Strafe_Left`, `HP_Strafe_Right`, `HP_Turn_Left`, `HP_Turn_Right`, `HP_Climb`, `HP_Sit`, `HP_Interact`, `HP_Damage`, and `HP_Death`.

The current runtime starts with LOD0 and swaps to LOD1/LOD2 by camera distance while preserving the active animation and playback position. Distance-based LOD swapping is implemented: LOD0 is used within 18 m of the active camera, LOD1 from 18–42 m, and LOD2 beyond 42 m. Transition quality and real-device performance still need visual QA. First-person mode hides the third-person model; dedicated first-person arms are pending. The procedural fallback is used in headless mode because the dummy renderer cannot perform a real visual rendering test.


## Editable Blender source

The generated editable source project is committed at `source/HP_Protagonist_Source.blend`. It contains the procedural model, materials, armature and animation actions used by the export generator.
