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

No production mesh or texture files are included yet. The existing procedural character remains a temporary gameplay placeholder until the required source asset and exports are delivered and validated.

## Automated Blender asset generator

The repository now includes `tools/generate_protagonist.py` and the GitHub Actions workflow `.github/workflows/protagonist-asset.yml`.

The workflow runs Blender headlessly and produces:
- `HP_Protagonist_LOD0.glb`
- `HP_Protagonist_LOD1.glb`
- `HP_Protagonist_LOD2.glb`

The GLB generator creates a modular character blockout, a humanoid armature, rigidly weighted mesh parts and named animation actions for idle, walk, run, sprint, crouch walk, sneak, jump, fall, landing, turns, backward/strafe movement, climb, sit, interact, damage and death. LOD1/LOD2 are decimated export variants.

Important quality note: this is a reproducible procedural asset pipeline and a rigged blockout, not a final AAA sculpt. The meshes are modular primitive-derived parts with rigid one-bone weights. The current generator does not create high-resolution skin pores, production retopology, facial blendshapes, realistic cloth simulation, physically authored texture maps or animator-polished motion. LODs are geometric decimation variants and must be visually reviewed. Do not mark the character production-ready until those requirements are fulfilled and real engine/device validation passes.

To build locally with Blender:
```bash
blender --background --factory-startup --python tools/generate_protagonist.py
```
