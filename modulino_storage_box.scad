// ============================================================================
//  Modulino + Nano R4 storage box  -  parametric, prints without supports
//
//  Default capacity:  15x Modulino Pixels (ABX00109)
//                      5x Nano R4         (ABX00142, no headers)
//                     20x other thin Modulinos (up to 5.2 mm thick, so not
//                          Knob, Latch or Joystick: see the "cols" list)
//                      + a compartment for the ~60 mm Qwiic cables
//  Lid: engraved Arduino logo.
//
//  Boards stand on their long edge, like cards in a file. Only the two ends of
//  each board are touched, where no Modulino has components.
//  Board sizes were measured from Arduino's official STEP files. Units: mm.
//
//  (c) 2026 jcarolinares, CC BY-SA 4.0 (the Arduino logo is not covered)
//  https://github.com/jcarolinares/arduino_modulino_parametric_box
// ============================================================================

/* [What to show / export] */
part = "assembly"; // [assembly, box, lid, plate, fit_test, cable_test]
// Mock-up boards (preview only, never export with this on)
show_boards = true;
// Lift the lid in the assembly view
lid_lift = 45; // [0:1:80]

/* [Fit] */
// Gap at each end of a board
side_clear = 0.5;
// Extra slot width on top of the PCB thickness
slot_clear = 0.5;
// Free space in front of the tallest component
front_clear = 0.6;
// Gap between the box lip and the lid (raise it if the lid is too tight)
lid_gap = 0.2;
// How far the snap ridge bites into the lid
snap_bite = 0.25;

/* [Walls] */
wall = 3.0;
divider = 1.6;
floor_t = 2.0;
lid_t = 2.0;
fin_t = 1.2;
corner_r = 4;

/* [Slots] */
// How far the fins reach in from the column wall (max 5.9: the joystick cap
// starts 5.9 mm from the end of its board)
comb_w = 5.6;
// Boards sit this far above the floor (the joystick cap hangs 1.1 below its PCB)
seat = 1.5;
// Fin height, measured from the seat of a Modulino
fin_h = 18;

/* [Cables] */
// Cable length including plugs
cable_len = 60;
// Distance between the two pinch walls: smaller = tighter grip on the wires
pinch_gap = 2.0;
// Pinch wall length and thickness
pinch_len = 25;
pinch_t = 1.6;

/* [Lid] */
lip_h = 5;
logo = true;
logo_w = 80;
logo_depth = 0.6;

/* [Hidden] */
$fn = 48;
eps = 0.01;
pcb_t = 1.64;

// ---------------------------------------------------------------------------
//  Slot types
//  front = PCB back face -> tallest component,  back = parts behind the PCB
//  nose  = height at the board's lower corners that is free of components
//               length  height  front  back  nose  overhang
function T(n) =
    n == "pixel" ? [41.00, 25.36,  4.59, 0,    7.0, 0]     :
    n == "slim"  ? [41.00, 25.36,  5.22, 0,    7.0, 0]   :
    n == "tall"  ? [41.00, 25.36, 21.13, 2.29, 7.0, 0] :
    n == "joy"   ? [41.00, 25.36, 34.86, 2.29, 7.0, 0]   :
    n == "nano"  ? [43.18, 17.78,  4.81, 0,    2.2, 1.11]    :
    assert(false, str("unknown slot type: ", n));

// ---------------------------------------------------------------------------
//  Layout: one list per column, each entry = [type, how many], back to front.
//  Every Modulino slot also takes any thinner Modulino. For thicker ones, swap
//  some "slim" slots for "tall" (Knob, Latch) or "joy" (Joystick), for example
//  [["slim", 7], ["tall", 2], ["joy", 1]]. The box resizes itself.
cols = [
    [["pixel", 15], ["nano", 5]],
    [["slim", 20]],
    [["bin", 11]],          // cables, piled in height: ["bin", width]
                            // 11 = two 5 mm cable plugs side by side
];
test_cols = [[["pixel", 2], ["nano", 1]]];
cable_test_cols = [[["bin", 11, cable_len + 6]]];   // third value = minimum length

// ---------------------------------------------------------------------------
//  Derived sizes
ref_h  = 25.36;            // tallest PCB: all board tops line up with it
has_joy = len([for (c = cols) for (g = c) if (g[0] == "joy") 1]) > 0;
top_h  = has_joy ? 26.42 : ref_h;   // highest point above the seat (the joystick cap
                                    // sticks out 1.1 mm above its PCB)
