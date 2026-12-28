// Groky enclosure, customizable. Rev 11 geometry in one OpenSCAD file.
//
// Needs a 2025 or newer OpenSCAD build (Manifold backend) to render quickly.
// Pick your parts in the Customizer, choose one part at a time under
// "part", render, and export. All sizes are in millimetres.
//
// Body frame: the display faces +Z, +Y is up through the speaker dots, and
// the dome is centred on the origin. The whole thing leans back 12 degrees
// on the desk.

/* [What to make] */
// The part to export. "preview" shows the assembled case and is not for printing
part = "preview"; // [preview, body, front_ring, gasket, speaker_cup, speaker_seal, washer_tray, washer_cap, dense_block_left, dense_block_right, foam_template]
// Turn the part the way it should sit on the print bed
print_pose = true;

/* [Your hardware] */
// Waveshare ESP32-P4-WIFI6-Touch-LCD-4C or 3.4C
display = "lcd_4c"; // [lcd_4c:4 inch (4C), lcd_3_4c:3.4 inch (3.4C)]
// The Dayton ND65-4 only fits the 4 inch case
speaker = "kit"; // [kit:Kit speaker 100 x 45 x 21 mm, dayton:Dayton ND65-4 in a sealed cup]
// The 16.5 mm board only fits with the kit speaker
light_sensor = "qwiic"; // [none:No sensor, qwiic:Adafruit 4162 with Qwiic sockets, header:Older 16.5 mm Adafruit board]

/* [Base] */
base = "foam"; // [flat:Flat, foam:Inset for a foam foot]
// Thickness of your foam sheet. 1 mm of it stands proud of the base
foam_thickness = 3; // [2:0.5:4]
// Weight shown in the preview. Export the tray, cap or blocks as parts
weight = "none"; // [none:None, washers:Washer tray, blocks:Dense printed blocks]

/* [Washers] */
// Outside diameter (1/4 inch US fender washer: 31.75)
washer_od = 31.75; // [18:0.05:32]
// Hole diameter (1/4 inch US fender washer: 7.14)
washer_id = 7.14; // [5.5:0.02:14]
// Thickness of one washer
washer_thickness = 1.65; // [0.8:0.05:3]
// Washers on each post
washers_per_post = 9; // [1:1:18]

/* [Quality] */
// Lower is faster, 160 matches the published files
smoothness = 160; // [64, 96, 160]

/* [Hidden] */
SMALL = display == "lcd_3_4c";
KIT = speaker == "kit";
SEG = smoothness;
e = 0.01;

assert(!(SMALL && !KIT), "The Dayton speaker only fits the 4 inch case. Choose the kit speaker or the 4 inch display.");
assert(!(!KIT && light_sensor == "header"), "The 16.5 mm sensor board only fits with the kit speaker. Choose the Qwiic board or the kit speaker.");
assert(washers_per_post * washer_thickness <= 15, "That washer stack is over 15 mm and would reach the parts above it. Use fewer washers.");

function pick(four, small) = SMALL ? small : four;

// ---- Shell ----------------------------------------------------------------
TILT = 12;
R_OUT = pick(70, 65);
WALL = 2.5;
R_IN = R_OUT - WALL;
C_BACK = pick(80, 76);          // the back half is stretched into an ellipsoid
BACK_Z = pick(-57, -54);
BACK_IN_Z = BACK_Z + WALL;
FOOT_DROP = pick(62.6, 57.6);
PAD_FILLET = 8;
REAR_PAD_R = pick(45.402244534, 41.945111882); // tangent to the ellipsoid

// ---- Display seat, thread and front ring ----------------------------------
FACE_Z = 24;
BODY_FACE_Z = 18.9;
POCKET_R = pick(63.4, 57.9);
LEDGE_TOP = 15.45;
LEDGE_BOT = 13.45;
LEDGE_IN_R = pick(58.5, 53);
POCKET_TOP = 12.4;
SKIRT_BOT = 12.8;
GLASS_FRONT = 21.45;
PITCH = 3.5;
LEAD = 7;                       // two starts
T_DEPTH = 1;
T_CREST = 0.75;
M_ROOT = POCKET_R + 1.2;
F_CREST = M_ROOT + 0.3;
F_ROOT = F_CREST + T_DEPTH;
M_Z = [13.05, 17.9];
SKIRT_CH_R = F_ROOT + 0.3;
LIP_IN_R = LEDGE_IN_R;
LIP_T = 1.8;
CROWN_OUT_R = pick(63, 58);
NOSE_R = LIP_T / 2;
EDGE_R = (R_OUT^2 - CROWN_OUT_R^2 - FACE_Z^2) / (2 * (R_OUT - FACE_Z));
DETENT_N = 36;
DETENT_R = pick(66.5, 61);
GASKET_R = [POCKET_R - 2.7, POCKET_R - 0.2];

