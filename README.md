# HOW TO LIVE AGAIN

*A rain-soaked, top-down psychological narrative adventure about a missing memory and a city caught at 03:17.*

HOW TO LIVE AGAIN is a story-driven Godot game. Two short knocks, one long. You know how to answer before you know your own name.

## Current build

**v0.0.7 · Chapter II preview** includes the Prologue, Chapter I and the first two scenes of *Forgotten Memories*. Continue a [v0.0.6](https://github.com/nihat1nci/how-to-live-again/tree/v0.0.6) school save or start a new game. English is the default. The title menu offers Turkish and a still-image mode with instant text.

### What's new in v0.0.7

- Both speakers stay in view during conversations and choices. The speaker's name and brighter portrait show whose turn it is. Calls and distant memories keep their original presentation.
- Read the signed drawing in the classroom. Choose one of three ways to respond to the boy about the train ticket.
- Play a short match with no timing requirement, sit after one pass, or walk straight to the step. All three paths lead to the same clue. The boy remembers what you did.
- The school corridor, classroom and courtyard have their own maps and checkpoints. The journal keeps the drawing, window-seat rule and wheel rhythm.

### What's new in v0.0.6

- Main clues unlock in story order. Older saves keep photographs collected early. You can still reach the school without completing optional encounters.
- You can delete individual saves from the title and pause menus. A confirmation protects each slot and its recovery backup.
- All six maps use the same illustrations and coordinates as the playable locations. The map changes with the street on both crossings.
- Elias reaches toward objects at two different heights. Rain drifts with the wind, ripples form where drops land and water gathers on the apartment window.
- On the first crossing, the apartment moves, the shop goes dark and ivy covers the car. The second crossing replaces the park with a building and reverses the rain.

### Returning features

- Wake up in first person and follow a familiar voice through the television static. English and Turkish dialogue connects the opening, notebook clues and conversations with the stranger and Mara.
- A short movement guide appears when you get out of bed. Open **Journal → How to play** at any time to see the controls again. The guide adds blue focus once you unlock it.
- Phone messages and dialogue choices sit near the bottom of the screen and resize to fit the text.
- Give the shop cat space to eat. In the park, help Mara with the bench or take the spare coupling to the tap. These encounters are optional.
- Look for footprints on the wet street and the light in the school window. Character scale, walking animations, reflections and footstep levels have been revised.
- Use one automatic checkpoint and five manual saves. Language, sound, display, reduced motion and map visibility share one settings screen.

## How to play

1. Approach the TV or cross the room. Read the notebook, open the bedside drawer, read the phone by the sofa and take the photograph from the coffee table. Get close to each object before clicking or pressing E.
2. Leave through the door on the right. In the hallway, check the noticeboard or take the stairs. The shop and the cat are optional.
3. Talk to the stranger at the shelter or the park gate. Meet Mara and touch the swing. If you agree to help with the plank or take the hose coupling, finish that task before touching the swing. You can also decline and go straight to the swing.
4. Use blue focus at the two points on the café glass, moving from left to right. Decide whether to answer the booth, wait or continue on foot.
5. Cross the underpass twice and compare the sign with its reflection. Watch the school window and enter through the lit front doors.
6. Open the last door on the right. Read the board, lift the paper by the window and talk to the boy. Return through the left door and meet him at the corridor window.
7. In the yard, approach the boy to play or inspect the marks on the low step. Copy the rhythm, then return through the door on the left. The preview ends at the upstairs bell.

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

Choose **Delete** beside a slot and confirm to remove that save and its recovery backup. Cancel is selected by default. Deleting the autosave disables Continue until the next checkpoint. The active session and the other slots remain intact.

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

The tests cover scene loading, keyboard and mouse interaction, blocked early clues, older saves, three phone routes, both crossings, blue focus, chapter completion, save deletion and recovery, audio cues and volume settings. They also check both languages, map coordinates, rain direction, reach poses, the timed guide, journal navigation and the size and placement of phone and choice panels.

## Project documentation

- [Technical architecture and save/audio systems](docs/PROJECT_ARCHITECTURE.md)
- [Turkish walkthrough, test results and proposed releases](docs/DEVELOPMENT_STATUS.md)
- [Story v2 scene mapping and acceptance tests in Turkish](docs/STORY_V2.md)
- [Visual assets and placement notes](docs/ART.md)

## License

Copyright © 2026 nihat1nci. The [Personal Play and Testing License](LICENSE) allows private, noncommercial play, study, testing and local modifications. You can send bug reports and proposed fixes to the maintainers. Redistribution, commercial use and reuse in other projects require prior written permission, subject to the exceptions in the license.

GitHub's public viewing and forking permissions remain in effect. [Godot Engine](https://godotengine.org/license/) and third-party materials retain their own terms.
