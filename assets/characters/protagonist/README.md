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
