# HACKER PROTOCOL: CYBER WORLD

A 3D futuristic cyber-adventure game prototype built with **Godot 4.x**.

## Current milestone: City Map Detail Upgrade 0.5

The first map blockout is a 500m x 500m cyberpunk district featuring:

- A connected 5-by-5 neon road grid across the 500m district.
- Sixteen procedural building shells with lit window panels.
- Five named locations with neon signage: Hacker Base, Residential Area, Police Station, Cyber Café and Shopping Zone.
- Walk-in Hacker Base interior with an open entrance, workstation, wall display and neon interior lighting.
- Sidewalk zones, road lane markings, glowing road edges and pedestrian crossings at all 25 intersections.
- Decorative planters with trees, four street benches and two neon-marked transit shelters.
- Street lamps and a central holographic plaza landmark.
- Perimeter walls defining the 500m x 500m prototype boundary.
- Collision on the ground, buildings and map boundary.
- Player spawn point and first-person / third-person exploration.

This is a playable greybox-style map foundation, not a finished open world. Building interiors, detailed props, traffic, NPCs, missions and streaming districts are planned for later milestones.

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
2. Map detail upgrade: pedestrian crossings, greenery, benches and transit shelters. (Committed; awaiting CI)
2. Player feel: analog mobile joystick, camera tuning and movement polish.
3. Cyber lab: player home base, terminals and upgrade interface.
4. Hacking gameplay: fictional network puzzles and mission logic.
5. District expansion: streets, interiors, NPCs, traffic and ambience.
6. Progression: missions, reputation, equipment and save system.
7. Combat and vehicles after movement and world systems are stable.
8. Multiplayer architecture and backend planning.
9. Android optimization, UI scaling, controls and APK export.
10. PC release polish, graphics settings and packaging.

The first release target is a stable single-player prototype. Multiplayer, online accounts and cloud services are later milestones, not dependencies for the first playable build.

## Validation status

The map generator has been committed to the repository. It still needs to be opened and run in Godot Editor, then tested on Windows and an Android device. No successful gameplay or Android export test is claimed yet.
