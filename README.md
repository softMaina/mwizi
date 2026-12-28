# Mwizi · Thika Road Rush

Four lanes of Nairobi traffic. Three gaps to run through. A choice at every exit.

Mwizi is a portrait 3D endless runner built in **Godot 4.7.2** with GDScript. Follow the marked passenger windows, watch for a matatu edging into your path and decide how long to keep the police on your tail. The road condenses the trip from Pangani to Thika into a 600 m loop.

<p align="center">
  <img src="docs/images/pangani.png" width="31%" alt="A phone marked at a passenger window in Pangani">
  <img src="docs/images/allsops.png" width="31%" alt="At Allsops, bank 395 points or run on at six times the base value">
  <img src="docs/images/ruiru.png" width="31%" alt="Two police bikes closing in during evening rain in Ruiru">
</p>

## Run it

Clone the repo, import `project.godot` in the [Godot editor](https://godotengine.org/download/archive/), then press **F5**. The editor lists the project as **Thika Rush**. The road, characters and vehicles appear when the game runs.

```sh
git clone https://github.com/softMaina/mwizi.git
cd mwizi
godot --headless --import
godot --path .
```

[Godot walkthrough](docs/godot.md) · [Android build](docs/android.md) · [How the traffic works](docs/traffic.md)

## Your first run

Stay in the middle for the first phone. As soon as you grab it, swipe left. The runner finishes passing the car before moving into the next gap. An amber indicator means a driver is about to cross a gap. Jump over barriers, dodge cars.

| Action | Touch | Keyboard |
| --- | --- | --- |
| Change gap | Swipe sideways | ← / → or A / D |
| Jump | Swipe up | ↑, W or Space |
| Pause or resume | Pause button | P or Esc |
| Bank and escape | Green button | B |
| Keep running | Yellow button | C or Space |

Only phones earn run points. Basic, Budget, Premium, Flagship and Gold phones pay **10, 25, 50, 100 and 500**. A streak of 3, 5 or 10 grabs raises the multiplier to 2×, 3× or 5×. Miss one and the streak resets.

At the first exit, 120 m in, you can bank the haul or double the value of future grabs. A ten-phone streak after one skipped exit makes a Gold phone worth **5,000 points**. Get caught and the whole unbanked haul goes with it.

The red bar under the stars shows how close the police are. Clean grabs buy space. At five stars, two bikes follow you and drivers merge more often. Listen for *“Weh, chunga gari!”* when someone cuts across.

Daily jobs, crew unlocks and the top ten escapes live on the device. The game runs offline.

## Development

Run the eight gameplay tests on macOS or Linux with `./tools/test.sh`. Set `GODOT` to the executable path if Godot is outside your PATH.

The [traffic notes](docs/traffic.md) explain why a lane can stop for seconds without the next queue driving into it. The [Godot guide](docs/godot.md) follows one pickup from the simulation to the camera and audio mix.
