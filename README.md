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


## Protagonist Character Prototype 0.9

- Replaced the single capsule visual with a modular cyberpunk streetwear character built from low-cost 3D meshes.
- Added separate head, hair, eyes, jacket panels, trousers, boots, hands and articulated arm/leg pivots.
- Added procedural idle sway and basic walk/run/sprint limb motion driven by player velocity.
- Preserved the existing CharacterBody3D movement, jump, camera toggle and Android touch-look input.
- The current character is a lightweight in-engine prototype, not yet a scanned/sculpted AAA asset, full humanoid Skeleton3D rig, facial rig or motion-captured animation set.

## Controls

| Action | Windows | Android |
|---|---|---|
| Move | W, A, S, D | Direction buttons |
| Sprint | Shift | RUN |
| Jump | Space | JUMP |
| Camera | V | CAM |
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
4. City life 0.7: ambient pedestrians, low-poly traffic, animated traffic signals, moving metro shuttle, animated river shader and day/night lighting. (Committed)\n5. City life 0.8: pedestrian limb animation, closed-loop turning traffic and pulsing neon billboard text. (Committed; awaiting CI)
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

The map generator has been committed to the repository. It still needs to be opened and run in Godot Editor, then tested on Windows and an Android device. No successful gameplay or Android export test is claimed yet.


## Production protagonist target

The approved production character requirements, asset pipeline, rig/animation expectations, Android budgets and acceptance checks are documented in [`docs/PROTAGONIST_MASTER_SPEC.md`](docs/PROTAGONIST_MASTER_SPEC.md). The asset workspace is `assets/characters/protagonist/`. The current procedural visual remains a temporary gameplay placeholder and is not represented as a finished AAA character.