slot_w = pcb_t + slot_clear;

function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
function lead(n)     = max(fin_t, T(n)[3] + 0.3);             // fin, room for back parts
function pitch(n)    = lead(n) + T(n)[2] + front_clear;
function env(n)      = T(n)[0] + T(n)[5] + 2 * side_clear;    // slot length
function lift(n)     = ref_h - T(n)[1];                       // short boards sit higher
function is_bin(c)    = c[0][0] == "bin";
function count(c)    = sum([for (g = c) g[1]]);
function need(c)     = is_bin(c) ? (is_undef(c[0][2]) ? 0 : c[0][2]) : sum([for (g = c) g[1] * pitch(g[0])]);
function depth(C)    = max([for (c = C) need(c)]);
function col_w(c)    = is_bin(c) ? c[0][1] : max([for (g = c) env(g[0])]);
function col_x(C, i) = wall + sum([for (k = [0:1:i - 1]) col_w(C[k]) + divider]);
function slack(C, c) = (depth(C) - need(c)) / count(c);       // spread over the slots
function grp_y(C, c, g) =
    sum([for (k = [0:1:g - 1]) c[k][1] * (pitch(c[k][0]) + slack(C, c))]);
function out_x(C) = 2 * wall + sum([for (c = C) col_w(c)]) + divider * (len(C) - 1);
function out_y(C) = 2 * wall + depth(C);

lip_top = floor_t + seat + fin_h + 1;
seam_z  = lip_top - lip_h;
ceil_z  = floor_t + seat + top_h + 0.6;   // boards can move 0.6 up before the lid stops them
lip_t   = (wall - lid_gap) / 2;
snap_z  = seam_z + lip_h * 0.55;

assert(comb_w <= 5.9, "comb_w would hit the joystick cap");
assert(lip_t >= 0.8, "wall is too thin for the lid lip");

// ---------------------------------------------------------------------------
module rrect(x, y, r, inset = 0) {
    translate([inset, inset]) offset(max(r - inset, 0.5)) offset(-max(r - inset, 0.5))
        square([x - 2 * inset, y - 2 * inset]);
}

// Extrude a side view drawn in (Y, Z) by w along X
module along_x(w) { rotate([90, 0, 90]) linear_extrude(w) children(); }

// Side view of one group of slots: seat, fins behind each board, nose in front
module comb_profile(n, cnt, p) {
    s = seat + lift(n);
    ld = lead(n);
    top = seat + fin_h;
    nose_t = min(3, p - ld - slot_w);
    ch = min(0.8, T(n)[4] / 3);
    translate([0, -eps]) square([cnt * p, s + eps]);
    for (i = [0:cnt - 1]) translate([i * p, 0]) {
        polygon([[0, 0], [ld, 0], [ld, top - 2.5], [ld / 2 + 0.35, top],
                 [ld / 2 - 0.35, top], [0, top - 2.5]]);
        // slim slots: the nose is solid up to the next fin; tall slots: 3 mm rib
        x0 = ld + slot_w;
        x1 = (p - x0 < 6) ? p : x0 + nose_t;
        polygon([[x0, 0], [x1 + eps, 0], [x1 + eps, s + T(n)[4]],
                 [x0 + ch, s + T(n)[4]], [x0, s + T(n)[4] - ch]]);
    }
}

module combs(C) {
    for (ci = [0:len(C) - 1]) if (!is_bin(C[ci])) {
        c = C[ci]; w = col_w(c);
        for (g = [0:len(c) - 1]) {
            n = c[g][0]; cnt = c[g][1];
            p = pitch(n) + slack(C, c);
            pad = (w - env(n)) / 2;
            translate([col_x(C, ci), wall + grp_y(C, c, g), floor_t])
                for (m = [0, 1]) translate([m * w, 0, 0]) mirror([m, 0, 0]) {
                    translate([-eps, 0, 0]) along_x(comb_w + pad + eps) comb_profile(n, cnt, p);
                    // boards shorter than the column: fill the difference
                    if (pad > eps)
                        translate([-eps, 0, -eps]) cube([pad + eps, cnt * p, seat + fin_h - 2.5]);
                }
        }
    }
}

