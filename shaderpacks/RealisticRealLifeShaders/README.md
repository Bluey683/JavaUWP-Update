# Realistic Real Life Shaders

Version: 0.1.0-alpha  
Target: Minecraft Java 1.21.11  
Shader loader target: Iris (GLSL compatibility profile)  
Preset: Ultra

## Included in this first implementation

- Terrain and entity-compatible textured rendering baseline.
- Directional material shading.
- Water tint and translucent water treatment.
- Lightweight bloom approximation, tone mapping and vignette post-processing.
- Configurable shadow-map settings for a compatible Iris pipeline.

## Important compatibility notes

This is an initial shaderpack foundation, not a complete path tracer. Screen-space post-processing is not ray tracing or true global illumination. The current terrain pass does not yet implement a shadow-map pass, so the shadow settings are preparatory and must not be presented as working dynamic shadows.

The pack requires a shader loader such as Iris. The JavaUWP launcher does not become shader-compatible merely by including these files: Iris (or another compatible loader), its mixins, and the required OpenGL capabilities must be installed and verified in the Minecraft runtime.

## Install

Copy the complete `RealisticRealLifeShaders` directory into the active Minecraft instance's `.minecraft/shaderpacks/` directory, then select it in Iris Shader Packs.

For JavaUWP, the launcher should expose the instance's shaderpacks directory from its actual LocalState game-directory resolver. Do not hardcode a Windows desktop path; use the same resolved game root used for resource packs and mods.

## Graphics settings

- Preset: Ultra
- Render scale: 1.0
- Shadow map target: 2048 (reserved for the upcoming shadow pass)
- Shadow distance target: 96 blocks (reserved for the upcoming shadow pass)

## Known limitations

- No ray tracing.
- No physically based global illumination.
- No volumetric cloud or volumetric fog pass yet.
- No real water refraction or reflection pass yet.
- No performance certification on Xbox UWP hardware yet.

## Development roadmap

1. Validate shader compilation on desktop Iris with Minecraft 1.21.11.
2. Add shadow rendering and PCF filtering.
3. Add depth-aware water and screen-space reflections.
4. Add atmospheric scattering and volumetric fog.
5. Profile the shader on JavaUWP's actual OpenGL backend and add safe quality fallbacks.
