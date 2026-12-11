# HACKER PROTOCOL: CYBER WORLD

A 3D futuristic cyber-adventure game prototype built with **Godot 4.x**.

## Current milestone: City Life Simulation 0.8

The first map blockout is a 500m x 500m cyberpunk district featuring:

- A connected 5-by-5 neon road grid across the 500m district.
- Sixteen procedural building shells with lit window panels.
- Five named locations with neon signage: Hacker Base, Residential Area, Police Station, Cyber Café and Shopping Zone.
- Walk-in Hacker Base interior with an open entrance, workstation, wall display and neon interior lighting.
- Sidewalk zones, road lane markings, glowing road edges and pedestrian crossings at all 25 intersections.
- Decorative planters with trees, four street benches and two neon-marked transit shelters.
- Street lamps and a central holographic plaza landmark.
- A large Central Cyber Park with landscaped paths, trees, benches and a reflecting pool.
- Detailed building facades with corner pillars, architectural bands and rooftop structures.
- District-themed neon billboards and holographic-style advertising panels.
- Underground Metro 01 entrance with a visible stairwell (tunnel gameplay is not implemented yet).
- Eastern riverfront, waterfront promenade details and a raised bridge.
- Four illuminated city entrance gates with open perimeter passages.
- Six lightweight ambient pedestrians with head, arm-swing and walking bob animation.
- Six low-poly traffic cars following a closed loop with corner turns.
- Animated traffic signal lights at selected intersections.
- A moving metro shuttle on a short visible track near Metro 01.
- A procedural animated river surface using a lightweight spatial shader.
- A slow day/night lighting cycle for the city atmosphere.\n- Pulsing neon billboard text for a more animated cyberpunk streetscape.
- Perimeter walls defining the 500m x 500m prototype boundary.
- Collision on the ground, buildings and map boundary.
- Player spawn point and first-person / third-person exploration.

This is a playable greybox-style map foundation, not a finished open world. Most buildings are still greybox exteriors; richer interiors, advanced traffic AI, missions and streaming districts are planned for later milestones.


## Graphics Realism Upgrade

The `graphics/realism-enhancement` development branch contains a conservative visual-quality pass that preserves the existing procedural 500m city layout and player systems.

- Improved sky and ambient-light balance using the existing Godot 4.3 GL Compatibility renderer.
- Filmic exposure and restrained atmospheric distance fog.
- Shadow-casting primary directional sunlight with a bounded shadow distance.
- Shared surface-material cache to reduce duplicate material allocations.
- Subtle procedural asphalt grain and high-roughness road response.
- Darker, more reflective architectural window panels instead of over-bright emissive window blocks.
- Refined HUD backplate, touch-button states and viewport-aware UI scale.

This is a stylized-realism foundation, not a photorealistic asset replacement. The repository currently builds most of its city from procedural geometry and has no authored high-resolution environment texture library. Visual acceptance still requires screenshots and performance checks on target Android devices.

## Protagonist Character 1.1

- Added a Blender source generator at `tools/generate_protagonist.py`.
- Generated and committed a humanoid GLB character with 47 bones, including articulated finger chains, 141 modular mesh parts and 19 named animation clips.
- Generated LOD0, LOD1 and LOD2 variants. The latest verified build measured approximately 27,380, 15,774 and 7,557 triangles respectively.
- Generated a separate `HP_Protagonist_FP_Arms.glb` viewmodel. Godot attaches it to the first-person camera and shares the animation state with the main character.
- Added an editable Blender source project workflow; the asset workflow publishes the GLB variants and source `.blend` into `assets/characters/protagonist/`.
- Godot loads the generated model on non-headless targets, switches LOD by camera distance (18 m / 42 m thresholds), and selects imported locomotion/action clips from movement state. First-person mode hides the third-person body and shows the dedicated arms viewmodel. A procedural fallback is retained for headless validation.
- Player controller includes walk, sprint, jump, crouch, camera switching, mouse/touch look, floor snapping and slope configuration.
- This is a procedural rigged blockout, not a finished photorealistic AAA sculpt. Detailed PBR image textures, continuous skin deformation, facial blendshapes, polished animation, automatic distance-based LOD switching, IK and dedicated first-person arms remain outstanding.

## Controls

| Action | Windows | Android |
|---|---|---|
| Move | W, A, S, D | Direction buttons |
| Sprint | Shift | RUN |
| Jump | Space | JUMP |
| Camera | V | CAM |
| Crouch | Ctrl | CROUCH |
| Look | Mouse | Drag on the right side of the screen |

## Run the project

1. Install Godot Engine 4.x.
2. Clone or download this repository.
3. Open the folder containing `project.godot` in Godot.
4. Press F5 to run the project.

## Development roadmap

1. Map foundation: city layout, roads, buildings, lighting and boundaries. (Complete)
2. Map detail upgrade: pedestrian crossings, greenery, benches and transit shelters. (Committed)
3. Expanded environment: central park, facade architecture, neon advertising, metro entrance, river bridge, waterfront and city gates. (Committed)
4. City life 0.7: ambient pedestrians, low-poly traffic, animated traffic signals, moving metro shuttle, animated river shader and day/night lighting. (Committed)\n5. City life 0.8: pedestrian limb animation, closed-loop turning traffic and pulsing neon billboard text. (Committed; CI passed)
6. Player feel: analog mobile joystick, camera tuning and movement polish.
7. Cyber lab: player home base, terminals and upgrade interface.
8. Hacking gameplay: fictional network puzzles and mission logic.
9. District expansion: streets, interiors, NPCs, traffic and ambience.
10. Progression: missions, reputation, equipment and save system.
11. Combat and vehicles after movement and world systems are stable.
12. Multiplayer architecture and backend planning.
13. Android optimization, UI scaling, controls and APK export.
14. PC release polish, graphics settings and packaging.

The first release target is a stable single-player prototype. Multiplayer, online accounts and cloud services are later milestones, not dependencies for the first playable build.

## Validation status

Godot project import and headless main-scene smoke checks have passed. Android export CI has also completed successfully in earlier builds. These checks do not replace visual gameplay testing on Windows or a real Android device; no device QA is claimed yet.


## Production protagonist target

The approved production character requirements, generated assets, rig/animation expectations, Android budgets and remaining acceptance checks are documented in [`docs/PROTAGONIST_MASTER_SPEC.md`](docs/PROTAGONIST_MASTER_SPEC.md). The editable source and runtime GLB variants are in `assets/characters/protagonist/`.
