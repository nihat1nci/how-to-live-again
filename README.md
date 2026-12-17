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
- Fullscreen: F11 or the pause menu
- Menu navigation: mouse or keyboard
- Dialogue choices: Left/Right, then E, or click a choice

## Current milestone

`v0.0.2` fixes the apartment exit after Continue and closes gaps at the door and the northern street boundary. Players can find the blue fragment before or after meeting the stranger. Activate Reflection manually before inspecting the underpass.

Continue supports earlier apartment and city saves. If the latest checkpoint is damaged, the menu offers **Continue from backup** when a valid previous checkpoint exists. See [save behavior](docs/PROJECT_ARCHITECTURE.md#save-behavior).

The apartment and Chapter I use procedural pixel art. Final production sprite sheets and audio are still planned.

## Validate

Run the headless checks in PowerShell from the project directory. Set `$godot` to your Godot 4.8 console executable. The engine is excluded from Git.

```powershell
$godot = ".\.tools\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/smoke_test.gd
& $godot --headless --path . res://tests/gameplay_flow_test.tscn
& $godot --headless --path . --fixed-fps 60 res://tests/progression_test.tscn
```

The progression test uses a separate temporary save. It exercises both clue orders, scene changes, collision boundaries, manual Reflection input, chapter completion and recovery from damaged saves.
