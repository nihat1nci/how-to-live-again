# HOW TO LIVE AGAIN - Technical Architecture

## Engine

- Engine: Godot 4.8-stable
- Language: GDScript
- Target: Windows PC
- Window: 1280 x 720 by default, resizable
- Render viewport: 960 x 540, scaled with nearest-neighbor filtering

## Core directories

- `scenes/`: reusable and location scenes
- `scripts/`: GDScript gameplay systems
- `tests/`: headless scene and gameplay flow checks
- `resources/`: future localization, themes, and data resources
- `assets/`: artwork, audio, and fonts
- `docs/`: production documentation
- `build/`: local export output

## Foundation systems

- `GameManager`: scene flow and objective state
- `SaveSystem`: local JSON save data
- `DisplayManager`: window sizing and fullscreen controls
- `player.gd`: CharacterBody2D movement and interaction detection
- `interactable.gd`: reusable Area2D interaction node
- `apartment.gd`: opening sequence and exit puzzle
- `exterior.gd`: Chapter I exploration and narrative beats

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
