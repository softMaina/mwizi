# Working on Mwizi in Godot

[README](../README.md) · [Traffic simulation](traffic.md) · [Android](android.md)

## Open the project

Use the standard Godot 4.7.2 editor. The scripts use GDScript and the Compatibility renderer. The six WAVs, shaders and mesh builders are included. There are no add-ons to install.

1. In Project Manager, choose **Import**, select the repository’s `project.godot` and open **Thika Rush**.
2. Let Godot import the audio and icon. The generated files live under `.godot/`. Keep the small `.import` and `.uid` files in Git.
3. Open [main.tscn](../main.tscn). The single Node2D is intentional. Press **F5** and use the **Remote** scene tree while the game runs to inspect the 3D nodes.
4. Press Space to start. Let the first phone come to you and press A for the next gap. Press P to freeze the simulation before inspecting a car.

The reference canvas is 720 × 1280. The desktop test window is 405 × 720. The HUD uses a fixed logical width and reads the viewport height each frame. Check the bottom hints on a tall screen after changing their coordinates.

## Trace a phone pickup

Set a breakpoint on `score+=1` in [game.gd](../game.gd) and start a fresh run. Inspect the debugger’s local variables when the first window reaches the runner.

- `row.slot` selects the passenger car in a four-car row. `row.items` describes the three runnable gaps. A value of 1 marks the target. After collection it becomes −1.
- `collect(row)` increments the phone count before looking up the streak multiplier. `score` counts phones, `loot` holds points at risk and `career.wallet` holds banked points.
- [highway.gd](../highway.gd) maps the row to its visible models, hides the collected phone and projects the next target onto the screen. [athlete.gd](../athlete.gd) animates the reaching arm and the phone in hand.
- The first grab raises heat. `announce()` sends the caption to [street_audio.gd](../street_audio.gd). The voice player uses the caption as a dictionary key. Change both places together when editing a line.

Resume with F12 or the debugger’s Continue button. Remove the breakpoint before a long run.

## Try a small change

To give players more time to react to a merge, find `m.signalling` in `update_positions()` and change the warning threshold from 21.2 to 23.2 metres. Leave the movement threshold at 15 metres. At a relative speed of 8 m/s, the indicator now comes on about a quarter of a second earlier.

Run the merge test below. Check both directions in the game too. The indicator should flash before the car starts moving, and a single swipe toward the marked window should still clear it. Restore 21.2 to return to the original timing.

## Where to edit

| Change | Start here |
| --- | --- |
| Sedan, hatchback, SUV and fastback body panels | [coachwork.gd](../coachwork.gd) |
| Matatus, passengers, tyres and indicators | [traffic.gd](../traffic.gd) |
| Clothing, hair and shoes | [runner_mesh.gd](../runner_mesh.gd) |
| Indexed meshes shared across models | [geometry.gd](../geometry.gd) |
| Pursuit bikes, patrol vehicle and boda | [pursuit.gd](../pursuit.gd) |
| Wet road and evening sky | [asphalt.gdshader](../asphalt.gdshader) and [nairobi.gdshader](../nairobi.gdshader) |
| Daily jobs, outfit costs and saved escapes | [career.gd](../career.gd) |

The save file is `user://record.cfg`. Use **Project → Open User Data Folder** to find it. Back it up before experimenting with save compatibility. Renaming the project can change the user data directory.

## Tests

From the repository root on macOS or Linux, run the suite with a temporary home directory so test runs leave your personal records alone.

```sh
./tools/test.sh
# Example for a macOS app bundle
GODOT="/Applications/Godot.app/Contents/MacOS/Godot" ./tools/test.sh
```

To run one script directly after importing the project, use the [Godot command line](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html).

```sh
godot --headless --import
godot --headless --script tests/merge.gd --quit-after 500
```

Each script prints a PASS line. The suite checks stop-and-go motion, merges, passenger windows, long runs, stride geometry, vehicle construction, police and banking, and audio state. Headless tests cannot judge how a mix sounds or how readable a prompt is. Play through the first exit with audio on before publishing a build.