// ---- USB-C jack -----------------------------------------------------------
JACK_CY = pick(-41.8, -37.1);
JACK_HOLE_SP = 17;

// ---- Speaker dots and mic holes -------------------------------------------
DOT_D = 2.8;
DOT_PITCH = 4.3;
MIC_AZ = [51.3, 126.2];
MIC_OFF = [-5.1, -1.7, 1.7, 5.1];

// ---- Kit speaker ----------------------------------------------------------
KIT_YF = pick(29, 14);
KIT_ZC = -18.5;
KIT_L = 100;
KIT_W = 45;

// ---- Dayton ND65-4 --------------------------------------------------------
D_ZC = -22.2;
D_YF = 43.5;
D_Y_SEAT = 39.75;
D_R_HOLE = 26;
D_R_NECK = 27.2;
D_R_SEAT = 31.4;
D_Y_FLOOR = -19;
D_BOX = [44.8, 27.2];
D_WALL = 1.2;
REL_X = 18.5;
REL_OUT = 30;
REL_WALL = 1.6;
EAR_HOLES = [[23.39, 0.93], [-23.38, 0.88], [23.39, -45.96], [-23.38, -46.01]];

// ---- Light sensor boards, from Adafruit's board files ----------------------
// Board frame: x and y along the edges from a corner, z up from the parts side.
QW_SENSOR = [12.7, 13.716];
QW_HOLES = [[2.54, 2.54], [22.86, 2.54], [2.54, 15.24], [22.86, 15.24]];
QW_GAP = pick(3.7, 3.9);
QW_XZ = KIT ? [5.55, KIT_ZC] : [-25.8, D_ZC];
QW_DECOYS = KIT ? [[0, KIT_ZC], [-5.55, KIT_ZC]] : [[25.8, D_ZC]];
HD_EYE = [9.1, 8.0];
HD_HOLES = [[2.54, 13.97], [13.97, 13.97]];
HD_RESTS = [[1, 1], [15.51, 1]];
HD_GAP = 2.9;
HD_XZ = [0, KIT_ZC];
HD_DECOYS = [[-5.55, KIT_ZC], [5.55, KIT_ZC]];

// ---- Foam foot ------------------------------------------------------------
FOAM_RX = 28;
FOAM_RY = 29.75;
FOAM_CY = 7.45;
FOAM_DEPTH = foam_thickness - 1;
FOAM_FLOOR = 2;
FOAM_FIT = 0.15;

// ===== Helpers ==============================================================
module cyl(r, z0, z1, r1 = undef, fn = SEG)
    translate([0, 0, z0]) cylinder(h = z1 - z0, r1 = r, r2 = is_undef(r1) ? r : r1, $fn = fn);
module cyl_y(r, y0, y1, r1 = undef, fn = 96) rotate([-90, 0, 0]) cyl(r, y0, y1, r1, fn);
module box(a, b) translate(a) cube(b - a);
module slab(z0, z1) box([-200, -200, z0], [200, 200, z1]);
module mirror_x() { children(); mirror([1, 0, 0]) children(); }
module rrect(w, h, r, z0, z1)
    translate([0, 0, z0]) linear_extrude(z1 - z0) offset(r = r, $fn = 48) square([w - 2 * r, h - 2 * r], center = true);
// Extrude an [x, z] outline along y
module prism_xz(pts, y0, y1)
    translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) polygon(pts);
module prism_xy(pts, z0, z1) translate([0, 0, z0]) linear_extrude(z1 - z0) polygon(pts);

// Slide along x with height: nothing at z0, dx at z1
module sheared(dx, z0, z1) let (k = dx / (z1 - z0))
    multmatrix([[1, 0, k, -k * z0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]]) children();

function unit(v) = v / norm(v);
module in_frame(o, x, y, z)
    multmatrix([[x[0], y[0], z[0], o[0]], [x[1], y[1], z[1], o[1]], [x[2], y[2], z[2], o[2]], [0, 0, 0, 1]]) children();

