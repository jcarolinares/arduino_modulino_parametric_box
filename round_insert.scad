// ============================================================================
//  Round insert for an existing circular box  -  parametric, no supports
//
//  Holds, standing upright:  15x Modulino Pixels (ABX00109)
//                             5x Nano R4         (ABX00142, no headers)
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
part = "assembly"; // [assembly, insert, logo, logo_pieces, ring_gauge, slot_test]
// Mock-up boards, cables and box (preview only)
show_boards = true;
show_box = true;

/* [Your box, estimated from photos: only used for the preview and the checks] */
box_d_floor = 124;
box_d_rim = 130.6;
box_depth = 49;

/* [Insert size] */
// Outer diameter at the bottom. Must be smaller than the flat floor of the box
d_bottom = 121;
// Outer diameter at the top of the lift tabs (the box gets wider towards the rim)
d_top = 127;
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
fin_t = 1.2;
// How far the rails reach in, behind and in front of a board. The front one is
// short because a small component sits 1.95 mm from the edge of most Modulinos
back_reach = 5;
front_reach = 1.8;
// Wall between the rows
sep = 1.6;

/* [Cables] */
cable_len = 60;
bin_h = 36;
// Distance between the two pinch walls: smaller = tighter grip on the wires
pinch_gap = 2.0;
pinch_len = 25;
pinch_t = 1.6;

/* [Lift tabs] */
tab_h = 45;
tab_w = 22;
tab_t = 2.4;

/* [Logo] */
logo_w = 90;
// Total thickness
logo_t = 1.5;
// Backing that joins the + and - to the rest (part of the total thickness)
logo_back = 0.6;

/* [Hidden] */
$fn = 180;
eps = 0.01;
pcb_t = 1.64;

//                 width  height  thickness (PCB back -> tallest component)
function T(n) =
    n == "pixel" ? [25.36, 41.00, 4.59] :
    n == "slim"  ? [25.36, 41.00, 5.22] :
    n == "nano"  ? [17.78, 44.29, 4.81] :      // height includes the USB connector
    assert(false, str("unknown slot type: ", n));

// One list per row, each entry = [type, how many]
rows = [
    [["slim", 12]],
    [["slim", 8], ["pixel", 7]],
    [["pixel", 8], ["nano", 5]],
];

// ---------------------------------------------------------------------------
//  Derived sizes
slot_w = pcb_t + slot_clear;
row_w  = 25.36 + 2 * side_clear;
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
function pitch(n) = fin_t + T(n)[2] + front_clear;
function row_len(r) = sum([for (g = r) g[1] * pitch(g[0])]);
function row_x(i) = (i - (len(rows) - 1) / 2) * (row_w + sep);
function grp_y(r, g) = -row_len(r) / 2 + sum([for (k = [0:1:g - 1]) r[k][1] * pitch(r[k][0])]);
function r_out(z) = (d_bottom + (d_top - d_bottom) * z / tab_h) / 2;
function chord(r, x) = 2 * sqrt(max(0, r * r - x * x));

r_in  = d_bottom / 2 - wall;
rails_top = floor_t + rail_h;
half_w = len(rows) * row_w / 2 + (len(rows) - 1) * sep / 2;   // outer edge of the rows
bin_x  = half_w + sep;                                        // cable pockets start here
bin_w  = sqrt(r_in * r_in - pow(cable_len / 2, 2)) - bin_x;   // width where the plugs lie

for (i = [0:len(rows) - 1]) {
    room = chord(r_in, abs(row_x(i)) + row_w / 2);
    echo(ROW = i, needs = row_len(rows[i]), room = room);
    assert(row_len(rows[i]) <= room, str("row ", i, " is too long for this diameter"));
}
echo(CABLE_POCKET_WIDTH_AT_PLUGS = bin_w);
assert(bin_w >= 5, "no room for the cables: remove some boards or use a bigger diameter");
assert(d_bottom < box_d_floor && r_out(tab_h) * 2 < box_d_floor + (box_d_rim - box_d_floor) * tab_h / box_depth,
       "the insert is wider than the box");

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

// Solid of revolution that follows the inside of the box, up to height h
module body(h, inset = 0) rotate_extrude()
    polygon([[0, 0], [r_out(0) - bottom_bevel - inset, 0], [r_out(bottom_bevel) - inset, bottom_bevel],
             [r_out(h) - inset, h], [0, h]]);
module shell(h, t = wall) difference() {
    body(h);
    translate([0, 0, floor_t]) rotate_extrude()
        polygon([[0, 0], [r_out(floor_t) - t, 0], [r_out(h + 1) - t, h + 1 - floor_t], [0, h + 1 - floor_t]]);
}

module pinch_walls(h) for (m = [0, 1])
    translate([0, pinch_len / 2, -eps]) mirror([m, 0, 0]) rotate([90, 0, 0]) linear_extrude(pinch_len)
        polygon([[pinch_gap / 2, 0], [pinch_gap / 2 + pinch_t, 0], [pinch_gap / 2 + pinch_t, h],
                 [pinch_gap / 2 + pinch_t / 2, h], [pinch_gap / 2, h - 1.5]]);