// Two small walls in the middle of each cable stack, parallel to the long walls.
// The wires are pushed down between them; the plugs stay outside, at both ends.
function cable_rows(len_y) = max(1, floor(len_y / (cable_len + 4)));
module pinch_walls(w, len_y) {
    rows = cable_rows(len_y);
    h = ceil_z - 0.6 - floor_t;
    g = pinch_gap / 2;
    for (k = [0:rows - 1], m = [0, 1])
        translate([w / 2, (k + 0.5) * len_y / rows + pinch_len / 2, -eps]) mirror([m, 0, 0])
            rotate([90, 0, 0]) linear_extrude(pinch_len)
                polygon([[g, 0], [g + pinch_t, 0], [g + pinch_t, h],
                         [g + pinch_t / 2, h], [g, h - 1.5]]);   // bevel guides the wires in
}

// Ridge along a wall, centred on the origin, pointing to -Y
module ridge(len, h, d) {
    rotate([90, 0, 90]) translate([0, 0, -len / 2]) linear_extrude(len)
        polygon([[0.3, -h / 2], [0, -h / 2], [-d, 0], [0, h / 2], [0.3, h / 2]]);
}
module on_four_sides(X, Y, inset) {
    translate([X / 2, inset]) children();
    translate([X / 2, Y - inset]) rotate(180) children();
    translate([inset, Y / 2]) rotate(-90) children();
    translate([X - inset, Y / 2]) rotate(90) children();
}
function snap_len(X, Y) = min(25, min(X, Y) * 0.4);

module box(C = cols) {
    X = out_x(C); Y = out_y(C); L = snap_len(X, Y);
    lip_in = wall - lip_t;      // outer face of the lip
    difference() {
        union() {
            linear_extrude(seam_z) rrect(X, Y, corner_r);
            linear_extrude(lip_top) rrect(X, Y, corner_r, lip_in);
        }
        for (i = [0:len(C) - 1])
            translate([col_x(C, i), wall, floor_t]) cube([col_w(C[i]), depth(C), 100]);
        // thumb scoops under the lid edge, front and back
        for (m = [0, 1]) translate([X / 2, m * Y]) mirror([0, m, 0])
            translate([-L / 2, 0, 0]) along_x(L)
                polygon([[-1, seam_z - 9], [0, seam_z - 9], [lip_in - 0.2, seam_z - 1],
                         [lip_in - 0.2, seam_z + eps], [-1, seam_z + eps]]);
    }
    combs(C);
    for (i = [0:len(C) - 1]) if (is_bin(C[i]))
        translate([col_x(C, i), wall, floor_t]) pinch_walls(col_w(C[i]), depth(C));
    // taller divider next to a bin, so cables cannot slide over the boards
    for (i = [1:1:len(C) - 1]) if (is_bin(C[i]) || is_bin(C[i - 1]))
        translate([col_x(C, i) - divider, wall + 0.5, floor_t - eps])
            cube([divider, depth(C) - 1, ceil_z - 0.6 - floor_t]);
    translate([0, 0, snap_z]) on_four_sides(X, Y, lip_in)
        ridge(L, 1.4, lid_gap + snap_bite);
}

module lid(C = cols, with_logo = logo) {
    X = out_x(C); Y = out_y(C); L = snap_len(X, Y);
    skirt_in = wall - lip_t - lid_gap;
    difference() {
        translate([0, 0, seam_z]) linear_extrude(ceil_z + lid_t - seam_z) rrect(X, Y, corner_r);
        translate([0, 0, seam_z - 1]) linear_extrude(lip_top + 0.4 - seam_z + 1)
            rrect(X, Y, corner_r, skirt_in);
        translate([wall, wall, seam_z]) cube([X - 2 * wall, Y - 2 * wall, ceil_z - seam_z]);
        translate([0, 0, snap_z]) on_four_sides(X, Y, skirt_in)
            ridge(L + 1, 1.8, snap_bite + 0.1);
        if (with_logo) lid_logo(X, Y);
    }
}

module lid_logo(X, Y)
    translate([X / 2, Y / 2, ceil_z + lid_t - logo_depth]) linear_extrude(logo_depth + 1)
        scale(logo_w / 100) arduino_logo();