// The desk frame: x across, y toward the back, z up from the flat base.
module desk_to_body()
    multmatrix([[1, 0, 0, 0], [0, sin(TILT), cos(TILT), 0], [0, -cos(TILT), sin(TILT), 0], [0, 0, 0, 1]])
        translate([0, 0, -FOOT_DROP]) children();
module body_to_desk()
    translate([0, 0, FOOT_DROP])
        multmatrix([[1, 0, 0, 0], [0, sin(TILT), -cos(TILT), 0], [0, cos(TILT), sin(TILT), 0], [0, 0, 0, 1]]) children();
// Cut everything below the base plane, or `extra` above it
module foot(extra = 0) difference() {
    children();
    desk_to_body() translate([-200, -200, -400 + extra]) cube(400);
}

// ===== Dome =================================================================
_cz = BACK_Z + PAD_FILLET;
_us = [for (i = [0:3000]) i * 90 / 3000];
_dome = [for (u = _us) [R_OUT * sin(u), -C_BACK * cos(u)]];
_dist = [for (p = _dome) p[1] >= BACK_Z ? norm(p - [REAR_PAD_R, _cz]) : 1e9];
_min = min(_dist);
_iq = [for (i = [0:3000]) if (_dist[i] == _min) i][0];
_a1 = atan2(_dome[_iq][1] - _cz, _dome[_iq][0] - REAR_PAD_R);
REAR = concat(
    [[0, BACK_Z]],
    [for (i = [0:23]) let (a = -90 + (_a1 + 90) * i / 23) [REAR_PAD_R + PAD_FILLET * cos(a), _cz + PAD_FILLET * sin(a)]],
    [for (i = [_iq + 20:20:2999]) _dome[i]],
    [[R_OUT, 0], [R_OUT, 5]]);

module half_plane() translate([0, -200]) square([200, 400]);
module rear_solid(inset = 0) rotate_extrude($fn = SEG) intersection() {
    offset(r = -inset, $fn = 96) polygon(concat(REAR, [for (i = [len(REAR) - 1:-1:1]) [-REAR[i][0], REAR[i][1]]]));
    half_plane();
}
module ball(r) rotate_extrude($fn = SEG) intersection() { circle(r, $fn = SEG); half_plane(); }

module outer_solid() foot() {
    intersection() { rear_solid(); slab(BACK_Z - 1, 0); }
    intersection() { ball(R_OUT); slab(0, BODY_FACE_Z); }
}

// Room behind the display. The 40 degree cone prints without support.
module cone_void() {
    zl = LEDGE_BOT - (200 - LEDGE_IN_R) / tan(40);
    rotate_extrude($fn = SEG) polygon([[0, BACK_Z - 5], [200, BACK_Z - 5], [200, zl], [LEDGE_IN_R, LEDGE_BOT], [LEDGE_IN_R, LEDGE_TOP], [0, LEDGE_TOP]]);
    difference() {
        cyl(SKIRT_CH_R, POCKET_TOP, LEDGE_TOP + e);
        cyl(POCKET_R - 0.4, POCKET_TOP - 1, LEDGE_TOP + 1);
    }
    cyl(POCKET_R, LEDGE_TOP, BODY_FACE_Z + 1);
}

// ===== Two-start thread =====================================================
function _tooth(u) = let (d = abs((u - floor(u / PITCH) * PITCH) - PITCH / 2))
    d <= T_CREST / 2 ? T_DEPTH : d >= T_CREST / 2 + T_DEPTH ? 0 : T_DEPTH - (d - T_CREST / 2);
module thread(r_root, z0, z1) {
    tw = 360 * (z1 - z0) / LEAD;
    translate([0, 0, z0])
        linear_extrude(z1 - z0, twist = -tw, slices = max(8, floor(tw / 4)) + 1)
            polygon([for (a = [0:359]) let (r = r_root + _tooth(z0 - LEAD * a / 360)) [r * cos(a), r * sin(a)]]);
}
module female_thread() {
    module tool() {
        thread(F_CREST, POCKET_TOP, BODY_FACE_Z + 0.6);
        cyl(F_CREST, BODY_FACE_Z - 0.6, BODY_FACE_Z + e, r1 = F_CREST + 0.61);
    }
    intersection() { tool(); slab(LEDGE_TOP, BODY_FACE_Z + 1); }
    difference() {
        intersection() { tool(); slab(POCKET_TOP - 0.5, LEDGE_TOP + e); }
        cyl(POCKET_R, POCKET_TOP - 1, LEDGE_TOP + 1);
    }
}

