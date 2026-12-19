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
- `exterior.gd` sets up the world, player, interactions and transitions outside the apartment. `childhood.gd` supplies the last three Chapter II scenes. `keepsake_ink.gd` draws translated paper clues and the photograph comparison.
- `conversation.gd` draws portraits and a speaker caption behind the existing HUD text and buttons. The HUD owns the queue, input and callbacks for both two- and three-option choices. The blur shader samples the scene only while the portraits are visible.
- `figure.gd`: directional character drawing, walk cycles and idle motion
- `atmosphere.gd` and `rain.gd`: shared light, glint and weather effects
- `night_ui.gd`: shared colors, system fonts and control styles

## Audio

The Sound autoload keeps the 48-second score *Three Seventeen* running across scenes and crossfades between two 12-second stereo rain loops. Pausing lowers the background mix. In Reflection, the rain recedes and the music comes forward. The player alternates left and right steps based on distance traveled, using wood in the apartment and wet pavement outside.

The title and pause menus share `audio_settings.gd`. Sliders control the Master, Music, Ambience and Effects buses. Closing the panel writes percentages to `user://htla_audio.cfg`. The story save remains independent.

All 22 WAV files are synthesized from oscillators, filtered noise and envelopes. Chapter II adds the bell, football kick, wheel rhythm, page turn, an unfinished piano phrase and a distant siren. To rebuild them, run `python tools/synthesize_audio.py` with Python 3 and NumPy from the repository root. Keep the committed import settings for the three looping tracks. Playing the game requires only the included assets and Godot.

## State model

The existing `GameManager` owns the event log and derives objectives from completed beats. `apply_event` checks dependencies, refuses duplicates and updates inventory, flags, abilities, memories and choices. `record` then updates the objective and saves. The journal reads the same event IDs and reveals the protagonist’s name only after the swing.

The apartment owns the opening and threshold. The exterior scene chooses the location from the checkpoint. All locations except the apartment and street share `chapter_painter.gd`. The street painter changes the same street for both underpass crossings. All areas instantiate the same player and HUD. The HUD looks up both languages in `story_text.gd`. Language and still mode live in `user://htla_story.cfg`.

`II01.PAPER` reveals the surname. An interruption before `II01.TICKET` restores the boy by the desk. The ticket response commits at the second bell. Only the first accepted pass awards `played_ball`. The match can end with a goal, a rest after the pass or no play. Each route allows `II02.WHEEL`. Returning to the corridor commits `II02.UPSTAIRS` after the boy's last line.

`class_model.gd` records each correctly placed piece independently. Both the classroom painting and the collision boundary use the restored piece count. A save between the third piece and the end of the teacher memory resumes the memory. Only the two street drawings unlock the library.

`II04.FRONT` keeps a copy of the map in the journal. The book and journal share the same map reader. `II04.PAGE` awards the melody fragment once, independently of `II04.RETURN`. The latter opens the rear door. Existing `II04.HOME` checkpoints can enter the kitchen through the same door.

`II05.WINDOW` grants green after the list. `II05.SHOOT` preserves the first connection across saves. `II05.LINK` opens the courtyard even without the optional breakfast note. `II06.STRIP` unlocks the racing memory without awarding the later keys or cups.

`II07.FACE` stores the scarf match. If the ticket conversation is interrupted, the cabinet resumes it. `II07.FIRST` and `II07.SECOND` commit separately on dismissal. Reopening the arcade resumes only the unread part. `II07.LIGHTS` ends Chapter II without granting red or setting an ending.

The map and the world share `world_art.gd`. The two temporary street states derive from `I06.PASS1` and `I06.PASS2` until `I06.SCHOOL`. This leaves the story's later loop counter unchanged.

## Save behavior

- An older save can retain an early photo. If it already contains the book but skipped the TV trigger, loading reconstructs that prerequisite. A park checkpoint without a stranger encounter falls back to the street.
- Slot deletion requires confirmation. It removes only the selected slot's temporary file, recovery backup and main file. Legacy migration archives remain separate and cannot be loaded by Continue.

- `user://htla_save.json` stores version 2 JSON. Allowed checkpoints are listed in `GameManager.PLACES`. The four locations added in v0.0.9 are kitchen, bedroom, balcony and arcade. A save cannot supply a scene path to load. The event sequence rebuilds rewards in order and ignores duplicates or steps without prerequisites.
- A write goes to `.tmp` first. After reading it back and validating it, the game moves the previous valid checkpoint to `.bak` and installs the new file. An invalid primary never replaces a valid backup.
- Continue falls back to the backup when the primary is missing or unreadable. If neither file is valid, Continue is disabled.
- Unversioned and version 1 saves are preserved in `.v1.bak` before upgrade. An old phone read implies the drawer and ticket. An old fragment restores blue focus. Old chapter completions resume at the school. Transient focus and modal locks reset on load.
- The autosave resumes at a location checkpoint. Five independent saves use `user://htla_save.slot1.json` through `user://htla_save.slot5.json`. Each one has a separate backup. Manual saves capture foot position, which is checked against scene bounds and obstacles on load. An unsafe position falls back to the entrance. Story progress resumes at the last committed event, including when saving during dialogue or a memory.
