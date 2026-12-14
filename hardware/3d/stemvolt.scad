// StemVolt: logger box, electrode cups and soil electrode sleeve
// CAD drafted and rendered to STL. Not sliced or printed. Licence: CERN-OHL-P-2.0.
// The cup holds a gel bridge against the stem; wrap with breathable tape. Never clamp the stem tightly.
include <oasis_lib.scad>
part = "all";  // "all" or one of: box-base, box-lid, stem-cup, soil-sleeve
module logger_base() {
  enc_base(118, 76, 32, glands=3);
  translate([18, 8, 2.3]) board_rails(64, 25.8);                       // ESP32-S3 DevKitC-1
  translate([22, 44, 2.3]) board_posts([[0,0],[34,0],[0,18],[34,18]]);  // microSD breakout
  translate([70, 46, 2.3]) board_posts([[0,0],[32,0],[0,17],[32,17]]);  // DS3231 module
}
module logger_lid() { enc_lid(118, 76); }

module stem_cup() {                 // shallow cup with two tape wings
  difference() {
    union() { cylinder(d=18, h=9); translate([-20, -4, 0]) rbox(40, 8, 2, 2); }
    translate([0,0,2]) cylinder(d=12.4, h=10);
    translate([0,0,4]) rotate([0,90,0]) cylinder(d=4, h=20);
    for (x=[-16, 16]) translate([x, 0, 0]) cube([2.4, 5, 8], center=true);
  }
}
module soil_sleeve() {              // protects the buried gel bridge, open at the bottom
  difference() {
    union() { cylinder(d=22, h=70); translate([0,0,70]) cylinder(d=30, h=3); }
    translate([0,0,-1]) cylinder(d=15, h=62);
    translate([0,0,55]) cylinder(d=6, h=30);
    for (a=[0:60:300], z=[8, 20, 32]) translate([0,0,z]) rotate([90,0,a]) cylinder(d=4, h=14);
  }
}

if (part == "box-base") logger_base();
if (part == "box-lid") logger_lid();
if (part == "stem-cup") stem_cup();
if (part == "soil-sleeve") soil_sleeve();
if (part == "all") {
  translate([0, 0, 0]) logger_base();
  translate([0, 95, 0]) logger_lid();
  translate([160, 20, 0]) stem_cup();
  translate([160, 70, 0]) soil_sleeve();
}