module shell() difference() {
    outer_solid();
    foot(WALL) intersection() {
        union() {
            intersection() { rear_solid(WALL); slab(BACK_IN_Z - 1, 0); }
            intersection() { ball(R_IN); slab(-e, POCKET_TOP + e); }
        }
        cone_void();
    }
    intersection() { cone_void(); slab(POCKET_TOP - e, BODY_FACE_Z + 2); }
    female_thread();
}

// ===== Foam foot ============================================================
module foam_ellipse(z0, z1, grow = 0)
    translate([0, FOAM_CY, z0]) linear_extrude(z1 - z0) scale([FOAM_RX + grow, FOAM_RY + grow]) circle(1, $fn = 180);
// Thicker floor over the recess, with a 45 degree edge
module foam_floor() {
    top = FOAM_DEPTH + FOAM_FLOOR;
    intersection() {
        desk_to_body() intersection() {
            union() {
                foam_ellipse(FOAM_DEPTH - 0.7, FOAM_DEPTH, 2 + FOAM_FLOOR);
                translate([0, FOAM_CY, FOAM_DEPTH]) linear_extrude(FOAM_FLOOR, scale = [(FOAM_RX + 2) / (FOAM_RX + 2 + FOAM_FLOOR), (FOAM_RY + 2) / (FOAM_RY + 2 + FOAM_FLOOR)])
                    scale([FOAM_RX + 2 + FOAM_FLOOR, FOAM_RY + 2 + FOAM_FLOOR]) circle(1, $fn = 180);
            }
            box([-60, FOAM_CY - FOAM_RY - 1.3, 0], [60, 60, top]);
        }
        outer_solid();
    }
}

// ===== Openings =============================================================
module usb_frame() in_frame([0, JACK_CY, BACK_Z], [1, 0, 0], [0, -1, 0], [0, 0, -1]) children();
module usb_cuts() usb_frame() {
    rrect(12.4, 7, 0.6, -WALL - 1, 3);
    for (s = [-1, 1]) translate([s * JACK_HOLE_SP / 2, 0, 0]) cyl(1.6, -WALL - 1, 3, fn = 48);
    rrect(22.6, 9.6, 1.3, -WALL - 2.1, -WALL);
}
module mic_cuts() for (a = MIC_AZ, o = MIC_OFF)
    rotate([0, 0, a]) translate([0, o, 9]) rotate([0, 90, 0]) cyl(0.85, pick(55, 49.5), pick(76, 71), fn = 32);

function hex_dots(n) = [for (j = [-n:n], i = [-n:n])
    [i * DOT_PITCH + (j % 2 != 0 ? DOT_PITCH / 2 : 0), j * DOT_PITCH * sqrt(3) / 2]];
KIT_DOTS = [for (s = [-1, 1], p = hex_dots(8)) if (abs(p[0]) + DOT_D / 2 <= 16 && abs(p[1]) + DOT_D / 2 <= 13) [s * 24 + p[0], p[1] + KIT_ZC]];
DAYTON_DOTS = [for (p = hex_dots(9)) if (norm(p) + DOT_D / 2 <= 24) [p[0], p[1] + D_ZC]];
module speaker_dots() for (p = KIT ? KIT_DOTS : DAYTON_DOTS)
    translate([p[0], 0, p[1]]) cyl_y(DOT_D / 2, 36, 90, fn = 24);

// ===== Light sensor mount ===================================================
// It looks out of one dot in the speaker pattern. The decoy dots are blind.
function dome_point(p) = let (c = p[1] >= 0 ? R_OUT : C_BACK)
    [p[0], R_OUT * sqrt(1 - (p[0] / R_OUT)^2 - (p[1] / c)^2), p[1]];
function dome_normal(p) = let (c = p[1] >= 0 ? R_OUT : C_BACK, q = dome_point(p))
    unit([q[0] / R_OUT^2, q[1] / R_OUT^2, q[2] / c^2]);
module on_dome(xz, eye, gap, along) {
    p = dome_point(xz);
    n = dome_normal(xz);
    u = unit(along - n * (along * n));
    v = cross(n, u);
    in_frame(p - n * (WALL + gap) - u * eye[0] - v * eye[1], u, v, n) children();
}
module qwiic_frame() on_dome(QW_XZ, QW_SENSOR, QW_GAP, [0, 0, 1]) children();
module header_frame() on_dome(HD_XZ, HD_EYE, HD_GAP, [1, 0, 0]) children();

