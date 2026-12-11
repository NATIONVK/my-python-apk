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

## Current project status (2026-12-11)

### Implemented and generated
- Godot player controller supports walk, sprint, jump, crouch, first/third-person camera switching, mouse/touch look, camera-relative directional input, floor snapping and slope-angle configuration.
- The Godot character script loads the generated GLB and chooses imported animation clips on non-headless game targets. A procedural fallback is retained for headless validation.
- A dedicated first-person arms/hands GLB is generated from the same rig and animation set, attached to the first-person camera and hidden in third-person mode.
- Directional state mapping selects idle, walk, run, sprint, crouch/sneak, backward, strafe, jump, fall and landing clips.
- Blender source generator: `tools/generate_protagonist.py`.
- Automated Blender workflow: `.github/workflows/protagonist-asset.yml`.
- Generated GLB deliverables are stored in `assets/characters/protagonist/generated/`.
- A successful Blender build produced 141 modular mesh objects, a 47-bone humanoid rig including articulated finger chains, and 19 named animation actions.
- The verified LOD build reported approximately 25,076 triangles for LOD0, 14,432 for LOD1 and 6,917 for LOD2. LOD0 is at the lower edge of the requested 25K–45K target.
- Godot resource validation confirmed the LOD0 GLB imports as a PackedScene with 141 non-null MeshInstance3D resources and 19 AnimationPlayer clips.
- Godot headless project import, GLB resource validation and main-scene smoke validation have passed on the validated build. The headless renderer is not a substitute for visual GPU or phone testing.

### Additional work committed (2026-12-11)

- Added a higher-density tapered face shell, ring-built continuous torso base, continuous upper/lower limb skin shells, and separately weighted palm/finger skin meshes. Weight influence is blended across adjacent segment bones at joints as an initial procedural skinning pass. These are topology/weighting improvements, not artist-finished anatomy; shoulder/elbow/knee deformation and facial silhouette still require visual Blender review and refinement.

- Added a pre-export mesh-binding integrity check: every generated mesh must contain vertices, have the protagonist armature modifier, use valid bone groups, and have normalized vertex weights. This validates export structure only; it does not replace blended skin weights or deformation review.

- Added generator preflight checks for critical humanoid bone-parent relationships and ensured every required animation action contains keyed bone-pose channels. This catches structural errors and empty clips, but does not prove visual deformation or animation quality.
- Added procedural noise and bump nodes to the Blender skin, jacket and cargo-fabric materials. GLB export compatibility for these procedural nodes has not yet been visually verified; do not assume the exported runtime materials retain this detail.
- Added upper/lower lip, chin and simple eyelid geometry to improve the face blockout. Lip color is now a separate muted material rather than the bright signal-red material.
- These are incremental procedural improvements only. They do not convert the model into a photorealistic sculpt or replace authored texture maps, facial rigging, deformation weights or animation polish. The asset workflow must complete successfully before the new GLBs can be considered generated.



- Added Blender facial control bones (jaw, left/right eyes and eyelids) plus initial jaw-open and left/right blink shape keys on the dense head shell. These are early deformation controls, not a complete facial rig or anatomically retopologized face.
- Added automated pose-deformation checks that rotate shoulder, elbow, hip and knee controls, evaluate the skinned body through Blender's dependency graph, and require affected vertices to move. Passing this structural test does not establish visually correct deformation; inspect posed silhouettes and pinching in Blender.
- Manual artistic Weight Paint remains outstanding. Current welded-body weights are transferred and normalized procedurally; the new Blender helper only prepares an artist-facing paint session and does not substitute for human painting or visual approval.

### Facial quad-loop and morph-export milestone

