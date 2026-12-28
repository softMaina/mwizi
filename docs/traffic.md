# Four lanes, three gaps

[Godot guide](godot.md) · [Source](../queue_motion.gd)

A row has four car positions. The runner moves along the three lane lines between them. In the diagram the passenger in car C is holding the target phone on the left side.

```text
car slot        0         1         2         3
               [A]       [B]     *[C]       [D]
gap index            0         1         2
runner lane         -1         0        +1
                               ↑
```

The leftmost gap has index 0 but the runner calls it lane −1. Convert with `index = lane + 1`. The physical distance between adjacent gaps is 3.5 m.

## Making a queue stop

[queue_motion.gd](../queue_motion.gd) defines the reference motion in a twelve-second cycle.

| Reference time | Motion |
| --- | --- |
| 0–5 s | Stationary with brake lights on |
| 5–7 s | Accelerate to 2.4 m/s |
| 7–10 s | Creep forward at 2.4 m/s |
| 10–12 s | Brake to a stop |

The car covers 12 m per reference cycle, averaging 1 m/s. Each lane gets a shuffled phase and its own real cycle length between 6.3 and 7.65 seconds. The five-second stop therefore lasts roughly 2.6–3.2 seconds in play.

The row already advances at the mean traffic speed relative to the runner. `deviation()` adds the difference between the curved travel profile and that straight line. Subtracting time removes the mean motion, adding 2.5 centres the offset, and multiplying by the lane period divided by 12 scales the distance with the clock. The offset repeats each cycle. A faster clock changes when a lane stops without letting it gain ground forever.

## Making a driver cut across

[game.gd](../game.gd) reserves the origin and destination when it creates a merge. One slot stays vacant. The moving vehicle changes its lateral position with `smoothstep`, and the phone sits one swipe away from the previous target. [highway.gd](../highway.gd) reads that same position for the model, indicator and camera.

The collision test uses the moving car’s actual position. If the visible car and the hit disagree, compare `row.merge.x` with the car node’s local X before changing collision tolerances.

[congestion.gd](../tests/congestion.gd) samples 4,800 frames and checks speed, spacing and simultaneous moving and stopped traffic. [merge.gd](../tests/merge.gd) checks left and right merges, both with and without an evasive swipe.