// A post that leans back into the dome, so it prints without support. Built from
// plain solids because hull() can drop a shape at some positions (CGAL error).
module post(p, r, h, dir, lean) translate([p[0], p[1], 0]) rotate([0, 0, dir]) {
    cyl(r, 0, h + 0.4, fn = 32);
    translate([lean, 0, 0]) cyl(r, h, h + 0.4, fn = 32);
    sheared(lean, 0, h) cyl(r, 0, h, fn = 32);
    prism_xz([[0, 0], [lean, h], [lean, h + 0.4], [0, h + 0.4]], -r, r);
}
module pin(p) translate([p[0], p[1], 0]) cyl(1.1, -3, 0.1, fn = 32);

module sensor_mount() intersection() {
    if (light_sensor == "qwiic") qwiic_frame() {
        for (p = QW_HOLES) post(p, 1.8, 5, 180, 5);
        pin(QW_HOLES[0]);
        pin(QW_HOLES[3]);
    } else if (light_sensor == "header") header_frame() {
        for (p = HD_HOLES) { post(p, 1.8, 4.4, 90, 4.4); pin(p); }
        for (p = HD_RESTS) post(p, 1.1, 4.4, 90, 4.4);
    }
    outer_solid();
}
module sensor_bore(eye, gap) translate([eye[0], eye[1], 0]) {
    cyl(DOT_D / 2, 2.35, gap + WALL + 4, fn = 48);
    cyl(2.2, gap - 1, gap + 0.2, fn = 48);
    cyl(2.2, gap + 0.19, gap + 1.5, r1 = DOT_D / 2, fn = 48);
}
module decoys(list) for (q = list) on_dome(q, [0, 0], -WALL, [1, 0, 0]) cyl(DOT_D / 2, -1.6, 4, fn = 24);
module sensor_cuts() {
    if (light_sensor == "qwiic") {
        qwiic_frame() {
            sensor_bore(QW_SENSOR, QW_GAP);
            // room for the two sockets, and for a plug in the front one
            for (x = [[-1.5, 5.25], [20.15, 25.4 + pick(1.5, 3)]]) box([x[0], 5.35, 1], [x[1], 12.45, 3.3]);
        }
        decoys(QW_DECOYS);
    } else if (light_sensor == "header") {
        header_frame() sensor_bore(HD_EYE, HD_GAP);
        decoys(HD_DECOYS);
    }
}

// ===== Speaker rails ========================================================
module kit_rails() {
    yb = KIT_YF - 21;
    zf = KIT_ZC + KIT_W / 2;
    shelf_y = yb - 0.05;
    lip = [KIT_YF + 0.05, KIT_YF + 2.45];
    bx = [50.4, 51.8];
    tooth_y = [KIT_YF - 10 + 0.25, lip[0] + e];
    box([-50.1, shelf_y - 3, -62], [50.1, shelf_y, zf - 0.5]);
    mirror_x() {
        box([bx[0], shelf_y - 3, -62], [bx[1], lip[1], zf]);
        box([46.2, lip[0], -62], [bx[1], lip[1], zf]);
        // snap teeth in front of and behind the speaker's ears
        zt = KIT_ZC + 14.65;
        prism_xz([[bx[0] + 0.3, zt], [46.2, zt], [bx[0] + 0.3, zt + 4.5]], tooth_y[0], tooth_y[1]);
        zr = KIT_ZC - 14.65;
        box([46.2, tooth_y[0], zr - 1.8], [bx[0] + 0.3, tooth_y[1], zr]);
    }
}
module dayton_rails() {
    z_hi = D_ZC + D_BOX[1];
    shelf_y = D_Y_FLOOR - 0.3;
    p0 = [D_BOX[0], 6];
    d = unit([D_R_NECK, 25] - p0);
    n = [-d[1], d[0]][0] < 0 ? [d[1], -d[0]] : [-d[1], d[0]];
    off = p0 + 0.3 * n;
    bx = [D_BOX[0] + 0.6, D_BOX[0] + 2];
    a = off + (bx[0] - off[0]) / d[0] * d;
    b = off + 8 * d;
    box([-45.1, shelf_y - 3, -62], [45.1, shelf_y, z_hi - 0.3]);
    mirror_x() {
        prism_xy([a, b, b + [0, 2.6], [bx[1], b[1] + 2.6], [bx[1], a[1]]], -62, z_hi);
        box([bx[0], shelf_y - 3, -62], [bx[1], b[1] + 2.6, z_hi]);
        translate([bx[0], -6, D_ZC]) sphere(1, $fn = 32);
        box([25, D_Y_FLOOR, -62], [35, D_Y_FLOOR + 10, D_ZC - D_BOX[1] - 0.35]);
    }
}

