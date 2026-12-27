// StemVolt: logger box, electrode cups and soil electrode sleeve (revision 3: rounded, ribbed, lighter parts)
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// The cup holds a gel bridge against the stem; wrap with breathable tape. Never clamp the stem tightly.
// Revision 3 (2026-12-18): holes, seats, fits and overall sizes are unchanged; checked with parts_check.json.
include <oasis_lib.scad>
part = "all";  // "all" or one of: box-base, box-lid, stem-cup, soil-sleeve
// ---------- revision 3 helpers ----------
// Prism with a 0.6 mm chamfer on the bed edge and a softened top edge; children() is a convex 2D shape.
module soft_prism(h, c=0.6, t=0.8) {
  hull() {
    linear_extrude(height=c) offset(delta=-c) children();
    translate([0, 0, c]) linear_extrude(height=h - c - t) children();
    translate([0, 0, h - eps]) linear_extrude(height=eps) offset(delta=-t) children();
  }
}
// Lid-post ears end in a corbel (55 degrees, prints without support) instead of running down to the bed.
module ear_relief(ix, iy, iz, wall=2.4, drop=18) {
  ox = ix + 2*wall; oy = iy + 2*wall; z0 = iz + wall - drop;
  for (p = lid_posts(ox, oy)) {
    n = p[1] < 0 ? [0, -1] : p[1] > oy ? [0, 1] : [1, 0];          // outward normal of that wall
    w = n[0] == 0 ? [p[0], n[1] < 0 ? 0 : oy] : [ox, p[1]];          // point on the wall face
    translate([w[0], w[1], 0]) rotate([0, 0, atan2(n[1], n[0])])    // local x = outward
      rotate([90, 0, 0]) linear_extrude(height=20, center=true)
        polygon([[0, -1], [0, z0], [8, z0 + 8*tan(55)], [10, z0 + 8*tan(55)], [10, -1]]);
  }
}

module logger_base() {
  difference() { enc_base(118, 76, 32, glands=3); ear_relief(118, 76, 32); }
  translate([18, 8, 2.3]) board_rails(64, 25.8);                       // ESP32-S3 DevKitC-1
  translate([22, 44, 2.3]) board_posts([[0,0],[34,0],[0,18],[34,18]]);  // microSD breakout
  translate([70, 46, 2.3]) board_posts([[0,0],[32,0],[0,17],[32,17]]);  // DS3231 module
}
module logger_lid() { enc_lid(118, 76); }

// Cup: turned profile with a chamfered foot and rounded rim; wings waisted and softened.
module wing_2d() {
  offset(r=-1.5) offset(r=1.5) union() {
    for (s=[-1, 1]) translate([s * 16, 0]) hull() for (x=[-2, 2], y=[-2, 2]) translate([x, y]) circle(r=2);
    square([30, 6], center=true);
  }
}
module stem_cup() {                 // shallow cup with two tape wings
  difference() {
    union() {
      rotate_extrude($fn=96) polygon([[0, 0], [8.4, 0], [9, 0.6], [9, 8.4], [8.4, 9], [0, 9]]);
      hull() {
        linear_extrude(height=0.5) offset(delta=-0.5) wing_2d();
        translate([0, 0, 0.5]) linear_extrude(height=1.5) wing_2d();
      }
    }
    translate([0,0,2]) cylinder(d=12.4, h=10);
    translate([0,0,4]) rotate([0,90,0]) cylinder(d=4, h=20);
    for (x=[-16, 16]) translate([x, 0, 0]) hull() for (y=[-1.3, 1.3]) translate([0, y, 0]) cylinder(d=2.4, h=8, center=true);
  }
}
// Sleeve: 2.5 mm tube with three soil ribs (contact diameter still 22 mm), a foot band, a 50-degree
// cone under the collar and a cone-topped bore instead of flat ceilings.
module soil_sleeve() {              // protects the buried gel bridge, open at the bottom
  difference() {
    union() {
      rotate_extrude($fn=96) polygon([[0, 0], [10.6, 0], [11, 0.4], [11, 3], [10, 4.2], [10, 64], [15, 70], [15, 72.4], [14.4, 73], [0, 73]]);
      for (a=[0:120:240]) rotate(a) hull() for (z=[3, 66]) translate([9.5, 0, z]) cylinder(d=3, h=eps);
      for (a=[0:120:240]) rotate(a) translate([9.5, -1.5, 3]) cube([1.5, 3, 63]);
    }
    translate([0,0,-1]) cylinder(d=15, h=62);
    translate([0,0,61 - eps]) cylinder(d1=15, d2=6, h=4.5 * tan(50));
    translate([0,0,55]) cylinder(d=6, h=30);
    for (a=[0:60:300], z=[8, 20, 32]) translate([0,0,z]) rotate([90,0,a]) cylinder(d=4, h=14);
  }
}

mat_scale() if (part == "box-base") logger_base();
mat_scale() if (part == "box-lid") logger_lid();
mat_scale() if (part == "stem-cup") stem_cup();
mat_scale() if (part == "soil-sleeve") soil_sleeve();
mat_scale() if (part == "all") {
  translate([0, 0, 0]) logger_base();
  translate([0, 95, 0]) logger_lid();
  translate([160, 20, 0]) stem_cup();
  translate([160, 70, 0]) soil_sleeve();
}
