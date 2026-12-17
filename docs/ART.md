# Visual assets for the story v2 prototype

## Source and use

The background illustrations and the three additional sprite sheets were generated for HOW TO LIVE AGAIN with OpenAI's built-in ImageGen tool. They are included in the playable prototype. Review asset provenance and disclosure requirements before a commercial release.

| File | Source pixels | Godot placement |
| --- | --- | --- |
| `assets/art/menu.png` | 1672 × 941 | Title background at 960 × 540 logical units |
| `assets/art/room.png` | 1671 × 941 | Apartment at 1280 × 720 world units |
| `assets/art/street.png` | 1870 × 841 | Scrolling street at 1600 × 720 world units |
| `assets/art/chapter_one.png` | 1672 × 941 | Hallway, shop, park and school in four regions |
| `assets/art/memories.png` | 1672 × 941 | Swing, shoelaces, café and napkin in four regions |
| `assets/art/people_and_car.png` | 1254 × 1254 | Two car states, Mara and a grey cat with transparent backgrounds |

The title illustration depicts the protagonist. In playable scenes, the character and stranger are independent pixel figures assembled from palette maps in `scripts/figure.gd`. Godot draws the traces, digital clock, phone, ripples and school window animation. The new sheets are sampled by region, leaving all three earlier paintings in place. System fonts are resolved at runtime. No third-party font files are bundled.

## Registration and motion

For v0.0.4, ImageGen moved the mirror and faucet from the open floor to a tiled washstand on the back wall. Its collision footprint starts at (360, 165). The clock sits to its right at (532, 126). The apartment objective appears on the right to leave both visible.

The figure scales from the feet by 1.75 in the apartment and 1.4 on the street. The stranger uses the street scale. The player's 18 × 24 contact rectangle stays at floor level.

The apartment camera shows the entire room. Obstacles use the furniture footprints, and interaction areas extend to the floor in front of them. The street camera scrolls horizontally. The top edge of the sidewalk starts at world y = 472.

Both locations draw light falloff from a shared radial gradient. Rain uses a single drawing node with two depths and pavement ripples. Reflection reveals footprints and an illuminated stairwell. The saved chapter flag restores the lit windows on Continue.

When replacing a painting, check the corresponding painter, collision rectangles and interaction areas together. Run the progression test and inspect the details in a rendered window.
