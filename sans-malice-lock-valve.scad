// ============================================================
//  « Sans Malice » — Lock & Valve, parametric reference model
//  Companion to Sheet Nº 04 (Rev A) — 2026-08-20
//
//  DATUM (all mm):  X0 = breech shoulder face (rear end of barrel
//  tube), +X toward muzzle.  Y0 = bore centerline, +Y up.
//  Z0 = center-plate mid-plane.
//
//  Units: mm.  $fn kept moderate; raise for export.
//  Parts: valve_body(), poppet(), striker(), trigger_lever(),
//         lock_assembly() (everything in datum position).
//
//  NOTE: this models the NEW lock/valve parts.  The center plate,
//  cheeks, barrel etc. are per Sheets 01/03 + Rev B deltas listed
//  on Sheet 04.  Export STL per part, or use the 2D projections
//  at the bottom for DXF (striker / trigger are flat 3 mm steel).
// ============================================================

$fn = 64;

// ---------- shared datum constants (keep in sync w/ Sheet 04) ----
VALVE_ANGLE   = 35;              // valve axis, deg above bore axis, rising forward
STEM_TIP      = [-12.2, 1.5];    // strike point S (X,Y)
FACE_CENTER   = [-14.2, 0.0];    // valve face center (stem protrudes 2.5)
SHAFT_POS     = [-21, 14];       // cock/striker shaft P, dia 5
TRIGGER_PIVOT = [-33, -25];      // trigger pivot T, dia 3
NOTCH_R       = 15;              // sear notch radius on striker, from P
STRIKE_R      = 15.3;            // striker toe radius, from P
COCK_ROT      = 55;              // rotation full-cock -> strike, deg
SAFETY_POS    = [-36.5, -15.5];  // cross-bolt dia 5

// ---------- valve body dims -------------------------------------
VB_OD        = 14;    // body dia (proud 2/side of 10 mm plate, cheek coves clamp)
VB_LEN       = 24;    // face to tail
FACE_WEB     = 3;     // stem-guide web at face
GALLERY_L    = 4;     // exhaust gallery behind face web
GALLERY_D    = 5;
SEAT_WEB     = 3;     // seat web
SEAT_HOLE    = 3.2;   // seat orifice (stem passes, relieved)
GUIDE_HOLE   = 3.2;   // stem guide in face web (leak annulus is downstream)
CHAMBER_D    = 9;     // chamber bore
CHAMBER_L    = 12;
TAIL_TAP_D   = 7;     // M8x1 tap drill for inlet plug
TAIL_TAP_L   = 6;
EXH_HOLE     = 2.0;   // face exhaust, offset R4 from axis
EXH_OFFSET   = 4;
FILL_PORT_D  = 4.1;   // radial capillary port into chamber
FILL_PORT_Z  = 16;    // from face, along axis
ORING_CB_D   = 6;     // face counterbore for 4x1 o-ring around exhaust
ORING_CB_DP  = 0.7;

// ---------- helper: place a child along the valve axis ----------
// local frame: +Z along axis from FACE toward TAIL (rear-down)
module on_valve_axis() {
  translate([FACE_CENTER[0], FACE_CENTER[1], 0])
    rotate([0, 0, VALVE_ANGLE])       // tilt in XY plane
      rotate([0, -90, 0])             // local +Z runs rear-down along axis
        children();
}

// =================================================================
//  VALVE BODY — brass round bar dia14 x 24, all drill-press ops
//  Machining order (see Sheet 04): face first, flip, tail ops,
//  radial port last.  Stem hole / seat / gallery coaxial +-0.15.
// =================================================================
module valve_body() {
  difference() {
    cylinder(d = VB_OD, h = VB_LEN);

    // --- from FACE (z=0) ---
    cylinder(d = GUIDE_HOLE, h = FACE_WEB + 0.1);                     // stem guide
    translate([0, EXH_OFFSET, -0.1])
      cylinder(d = EXH_HOLE, h = FACE_WEB + 0.2);                     // exhaust to plate joint
    translate([0, EXH_OFFSET, -0.05])
      cylinder(d = ORING_CB_D, h = ORING_CB_DP);                      // 4x1 o-ring gland
    // gallery
    translate([0, 0, FACE_WEB]) cylinder(d = GALLERY_D, h = GALLERY_L);
    // seat orifice
    translate([0, 0, FACE_WEB + GALLERY_L - 0.05])
      cylinder(d = SEAT_HOLE, h = SEAT_WEB + 0.1);

    // --- from TAIL (z=VB_LEN) ---
    translate([0, 0, FACE_WEB + GALLERY_L + SEAT_WEB])
      cylinder(d = CHAMBER_D, h = CHAMBER_L + 0.05);                  // chamber ~0.95 cc total
    translate([0, 0, VB_LEN - TAIL_TAP_L])
      cylinder(d = TAIL_TAP_D, h = TAIL_TAP_L + 0.1);                 // M8x1 inlet plug tap

    // --- radial capillary fill port ---
    translate([0, 0, FILL_PORT_Z])
      rotate([90, 0, 0]) cylinder(d = FILL_PORT_D, h = VB_OD);        // pot dia4 x dia2.5 brass line, Loctite 638
  }
}