// ===== Body =================================================================
module body() {
    foot() difference() {
        union() {
            shell();
            intersection() { if (KIT) kit_rails(); else dayton_rails(); outer_solid(); }
            if (base == "foam") foam_floor();
            sensor_mount();
        }
        // lets the rear of the Dayton cup pass the wall
        if (!KIT) box([-8, 41.8, -55.3], [8, 44.5, -54.4]);
        mic_cuts();
        usb_cuts();
        speaker_dots();
        sensor_cuts();
        if (base == "foam") desk_to_body() foam_ellipse(-1, FOAM_DEPTH);
    }
    // one bump that clicks into the front ring's notches
    difference() {
        translate([DETENT_R, 0, BODY_FACE_Z - 0.25]) sphere(0.6, $fn = 32);
        slab(BODY_FACE_Z - 5, BODY_FACE_Z);
    }
    translate([DETENT_R, 0, 0]) cyl(0.6, BODY_FACE_Z - 0.3, BODY_FACE_Z + 0.001, fn = 24);
}

// ===== Front ring and gasket ================================================
function ring_profile() = let (
    cz = FACE_Z - EDGE_R,
    a_t = atan2(cz, CROWN_OUT_R),
    a0 = asin(BODY_FACE_Z / R_OUT),
    edge = [for (i = [1:47]) let (a = a_t + (45 - a_t) * i / 47) [CROWN_OUT_R + EDGE_R * cos(a), cz + EDGE_R * sin(a)]],
    pe = edge[46],
    nc = [LIP_IN_R + NOSE_R, FACE_Z - NOSE_R],
    pn = nc + NOSE_R * [cos(135), sin(135)])
    concat(
        [[POCKET_R, SKIRT_BOT], [M_ROOT, SKIRT_BOT], [M_ROOT, BODY_FACE_Z], [sqrt(R_OUT^2 - BODY_FACE_Z^2), BODY_FACE_Z]],
        [for (i = [1:11]) let (a = a0 + (a_t - a0) * i / 11) R_OUT * [cos(a), sin(a)]],
        edge,
        [[pe[0] - (FACE_Z - pe[1]), FACE_Z], [pn[0] + (FACE_Z - pn[1]), FACE_Z]],
        [for (i = [0:47]) let (a = 135 + 135 * i / 47) nc + NOSE_R * [cos(a), sin(a)]],
        [[POCKET_R, FACE_Z - LIP_T]]);
module front_ring() difference() {
    union() {
        rotate_extrude($fn = SEG) polygon(ring_profile());
        intersection() {
            difference() {
                thread(M_ROOT - 0.2, M_Z[0] - 0.2, M_Z[1]);
                cyl(POCKET_R + 0.5, M_Z[0] - 1, M_Z[1] + 1);
            }
            rotate_extrude($fn = SEG) polygon([[0, M_Z[0] - 1], [M_ROOT - 1, M_Z[0] - 1], [M_ROOT + 3, M_Z[0] + 3], [M_ROOT + 3, 40], [0, 40]]);
        }
    }
    for (k = [0:DETENT_N - 1]) rotate([0, 0, 360 * k / DETENT_N])
        translate([DETENT_R - 0.7, 0, BODY_FACE_Z]) rotate([90, 0, 90]) linear_extrude(1.4) polygon([[-0.7364, -0.1], [0.7364, -0.1], [0, 0.6364]]);
}
module gasket() difference() {
    cyl(GASKET_R[1], GLASS_FRONT, GLASS_FRONT + 1);
    cyl(GASKET_R[0], GLASS_FRONT - 1, GLASS_FRONT + 2);
}

