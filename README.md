# HOW TO LIVE AGAIN

*A rain-soaked, top-down psychological narrative adventure about a missing memory and a city caught at 03:17.*

HOW TO LIVE AGAIN is a story-driven Godot game. Wake in a dark apartment, follow the clues left on a phone and in a photograph, then search a rain-soaked city for the person who has been waiting for you. The things you discover - and the way you respond to them - lead to a new way of seeing the world.

## Current build

`v0.0.4 - Sound and Atmosphere`

The current build includes the opening apartment and Chapter I's city route, with illustrated scenes, animated pixel characters, rain, original music and sound effects. The apartment's phone and photograph point toward the bus stop; after finding a blue fragment outside, Reflection reveals a trail toward the underpass.

## How to play

1. Start a **New Game**. Read or advance the opening dialogue to wake in the apartment.
2. Inspect the glowing phone and photograph. You can interact with them in either order. The phone contains a message; the photograph points to someone at the bus stop.
3. Once both clues are found, the apartment door unlocks. Interact with it to leave for the city.
4. Follow the objective to the bus stop and speak with the stranger. You can also investigate the street and make an optional choice about a stray cat.
5. Search the park for the blue fragment. Finding it unlocks **Reflection**.
6. Activate Reflection and follow the revealed footprints to the underpass. Interact with the echo while Reflection is active to finish Chapter I.

The objective panel gives your current goal. Interaction prompts appear when you are near an object; highlighted objects and glints help point out important clues.

## Controls

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD | Left stick |
| Interact / advance dialogue | E or Enter; left-click an object or dialogue | Bottom face button |
| Pause | Escape | Menu button |
| Toggle Reflection | Q, after finding the blue fragment | Left face button (Xbox X / PlayStation Square) |
| Choose a dialogue response | Left/Right, then E; or click a choice | D-pad/stick, then bottom face button |
| Fullscreen | F11 or the pause menu | Pause menu |

Use the **Audio** option on the title screen or pause menu to adjust Master, Music, Ambience and Effects volumes. Press **Done** or Escape to close the panel; the settings are saved separately from story progress.

The game starts in a resizable 1280 x 720 window. Fullscreen and minimize controls work in a standalone game window; when the game is embedded in the Godot editor, the editor controls its window.

## Install and run

### Requirements

- Godot Engine 4.8-stable
- Windows 10/11 is the target platform

### Start the game

1. Open `project.godot` in Godot 4.8.
2. Wait for the first asset import to finish.
3. Press **F5** to launch the title screen.

The game currently includes its music, rain and effects in the repository. No separate audio setup is needed to play.

## Progress and saves

Use **Save** from the pause menu to create a checkpoint. Story progress is also saved at key moments. Select **Continue** on the title screen to resume; if the newest save is damaged and a valid previous checkpoint exists, the menu offers **Continue from backup**.

Saves retain story flags and the current location, not the exact player position or an unfinished dialogue line. Older apartment and city saves remain supported. See [save behavior](docs/PROJECT_ARCHITECTURE.md#save-behavior).

## Art and audio

The game combines illustrated backgrounds with pixel characters, lighting, rain, animated environmental details and interaction effects. Read the [art notes](docs/ART.md) for asset dimensions, placement and provenance.

The Sound system keeps the score running across scene changes, crossfades between indoor and outdoor rain, and plays surface-specific footsteps and story cues. To regenerate the original WAV files, install Python 3 and NumPy, then run this from the repository root:

```powershell
python tools/synthesize_audio.py
```

See the [audio architecture notes](docs/PROJECT_ARCHITECTURE.md#audio) for details.

## Validate

Run the headless checks in PowerShell from the project directory. Set `$godot` to your Godot 4.8 console executable; the engine itself is excluded from Git.

```powershell
$godot = ".\.tools\Godot_v4.8-stable_win64_console.exe"
& $godot --headless --path . --import
& $godot --headless --path . --script res://tests/smoke_test.gd
& $godot --headless --path . res://tests/gameplay_flow_test.tscn
& $godot --headless --path . --fixed-fps 60 res://tests/progression_test.tscn
```

The tests cover scene loading, keyboard and mouse interaction, both apartment clue orders, the city route, Reflection, chapter completion, save recovery, audio cues, volume settings and interaction placement.

## Project documentation

- [Technical architecture and save/audio systems](docs/PROJECT_ARCHITECTURE.md)
- [Development status and verified features](docs/DEVELOPMENT_STATUS.md)
- [Visual assets and placement notes](docs/ART.md)
