// ============================================================================
//  Round insert for an existing circular box  -  parametric, no supports
//
//  Holds, standing upright:  15x Modulino Pixels (ABX00109)
//                             1x UNO Q           (ABX00162)
//                            20x other thin Modulinos (up to 5.2 mm thick, so
//                                not Knob, Latch or Joystick)
//                            + two pockets for the ~60 mm Qwiic cables
//  Also: an Arduino logo, 1.5 mm thick, to glue on the outside of the box lid.
//
//  Keep modulino_storage_box.scad in the same folder: the logo comes from it.
//
//  (c) 2026 jcarolinares, CC BY-SA 4.0 (the Arduino logo is not covered)
//  https://github.com/jcarolinares/arduino_modulino_parametric_box
// ============================================================================
use <modulino_storage_box.scad>

/* [What to show / export] */
part = "assembly"; // [assembly, insert, logo, size_gauge, slot_test, uno_test]
// Mock-up boards, cables and box (preview only)
show_boards = true;
show_box = true;

/* [Your box: vertical walls, measured from photos] */
// Inside diameter
box_d = 130.7;
// Only used for the preview
box_depth = 50;

/* [Insert size] */
// Outside diameter of the insert. Leave 1 to 2 mm of play in the box
insert_d = 129;
wall = 1.6;
floor_t = 1.6;
// Bevel at the bottom edge, for boxes with a rounded inside corner
bottom_bevel = 1.5;

/* [Slots] */
// Height of the rails that hold the boards
rail_h = 25;
// Gap at each side of a board
side_clear = 0.4;
// Extra slot width on top of the PCB thickness
slot_clear = 0.5;
// Free space in front of the tallest component
front_clear = 0.6;
// Extra distance between boards, to get your fingers in
finger_gap = 0.9;
fin_t = 1.2;
// How far the rails reach in, behind and in front of a board. The front one is
// short because a small component sits 1.95 mm from the edge of most Modulinos
back_reach = 5;
front_reach = 1.8;
// Wall between the rows
sep = 1.6;

/* [UNO Q] */
// Free space between the UNO Q and the boards in front of it
uno_clear = 1.0;
// Extra slot width on top of its 1 mm PCB
uno_slot_clear = 0.5;
uno_side_clear = 0.5;

/* [Cables] */
cable_len = 60;
bin_h = 36;

/* [Lift tabs] */
tab_h = 45;
tab_w = 22;
tab_t = 2.4;

/* [Logo] */
logo_w = 60;
logo_t = 1.5;

/* [Hidden] */
$fn = 180;
eps = 0.01;
pcb_t = 1.64;

//                 width  height  thickness (PCB back -> tallest component)
function T(n) =
    n == "pixel" ? [25.36, 41.00, 4.59] :
    n == "slim"  ? [25.36, 41.00, 5.22] :
    assert(false, str("unknown slot type: ", n));

// One list per row, each entry = [type, how many]
rows = [
    [["slim", 11]],
    [["slim", 9], ["pixel", 3]],
    [["pixel", 12]],
];

// UNO Q, from its STEP file: width, height, PCB thickness, front parts (above the PCB)
uno = [68.58, 53.34, 1.0, 8.5];
uno_back = 5.0;     // depth of the connectors on the back
uno_back_x = 25.8;  // and how far they reach from the middle of the board
uno_seat = 0.6;     // floor left under the board, which stands in a groove

// ---------------------------------------------------------------------------
//  Derived sizes
slot_w = pcb_t + slot_clear;
row_w  = 25.36 + 2 * side_clear;
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
function pitch(n) = fin_t + T(n)[2] + front_clear + finger_gap;
function row_len(r) = sum([for (g = r) g[1] * pitch(g[0])]);
function row_x(i) = (i - (len(rows) - 1) / 2) * (row_w + sep);
function grp_y(r, g) = rows_end - row_len(r) + sum([for (k = [0:1:g - 1]) r[k][1] * pitch(r[k][0])]);
function chord(r, x) = 2 * sqrt(max(0, r * r - x * x));

r_in  = insert_d / 2 - wall;
rails_top = floor_t + rail_h;
half_w = len(rows) * row_w / 2 + (len(rows) - 1) * sep / 2;   // outer edge of the rows
bin_x  = half_w + sep;                                        // cable pockets start here
bin_w  = sqrt(r_in * r_in - pow(cable_len / 2, 2)) - bin_x;   // width where the plugs lie

// The UNO Q stands across the end of the rows, as close to the wall as its corners
// allow, facing the other boards. uno_y = outer side of its slot
uno_half = uno[0] / 2 + uno_side_clear;
uno_slot = uno[2] + uno_slot_clear;
// (second value: the connectors on its back, 5 mm deep, must clear the curved wall)
uno_y    = min(sqrt(r_in * r_in - uno_half * uno_half) - 0.1,
               sqrt(r_in * r_in - pow(uno_back_x + uno_side_clear, 2)) - uno_back - 0.3);
rows_end = uno_y - uno_slot - uno[3] - uno_clear;