// ===== Dayton cup and seal ==================================================
module cup_finger() {
    y = D_YF + 0.02;
    top = y + 0.6 + 3.3;
    box([32.9, 14, -4], [34.3, top, 4]);
    prism_xy([[32.91, y], [31, y], [31, y + 0.6], [34.29, top]], -4, 4);
}
module speaker_cup() {
    w = D_WALL;
    collar_y = D_Y_SEAT - (D_R_SEAT - D_R_NECK);
    module loft(x, z, r, y1) {
        hull() {
            box([-x, 5.99, D_ZC - z], [x, y1, D_ZC + z]);
            translate([0, 0, D_ZC]) cyl_y(r, 25, 25.01, fn = 96);
        }
    }
    difference() {
        union() {
            difference() {
                union() {
                    box([-D_BOX[0], D_Y_FLOOR, D_ZC - D_BOX[1]], [D_BOX[0], 6, D_ZC + D_BOX[1]]);
                    loft(D_BOX[0], D_BOX[1], D_R_NECK, 6);
                    translate([0, 0, D_ZC]) {
                        cyl_y(D_R_NECK, 24.99, collar_y + e);
                        cyl_y(D_R_NECK, collar_y, D_Y_SEAT, r1 = D_R_SEAT);
                        for (a = [0, 180]) rotate([0, a, 0]) cup_finger();
                    }
                    box([-REL_X - REL_WALL, 17.5, D_ZC - REL_OUT - REL_WALL], [REL_X + REL_WALL, 41.6, D_ZC - D_R_NECK + 0.5]);
                }
                box([w - D_BOX[0], D_Y_FLOOR + 1.6, D_ZC - D_BOX[1] + w], [D_BOX[0] - w, 6, D_ZC + D_BOX[1] - w]);
                loft(D_BOX[0] - w, D_BOX[1] - w, D_R_HOLE, 6.001);
                translate([0, 0, D_ZC]) cyl_y(D_R_HOLE, 24.99, D_Y_SEAT + 1);
                // terminal relief, wire hole, detent dimples, front trim
                box([-REL_X, 17.5 + REL_WALL, D_ZC - REL_OUT], [REL_X, 42.6, D_ZC - D_R_HOLE + 1.5]);
                translate([-D_R_HOLE + 4, 30, D_ZC]) rotate([0, -90, 0]) cyl(1.75, 0, 20, fn = 32);
                for (s = [-1, 1]) translate([s * (D_BOX[0] + 0.2), -6, D_ZC]) sphere(1.5, $fn = 32);
                box([-60, 30, D_ZC + D_BOX[1] + 0.1], [60, 38, D_ZC + 60]);
            }
            for (p = EAR_HOLES) translate([p[0], 0, p[1]]) cyl_y(2.8, 18, 42.35, fn = 48);
        }
        for (p = EAR_HOLES) translate([p[0], 0, p[1]]) cyl_y(1.25, 34.35, 43.35, fn = 32);
    }
}
module speaker_seal(t = 3) difference() {
    translate([0, 0, D_ZC]) difference() {
        cyl_y(31, D_Y_SEAT, D_Y_SEAT + t);
        cyl_y(26.8, D_Y_SEAT - 1, D_Y_SEAT + t + 1);
    }
    box([-REL_X, D_Y_SEAT - 1, D_ZC - REL_OUT - REL_WALL - 1], [REL_X, D_Y_SEAT + t + 1, D_ZC - 24.5]);
    for (p = EAR_HOLES) translate([p[0], 0, p[1]]) cyl_y(3.2, D_Y_SEAT - 1, D_Y_SEAT + t + 1, fn = 48);
}

