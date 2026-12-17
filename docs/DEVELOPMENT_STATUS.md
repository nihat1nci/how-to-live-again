# Development Status

## Milestone

`v0.0.4 - Sound and Atmosphere`

## Verified in Godot 4.8 headless tests for v0.0.4

- The back-wall washstand blocks movement at its base and the previous sink position is clear.
- Door, phone, TV and surface-specific footstep cues play. Rain changes as the player goes outdoors.
- Audio sliders mute individual buses, save across reloads and return focus to the correct menu.

- New and resumed games can leave the apartment after finding both clues in either order.
- The apartment doorway and the northern edge of the street block movement outside the map.
- The city restores the correct objective after out-of-order exploration and stale saves.
- Reflection requires a manual input. Simulated keyboard and controller events both complete the underpass sequence.
- Legacy saves, backup recovery and invalid data handling are covered by `tests/progression_test.tscn`.
- The updated interaction zones select the intended objects from the tested positions.
- Pausing during a choice gives focus to Resume and restores the selected answer after unpausing.

## Implemented features

- Godot 4.8-stable project configuration
- Main menu
- New game and continue entry paths
- Character movement and pixel-oriented collision setup
- Reusable interaction nodes
- Apartment with animated TV static, phone, window rain and the frozen digital clock
- Opening dialogue sequence
- Frozen clock, television, photograph, phone, and mirror interactions
- Phone and photograph exit-puzzle state
- Locked apartment door
- Exterior rainy street scene
- Pause, save, and main-menu return controls
- Versioned JSON saves with a previous checkpoint
- Headless scene loading validation
- Internal 960x540 pixel-art render viewport
- Three illustrated backgrounds with Godot lighting and rain
- A hand-authored pixel character with directional walking, idle and interaction animation
- Reflected footprints, an illuminated stairwell and a persistent chapter-ending light change
- Resizable 1280x720 default window with F11 fullscreen toggle
- Typewriter dialogue, compact readable text, pause controls, and a two-option choice panel
- Expanded apartment prologue with optional environmental clues and a one-time phone/photo door puzzle
- Chapter I city route with a mysterious stranger, an optional stray-cat choice, a memory fragment, a reflection ability, and an ending hook
- Scene-aware save continuation between the apartment and city
- Original stereo music and rain loops, action sounds and four independent volume controls

## Requires local verification

- Visual acceptance on additional displays and aspect ratios
- Controller input hardware
- Listening checks on physical speakers and headphones
- Windows executable export
- Steam packaging

## Available next actions

1. Open `project.godot` in Godot 4.8-stable.
2. Press F5, try the Audio sliders and listen for the phone on the last line of the opening.
3. Advance dialogue with E or Enter. Inspect the phone and photograph.
4. Press Escape, return to the main menu and choose Continue. Interact with the unlocked apartment door.
5. Visit the park and bus stop in either order. Toggle Reflection with Q and inspect the underpass.