for (i = [0:len(rows) - 1]) {
    room = rows_end + chord(r_in, abs(row_x(i)) + row_w / 2) / 2;
    echo(ROW = i, needs = row_len(rows[i]), room = room);
    assert(row_len(rows[i]) <= room, str("row ", i, " is too long for this diameter"));
}
echo(UNO_Q_TOP = uno_seat + uno[1], UNO_Y = uno_y, ROWS_END = rows_end);
echo(CABLE_POCKET_WIDTH_AT_PLUGS = bin_w);
assert(bin_w >= 5, "no room for the cables: remove some boards or use a bigger diameter");
assert(insert_d < box_d, "the insert is wider than the box");

// ---------------------------------------------------------------------------
//  Rails of one row, seen from above. Boards face +Y
module rails_2d(r) {
    for (g = [0:len(r) - 1]) {
        n = r[g][0]; p = pitch(n);
        pad = (row_w - T(n)[0]) / 2 - side_clear;       // narrow boards: thicker rails
        translate([0, grp_y(r, g)]) for (i = [0:r[g][1] - 1], m = [0, 1])
            translate([0, i * p]) mirror([m, 0]) translate([-row_w / 2 - eps, 0]) {
                square([pad + back_reach + eps, fin_t]);
                translate([0, fin_t - eps]) square([pad + eps, slot_w + 2 * eps]);
                translate([0, fin_t + slot_w]) square([pad + front_reach + eps, p - fin_t - slot_w + eps]);
            }
    }
}

// Extrude with a narrower top, so the boards find their slot
module lead_in(h) {
    linear_extrude(h - 2.4) children();
    for (k = [1:4]) translate([0, 0, h - 2.4 + (k - 1) * 0.6 - eps])
        linear_extrude(0.6 + eps) offset(delta = -0.07 * k) children();
}

// Straight cylinder with a small bevel at the bottom, and the same as an open cup
module body(h, inset = 0) rotate_extrude() let (R = insert_d / 2 - inset)
    polygon([[0, 0], [R - bottom_bevel, 0], [R, bottom_bevel], [R, h], [0, h]]);
module shell(h, t = wall) difference() {
    body(h);
    translate([0, 0, floor_t]) cylinder(r = insert_d / 2 - t, h = h);
}

// The two rails that hold the UNO Q by its short sides. They stay clear of its parts:
// the right-hand side has connectors from 11 mm up, so the front rail there is short
module uno_rails() {
    y_in = uno_y - uno_slot;
    for (m = [0, 1]) mirror([m, 0, 0]) {
        translate([uno_half, y_in - 2, 0]) cube([30, 30, rails_top]);       // side
        translate([uno_half - 5, uno_y, 0]) cube([10, 30, rails_top]);      // behind
    }
    translate([-uno_half - 1, y_in - 2, 0]) cube([1 + 4, 2, rails_top]);    // front, left
    translate([uno_half - 2.7, y_in - 2, 0]) cube([1 + 2.7, 2, uno_seat + 10]);   // front, right
}

module insert() difference() {
    insert_solid();
    translate([-uno_half, uno_y - uno_slot, uno_seat]) cube([2 * uno_half, uno_slot, 100]);
}

module insert_solid() {
    shell(rails_top);
    // everything inside the wall
    intersection() {
        body(tab_h, wall / 2);
        union() {
            for (i = [0:len(rows) - 1]) translate([row_x(i), 0, floor_t - eps])
                lead_in(rail_h + eps) rails_2d(rows[i]);
            for (i = [0:1:len(rows) - 2])
                translate([row_x(i) + row_w / 2 - eps, -100, 0])
                    cube([sep + 2 * eps, 100 + rows_end, rails_top - 1]);
            for (m = [0, 1]) mirror([m, 0, 0])
                translate([half_w - eps, -100, 0]) cube([sep + eps, 200, bin_h]);
            uno_rails();
        }
    }
    // higher outer wall around the cables
    intersection() {
        shell(bin_h);
        for (m = [0, 1]) mirror([m, 0, 0]) translate([half_w, -100, 0]) cube([100, 200, 100]);
    }
    // two tabs with a finger hole, to lift the insert out of the box
    difference() {
        intersection() {
            shell(tab_h, tab_t);
            translate([0, 0, tab_h - tab_w / 2]) rotate([90, 0, 0]) linear_extrude(200, center = true) {
                circle(d = tab_w);
                translate([-tab_w / 2, -tab_h]) square([tab_w, tab_h]);
            }
        }
        translate([0, 0, tab_h - tab_w / 2]) rotate([90, 0, 0]) cylinder(d = tab_w - 8, h = 200, center = true);
    }
}

// ---------------------------------------------------------------------------
//  Logo to glue on the lid: three loose pieces, printed in their final position
module logo() linear_extrude(logo_t) scale(logo_w / 100) arduino_logo();

