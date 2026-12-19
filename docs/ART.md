# Visual assets for the story v2 prototype

## Source and use

The background illustrations and sprite sheets were generated for HOW TO LIVE AGAIN with OpenAI's built-in ImageGen tool. They are included in the playable prototype. Review asset provenance and disclosure requirements before a commercial release.

| File | Source pixels | Godot placement |
| --- | --- | --- |
| `assets/art/menu.png` | 1672 × 941 | Title background at 960 × 540 logical units |
| `assets/art/room.png` | 1671 × 941 | Original apartment painting, retained for reference |
| `assets/art/interior.png` | 1670 × 941 | Source of the collectible photograph on the coffee table |
| `assets/art/dresser.png` | 1670 × 942 | Apartment with a straight dresser, desk calendar and clear tabletop at 1280 × 720 world units. Also used for the 160 × 90 map. |
| `assets/art/wake.png` | 1182 × 1330 | Two first-person views stacked vertically, from the ceiling to the bedside |
| `assets/art/garden.png` | 1672 × 941 | Park with the cart, tea, bench, tap and swing at 960 × 540 |
| `assets/art/passage.png` | 1870 × 841 | Alternate street with footprints and stairs revealed in blue focus |
| `assets/art/tabby.png` | 1254 × 1254 | Six walking poses, two lowered poses and a bowl |
| `assets/art/atlas.png` | 1536 × 1024 | Previous map atlas, retained for reference. All six maps now use the world paintings. |
| `assets/art/reach.png` | 1536 × 1024 | Four side-facing poses per row, chest height above and waist height below. Mirror for the left side. |
| `assets/art/overgrown.png` | 1254 × 1254 | The same sedan years later. Open door above, closed below. |
| `assets/art/crossing.png` | 1870 × 841 | First crossing, with the apartment beside the shelter, an overgrown wall and the darkened market. |
| `assets/art/lost.png` | 1870 × 841 | Second crossing, with the park replaced by a brick building. The stair reveal only covers the eastern end. |
| `assets/art/street.png` | 1870 × 841 | Original street illustration retained for reference |
| `assets/art/market_open.png` | 1870 × 841 | Street with an open shop entrance at 1600 × 720 world units. Blue focus changes only the eastern passage. |
| `assets/art/chapter_one.png` | 1672 × 941 | Hallway, shop, park and school in four regions |
| `assets/art/memories.png` | 1672 × 941 | Swing, shoelaces, café and napkin in four regions |
| `assets/art/people_and_car.png` | 1254 × 1254 | Two car states, Mara and a grey cat with transparent backgrounds |
| `assets/art/elias.png` | 1254 × 1254 | Standing views, frontal and rear strides, washstand portrait |
| `assets/art/elias_walk.png` | 1536 × 1024 | Eight side-facing steps, mirrored for leftward motion |
| `assets/art/encounters.png` | 1536 × 1024 | Stranger and umbrella, child and wooden train |
| [portraits.png](../assets/art/portraits.png) | 1254 × 1254 | Elias, Mara, the stranger and young Elias. Two busts share the dialogue stage in `conversation.gd`. |
| [school_days.png](../assets/art/school_days.png) | 1672 × 941 | The corridor, classroom and courtyard share their regions with the minimap. The fourth cell is the station close-up. |
| [window_seat.png](../assets/art/window_seat.png) | 1672 × 941 | Train drawing on the pupil’s paper. Godot adds the text and signature in the selected language. |
| [schoolboy.png](../assets/art/schoolboy.png) | 1254 × 1254 | The child holding his train, waiting for a pass, sitting down and a separate ball. |
| [corridor_boy.png](../assets/art/corridor_boy.png) | 1254 × 1254 | Two relaxed poses at the corridor window. He holds the ball before the game and leaves it in the yard afterwards. Both poses turn towards the player. |
| [school_wing.png](../assets/art/school_wing.png) | 1671 × 941 | Restored floor, library, childhood street and the teacher's memory. |
| [school_echoes.png](../assets/art/school_echoes.png) | 1670 × 941 | Missing floor and the open rear door. The map shares the world drawing code. |
| [class_memory.png](../assets/art/class_memory.png) | 1182 × 1330 | Photograph and tabletop model. Godot prints the localized text on the cup before mirroring the photo. |
| [class_pieces.png](../assets/art/class_pieces.png) | 1254 × 1254 | Window, teacher's desk, back desk with plant and the model by the threshold. |
| [paper_routes.png](../assets/art/paper_routes.png) | 1672 × 941 | Two street drawings and both sides of the map. Godot draws the two signatures and three waves. |
| [childhood.png](../assets/art/childhood.png) | 1672 × 941 | Kitchen, bedroom and balcony before interaction. |
| [childhood_open.png](../assets/art/childhood_open.png) | 1672 × 941 | Recovered note, open window, connected vines and gate. |
| [piano_room.png](../assets/art/piano_room.png) | 1672 × 941 | Four arcade states share the same framing. The seated characters are painted into their seats. |
| [arcade_cast.png](../assets/art/arcade_cast.png) | 1254 × 1254 | Upper row supplies Noah and Nora's conversation portraits. |
| [small_things.png](../assets/art/small_things.png) | 1671 × 941 | Breakfast note, childhood list, forked shoot and hospital window. |
| [friday.png](../assets/art/friday.png) | 1672 × 941 | Piano, racing memory, restored photo and Friday tickets. |
| [keepsakes.png](../assets/art/keepsakes.png) | 1672 × 941 | Piano bench, blank strip, damaged photo shared with the Prologue and ticket. Godot draws the four symbols and localized platform details. |
| [football.png](../assets/art/football.png) | 1254 × 1254 | Backswing and contact for each player. The planted boots stay anchored while the ball follows its own arc. |

The title illustration depicts the protagonist. In playable scenes, `scripts/figure.gd` selects transparent regions from the character sheets. Godot draws the phone, ripples, cat tracks and school window animation. The child and toy sit behind the original painted window frame. System fonts are resolved at runtime. No third-party font files are bundled.

## Registration and motion

The washstand footprint starts at (360, 165). The illustrated clock sits at (514, 57). The objective appears over the window to keep the clock and kitchen visible. The note has its own hit area on the tile above the plates, with a separate keyboard approach at the counter.

Each location has a world-space height in `figure.gd`. The player's 18 × 24 contact rectangle stays at floor level. Distance traveled drives both the walk cycle and alternating footstep sounds. The car uses a separate depth layer so the roof occludes passing feet on the far sidewalk.

The first-person opening uses two illustrations. After the second view the apartment camera pulls back from the bed to show the entire room. Skipping the opening or enabling reduced motion bypasses camera travel. Obstacles use the furniture footprints, and interaction areas extend to the floor in front of them. The street camera scrolls horizontally. The top edge of the sidewalk starts at world y = 472.

All locations draw light falloff from a shared radial gradient. Rain uses one drawing node with depth-dependent speed, drift and impact rings. Still mode freezes rain and omits reach animation. Blue focus reveals footprints and an illuminated stairwell. The saved chapter flag restores the lit windows on Continue.

When replacing a painting, check the corresponding painter, collision rectangles and interaction areas together. Run the progression test and inspect the details in a rendered window.
