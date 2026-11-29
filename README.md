# The Neighborhood

Godot 4 prototype for a warm, modular Japanese-neighbourhood exploration game.

## Current playable slice

- Third-person `CharacterBody3D` player: WASD walk, Shift jog, mouse orbit, scroll zoom.
- Bamboo Copter flight: F/Space to activate, Space to rise, Ctrl to descend, F to request landing.
- Collision-ready 405 m stylized low-poly neighbourhood: houses, school, shopping street, park, open lot, river, bridge, and hill.
- First Phase 3 art pass: toon lighting, outlines, painted plaster facades, and reusable street props.
- Small global modules for state, events, and future universal interactions.
- Scene-based building blocks so each greybox building can be independently replaced by finished content.

## Run

Open [project.godot](project.godot) in Godot 4.7 or newer and run the main scene. The required controls are shown in-game.

## Module boundaries

- `autoloads/`: global signals, state, and interaction routing.
- `scenes/player/`: player controller and scene only.
- `scenes/world/`: world composition and reusable greybox building scene.
- `scenes/ui/`: transient HUD feedback only.