// Stepped bar to measure the box. Printed wide side down; turn it over and push it into
// the box, narrow side first, across the middle. Each 2 mm step is 1 mm longer:
// the longest step that goes in is the inside diameter
gauge_d = [132, 131, 130, 129, 128];
module size_gauge() for (k = [0:len(gauge_d) - 1]) translate([0, 0, 2 * k - (k > 0 ? eps : 0)])
    linear_extrude(2 + (k > 0 ? eps : 0)) intersection() {
        circle(d = gauge_d[k]);
        square([200, 10], center = true);
    }

// Two slots, to check that your boards slide in
module slot_test() {
    r = [["pixel", 1], ["slim", 1]]; L = row_len(r);
    y0 = rows_end - L;
    translate([-row_w / 2 - 2, y0, 0]) cube([row_w + 4, L + fin_t, floor_t]);
    for (m = [0, 1]) mirror([m, 0, 0]) translate([row_w / 2 - eps, y0, 0]) cube([2 + eps, L + fin_t, rails_top - 1]);
    translate([0, 0, floor_t - eps]) lead_in(rail_h + eps) rails_2d(r);
}

// ---------------------------------------------------------------------------
//  Preview only
module board(n) {
    w = T(n)[0];
    color("#00979d") translate([-w / 2, 0, 0]) cube([w, pcb_t, 41]);
    color("#eee") for (z = [0.54, 35.51]) translate([-3, pcb_t, z]) cube([6, 2.95, 4.95]);
    if (n == "pixel") color("white") for (i = [0:7]) translate([-1, pcb_t, 7.95 + 3.3 * i]) cube([2, 0.9, 2]);
    if (n == "slim") color("#333") translate([-6, pcb_t, 14.5]) cube([12, 3, 12]);
}
// UNO Q, front towards -Y, USB-C on the left
module uno_board() translate([-uno[0] / 2, 0, 0]) rotate([90, 0, 0]) {
    color("#1b5e8a") linear_extrude(1) difference() {
        square([68.58, 53.34]);
        translate([66.04, -1]) square([3, 5]);
        translate([66.04, 39.5]) square([3, 15]);
    }
    color("#222") { translate([17.29, 49.56, 1]) cube([47.73, 2.5, 8.5]); translate([26.42, 1.3, 1]) cube([38.7, 2.5, 8.5]);
        for (x = [10.18, 57.04]) translate([x, 7.43, -5]) cube([3, 38.5, 5]); }
    color("silver") { translate([-0.52, 33.39, 1]) cube([7.89, 8.94, 3]); translate([5.45, 5.86, 1]) cube([12, 16, 2]); }
    color("#444") { translate([12.15, 41.92, 1]) cube([12.7, 5, 3.5]); translate([27.05, 36.88, 1]) cube([14.5, 10, 1]);
        translate([28.11, 23.77, 1]) cube([12.4, 12, 1]); translate([62.44, 24.15, 1]) cube([5, 7.6, 3]); translate([63.81, 11.36, 1]) cube([4.25, 6, 3]); }
}
// A loose pile of cables
module cables() for (layer = [0:9], k = [0:1]) translate([k * 5.5 - 0.5, 0, layer * 3.1]) {
    half = cable_len / 2 - k * 4;
    for (m = [0, 1]) mirror([0, m, 0]) color("white") translate([-2.5, half - 4, 0]) cube([5, 4, 3]);
    for (j = [0:3]) color(["#222", "#c22", "#28c", "#dc2"][j])
        translate([(j - 1.5) * 1.1, half - 3, 1.5]) rotate([90, 0, 0]) cylinder(d = 0.95, h = 2 * half - 6, $fn = 6);
}
module contents() for (i = [0:len(rows) - 1], g = [0:len(rows[i]) - 1]) {
    r = rows[i]; n = r[g][0];
    for (k = [0:r[g][1] - 1]) {
        pos = [row_x(i), grp_y(r, g) + k * pitch(n) + fin_t, floor_t];
        echo(SLOT = [i, n, pos[0], pos[1], pos[2]]);
        if ($preview && show_boards) translate(pos + [0, slot_clear / 2, 0]) board(n);
    }
}

module uno_place() translate([0, uno_y - uno_slot_clear / 2, uno_seat]) uno_board();
if (part == "assembly") {
    color("#f2f2f2") insert();
    contents();
    if ($preview && show_boards) uno_place();
    if ($preview && show_boards) for (m = [0, 1]) mirror([m, 0, 0])
        translate([bin_x + 3.2, 0, floor_t]) cables();
    if ($preview && show_box) color("#333", 0.35) translate([0, 0, -2]) difference() {
        cylinder(d = box_d + 4, h = box_depth + 2);
        translate([0, 0, 2]) cylinder(d = box_d, h = box_depth + eps);
    }
}
if (part == "insert") insert();
if (part == "logo") logo();
if (part == "size_gauge") size_gauge();
if (part == "slot_test") slot_test();
// Only the end of the insert with the UNO Q slot
if (part == "uno_test") intersection() {
    insert();
    translate([-50, uno_y - uno_slot - 4, 0]) cube([100, 100, rails_top - 0.01]);
}
