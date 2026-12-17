# HOW TO LIVE AGAIN - Technical Architecture

## Engine

- Engine: Godot 4.8-stable
- Language: GDScript
- Target: Windows PC
- Window: 1920 x 1080
- Render viewport: 960 x 540, scaled with nearest-neighbor filtering

## Core directories

- `scenes/`: reusable and location scenes
- `scripts/`: GDScript gameplay systems
- `tests/`: headless scene and gameplay flow checks
- `resources/`: future localization, themes, and data resources
- `assets/`: artwork, audio, and fonts
- `docs/`: production documentation
- `tests/`: headless validation scripts
- `build/`: local export output

## Foundation systems

- `GameManager`: scene flow and objective state
- `SaveSystem`: local JSON save data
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

Persistent saves store the same data and may be extended without changing scene APIs.
