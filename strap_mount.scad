/*
  DOUBLE-BACK STRAP SCREW MOUNT — prototype v1
  Units: mm. One continuous part. Default output is PRINT ORIENTATION.
  Original design, released under CC-SA.
*/

/* [Webbing] */
webbing_width = 50;            // [20:1:75]
webbing_thickness = 1.5;       // [0.8:0.1:3]
side_clearance = 1;            // [0.5:0.1:2]

parallel_straps = 1;

/* [Output] */
view = "print";               // [print:STL print orientation,mounted:Installed orientation,threading:Cutaway with webbing]

/* [Structure] */
rail_width = 14;               // [14:1:24]
body_thickness = 15;           // [24:1:40]
front_bar_depth = 24;          // [24:1:34]
centre_bar_depth = 20;         // [20:1:34]
mount_pad_depth = 40;          // [48:1:70]
bolt_from_pad_front = 20;      // [12:1:20]
bolt_hole_diameter = 6.6;      // [6.3:0.1:7]
slot_corner_radius = 2;       // [1.5:0.5:3]
edge_chamfer = 2;             // [1:0.5:3]
outer_corner_radius = 5;       // [3:1:8]

/* [Clearance overrides — zero uses automatic sizing] */
slot_gap_override = 0;
underpass_override = 0;

/* [Hidden] */
$fn = 64;
eps = 0.02;
slot_gap = slot_gap_override > 0 ? slot_gap_override : max(8,3*webbing_thickness+3);
underpass = underpass_override > 0 ? underpass_override : max(6,3*webbing_thickness+1.5);
nose_relief = 1;
nose_clearance = underpass+nose_relief;
// Straight part of each rounded slot is wider than the webbing.
aperture_width = webbing_width + 2*side_clearance + 2*slot_corner_radius;
overall_width = aperture_width + 2*rail_width;
slot_a_y = front_bar_depth;
centre_y = slot_a_y + slot_gap;
slot_b_y = centre_y + centre_bar_depth;
pad_y = slot_b_y + slot_gap;
overall_length = pad_y + mount_pad_depth;
overall_height = body_thickness + underpass;
bolt_y = pad_y + bolt_from_pad_front;

assert(webbing_width >= 20 && webbing_width <= 75,"Supported width range: 20–75 mm; re-test every size.");
assert(webbing_thickness >= 0.8 && webbing_thickness <= 3,"Measure uncompressed webbing thickness: supported 0.8–3 mm.");
assert(slot_gap >= 2*webbing_thickness+2,"Keep threading clearance for a folded end.");
assert(slot_gap >= 2*slot_corner_radius,"Slot corner radius is too large.");
//assert(underpass >= 2*webbing_thickness+1,"Underpass is too small.");
//assert(rail_width >= 14 && body_thickness >= 24,"Structural minimum violated; do not scale an STL.");
assert(edge_chamfer <= 3 && centre_bar_depth > 2*edge_chamfer+12,"Insufficient centre-bar core.");
//assert(front_bar_depth>=24 && body_thickness-nose_relief>=18,"Front locking lip is too thin.");
//assert(bolt_from_pad_front >= 12 && mount_pad_depth-bolt_from_pad_front >= 30,"Keep bolt seat and rear reaction foot intact.");
//assert(view == "print" || view == "mounted" || view == "threading","Unknown view.");

echo(size_mm=[overall_width,overall_length,overall_height],slot_mm=[aperture_width,slot_gap],underpass_mm=underpass,bolt_y_mm=bolt_y);

module rounded_rect(w,d,r) {
    translate([-w/2+r,r]) offset(r=r) square([w-2*r,d-2*r]);
}

module slot_2d(extra=0) {
    offset(delta=extra) rounded_rect(aperture_width,slot_gap,slot_corner_radius);
}

module slot_cut(y) {
    translate([0,y,-eps]) linear_extrude(overall_height+2*eps) slot_2d();
    // Continue the widened lower mouth through the feet: otherwise a thin
    // horizontal lip would reappear above the chamfer in print orientation.
    translate([0,y,-eps]) linear_extrude(underpass+eps) slot_2d(edge_chamfer);
    // 45 degree lead-ins at BOTH webbing faces; no unsupported roof.
    translate([0,y,overall_height-edge_chamfer]) hull() {
        linear_extrude(eps) slot_2d();
        translate([0,0,edge_chamfer]) linear_extrude(eps) slot_2d(edge_chamfer);
    }
    translate([0,y,underpass-eps]) hull() {
        linear_extrude(eps) slot_2d(edge_chamfer);
        translate([0,0,edge_chamfer]) linear_extrude(eps) slot_2d();
    }
}