// =================================================================
//  POPPET — M3 brass screw, shank relieved to dia2.2 through seat
//  zone; 3x1.5 o-ring under head = seat face; M3 brass dome nut on
//  the stem = strike face + protrusion adjust.
//  Modeled closed (o-ring on seat web).
// =================================================================
module poppet() {
  head_z = FACE_WEB + GALLERY_L + SEAT_WEB;   // chamber side of seat web
  color("goldenrod") {
    // stem: through seat, gallery, guide; tip protrudes 2.5 past face
    translate([0, 0, -2.5]) cylinder(d = 2.9, h = 2.5 + FACE_WEB + 0.5);    // full M3 in guide
    translate([0, 0, FACE_WEB + 0.5]) cylinder(d = 2.2, h = GALLERY_L + SEAT_WEB); // relieved zone
    // head dia5.5 inside chamber
    translate([0, 0, head_z + 1.5]) cylinder(d = 5.5, h = 2);
    // dome nut (strike face)
    translate([0, 0, -4.5]) cylinder(d = 5.4, h = 2.4, $fn = 6);
  }
  // 3x1.5 o-ring (seat seal, contact line ~dia4.3)
  color("firebrick") translate([0, 0, head_z + 0.75])
    rotate_extrude() translate([2.25, 0]) circle(d = 1.5);
  // return spring, dia6 x 0.5 wire (schematic)
  color("silver") translate([0, 0, head_z + 3.5]) cylinder(d = 6, h = CHAMBER_L - 5, $fn = 24);
}

// =================================================================
//  STRIKER — 3 mm mild steel, runs inside plate through-slot,
//  keyed (D-flat) to dia5 shaft at P.  Toe strikes stem at S after
//  55 deg fall.  Notch at R15: depth 0.8, face angle +3 deg
//  (positive = safe).  Polish notch + toe, light oil.
//  2D profile — cut from the projection below.
// =================================================================
module striker_2d() {
  difference() {
    union() {
      circle(d = 12);                                    // hub
      // toe arm to strike radius 15.3 toward S (local frame: S at angle -55.6deg)
      rotate(-56) translate([0, -3]) square([STRIKE_R + 1.5, 6]);
      rotate(-56) translate([STRIKE_R, 0]) circle(d = 6); // toe pad
      // breast lobe carrying the sear notch at R15, ~-109 deg
      rotate(-109) translate([0, -3.5]) square([NOTCH_R + 1, 7]);
      rotate(-109) translate([NOTCH_R - 1, 0]) circle(d = 7);
    }
    // shaft bore dia5 with D-flat key
    difference() { circle(d = 5); translate([1.9, -3]) square(6); }
    // sear notch: 0.8 deep, +3 deg face (cut as a small wedge)
    rotate(-109) translate([NOTCH_R, -0.4])
      rotate(3) square([2.5, 0.8]);
  }
}
module striker() { linear_extrude(3, center = true) striker_2d(); }

// =================================================================
//  TRIGGER — 3 mm steel, Z-form: blade in the bow, corridor leg
//  rising behind the valve tail, nose arm forward-up to the
//  striker notch at C ~ (-29.5, +2).  Pivot dia3 H7 at T.
//  All coordinates in datum frame relative to T.
// =================================================================
module trigger_2d() {
  // key stations rel. to T = (-33,-25):
  //   nose tip  C' = ( 3.5, 27)   [datum (-29.5, +2)]
  //   corridor  K  = (-6.0, 13)   [datum (-39,   -12)]
  //   blade tip B  = (11.0,-15)   [datum (-22,   -40)]
  difference() {
    union() {
      circle(d = 8);                                     // pivot boss
      hull() { circle(d = 7); translate([-6, 13]) circle(d = 6); }        // up-rear leg
      hull() { translate([-6, 13]) circle(d = 6); translate([3.5, 27]) circle(d = 4); } // nose arm
      hull() { circle(d = 7); translate([11, -15]) circle(d = 5); }       // blade
      translate([11, -15]) rotate(-20) translate([0, -3]) square([4, 8]); // blade curl
    }
    circle(d = 3);                                       // pivot hole dia3 H7
    // sear nose: flat face, engagement 0.8 at the tip
    translate([3.5, 27]) rotate(42) translate([0.6, -4]) square([4, 8]);
  }
}
module trigger_lever() { linear_extrude(3, center = true) trigger_2d(); }

// =================================================================
//  ASSEMBLY — everything in datum position (side view = XY)
// =================================================================
module lock_assembly(cocked = true) {
  // valve group on its axis
  on_valve_axis() {
    color("gold") valve_body();
    poppet();
  }
  // striker on shaft at P (rotated back COCK_ROT if cocked)
  translate([SHAFT_POS[0], SHAFT_POS[1], 0])
    rotate([0, 0, cocked ? COCK_ROT : 0])
      color("dimgray") striker();
  // shaft
  translate([SHAFT_POS[0], SHAFT_POS[1], 0])
    rotate([90, 0, 0]) color("silver") cylinder(d = 5, h = 36, center = true);
  // trigger at T
  translate([TRIGGER_PIVOT[0], TRIGGER_PIVOT[1], 0])
    color("dimgray") trigger_lever();
  // safety cross-bolt
  translate([SAFETY_POS[0], SAFETY_POS[1], 0])
    rotate([90, 0, 0]) color("darkred") cylinder(d = 5, h = 24, center = true);
  // bore centerline + breech face (reference)
  color("tan", 0.3) translate([0, -0.25, -0.1]) cube([60, 0.5, 0.2]);
  color("tan", 0.3) translate([-0.1, -20, -0.25]) cube([0.2, 40, 0.5]);
}

// ---------- what to render ----------
lock_assembly(cocked = true);

// ---------- DXF exports (uncomment ONE, render, File>Export>DXF) --
// striker_2d();
// trigger_2d();