// ===== Weights, in the desk frame ===========================================
W_FLOOR = base == "foam" ? FOAM_DEPTH + FOAM_FLOOR : WALL;
W_PAD = 11;                     // the washers start here
W_BLOCK_TOP = 33;
W_Y = 6;
W_X = 8.625 + washer_od / 2;
W_POST_D = washer_id - 0.74;
W_POST_H = washers_per_post * washer_thickness + 2; // 2 mm for the foam ring
W_PAD_R = min(12.5, washer_od / 2 - 1);
module washer_tray() {
    fx = W_X - 4;
    // each lobe leans out at 45 degrees, which prints without support and
    // follows the dome in
    fr = W_PAD_R + 4 - (W_PAD - 1.5 - W_FLOOR);
    difference() {
        union() {
            box([-fx, W_Y - 8, W_FLOOR], [fx, W_Y + 8, W_FLOOR + 2.4]);
            for (s = [-1, 1]) {
                translate([s * fx, W_Y, 0]) sheared(s * 4, W_FLOOR, W_PAD - 1.5)
                    cyl(fr, W_FLOOR, W_PAD - 1.5, r1 = W_PAD_R, fn = 96);
                translate([s * W_X, W_Y, 0]) cyl(W_PAD_R, W_PAD - 1.5, W_PAD, fn = 96);
                translate([s * W_X, W_Y, 0]) cyl(W_POST_D / 2, W_PAD, W_PAD + W_POST_H, fn = 96);
            }
        }
        for (s = [-1, 1]) translate([s * W_X, W_Y, 0])
            cyl(1.25, max(W_PAD - 1, W_PAD + W_POST_H - 10), W_PAD + W_POST_H + 0.1, fn = 96);
    }
}
module washer_stack() for (s = [-1, 1]) translate([s * W_X, W_Y, 0]) difference() {
    cyl(washer_od / 2, W_PAD, W_PAD + washers_per_post * washer_thickness, fn = 96);
    cyl(washer_id / 2, W_PAD - 1, W_PAD + 40, fn = 96);
}
module washer_cap() difference() {
    cyl(min(12, washer_od / 2), 0, 2, fn = 96);
    cyl(1.7, -1, 3, fn = 48);
}
module dense_block(s = 1) {
    low = [[9, -9], [28, -9], [30.5, -3], [31, 5], [30.5, 12], [27, 20], [22.5, 27], [9, 27]];
    high = [[9, -9], [47, -9], [48.5, -3], [48, 5], [48, 12], [47, 20], [45, 27], [9, 27]];
    // sized at 4 mm and 33 mm above the desk; carries the slope on to any floor
    k = (W_FLOOR - 4) / 29;
    h = W_BLOCK_TOP - W_FLOOR;
    translate([0, 0, W_FLOOR]) mirror([s < 0 ? 1 : 0, 0, 0]) hull() {
        linear_extrude(1e-3) polygon([for (i = [0:7]) low[i] + k * (high[i] - low[i])]);
        translate([0, 0, h - 1e-3]) linear_extrude(1e-3) polygon(high);
    }
}

// ===== Foam cutting template ================================================
module foam_template() {
    module oval(inset) scale([FOAM_RX - FOAM_FIT - inset, FOAM_RY - FOAM_FIT - inset]) circle(1, $fn = 180);
    // 0.4 mm bevel keeps the spread first layer out of the knife's way
    a = FOAM_RX - FOAM_FIT;
    b = FOAM_RY - FOAM_FIT;
    linear_extrude(0.4, scale = [a / (a - 0.4), b / (b - 0.4)]) oval(0.4);
    translate([0, 0, 0.4]) linear_extrude(3.6) oval(0);
    translate([0, 0, 3.9]) linear_extrude(10.1) difference() { oval(6); oval(8); }
    translate([0, 0, 3.9]) rotate_extrude($fn = 96) difference() {
        square([17, 32.1]);
        translate([17, 5.1]) circle(5, $fn = 64);
        translate([12, 5.1]) square([10, 40]);
        translate([12, 32.1]) rotate(45) square(2 * sqrt(2), center = true);
    }
}

// ===== Preview ==============================================================
module preview() {
    body_to_desk() {
        color("#8a919c") body();
        color("#3c4148") front_ring();
        color("#15171a") cyl(POCKET_R - 0.4, LEDGE_TOP, GLASS_FRONT);
        if (!KIT) color("#b8bcc2") speaker_cup();
    }
    if (base == "foam") color("#2f3338") translate([0, 0, FOAM_DEPTH - foam_thickness]) foam_ellipse(0, foam_thickness, -FOAM_FIT);
    if (weight == "washers") { color("#e08a3c") washer_tray(); color("#c9ced6") washer_stack(); }
    if (weight == "blocks") color("#e08a3c") { dense_block(1); dense_block(-1); }
}

// ===== Output ===============================================================
module posed(rot, lift) if (print_pose) translate([0, 0, lift]) rotate(rot) children(); else children();

if (part == "preview") preview();
else if (part == "body") posed([0, 0, 0], -BACK_Z) body();
else if (part == "front_ring") posed([180, 0, 0], FACE_Z) front_ring();
else if (part == "gasket") posed([0, 0, 0], -GLASS_FRONT) gasket();
else if (part == "speaker_cup") posed([90, 0, 0], -D_Y_FLOOR) speaker_cup();
else if (part == "speaker_seal") posed([90, 0, 0], -D_Y_SEAT) speaker_seal();
else if (part == "washer_tray") posed([0, 0, 0], -W_FLOOR) washer_tray();
else if (part == "washer_cap") washer_cap();
else if (part == "dense_block_left") posed([180, 0, 0], W_BLOCK_TOP) dense_block(-1);
else if (part == "dense_block_right") posed([180, 0, 0], W_BLOCK_TOP) dense_block(1);
else if (part == "foam_template") foam_template();