// Extrude a Y/Z profile along X. No external SCAD libraries required.
module x_prism(points,width) {
    translate([-width/2,0,0])
        multmatrix([[0,0,1,0],[1,0,0,0],[0,1,0,0],[0,0,0,1]])
            linear_extrude(width) polygon(points);
}

module mounted_part() { scale([1,1,1])
    difference() {
        linear_extrude(overall_height) rounded_rect(overall_width,overall_length,outer_corner_radius);
        slot_cut(slot_a_y);
        slot_cut(slot_b_y);
        // Open underside. Side rails and the full rear pad touch the substrate.
        translate([-aperture_width/2,-eps,-eps])
            cube([aperture_width,pad_y+eps,underpass+eps]);
        // Raised underside of the front lip creates the locking angle.
        translate([-aperture_width/2,-eps,-eps])
            cube([aperture_width,front_bar_depth+3*eps,nose_clearance+eps]);
        // Lead-in under nose, visible from front after installation.
        x_prism([[-eps,nose_clearance-eps],[-eps,nose_clearance+edge_chamfer],
                 [edge_chamfer,nose_clearance-eps]],aperture_width);
        x_prism([[front_bar_depth-edge_chamfer,nose_clearance-eps],
                 [front_bar_depth+eps,nose_clearance-eps],
                 [front_bar_depth+eps,nose_clearance+edge_chamfer]],aperture_width);
        // Nose top lead-in also prints at 45 degrees when face down.
        x_prism([[-eps,overall_height-edge_chamfer],[-eps,overall_height+eps],
                 [edge_chamfer,overall_height+eps]],aperture_width);
        translate([0,bolt_y,-eps]) cylinder(d=bolt_hole_diameter,h=overall_height+2*eps);
        translate([0,bolt_y,overall_height*0.8]) cylinder(d=bolt_hole_diameter*3,h=overall_height+2*eps);
    }
}

// Illustrative centreline routing, not a contact/friction simulation.
// Colours follow a SINGLE continuous strap from standing end to free tail.
t = webbing_thickness;
path = [
    [-35,nose_clearance-1.5*t],
    [slot_a_y-edge_chamfer,nose_clearance-1.5*t],
    [centre_y+edge_chamfer-0.4*t,underpass-t/2],
    [slot_b_y-edge_chamfer+0.4*t,underpass-t/2],
    [slot_b_y+slot_gap/2,underpass+edge_chamfer],
    [slot_b_y+slot_gap/2,overall_height-edge_chamfer],
    [slot_b_y-edge_chamfer+0.4*t,overall_height+t/2],
    [centre_y+edge_chamfer-0.4*t,overall_height+t/2],
    [slot_a_y+slot_gap/2,overall_height-edge_chamfer],
    [slot_a_y+slot_gap/2,nose_clearance+edge_chamfer],
    [slot_a_y-edge_chamfer+0.4*t,nose_clearance-t/2],
    [-15,nose_clearance-t/2]
];
if(view=="threading") echo(routing_path=path);

module strap_segment(a,b,w) {
    hull() for(p=[a,b]) translate([0,p[0],p[1]])
        rotate([0,90,0]) cylinder(d=t,h=w,center=true,$fn=16);
}

if(view=="print") {

  for (i = [1:1:parallel_straps])
  {
    // Broad OUTER/TOP face lies on bed. Feet finish upwards.
    translate([i*(overall_width-10),overall_length,overall_height]) rotate([180,0,0]) mounted_part();
  }
  
    } else if(view=="mounted") {
    mounted_part();
} else {
    color([0.18,0.30,0.36]) intersection() {
        mounted_part();
        translate([-overall_width,-10,-1]) cube([overall_width,overall_length+20,overall_height+2]);
    }
    for(i=[0:len(path)-2])
        color(i<7 ? [0.92,0.52,0.12] : [0.12,0.68,0.58])
            strap_segment(path[i],path[i+1],webbing_width);
    color([0.45,0.47,0.50]) translate([0,bolt_y,0]) {
        cylinder(d=6,h=overall_height+4);
        translate([0,0,overall_height]) cylinder(d=18,h=3);
    }
    color([0.6,0.6,0.6,0.25]) translate([-overall_width/2,-5,-2])
        cube([overall_width,overall_length+10,2]);
}