// ---------------------------------------------------------------------------
//  Simple board mock-ups, preview only
module board(n) {
    t = T(n);
    color(n == "nano" ? "#1b5e8a" : "#00979d") cube([t[0], pcb_t, t[1]]);
    if (n == "nano") {
        color("silver") translate([-1.11, 1.2, 4.12]) cube([6.8, 3.6, 9.54]);
        color("#333") translate([21.95, pcb_t, 3.87]) cube([10, 1.65, 10]);
        color("#eee") translate([37.8, pcb_t, 5.87]) cube([4.95, 2.95, 6]);
    } else {
        color("#eee") for (x = [0.54, 35.51]) translate([x, pcb_t, 9.68]) cube([4.95, 2.95, 6]);
        if (n == "pixel") color("white") for (i = [0:7])
            translate([7.95 + 3.3 * i, pcb_t, 11.68]) cube([2, 0.9, 2]);
        if (n == "slim") color("#333") translate([14.5, pcb_t, 6.68]) cube([12, 3, 12]);
        if (n == "tall") color("#444") {
            translate([14.5, pcb_t, 6.83]) cube([12, 11.5, 11.7]);
            translate([20.5, pcb_t, 12.68]) rotate([-90, 0, 0]) cylinder(d = 6, h = 19.5);
        }
        if (n == "joy") color("#444") {
            translate([12, pcb_t, 4]) cube([18, 13, 17]);
            translate([21.4, 14.5, 12.67]) rotate([-90, 0, 0]) cylinder(d1 = 27.5, d2 = 20, h = 20.3);
        }
    }
}

// A pile of cables between the pinch walls, preview only
module cables(w, len_y) {
    across = floor(w / 5); rows = cable_rows(len_y); half = cable_len / 2;
    module seg(a, b) hull() for (q = [a, b]) translate(q) sphere(d = 0.95, $fn = 6);
    for (row = [0:rows - 1], layer = [0:5], k = [0:across - 1])
        translate([w / 2, (row + 0.5) * len_y / rows, layer * 3.1]) for (m = [0, 1]) mirror([0, m, 0]) {
            xc = (k + 0.5 - across / 2) * w / across;
            color("white") translate([xc - 2.5, half - 4, 0]) cube([5, 4, 3]);
            for (j = [0:3]) color(["#222", "#c22", "#28c", "#dc2"][j]) {
                n = k * 4 + j;
                mid = [((n % 2) - 0.5) * 0.98, 0, 0.5 + floor(n / 2) * 0.8];
                seg(mid, mid + [0, pinch_len / 2, 0]);
                seg(mid + [0, pinch_len / 2, 0], [xc + (j - 1.5), half - 4, 1.5]);
            }
        }
}

module all_slots(C) {
    for (ci = [0:len(C) - 1]) if (is_bin(C[ci])) {
        if (show_boards && $preview) translate([col_x(C, ci), wall, floor_t]) cables(C[ci][0][1], depth(C));
    } else for (g = [0:len(C[ci]) - 1]) {
        c = C[ci]; n = c[g][0]; p = pitch(n) + slack(C, c);
        for (i = [0:c[g][1] - 1]) {
            pos = [col_x(C, ci) + (col_w(c) - env(n)) / 2 + side_clear + T(n)[5],
                   wall + grp_y(C, c, g) + i * p + lead(n), floor_t + seat + lift(n)];
            echo(SLOT = [ci, n, pos[0], pos[1], pos[2]]);
            translate(pos) translate([0, slot_clear / 2, 0]) if (show_boards && $preview) board(n);
        }
    }
}

module lid_for_printing(C = cols, with_logo = logo)
    translate([0, out_y(C), ceil_z + lid_t]) rotate([180, 0, 0]) lid(C, with_logo);

// ---------------------------------------------------------------------------
echo(OUTER = [out_x(cols), out_y(cols), ceil_z + lid_t], SEAM = seam_z, LIP_TOP = lip_top);

if (part == "assembly") {
    color("#f2f2f2") box();
    all_slots(cols);
    translate([0, 0, lid_lift]) {
        color("#e07b39") lid();
        // tint the engraving so it is easy to see (preview only)
        if (logo && $preview) color("#fff") intersection() {
            lid_logo(out_x(cols), out_y(cols));
            translate([0, 0, ceil_z]) cube([out_x(cols), out_y(cols), lid_t - logo_depth + 0.05]);
        }
    }
}
if (part == "box") box();
if (part == "lid") lid_for_printing();
if (part == "plate") {
    box();
    translate([out_x(cols) + 8, 0, 0]) lid_for_printing();
}
if (part == "fit_test") {
    box(test_cols);
    translate([0, out_y(test_cols) + 6, 0]) lid_for_printing(test_cols, false);
}
if (part == "cable_test") {
    box(cable_test_cols);
    all_slots(cable_test_cols);
}

