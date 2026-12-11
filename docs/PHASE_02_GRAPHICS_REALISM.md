# Phase 02 Graphics Realism Upgrade

## Scope of this implementation slice

This branch preserves the existing Godot 4.3 project, GL Compatibility renderer, procedural city builder, player controller, map layout, and Android export architecture.

Implemented:
- Added `scripts/graphics_quality.gd` with LOW, MEDIUM, HIGH, ULTRA, and AUTO profiles.
- AUTO selects MEDIUM on mobile-feature builds and HIGH on non-mobile builds.
- Profiles configure 3D MSAA and the primary directional sunlight shadow distance.
- Integrated profile application after the existing city-life and sunlight setup.
- Added material-response presets for glass, road, concrete, metal, wood, vegetation, and generic surfaces.
- Applied the concrete response to the main ground slab and procedural building shells.
- Added the project setting `graphics/quality/profile`, defaulting to `AUTO`.

## Profile behavior

| Profile | 3D MSAA | Directional shadows | Shadow distance |
|---|---:|---|---:|
| LOW | Off | Off | 45 m |
| MEDIUM | 2x | On | 70 m |
| HIGH | 4x | On | 100 m |
| ULTRA | 4x | On | 130 m |
| AUTO | MEDIUM on mobile, HIGH elsewhere | Profile-dependent | Profile-dependent |

Change `graphics/quality/profile` in Project Settings to one of `LOW`, `MEDIUM`, `HIGH`, `ULTRA`, or `AUTO`.

## Important limitations

This is an incremental graphics foundation, not a completed AAA environment overhaul. It does not yet add authored PBR texture maps, full terrain sculpting, production building meshes, reflection probes, global illumination, or a complete in-game graphics settings menu. The GL Compatibility renderer has feature limitations, so effects must be selected and verified against the actual mobile renderer.

## Validation status

- Source changes committed to a feature branch.
- Repository diff inspected.
- Godot parser/import test: not run in this environment.
- Android APK build: not run.
- Vivo Y29 frame-time, memory, thermal, and visual QA: not run.
- Before/after screenshots: not captured.

Do not treat this branch as release-ready until Godot import, Android export, and real-device visual/performance checks pass.


## World map graphics implementation slice

Additional changes on this branch:
- Replaced the single spherical planter crown with a deterministic multi-cluster tree model using a tapered trunk, branch meshes, varied leaf-cluster sizes, and a small foliage palette. Existing planter positions and map coordinates are unchanged.
- Added a procedural grass surface shader to the existing central park footprint. It overlays the existing park ground and does not change the park boundary or paths.
- Reworked the existing river shader with animated multi-directional ripples and a Fresnel-style view-angle sheen. This is a mobile-friendly stylized water response, not true planar reflection or refraction.
- Connected the existing slow day/night sun cycle to sky-top, horizon, and ambient-light changes for a more visible environmental transition.

Still outstanding for the full requested acceptance target:
- Sculpted terrain, hills, soil/rock texture sets, terrain blending and terrain-aware collision.
- Building facade replacement with authored meshes, detailed doors, balconies and production PBR texture maps.
- Road/sidewalk surface atlas, drainage details, street furniture expansion and road mesh batching.
- Full vegetation instancing/LOD, frustum and occlusion strategy.
- Real reflection/refraction, reflection probes and physically based environment lighting beyond GL Compatibility limits.
- Weather states (rain, heavy rain, fog, wind, wetness) and cloud/star/moon rendering.
- Runtime graphics settings UI and device capability benchmarking.

Validation remains pending: no Godot import, scene smoke test, Android APK build, device FPS/memory test, or before/after screenshot has been executed for these latest commits.


## Expanded procedural realism pass

The latest graphics pass adds `scripts/world_graphics_overhaul.gd`, integrated into the existing world-builder sequence after the original city and landmark geometry is created.

- Batches facade window instances with deterministic warm/cool occupancy variation across the existing regular buildings.
- Adds non-colliding rooftop HVAC housings, vent fins and antenna silhouettes.
- Adds a compact MultiMesh park grass-blade layer while leaving the existing park cross-paths and pool clear.
- Adds segmented decorative stone/metal detail along the existing waterfront edges.
- Uses shared materials and MultiMesh batching for repeated visual details to reduce per-object draw-call overhead.
- Does not move existing buildings, roads, player spawn, park boundaries, water corridor, collision shapes or navigation geometry.

This remains a procedural stylized-realism pass, not photogrammetry or a finished AAA asset pack. It does not yet provide authored albedo/normal/roughness/metallic texture maps, terrain sculpting, real-time weather, volumetric clouds, reflection probes, or verified device-side LOD and occlusion. Visual quality and frame-time impact must be checked on target Android hardware before raising the default quality profile.