module insert() {
    shell(rails_top);
    // everything inside the wall
    intersection() {
        body(tab_h, wall / 2);
        union() {
            for (i = [0:len(rows) - 1]) translate([row_x(i), 0, floor_t - eps])
                lead_in(rail_h + eps) rails_2d(rows[i]);
            for (i = [0:1:len(rows) - 2])
                translate([row_x(i) + row_w / 2 - eps, -100, 0]) cube([sep + 2 * eps, 200, rails_top - 1]);
            for (m = [0, 1]) mirror([m, 0, 0]) {
                translate([half_w - eps, -100, 0]) cube([sep + eps, 200, bin_h]);
                translate([bin_x + bin_w / 2, 0, floor_t]) pinch_walls(bin_h - floor_t);
                // ribs that brace the two pinch walls
                difference() {
                    translate([half_w, -pinch_t / 2, 0]) cube([100, pinch_t, bin_h - 1]);
                    translate([bin_x + bin_w / 2 - pinch_gap / 2 - pinch_t / 2, -5, floor_t])
                        cube([pinch_gap + pinch_t, 10, 100]);
                }
            }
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
//  Logo to glue on the lid. Printed face up: change the filament at logo_back
//  to get a two-colour logo
module logo_2d() scale(logo_w / 100) arduino_logo();
module logo_fill() {                    // fills the two loops, stays inside the outline
    scale(logo_w / 100) for (s = [-1, 1]) hull() {
        translate([25.4 * s, 0]) circle(r = 19);
        translate([3 * s, 0]) circle(r = 1);
    }
}
module logo(back = logo_back) {
    linear_extrude(logo_t) logo_2d();
    if (back > 0) linear_extrude(back) logo_fill();
}

// Four loose rings, 1 to 4 notches: find the largest one that lies flat on the
// floor of your box, and keep d_bottom at or below it
gauge_d = [118, 121, 124, 127];
module ring_gauge() for (k = [0:3]) difference() {
    cylinder(d = gauge_d[k], h = 3);
    translate([0, 0, -1]) cylinder(d = gauge_d[k] - 1.8, h = 5);
    for (j = [0:k]) rotate(j * 8) translate([gauge_d[k] / 2, 0, 3]) cube([6, 4, 2.4], center = true);
}

// Three slots, to check that your boards slide in
module slot_test() {
    r = [["pixel", 1], ["slim", 1], ["nano", 1]]; L = row_len(r);
    translate([-row_w / 2 - 2, -L / 2, 0]) cube([row_w + 4, L + fin_t, floor_t]);
    for (m = [0, 1]) mirror([m, 0, 0]) translate([row_w / 2 - eps, -L / 2, 0]) cube([2 + eps, L + fin_t, rails_top - 1]);
    translate([0, 0, floor_t - eps]) lead_in(rail_h + eps) rails_2d(r);
}

// ---------------------------------------------------------------------------
//  Preview only
module board(n) {
    w = T(n)[0];
    color(n == "nano" ? "#1b5e8a" : "#00979d") translate([-w / 2, 0, 0]) cube([w, pcb_t, n == "nano" ? 43.18 : 41]);
    if (n == "nano") {
        color("silver") translate([-4.77, 1.2, 37.49]) cube([9.54, 3.6, 6.8]);
        color("#333") translate([-5, pcb_t, 11]) cube([10, 1.65, 10]);
    } else {
        color("#eee") for (z = [0.54, 35.51]) translate([-3, pcb_t, z]) cube([6, 2.95, 4.95]);
        if (n == "pixel") color("white") for (i = [0:7]) translate([-1, pcb_t, 7.95 + 3.3 * i]) cube([2, 0.9, 2]);
        if (n == "slim") color("#333") translate([-6, pcb_t, 14.5]) cube([12, 3, 12]);
    }
}
module cables() {
    module seg(a, b) hull() for (q = [a, b]) translate(q) sphere(d = 0.95, $fn = 6);
    half = cable_len / 2;
    for (layer = [0:9], m = [0, 1]) translate([0, 0, layer * 3.1]) mirror([0, m, 0]) {
        color("white") translate([-2.5, half - 4, 0]) cube([5, 4, 3]);
        for (j = [0:3]) color(["#222", "#c22", "#28c", "#dc2"][j]) {
            mid = [((j % 2) - 0.5) * 0.98, 0, 0.8 + floor(j / 2) * 1.1];
            seg(mid, mid + [0, pinch_len / 2, 0]);
            seg(mid + [0, pinch_len / 2, 0], [j - 1.5, half - 4, 1.5]);
        }
    }
}
module contents() for (i = [0:len(rows) - 1], g = [0:len(rows[i]) - 1]) {
    r = rows[i]; n = r[g][0];
    for (k = [0:r[g][1] - 1]) {
        pos = [row_x(i), grp_y(r, g) + k * pitch(n) + fin_t, floor_t];
        echo(SLOT = [i, n, pos[0], pos[1], pos[2]]);
        if ($preview && show_boards) translate(pos + [0, slot_clear / 2, 0]) board(n);
    }
}

if (part == "assembly") {
    color("#f2f2f2") insert();
    contents();
    if ($preview && show_boards) for (m = [0, 1]) mirror([m, 0, 0])
        translate([bin_x + bin_w / 2, 0, floor_t]) cables();
    if ($preview && show_box) color("#333", 0.35) translate([0, 0, -2]) difference() {
        cylinder(d1 = box_d_floor + 4, d2 = box_d_rim + 4, h = box_depth + 2);
        translate([0, 0, 2]) cylinder(d1 = box_d_floor, d2 = box_d_rim, h = box_depth + eps);
    }
}
if (part == "insert") insert();
if (part == "logo") logo();
if (part == "logo_pieces") logo(0);
if (part == "ring_gauge") ring_gauge();
if (part == "slot_test") slot_test();
