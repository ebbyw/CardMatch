# Card Match artwork

[1-bit Pixel Icons](https://nikoichu.itch.io/pixel-icons) by Nikoichu is available under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

The 16 × 16 PNGs in `Assets/Resources/Night` and `Godot/assets/night` are unmodified copies from the Make10 download of `1-bit_Pixel_Icons.zip` (SHA-256 `04c7b95d56b867731de1b82f6c7af88882d1282866a18fde63b13396bc616170`). Each engine applies color at runtime. The star marks card backs, the trophy counts wins, and the moon appears in the header and deck. The other 13 icons are the remaining pairs.

| Project file | Archive path |
|---|---|
| `backpack.png` | `Sprites/Travel_Backpack_Bag_School.png` |
| `bolt.png` | `Sprites/Software_Power_Electricity_Battery_Thunder_Lightning_Bolt_Zap.png` |
| `books.png` | `Sprites/Tools_Crafting_Books_Pile_Library_Reading.png` |
| `clock.png` | `Sprites/Software_Clock_Time_Wait_2.png` |
| `cloud.png` | `Sprites/Weather_Cloudy_Overcast.png` |
| `flag.png` | `Sprites/Sports_Racing_Start_Flag.png` |
| `flame.png` | `Sprites/Weather_Wildfire_Flame_Element_Hot_Burn.png` |
| `gamepad.png` | `Sprites/Controller_Gamepad.png` |
| `hourglass.png` | `Sprites/Software_Hourglass_Sand_Time_Wait_Middle.png` |
| `moon.png` | `Sprites/Weather_Moon_Night_Crescent_Darkness_Mode_Twilight_Big.png` |
| `music.png` | `Sprites/Media_Musical_Note_Beam.png` |
| `palette.png` | `Sprites/Tools_Crafting_Graphic_Design_Paint_Color_Palette.png` |
| `plant.png` | `Sprites/Tools_Crafting_Farming_Plant_Crop.png` |
| `star.png` | `Sprites/RPG_Stat_MP_Mana_Star.png` |
| `trees.png` | `Sprites/Map_Markers_Tree_Forest_Decidous_1.png` |
| `trophy.png` | `Sprites/Sports_Winner_Award_Cup_Achievement_Trophy.png` |

## Launcher icon

The mint moon and purple star cards use the same Nikoichu sprites, colors and shader as the board. [The launcher renderer](Tools/GodotQA/render_icon.gd) writes the Unity and Godot sizes and Android layers. Run it from the repository root with Godot 4.8 after importing the project. The old AppStoreIcon.xcf belongs to the retired playing-card design.