// ---------------------------------------------------------------------------
//  Arduino symbol, traced from the official SVG: 100 wide, centred on the origin
module arduino_logo() polygon(
  points = [
    [27.39,-23.68],[29.37,-23.44],[31.29,-23.06],[33.15,-22.54],[34.95,-21.89],[36.68,-21.1],[38.34,-20.19],
    [39.91,-19.17],[41.39,-18.03],[42.78,-16.79],[44.07,-15.45],[45.24,-14.02],[46.31,-12.51],[47.25,-10.91],
    [48.06,-9.24],[48.74,-7.5],[49.28,-5.71],[49.68,-3.85],[49.92,-1.95],[50,-0],[49.92,1.94],
    [49.68,3.85],[49.28,5.7],[48.74,7.5],[48.06,9.24],[47.25,10.91],[46.3,12.5],[45.24,14.02],
    [44.06,15.45],[42.78,16.79],[41.39,18.03],[39.91,19.17],[38.33,20.19],[36.68,21.1],[34.95,21.89],
    [33.14,22.54],[31.28,23.06],[29.36,23.44],[27.38,23.68],[25.37,23.76],[25.18,23.75],[24.99,23.75],
    [24.8,23.75],[24.61,23.75],[24.42,23.74],[24.23,23.73],[24.04,23.72],[23.85,23.71],[23.67,23.7],
    [23.48,23.69],[23.29,23.68],[23.1,23.66],[22.91,23.64],[22.72,23.63],[22.53,23.61],[22.34,23.59],
    [22.15,23.56],[21.96,23.54],[21.77,23.51],[21.58,23.49],[20.02,23.22],[18.52,22.86],[17.06,22.43],
    [15.66,21.92],[14.31,21.34],[13.01,20.7],[11.76,20.01],[10.56,19.26],[9.42,18.47],[8.32,17.65],
    [7.27,16.79],[6.27,15.9],[5.32,14.99],[4.41,14.07],[3.56,13.14],[2.76,12.21],[2,11.28],
    [1.29,10.36],[0.62,9.45],[0.01,8.57],[-0.61,9.45],[-1.28,10.36],[-1.99,11.28],[-2.75,12.21],
    [-3.56,13.14],[-4.41,14.07],[-5.31,14.99],[-6.26,15.9],[-7.27,16.79],[-8.31,17.65],[-9.41,18.47],
    [-10.56,19.26],[-11.76,20.01],[-13.01,20.7],[-14.31,21.34],[-15.66,21.92],[-17.06,22.43],[-18.51,22.86],
    [-20.02,23.22],[-21.57,23.49],[-21.76,23.51],[-21.95,23.54],[-22.14,23.56],[-22.33,23.59],[-22.52,23.61],
    [-22.71,23.63],[-22.9,23.64],[-23.09,23.66],[-23.28,23.68],[-23.47,23.69],[-23.66,23.7],[-23.85,23.71],
    [-24.04,23.72],[-24.23,23.73],[-24.42,23.74],[-24.61,23.75],[-24.8,23.75],[-24.99,23.75],[-25.18,23.75],
    [-25.36,23.76],[-27.38,23.68],[-29.36,23.44],[-31.28,23.06],[-33.14,22.54],[-34.95,21.89],[-36.68,21.1],
    [-38.33,20.19],[-39.91,19.17],[-41.39,18.03],[-42.78,16.79],[-44.06,15.45],[-45.24,14.02],[-46.3,12.5],
    [-47.25,10.91],[-48.06,9.24],[-48.74,7.5],[-49.28,5.7],[-49.68,3.85],[-49.92,1.94],[-50,-0],
    [-49.92,-1.95],[-49.68,-3.85],[-49.28,-5.71],[-48.74,-7.5],[-48.06,-9.24],[-47.25,-10.91],[-46.31,-12.51],
    [-45.24,-14.02],[-44.06,-15.45],[-42.78,-16.79],[-41.39,-18.03],[-39.91,-19.17],[-38.34,-20.19],[-36.68,-21.1],
    [-34.95,-21.89],[-33.15,-22.54],[-31.29,-23.06],[-29.36,-23.44],[-27.39,-23.68],[-25.37,-23.76],[-25.18,-23.75],
    [-25,-23.75],[-24.81,-23.75],[-24.62,-23.75],[-24.43,-23.74],[-24.24,-23.73],[-24.05,-23.73],[-23.86,-23.72],
    [-23.66,-23.71],[-23.47,-23.69],[-23.28,-23.68],[-23.09,-23.67],[-22.9,-23.65],[-22.71,-23.63],[-22.52,-23.61],
    [-22.33,-23.59],[-22.14,-23.57],[-21.95,-23.55],[-21.76,-23.52],[-21.57,-23.5],[-20.02,-23.22],[-18.51,-22.87],
    [-17.06,-22.43],[-15.66,-21.92],[-14.31,-21.34],[-13.01,-20.7],[-11.76,-20.01],[-10.56,-19.26],[-9.41,-18.47],
    [-8.31,-17.64],[-7.27,-16.78],[-6.26,-15.9],[-5.31,-14.99],[-4.41,-14.07],[-3.56,-13.14],[-2.75,-12.2],
    [-1.99,-11.27],[-1.28,-10.35],[-0.61,-9.45],[0.01,-8.56],[0.62,-9.45],[1.29,-10.35],[2,-11.27],
    [2.76,-12.2],[3.56,-13.14],[4.41,-14.07],[5.32,-14.99],[6.27,-15.9],[7.27,-16.78],[8.32,-17.64],
    [9.42,-18.47],[10.56,-19.26],[11.76,-20.01],[13.01,-20.7],[14.31,-21.34],[15.66,-21.92],[17.06,-22.43],
    [18.52,-22.87],[20.02,-23.22],[21.58,-23.5],[21.77,-23.52],[21.96,-23.55],[22.15,-23.57],[22.34,-23.59],
    [22.53,-23.61],[22.72,-23.63],[22.91,-23.65],[23.1,-23.67],[23.29,-23.68],[23.48,-23.69],[23.67,-23.71],
    [23.86,-23.72],[24.05,-23.73],[24.24,-23.73],[24.43,-23.74],[24.62,-23.75],[24.81,-23.75],[25,-23.75],
    [25.19,-23.75],[25.38,-23.76],
    [-26.7,-15.29],[-28,-15.14],[-29.26,-14.9],[-30.49,-14.56],[-31.67,-14.13],[-32.81,-13.63],[-33.9,-13.04],
    [-34.94,-12.38],[-35.91,-11.64],[-36.83,-10.84],[-37.67,-9.98],[-38.45,-9.05],[-39.15,-8.07],[-39.77,-7.04],
    [-40.3,-5.97],[-40.75,-4.84],[-41.11,-3.68],[-41.36,-2.49],[-41.52,-1.26],[-41.58,-0],[-41.52,1.25],
    [-41.36,2.48],[-41.11,3.68],[-40.75,4.84],[-40.3,5.96],[-39.77,7.04],[-39.15,8.07],[-38.45,9.05],
    [-37.67,9.98],[-36.82,10.84],[-35.91,11.64],[-34.93,12.38],[-33.9,13.04],[-32.81,13.63],[-31.67,14.13],
    [-30.48,14.56],[-29.26,14.9],[-27.99,15.14],[-26.69,15.29],[-25.36,15.34],[-25.24,15.34],[-25.11,15.34],
    [-24.98,15.34],[-24.85,15.33],[-24.72,15.33],[-24.59,15.32],[-24.46,15.32],[-24.33,15.31],[-24.2,15.3],
    [-24.07,15.29],[-23.94,15.28],[-23.81,15.27],[-23.68,15.26],[-23.55,15.25],[-23.42,15.23],[-23.29,15.22],
    [-23.16,15.2],[-23.03,15.19],[-22.9,15.17],[-22.77,15.15],[-21.3,14.88],[-19.9,14.49],[-18.55,14],
    [-17.26,13.41],[-16.03,12.74],[-14.86,12],[-13.75,11.19],[-12.7,10.34],[-11.7,9.44],[-10.76,8.52],
    [-9.89,7.58],[-9.07,6.62],[-8.31,5.67],[-7.61,4.74],[-6.97,3.83],[-6.39,2.95],[-5.87,2.12],
    [-5.41,1.34],[-5.01,0.63],[-4.67,0],[-5.01,-0.63],[-5.41,-1.34],[-5.87,-2.12],[-6.39,-2.95],
    [-6.97,-3.83],[-7.61,-4.74],[-8.31,-5.68],[-9.07,-6.62],[-9.89,-7.58],[-10.77,-8.52],[-11.7,-9.44],
    [-12.7,-10.34],[-13.75,-11.19],[-14.87,-12],[-16.04,-12.74],[-17.27,-13.41],[-18.56,-14],[-19.9,-14.49],
    [-21.31,-14.88],[-22.77,-15.15],[-22.9,-15.17],[-23.03,-15.19],[-23.16,-15.21],[-23.29,-15.22],[-23.42,-15.24],
    [-23.55,-15.25],[-23.68,-15.26],[-23.81,-15.27],[-23.94,-15.28],[-24.07,-15.29],[-24.2,-15.3],[-24.33,-15.31],
    [-24.46,-15.32],[-24.59,-15.33],[-24.72,-15.33],[-24.85,-15.34],[-24.98,-15.34],[-25.11,-15.34],[-25.24,-15.34],
    [-25.37,-15.34],
    [-17.36,2.32],[-32.15,2.32],[-32.15,-2.45],[-17.36,-2.45],
    [25.25,-15.34],[25.12,-15.34],[24.99,-15.34],[24.86,-15.34],[24.73,-15.33],[24.6,-15.33],[24.47,-15.32],
    [24.34,-15.31],[24.21,-15.3],[24.08,-15.29],[23.95,-15.28],[23.82,-15.27],[23.68,-15.26],[23.55,-15.25],
    [23.42,-15.24],[23.29,-15.22],[23.16,-15.21],[23.03,-15.19],[22.9,-15.17],[22.77,-15.15],[21.31,-14.88],
    [19.9,-14.49],[18.56,-14],[17.27,-13.41],[16.04,-12.74],[14.87,-12],[13.75,-11.19],[12.7,-10.34],
    [11.7,-9.44],[10.77,-8.52],[9.89,-7.57],[9.07,-6.62],[8.31,-5.67],[7.61,-4.74],[6.97,-3.83],
    [6.39,-2.95],[5.88,-2.12],[5.42,-1.34],[5.02,-0.63],[4.68,-0],[5.02,0.63],[5.42,1.34],
    [5.88,2.11],[6.4,2.95],[6.98,3.82],[7.62,4.74],[8.32,5.67],[9.07,6.62],[9.89,7.57],
    [10.77,8.52],[11.71,9.44],[12.7,10.34],[13.75,11.19],[14.87,12],[16.04,12.74],[17.27,13.41],
    [18.56,14],[19.9,14.49],[21.31,14.88],[22.77,15.15],[22.9,15.17],[23.03,15.19],[23.16,15.2],
    [23.29,15.22],[23.42,15.23],[23.55,15.25],[23.68,15.26],[23.81,15.27],[23.94,15.28],[24.07,15.29],
    [24.2,15.3],[24.33,15.31],[24.46,15.32],[24.59,15.32],[24.72,15.33],[24.85,15.33],[24.98,15.34],
    [25.11,15.34],[25.24,15.34],[25.37,15.34],[26.69,15.29],[27.99,15.14],[29.26,14.9],[30.49,14.56],
    [31.67,14.13],[32.81,13.63],[33.9,13.04],[34.93,12.38],[35.91,11.64],[36.82,10.84],[37.67,9.98],
    [38.45,9.05],[39.15,8.07],[39.77,7.04],[40.3,5.96],[40.75,4.84],[41.11,3.68],[41.36,2.48],
    [41.52,1.25],[41.58,-0],[41.52,-1.26],[41.36,-2.49],[41.11,-3.68],[40.75,-4.84],[40.3,-5.97],
    [39.77,-7.04],[39.15,-8.07],[38.45,-9.05],[37.67,-9.98],[36.83,-10.84],[35.91,-11.64],[34.94,-12.38],
    [33.9,-13.04],[32.81,-13.63],[31.68,-14.13],[30.49,-14.56],[29.26,-14.9],[28,-15.14],[26.7,-15.29],
    [25.38,-15.34],
    [27.01,-2.45],[32.01,-2.45],[32.01,2.32],[27.01,2.32],[27.01,7.34],[22.23,7.34],[22.23,2.32],
    [17.22,2.32],[17.22,-2.45],[22.23,-2.45],[22.23,-7.46],[27.01,-7.46]],
  paths = [for (r = [[0, 239], [240, 359], [360, 363], [364, 483], [484, 495]]) [for (i = [r[0]:r[1]]) i]]);
