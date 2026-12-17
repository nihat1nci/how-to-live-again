# HOW TO LIVE AGAIN - Technical Architecture

## Engine

- Engine: Godot 4.8-stable
- Language: GDScript
- Target: Windows PC
- Window: 1280 x 720 by default, resizable
- Design viewport: 960 x 540, fixed 16:9 composition with canvas item scaling

## Core directories

- `scenes/`: reusable and location scenes
- `scripts/`: GDScript gameplay systems
- `tests/`: headless scene and gameplay flow checks
- `resources/`: future localization, themes, and data resources
- `assets/art/`: scene backgrounds and import settings
- `assets/audio/` contains the WAV files and their Godot import settings.
- `docs/`: production documentation
- `build/`: local export output

## Foundation systems

- `GameManager`: scene flow and objective state
- `SaveSystem`: local JSON save data
- `DisplayManager`: window sizing and fullscreen controls
- `Sound` manages music, weather, one-shot sounds and volume preferences.
- `player.gd`: CharacterBody2D movement and interaction detection
- `interactable.gd`: reusable Area2D interaction node
- `apartment.gd`: opening sequence and exit puzzle
- `exterior.gd`: Chapter I exploration and narrative beats
- `figure.gd`: directional character drawing, walk cycles and idle motion
- `atmosphere.gd` and `rain.gd`: shared light, glint and weather effects
- `night_ui.gd`: shared colors, system fonts and control styles

## Audio

The Sound autoload keeps the 48-second score *Three Seventeen* running across scenes and crossfades between two 12-second stereo rain loops. Pausing lowers the background mix. In Reflection, the rain recedes and the music comes forward. The player alternates left and right steps based on distance traveled, using wood in the apartment and wet pavement outside.

The title and pause menus share `audio_settings.gd`. Sliders control the Master, Music, Ambience and Effects buses. Closing the panel writes percentages to `user://htla_audio.cfg`. The story save remains independent.

All 13 WAV files are synthesized from oscillators, filtered noise and envelopes. To rebuild them, run `python tools/synthesize_audio.py` with Python 3 and NumPy from the repository root. Keep the committed import settings for the three looping tracks. Playing the game requires only the included assets and Godot.

## State model

The current milestone uses a small in-memory state model owned by `GameManager`:

- `phone_read`
- `photograph_seen`
- `objective`
- Chapter I memory, reflection, NPC, and companion flags

The apartment scene owns the fullscreen fade layer on both new and continued games. Its right wall remains solid when unlocked. Interacting with the door triggers the scene change.

The city derives the objective from progress on entry and after each discovery. Chapter completion takes priority, followed by the memory fragment, the stranger encounter and finally the initial bus stop objective.

## Save behavior

- `user://htla_save.json` stores version 1 JSON with the scene path, objective and boolean story flags. Only the apartment and exterior are valid destinations.
- A write goes to `.tmp` first. After reading it back and validating it, the game moves the previous valid checkpoint to `.bak` and installs the new file. An invalid primary never replaces a valid backup.
- Continue falls back to the backup when the primary is missing or unreadable. If neither file is valid, Continue is disabled.
- Unversioned saves remain readable. Early saves without a scene path resume in the apartment. The two clues determine the door state, and the memory fragment unlocks Reflection. Active Reflection resets on load.
- Players resume at the scene entrance. Exact position and mid-dialogue progress are not saved.
