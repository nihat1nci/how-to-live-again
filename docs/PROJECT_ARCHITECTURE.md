# HOW TO LIVE AGAIN - Technical Architecture

## Engine

- Engine: Godot 4.8-stable
- Language: GDScript
- Target: Windows PC
- Rendering: 2D pixel-art, nearest-neighbor filtering

## Core directories

- `scenes/`: reusable and location scenes
- `scripts/`: GDScript gameplay systems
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

## State model

The current milestone uses a small in-memory state dictionary owned by `GameManager`:

- `phone_read`
- `photograph_seen`
- `objective`

Persistent saves store the same data and may be extended without changing scene APIs.
