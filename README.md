# Parametric storage box for Arduino Modulino and Nano R4 boards

A 3D-printable box with a snap-on lid, written in [OpenSCAD](https://openscad.org/). Change the list of boards and the box resizes itself.

![The printed box, open, with boards and cables, next to its lid with the Arduino logo](photo_printed_box.jpg)

By default it holds:

- 15 × Modulino Pixels (ABX00109)
- 5 × Nano R4 without headers (ABX00142)
- 20 × other thin Modulinos (up to 5.2 mm thick, so not Knob, Latch or Joystick)
- a compartment for 60 mm Qwiic cables, with two small walls that pinch the wires

Closed size: **107.5 × 146.4 × 31.5 mm**. Board sizes were measured from Arduino's official STEP files.

> **Status:** printed, as the photo shows. Printers differ, so print the two small test pieces first.

## Printing

| File | What it is | Filament | Time |
|---|---|---|---|
| `fit_test.stl` | Small box to test the board slots and the lid snap | 19 g | about 2 h |
| `cable_test.stl` | Cable compartment only, to test the grip | 16 g | about 1.5 h |
| `box.stl` | The box | 101 g | about 10 h |
| `lid.stl` | The lid, printed top face down | 44 g | about 4 h |

Estimates are for 0.2 mm layers, 3 perimeters and 15 % infill. No supports needed. Print the box and the lid from the same version of the files.

If something doesn't fit, change these values and export again:

| Problem | Parameter |
|---|---|
| Boards too tight or too loose in their slots | `slot_clear` |
| Lid too tight or too loose | `lid_gap` |
| Lid snaps too hard or too softly | `snap_bite` |
| Cables too loose or too tight | `pinch_gap` |

## Changing what it holds

Edit `cols` in `modulino_storage_box.scad`. Each inner list is one column, and each entry is `[type, how many]`:

```openscad
cols = [
    [["pixel", 15], ["nano", 5]],
    [["slim", 20]],
    [["bin", 11]],          // cable compartment, 11 mm wide
];
```

| Type | Fits |
|---|---|
| `pixel` | Modulino Pixels, and other Modulinos up to 4.6 mm thick |
| `slim` | Modulinos up to 5.2 mm thick |
| `tall` | Modulino Knob or Latch |
| `joy` | Modulino Joystick (makes the box about 1 mm taller) |
| `nano` | Nano R4 without headers |
| `bin` | Open compartment; the number is its width in mm |

## Exporting

Open the file in OpenSCAD, choose `part` in the Customizer, render (F6) and export. Or from a terminal:

```bash
openscad -D 'part="box"' -o box.stl modulino_storage_box.scad
openscad -D 'part="lid"' -o lid.stl modulino_storage_box.scad
```

`part` can be `assembly`, `box`, `lid`, `plate`, `fit_test` or `cable_test`.

## More pictures

![3D model of the open box with boards and cables](preview_open.png)

| Lid | Closed | Cut-away |
|---|---|---|
| ![Lid](preview_lid.png) | ![Closed box](preview_closed.png) | ![Cut-away](preview_cutaway.png) |

![Cable holder](preview_cable_holder.png)

## License

© 2026 [jcarolinares](https://github.com/jcarolinares). Licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/): you can use, share and change this design, also commercially, if you give credit and share your changes under the same license. The full text is in [LICENSE](LICENSE).

The license does not cover the Arduino name and logo, which are trademarks of Arduino. Set `logo = false` to print a plain lid.
