# Parametric storage box for Arduino Modulino and Nano R4 boards

A 3D-printable box with a snap-on lid, written in [OpenSCAD](https://openscad.org/). Change the list of boards and the box resizes itself.

![Open box with boards and cables](preview_open.png)

By default it holds:

- 15 × Modulino Pixels (ABX00109)
- 5 × Nano R4 without headers (ABX00142)
- 20 × other thin Modulinos (up to 5.2 mm thick, so not Knob, Latch or Joystick)
- a compartment for 60 mm Qwiic cables, with two small walls that pinch the wires

Closed size: **107.5 × 146.4 × 31.5 mm**. Board sizes were measured from Arduino's official STEP files.

> **Status:** checked in CAD and in a slicer, but not printed yet. Print the two small test pieces first.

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

| Lid | Closed | Cut-away |
|---|---|---|
| ![Lid](preview_lid.png) | ![Closed box](preview_closed.png) | ![Cut-away](preview_cutaway.png) |

![Cable holder](preview_cable_holder.png)

## Round insert for an existing circular box

`round_insert.scad` is a second design: a round holder that drops into a circular box you already have, so it needs no lid. Everything stands upright:

- 15 × Modulino Pixels (ABX00109)
- 20 × other thin Modulinos (up to 5.2 mm thick, so not Knob, Latch or Joystick)
- 1 × UNO Q (ABX00162), across one end, facing the other boards with the USB-C connector on its left
- two open compartments for 60 mm Qwiic cables

Two tabs with finger holes lift it out.

![Round insert inside the box](round_preview_in_box.png)

| Without the box | Empty | Logo |
|---|---|---|
| ![Insert with boards](round_preview_boards.png) | ![Empty insert](round_preview_empty.png) | ![Logo](round_preview_logo.png) |

The insert is a straight cylinder, 129 mm wide and 45 mm tall, for a box with vertical walls and an inside diameter of about 130.7 mm.

> **Check your lid first.** The UNO Q reaches 54 mm above the floor of the box. The box is about 50 mm deep, so the board sticks out about 4 mm above the rim. The lid only closes if it has that much room inside.

![Side view: the UNO Q is higher than the rim](round_preview_side.png)

> **Status:** not printed yet. The box was measured from photos: about 130.7 mm inside and 50 mm deep. Print the size gauge first to check the diameter.

| File | What it is | Filament | Time |
|---|---|---|---|
| `round_size_gauge.stl` | Stepped bar, 128 to 132 mm in steps of 1 mm | 8 g | about 35 min |
| `round_uno_q_test.stl` | Only the end with the UNO Q slot | 9 g | about 1 h |
| `round_slot_test.stl` | Two slots: Pixels and thin Modulino | 5 g | about 50 min |
| `round_insert.stl` | The insert | 103 g | about 13 h |
| `round_logo.stl` | Arduino logo to glue on the lid, 60 mm wide, 1.5 mm thick, three loose pieces | 2 g | about 10 min |

- **Size:** turn the gauge over and push it into the box, narrow side first, across the middle. The longest step that goes in is the inside diameter. The insert needs at least 130 mm. For another size, set `insert_d` 1 to 2 mm below what you measure. The file stops with a message when a row of boards no longer fits.
- **Finger space:** `finger_gap` is the extra distance between boards.
- **Logo:** the + and - are small, so use a brim if they come loose while printing. Change `logo_w` for the width and `logo_t` for the thickness.

## License

© 2026 [jcarolinares](https://github.com/jcarolinares). Licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/): you can use, share and change this design, also commercially, if you give credit and share your changes under the same license. The full text is in [LICENSE](LICENSE).

The license does not cover the Arduino name and logo, which are trademarks of Arduino. Set `logo = false` to print a plain lid.
