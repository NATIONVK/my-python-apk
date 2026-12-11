# Interactive Headquarters Lobby Development

Date: 2026-12-11
Branch: feature/interactive-hq-lobby
Base project: Godot 4.x / GDScript, existing city scene and protagonist preserved.

## Milestone 1: Integrated underground hub foundation

Implemented in this branch:
- Added `scripts/headquarters.gd` as a modular underground headquarters builder.
- Added a central atrium, connected side wings, low-cost geometric consoles, emissive wayfinding strips and local OmniLights.
- Added proximity-based station detection and a contextual USE prompt.
- Added keyboard `E` and Android HUD `USE` action through the `interact` InputMap action.
- Added facility panels for Command Center, Holographic Map, Armory, Garage, Hacking Lab and Training Zone.
- Added a city elevator return point and a surface elevator entry point.
- Added map travel targets for the existing plaza, Hacker Base district, Central Cyber Park and Metro 01.
- Added local operation preparation state, loadout selection state and a small offline logic tutorial challenge.
- Added four headquarters personnel archetypes: security patrol, mission coordinator, systems engineer and network operator.
- Added lightweight collision-aware waypoint patrol movement for security personnel and contextual dialogue for all four NPCs.
- Added working NORMAL, EMERGENCY RED and LOW-POWER lighting modes for the headquarters' registered local lights and emissive strips.
- Integrated the module into the existing `scripts/world_builder.gd`; the city builder and original player scene remain in use.

## Milestone 2: Automatic collision-aware elevator doors

Implemented in this branch:
- Added paired sliding door leaves at the underground HQ exit and the surface re-entry marker.
- Door leaves use `AnimatableBody3D` with matching collision shapes, so the panels are not visual-only meshes.
- Doors automatically slide open as the player approaches and close after the player leaves the trigger radius.
- Added tweened synchronized movement and a simple status-light color change.

## Honest integration limits
- Mission buttons prepare local operation state only. There is no connected mission objective/runtime system yet.
- Map destinations are direct position transitions in the existing map, not a streamed-world navigation service.
- Armory selections are local UI state; actual weapon inventory, weapon meshes and combat stats are not connected.
- Garage is a status interface only; vehicle spawning/customization is not connected.
- Hacking challenge is a local tutorial puzzle, not a real multiplayer or network simulation.
- NPCs are currently procedural greybox figures with simple patrol/bob motion and text dialogue; final character assets, full animation clips, richer behavior trees and voice acting remain outstanding.
- The elevator doors now animate, but there is still no moving elevator platform/cabin ride; the current city/HQ transition remains a direct player position transition.
- Voice chat, party synchronization, cinematic door sequences, audio mixing and save persistence for HQ selections remain outstanding.
- The lobby is currently built from procedural primitive geometry. It is a functional greybox foundation, not a finished AAA art pass.

## Verification status
- Repository source files and scene integration points were inspected before editing.
- Source-level integration checks confirmed the new HQ script, NPC controller, existing world-builder hook and player spawn references are present on the development branch.
- No Godot editor/runtime or Android device test was executed in this environment; the Godot executable is not available in this work environment.
- The new door script changes received source-level inspection only; collision timing, tween behavior and parser validity still require a Godot 4.x run.
- No claim is made that the new scene compiles, passes visual QA, reaches 30 FPS, or is Android-device verified.
- Required next gate: run Godot 4.x headless import and main-scene smoke test on this branch, fix parser/runtime errors, then perform visual and touch-control testing on the target Vivo Y29.
