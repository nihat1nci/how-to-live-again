# HOW TO LIVE AGAIN

HOW TO LIVE AGAIN is a top-down psychological narrative adventure developed with Godot 4.

## Requirements

- Godot Engine 4.8-stable
- Windows 10/11 for the target build

## Run

Open `project.godot` in Godot, wait for the first import and press F5 to start at the main menu.

## Controls

- Move: WASD or controller left stick
- Interact: E, Enter, left click or the bottom controller face button
- Pause: Escape or controller menu button
- Toggle Reflection after finding the blue fragment: Q or the left controller face button (Xbox X / PlayStation Square)
- Use F11 or the pause menu for fullscreen in a standalone window. The editor manages its own embedded window.
- Open **Audio** from the title or pause menu. Adjust the four sliders and press Done or Escape to save.
- Menu navigation: mouse or keyboard
- Dialogue choices: Left/Right, then E, or click a choice

## Current milestone

`v0.0.4` adds an original score, indoor and outdoor rain, footsteps and story sounds. The player now matches the size of the furniture. The mirror and washstand sit against the back wall between the bed and the clock.

Follow the glints on the phone and photograph. After collecting the blue fragment, activate Reflection to reveal a trail of footprints leading to the underpass.

Continue supports earlier apartment and city saves. If the latest checkpoint is damaged, the menu offers **Continue from backup** when a valid previous checkpoint exists. See [save behavior](docs/PROJECT_ARCHITECTURE.md#save-behavior).

See the [art notes](docs/ART.md) for the backgrounds, characters and weather. The [audio notes](docs/PROJECT_ARCHITECTURE.md#audio) cover playback, settings and how to regenerate the sounds.

## Validate

Run the headless checks in PowerShell from the project directory. Set `$godot` to your Godot 4.8 console executable. The engine is excluded from Git.

```powershell
$godot = ".\.tools\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/smoke_test.gd
& $godot --headless --path . res://tests/gameplay_flow_test.tscn
& $godot --headless --path . --fixed-fps 60 res://tests/progression_test.tscn
```

The progression test uses temporary save and audio settings files. It checks interaction targets, both clue orders, collisions, menu focus, Reflection, chapter completion, save recovery, loop settings, sound cues and volume persistence.
