# HACKER PROTOCOL: CYBER WORLD
## Master Player Character Specification

Status: Approved target specification
Runtime engine: Godot 4.3
Target platforms: Android (ARM64) and Windows PC
Primary asset format: GLB (glTF 2.0); FBX may be retained as a source/interchange format.

## 1. Character identity
- Young adult male protagonist, apparent age 22–25.
- Target height: 1.78 m.
- Athletic, natural human proportions.
- Modern urban cyber-tactical identity.
- The same face, body proportions, hairstyle, outfit and accessories must be preserved across all LODs and animations.

## 2. Required visual asset
A production-quality, fully modeled human character is required. Primitive meshes and capsule assemblies are prototype placeholders and do not satisfy this specification.
- Face: realistic anatomy, skin pores/microdetail, eyelids, brows, lashes, iris detail, lips, nose, ears and jaw.
- Hair: groom or optimized hair cards/mesh suitable for the mobile target.
- Body: anatomically plausible torso, back, shoulders, elbows, wrists, hips, knees, ankles and feet.
- Hands: five individually modeled fingers per hand, joint loops and fingernails.
- Clothing: black tactical urban jacket, dark fitted T-shirt, cargo trousers, tactical sneakers, fingered gloves, utility belt, digital watch, compact backpack and communication earpiece.
- Clothing must be separate where useful for modularity and must deform without obvious intersections during the required animation set.

## 3. Materials and texture sets
Use PBR materials with consistent color management. Provide separate material slots for skin, eyes, hair, jacket, shirt, trousers, gloves, footwear and accessories.
Required maps where appropriate:
- Base Color / Albedo
- Normal
- Roughness
- Metallic (only for metallic surfaces)
- Ambient Occlusion (baked or packed where appropriate)
- Optional height/detail masks for close-up PC quality

Provide mobile texture variants and document texture dimensions, compression and memory estimates. Avoid expensive translucent hair and excessive material slots on Android.

## 4. Rig and deformation
- Humanoid skeleton with documented, stable bone names and parent hierarchy.
- Deformation-friendly edge flow and skin weights.
- Finger bones for both hands.
- IK targets/constraints for feet and hands where supported by the authoring tool.
- Facial blendshapes or a documented facial rig for blink, eye direction and core expressions.
- Maintain a consistent forward axis, scale (1 unit = 1 metre) and rest pose.
- Export a clean GLB for Godot. Keep an FBX source export if required by the DCC pipeline.
- Unreal-compatible humanoid mapping is an interchange goal, not the runtime target.

## 5. Animation set
Required clips, each with a clear name, duration, loop setting and root-motion policy:
- Idle
- Walk forward
- Run forward
- Sprint forward
- Jump start, fall/air loop and landing
- Crouch idle and crouch locomotion
- Sneak
- Turn left/right
- Move backward and strafe left/right
- Climb
- Sit
- Interact
- Damage reaction
- Death
Also support facial blink, eye movement and a small expression set. Locomotion must blend smoothly by speed and direction. Missing clips must be marked as not implemented rather than silently represented by the same animation.

## 6. Gameplay integration
- Godot CharacterBody3D remains the gameplay root.
- Character visual/rig is a child of the controller and must not own gameplay collision.
- Use a configurable capsule collider aligned to the 1.78 m character.
- Camera-relative movement, first-person and third-person camera modes.
- First-person mode hides the head/body as needed while retaining visible arms/hands if a first-person arms asset is supplied.
- Ground detection, floor snapping, slope/stair behavior and collision must be tuned in the controller.
- Preserve existing keyboard/mouse and Android touch controls.
- Animation state is driven by actual movement state, vertical velocity, grounded state and crouch/action state.

## 7. Android performance targets
- LOD0 target: 25K–45K triangles.
- LOD1 and LOD2: progressively reduced geometry with silhouette and facial identity preserved at their intended distances.
- Use texture atlases/material consolidation where it does not compromise quality.
- Keep skinning, bone count, material count, shadow casting and texture memory within a measured mobile budget.
- Provide scalable shadow and quality settings.
- Validate on the project's actual target Android device; editor/headless CI success is not device performance validation.

## 8. Required deliverables and acceptance checks
1. Source 3D project file from the chosen DCC tool.
2. Complete character mesh and modular clothing meshes.
3. PBR texture maps and material definitions.
4. Humanoid skeleton, finger bones, facial rig and skin weights.
5. Named animation clips listed above.
6. LOD0, LOD1 and LOD2.
7. Collision dimensions and setup notes.
8. Exported GLB and, if needed, FBX interchange file.
9. Godot-ready character scene/prefab and controller integration.
10. Technical documentation covering scale, axes, skeleton map, clips, texture sizes, triangle counts, material count and measured performance.

Acceptance requires opening the exported asset in Godot, checking skeleton and animation imports, running every required animation, testing first/third-person modes, checking collisions and completing a real Android device test. A rendered concept image, primitive placeholder or successful headless import alone does not pass.

## 9. Implementation stages
- Stage A: asset specification, naming convention, scale/axis rules and import pipeline.
- Stage B: high-quality base mesh, clothing, materials and topology.
- Stage C: humanoid/facial rig, skin weights and animation clips.
- Stage D: LOD generation and Android optimization.
- Stage E: Godot scene/controller integration and gameplay validation.
- Stage F: Windows and Android device QA.

## Current project status (updated 2026-12-11)
The repository now contains a named Skeleton3D hierarchy with BoneAttachment3D rigid-segment visuals, finger bones, a tactical outfit blockout, procedural locomotion/crouch/air posing, and controller crouch integration. This is an intermediate rigged blockout, not a production skinned character.

Still outstanding: high-resolution sculpt and retopology, deformation skinned body/clothing meshes, high-quality PBR maps, detailed facial rig/blendshapes, authored animation clips for every listed action, LOD0/1/2 meshes, final GLB/FBX exports, measured triangle/material/texture budgets, and real Android/Windows gameplay QA.

The repository previously contained only a lightweight procedural visual prototype. It is useful for controller iteration only. It is not a photorealistic sculpted model, does not contain a complete Skeleton3D skinning rig, does not include the full animation library, and does not meet the LOD or texture deliverables. Each stage above must be completed and verified before the character is described as production-ready.
