# Graphics Realism Upgrade

## Scope

Repository: `NATIONVK/my-python-apk`
Base branch: `main`
Development branch: `graphics/realism-enhancement`
Engine: Godot 4.3
Language: GDScript
Renderer: GL Compatibility (mobile)
Android target: arm64-v8a

## Repository findings

- The repository is a Godot 3D game project, not a conventional Android Views or Jetpack Compose application.
- The world is generated procedurally in `scripts/world_builder.gd`.
- The main scene instantiates the existing world builder and player scene.
- The city blockout uses BoxMesh, procedural materials, Label3D signage, a water shader and lightweight ambient traffic/pedestrians.
- The player visual loads generated protagonist GLB LOD assets.
- The Android export preset and GitHub Actions APK workflow are already present.
- No large library of authored high-resolution environment textures or PBR material maps is currently present in the repository.

## Implemented in this branch

### Environment and lighting
- Rebalanced procedural sky colors for a less saturated horizon.
- Switched ambient illumination to the procedural sky contribution.
- Tuned filmic exposure, contrast and saturation.
- Added restrained distance fog to soften far-city silhouettes.
- Reduced the always-on moon fill so it does not wash out the day/night lighting.
- Enabled bounded directional sunlight shadows for the existing moving sun.

### Materials and surfaces
- Added a shared material cache keyed by surface color and material type to reduce duplicate StandardMaterial3D allocations.
- Reduced emissive intensity on decorative glow geometry and disabled its shadow casting.
- Added a procedural asphalt shader with subtle multi-scale grain and a high-roughness response.
- Changed building window panels from bright emissive blocks to darker, moderately reflective glass-like surfaces.

### HUD
- Added a restrained dark translucent HUD backplate with a cyan edge.
- Added consistent normal, hover, pressed and focus button states.
- Added viewport-aware UI scaling while retaining existing input actions and navigation.

## Preserved
- Existing 500m x 500m map layout and procedural world construction.
- Existing player scene and generated protagonist assets.
- Existing movement, jump, sprint, crouch and camera actions.
- Existing Android export preset and package identity.
- Existing world animation and interaction logic.

## Validation gates

Do not label this graphics pass complete until all gates below are satisfied.

| Gate | Status |
|---|---|
| Repository and renderer analysis | Complete |
| Source changes committed to feature branch | Complete |
| Godot import and script validation | Pending CI |
| Main scene headless smoke test | Pending CI |
| Android APK export | Pending CI |
| APK install and launch on physical Android | Not tested |
| Day/night visual review on device | Not tested |
| UI safe-area and aspect-ratio review | Not tested |
| Frame-time, memory and thermal profiling | Not tested |
| Before/after visual comparison | Not tested |

## Known limitations

- Procedural geometry is still blockout quality; this change does not create detailed photorealistic architecture.
- No high-resolution albedo, normal, roughness or metallic texture sets were added because no matching source assets are present.
- GL Compatibility has more limited screen-space rendering features than Forward+; the changes avoid relying on unsupported desktop-only effects.
- No device FPS or memory numbers are claimed without profiling on target hardware.

## Next recommended visual milestones

1. Capture baseline and updated screenshots on a real Android device.
2. Profile shadow cost and tune the shadow distance/quality for 6 GB devices.
3. Create a small consistent PBR texture set for asphalt, concrete, painted metal and glass.
4. Replace procedural building facades incrementally with optimized modular meshes while preserving map coordinates and collisions.
5. Add carefully limited local lighting to key landmarks only.
6. Run low, medium and high graphics profiles with measured frame-time and memory budgets.
