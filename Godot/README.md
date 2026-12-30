# Card Match on Godot 4.8

Double-click [preview.command](../Tools/GodotQA/preview.command) on this Mac, or import [project.godot](project.godot) into Godot 4.8 Standard and press **F5**. The launcher imports assets before starting. Set `GODOT` to override the executable path.

Match all 14 pairs on the 4 × 7 board to earn a win. **New Game** cancels pending flips and reshuffles the deck. A repeated tap on a revealed card is ignored. Like Unity, only the win total survives a restart.

## Test from the repository root

```sh
godot=/Applications/Godot.app/Contents/MacOS/Godot
"$godot" --headless --path Godot --import
"$godot" --headless --path Godot --script tests/run.gd
```

The scene test takes about 8 seconds. It clicks the cards, checks mismatches and input locks, restarts mid-flip, solves the board and reloads a disposable win file. Omit `--headless` on the second command to watch it. Create `Godot/build/` first to keep a windowed capture in `build/one-match.png`, `build/mid-game.png` and `build/victory.png`.

## Android QA

With 4.8 export templates, a configured Android SDK, JDK and debug keystore, run from the repository root.

```sh
mkdir -p Godot/build
"$godot" --headless --path Godot --export-debug "Android QA"
```

The debug APK uses `com.MagicPotionStudios.CardMatch.qa` and can coexist with the Play app. The stock APK template uses minimum API 24 and target 36. Unity remains the release pipeline. For a future production switch, use a Gradle bundle with minimum API 26, the original application ID, the correct signing setup and a fresh Play version code.

[Wins](core/wins.gd) reads the current Android package's Unity PlayerPrefs and stores the imported total separately from Godot wins in `user://wins.cfg`. It leaves Unity preferences untouched. A missing or unavailable baseline is retried at startup. Verify an in-place update with a same-package, same-signer Unity test install before switching production.

## Source assets

The 14 pictures, star and trophy use [Nikoichu’s CC0 icons](../ASSET_CREDITS.md). The card shader draws the borders and tints each picture. The launcher icon uses the same shader and sprites. The Kenney Future Narrow font and both WAVs come from the Unity Assets directory. The Godot project runs independently of Unity and Make10.
