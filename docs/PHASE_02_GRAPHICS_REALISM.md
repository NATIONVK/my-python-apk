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