- Added explicit concentric quad-loop patches around both eye regions and the mouth. They provide local loop structure for early eyelid and mouth deformation tests; they are not a complete anatomical retopology of the whole face.
- Added left/right blink and mouth-open shape keys to the facial loop patches. The head shell retains its jaw-open and blink keys.
- Enabled morph-target export in the GLB exporter and added a Blender preflight that evaluates each required facial key and fails if it moves no vertices.
- Added `tools/prepare_protagonist_weight_paint.py`. Open the generated source `.blend` in Blender, run this script from the Text Editor, then manually refine the welded body's shoulder, elbow, spine, hip and knee vertex groups. It selects the welded body, enables X mirror and auto-normalize, and enters Weight Paint mode. It does not paint or approve weights automatically.
- Manual artist painting and visual approval are still outstanding. The facial patches are local quad-loop regions layered over the existing head shell, not full facial edge-flow retopology. Blender generation and Godot runtime verification must pass before the exported result can be accepted.

### Still outstanding before production-ready acceptance
- The current model is procedural primitive-derived geometry with strand-like hair details, not a sculpted photorealistic human face/body.
- Mesh parts use rigid one-bone weights. Continuous skin deformation and artist-refined skin weights are not complete.
- Procedural Principled materials now include subtle shader-based skin microdetail and fabric-grain bump variation. This is a lightweight mobile-friendly enhancement, not authored skin pore maps or production PBR texture sets. No authored 2K/4K albedo, normal, roughness atlases or texture-baking pipeline yet.
- Initial jaw/eye/eyelid control bones, jaw/blink/mouth morph targets and local eye/mouth quad-loop patches are present. Full skull-wide anatomical edge-flow retopology, robust eye-direction controls, complete facial rigging and polished expressions remain incomplete.
- Animation clips are procedural keyed poses, not motion-captured or animator-polished. Every action requires visual review and refinement.
- Runtime LOD switching is implemented: LOD0 is selected within 18 m of the active camera, LOD1 from 18–42 m and LOD2 beyond 42 m. Visual transition quality and real-device performance still need review.
- Hand/foot IK, foot placement, stair traversal, slope edge cases and root-motion policy need further work. Manual weight painting and visual pose approval for shoulder, elbow, hip and knee remain outstanding.
- First-person arms are now supplied as a separate viewmodel. Their screen placement, clipping, weapon/interaction poses and visual polish still need device QA.
- No Unreal Engine retargeting profile or FBX source export yet; the editable Blender `.blend` source and Godot GLB exports are the current asset pipeline.
- No real Android device or Windows gameplay/performance QA has been performed.

The target triangle budget is met at LOD0, but this alone does not imply AAA visual quality. Texture memory, material count, deformation, animation quality, frame time and device performance remain acceptance checks. A successful import/build is not equivalent to final character approval.


### Release acceptance matrix

| Gate | Required evidence | Current state |
|---|---|---|
| Blender generation | Workflow completes and all four GLBs plus the editable source file exist | Pending latest workflow confirmation |
| Godot import | GLBs import without errors; skeleton, mesh instances and animation clips are present | Passed on an earlier generated build; rerun after latest generator changes |
| Visual identity | Front, side and back inspection at close, medium and far distances | Not verified |
| Deformation | Walk, sprint, crouch, jump, landing, climb and sit show no visible mesh separation or severe intersections | Not verified; current rigid one-bone part weights are a known limitation |
| Facial quality | Eye direction, blink, expressions and close-up face inspection | Not implemented |
| First-person viewmodel | Both arms remain correctly framed without camera clipping during movement and interaction | Not verified on device |
| Android performance | Sustained frame-time, memory, thermal and battery checks on the target phone | Not tested |
| Windows gameplay | Input, camera, collision and animation checks in a desktop build | Not tested |

#### Mandatory QA capture set
1. Neutral front, side and rear screenshots with a neutral pose.
2. Close-up face screenshots showing both eyes, eyelids, nose, lips and hairline.
3. One screenshot or short capture for each imported animation clip.
4. First-person screenshots at rest, while walking and while interacting.
5. Godot import log and animation list from the exact generated GLB revision.
6. Android device report with resolution, quality settings, average frame rate, 1% low frame rate, memory use and test duration.

Do not mark a gate passed from source-code inspection alone. Attach evidence from the generated asset or target runtime. If a test cannot be performed, keep its state as Not verified rather than assuming success.
