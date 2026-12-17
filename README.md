# HOW TO LIVE AGAIN

HOW TO LIVE AGAIN is a top-down psychological narrative adventure developed with Godot 4.

## Requirements

- Godot Engine 4.8-stable
- Windows 10/11 for the target build

## Run

Open `project.godot` in Godot, then press F6 to run the main scene or F5 to run the project.

## Controls

- Move: WASD or controller left stick
- Interact: E or controller face button 0
- Pause: Escape or controller menu button
- Reflection ability: Q (after unlocking it)
- Menu navigation: mouse or keyboard
- Dialogue choices: Left/Right, then E, or click a choice

## Current milestone

`v0.0.1 - The Awakening` includes the apartment prologue and the playable first chapter, "The Empty City". The scene artwork is original procedural pixel art; final production sprite sheets and audio are still planned.

## Validate

Run the headless checks from PowerShell:

```powershell
& ".\.tools\Godot_v4.8-stable_win64_console.exe" --headless --path . --script res://tests/smoke_test.gd
& ".\.tools\Godot_v4.8-stable_win64_console.exe" --headless --path . res://tests/gameplay_flow_test.tscn
```
