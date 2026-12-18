# HOW TO LIVE AGAIN

*A rain-soaked, top-down psychological narrative adventure about a missing memory and a city caught at 03:17.*

HOW TO LIVE AGAIN is a story-driven Godot game. Two short knocks, one long. You know how to answer before you know your own name.

## Current build

[`v0.0.5`](https://github.com/nihat1nci/how-to-live-again/tree/v0.0.5) follows the v2 story through the Prologue and Chapter I. Start a new game for the revised opening. English is the default. The title menu offers Turkish and a still-image mode with instant text.

### What's new

- Wake up in first person and follow a familiar voice through the television static. Revised English and Turkish dialogue connects the opening, notebook clues and conversations with the stranger and Mara.
- A short movement guide appears when you get out of bed. Open **Journal → How to play** at any time to see the controls again. The guide adds blue focus once you unlock it.
- Explore six illustrated locations. The apartment map now uses the room painting itself, including the corrected dresser and calendar. Street signs are part of the scenery and the shop entrance is visibly open.
- Phone messages and dialogue choices sit near the bottom of the screen and resize to fit the text.
- Give the shop cat space to eat. In the park, help Mara with the bench or take the spare coupling to the tap. These encounters are optional.
- Look for footprints on the wet street and the light in the school window. Character scale, walking animations, reflections and footstep levels have been revised.
- Use one automatic checkpoint and five manual saves. Language, sound, display, reduced motion and map visibility share one settings screen.

## How to play

1. Explore the apartment. The blue thread links a notebook and a locked drawer. Look for a ticket, a house key, a seaside photograph and a message.
2. Leave through the door on the right. In the hallway, check the noticeboard or take the stairs. The shop and the cat are optional.
3. Talk to the stranger at the shelter or the park gate. Meet Mara and touch the swing. Try the journal after remembering a name.
4. Use blue focus at the two points on the café glass, moving from left to right. Decide whether to answer the booth, wait or continue on foot.
5. Cross the underpass twice and compare the sign with its reflection. The current chapter ends at the school window.

## Controls

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD | Left stick |
| Interact / advance dialogue | E, Enter or left-click an object or dialogue | Bottom face button |
| Pause | Escape | Menu button |
| Blue focus | Q after the swing | Left face button (Xbox X / PlayStation Square) |
| Journal | Tab or click the journal button. Pick a note, use the wheel over the text, or press Left/Right. | Y, then D-pad |
| Phone | P | Right shoulder |
| Back | Escape | B |
| Skip the opening or swing memory | R | Back / View |
| Choose a dialogue response | Left/Right, then E, or click a choice | D-pad/stick, then bottom face button |
| Fullscreen | F11 or the pause menu | Pause menu |

Open **Settings** from the title or pause menu to adjust volume, language, reduced motion, fullscreen and the minimap. The blue arrow tracks your position and heading. A gold diamond marks the next objective, pale squares indicate exits and dots show nearby interactions. The map hides during dialogue and memories.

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

**Continue** resumes the automatic story checkpoint. **Load Game** lists that checkpoint and five independent manual slots with location and time. Pause and choose **Save** to write a manual slot. The game asks before replacing a manual save or leaving a session to load another one. If a file becomes unreadable, its slot can use the last verified backup.

Saves retain event IDs, choices and location checkpoints. An earlier city completion continues at the school window. The previous save format is backed up before conversion. See [save behavior](docs/PROJECT_ARCHITECTURE.md#save-behavior).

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
& $godot --headless --path . --fixed-fps 60 res://tests/walk_test.tscn
& $godot --headless --path . --fixed-fps 60 res://tests/polish_test.tscn
```

The tests cover scene loading, keyboard and mouse interaction, both apartment clue orders, the city route, blue focus, chapter completion, save recovery, audio cues and volume settings. They also check both languages, map coordinates, the timed guide, journal navigation and the size and placement of phone and choice panels.

## Project documentation

- [Technical architecture and save/audio systems](docs/PROJECT_ARCHITECTURE.md)
- [Development status and verified features](docs/DEVELOPMENT_STATUS.md)
- [Story v2 scene mapping and acceptance tests in Turkish](docs/STORY_V2.md)
- [Visual assets and placement notes](docs/ART.md)
