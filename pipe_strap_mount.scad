/*
  Pipe strap mounts, mm. X crosses the pipes, Y follows their axes, Z is up.
  Thread the pipes axially through the end cheeks. See the threading view
  and README for the double-back and bonded brake liner.
*/

/* [Mount] */
mount_style = "single";      // [single,bridge,cradle]
pipe_od = 33.7;              // Measured outside diameter (25 NB default)
pipe_spacing = 150;          // [50:1:400] Centre to centre
load_diameter = 120;         // Round load in the cradle
parallel_straps = 1;         // [1:1:5]
webbing_width = 25;          // [20:1:75]
webbing_thickness = 1.5;     // [0.8:0.1:3]
side_clearance = 1;          // Clearance per edge of the webbing

/* [Hardware] */
brake_thickness = 2;         // Thickness of bonded rubber or TPU liner
screw_depth = 10;            // [5:1:15] Guide length from outside to pipe bore

/* [Output] */
view = "print";              // [print,mounted,threading,brake]

/* [Hidden] */
$fn = 64;
eps = 0.02;
single = mount_style == "single";
cradle = mount_style == "cradle";
r = pipe_od/2;
t = webbing_thickness;
bore_r = r + 0.6;
cheek_r = bore_r + screw_depth;
end_cheek = 11;
divider = 5;
lane = webbing_width + 2*side_clearance;
width = 2*end_cheek + parallel_straps*lane + (parallel_straps-1)*divider;
function lane_y(i) = -width/2 + end_cheek + lane/2 + i*(lane+divider);

// In each bay the lined shoe also carries the nose of the double-back.
// The loaded layer bends over the tail at the inboard lip of this nose.
bar_r = 4;
slot = max(6, 2*t + 3);
lip_x = -r + bar_r;
nose_end = r*0.35;
bar_x = nose_end + 2*bar_r + slot;
nose_z = r + brake_thickness + 6;
brake_angle = 48;
shoe_r = r + brake_thickness;
deck_r = 5;
station_x = single ? 0 : pipe_spacing/2;
anchor_x = -r - (2*bar_r + slot) - bar_r - 9;
anchor_z = r+2;

// The curved deck is a circular sweep with rolled lips and flat extensions
// to the fairleads. Raise the lips just enough to clear the inboard webbing.
seat_r = load_diameter/2 + 0.4;
sweep_r = seat_r + deck_r;
half_chord = min(station_x, sweep_r*sin(60));
seat_angle = cradle ? asin(half_chord/sweep_r) : 0;
inner_x = min(half_chord, max(0, station_x-r-2*t));
drop_at_lock = cradle ? sqrt(sweep_r*sweep_r-inner_x*inner_x)
                        - sweep_r*cos(seat_angle) : 0;
land_z = nose_z + bar_r + 2*t + 5 + deck_r + drop_at_lock;
arc_z = land_z + sweep_r*cos(seat_angle);
// Keep the tangent from the tube to the deck outside the round lock bar,
// including when a steep cradle needs a taller outboard land.
fair_x = max(bar_x + bar_r + 10, (r-deck_r)/cos(38) + land_z*tan(38));
left_tip = single ? anchor_x+deck_r-bar_r : -station_x-fair_x;
right_tip = station_x + fair_x;

assert(single || cradle || mount_style=="bridge", "Unknown mount_style");
assert(view=="print" || view=="mounted" || view=="threading" || view=="brake",
       "Unknown view");
assert(pipe_od >= 20 && brake_thickness >= 1 && brake_thickness <= 4,
       "Use a pipe OD of at least 20 mm and a 1-4 mm liner");
assert(single || pipe_spacing >= pipe_od + 4*t + 3,
       "Leave room between the pipes for both folded tails");
assert(!cradle || load_diameter >= 20, "Cradle load diameter must be at least 20 mm");
assert(parallel_straps >= 1 && floor(parallel_straps)==parallel_straps);
assert(webbing_width >= 20 && webbing_width <= 75 && t >= 0.8 && t <= 3);
assert(side_clearance >= 0.5 && screw_depth >= 5 && screw_depth <= 15);

function polar(c, radius, a) = c + radius*[cos(a),sin(a)];
function arc(c, radius, a, b, step=4) =
    let(n=max(1,ceil(abs(b-a)/step)))
    [for(i=[0:n]) polar(c,radius,a+(b-a)*i/n)];

// Extrude an X/Z section symmetrically about a chosen pipe-axis position.
module across(w, y=0) {
    translate([0,y,0]) rotate([90,0,0]) linear_extrude(w,center=true) children();
}

module disc(p, radius) { translate(p) circle(r=radius); }

module stations() {
    translate([station_x,0,0]) children();
    if (!single) mirror([1,0,0]) translate([station_x,0,0]) children();
}

module liner_section() {
    polygon(concat(arc([0,0], r, 90-brake_angle,90+brake_angle),
                   arc([0,0], shoe_r,90+brake_angle,90-brake_angle)));
}

module nose_section() {
    union() {
        hull() for(x=[lip_x,nose_end]) disc([x,nose_z],bar_r);
        polygon(concat(arc([0,0],shoe_r,90+brake_angle,90-brake_angle),
                       [[nose_end,nose_z],[lip_x,nose_z]]));
    }
}

module cheek_outline() {
    union() {
        circle(r=cheek_r);
        hull() {
            disc([0,r/2],bar_r);
            for(x=[lip_x,nose_end]) disc([x,nose_z],bar_r+1);
            disc([bar_x,nose_z+t],bar_r+1);
            // The deck crosses this post on its flat outboard land.
            disc([fair_x-5,land_z-4],bar_r);
        }
        if(single) hull() {
            disc([0,r/2],bar_r);
            disc([anchor_x,anchor_z],bar_r+1);
            disc([anchor_x+2*bar_r+slot,anchor_z-t],bar_r+1);
            disc([left_tip+5,land_z-4],bar_r);
        }
    }
}

module cheek(w,y) {
    across(w,y) difference() {
        union() {
            translate([station_x,0]) cheek_outline();
            if(!single) mirror([1,0]) translate([station_x,0]) cheek_outline();
        }
        for(x=single ? [0] : [-station_x,station_x]) disc([x,0],bore_r);
    }
}

module lock_bars() {
    // Bury the ends in the cheeks, clear of their exterior planar faces.
    across(width-end_cheek) {
        nose_section();
        disc([bar_x,nose_z+t],bar_r);
        if(single) {
            disc([anchor_x,anchor_z],bar_r);
            disc([anchor_x+2*bar_r+slot,anchor_z-t],bar_r);
        }
    }
}

// Rounded rectangle in the radial/axial plane. Its ends fillet both long
// edges of the load face, including along the entire circular cradle.
module deck_section() {
    edge_r = 2.5;
    offset(r=edge_r) square([2*(deck_r-edge_r),width-2*edge_r],center=true);
}

module rolled_tip(x) {
    translate([x,0,land_z]) rotate([90,0,0]) rotate_extrude()
        intersection() {
            deck_section();
            translate([0,-width/2-1]) square([deck_r+1,width+2]);
        }
}

module deck() {
    if(cradle) {
        translate([0,0,arc_z]) rotate([90,0,0]) rotate([0,0,270-seat_angle])
            rotate_extrude(angle=2*seat_angle,$fn=max(96,ceil(2*PI*sweep_r/2)))
                translate([sweep_r,0]) deck_section();
        for(s=[-1,1]) hull() {
            rolled_tip(s*half_chord);
            rolled_tip(s*right_tip);
        }
    } else hull() {
        rolled_tip(left_tip);
        rolled_tip(right_tip);
    }
}

// Two 6 mm guides on each axial end cheek. They open radially into the bore
// so screws can engage the pipe. Both entries are below the load and web.
module screw_guides() {
    for(s=[-1,1], angle=[-24,24])
        translate([0,s*(width-end_cheek)/2,0]) rotate([0,angle,0])
            translate([0,0,-cheek_r-1]) cylinder(d=6,h=screw_depth+2);
}

module body() {
    difference() {
        union() {
            for(s=[-1,1]) cheek(end_cheek,s*(width-end_cheek)/2);
            if(parallel_straps>1) for(i=[0:parallel_straps-2])
                cheek(divider,lane_y(i)+(lane+divider)/2);
            stations() lock_bars();
            deck();
        }
        stations() screw_guides();
    }
}

// Sectional threading illustration. All points are webbing centrelines.
// The two passes over the nose are one webbing thickness apart.
function lock_standing(first,last,z) =
    let(roll=bar_r+t/2, outer=roll+t, x=last+2*bar_r+slot)
    concat(arc([first,z],outer,180,90), arc([x,z+t],roll,90,-90));
function lock_return(first,last,z) =
    let(roll=bar_r+t/2, x=last+2*bar_r+slot, turn=1.5, bottom=z+t-roll)
    concat([[x,bottom]],
           arc([last+roll+turn,bottom+turn],turn,-90,-180),
           arc([last,z],roll,0,90), arc([first,z],roll,90,180));

// Outward common tangent of two circles, normal angle in the X/Z sketch.
function tangent(a,ra,b,rb) =
    atan2(b[1]-a[1],b[0]-a[0]) - acos((ra-rb)/norm(b-a));
demo_center = [single ? (left_tip+right_tip)/2 : 0,
               cradle ? arc_z-0.4 : land_z+deck_r+(single ? 32 : pipe_spacing/3)];
demo_r = cradle ? seat_r-0.4 : (single ? 32 : pipe_spacing/3);
pipe_normal = tangent([0,0],r,[fair_x,land_z],deck_r);
tip_normal = tangent([right_tip,land_z],deck_r+t,demo_center,demo_r);
touches_tip = tip_normal >= pipe_normal;
load_normal = touches_tip ? tip_normal
    : tangent([station_x,0],r+t,demo_center,demo_r);
left_normal = single ? 180-tangent([-left_tip,land_z],deck_r+t,
                                   [-demo_center[0],demo_center[1]],demo_r)
                     : 180-load_normal;
tail_on_deck = 16;

module ribbon(path) {
    across(webbing_width,lane_y(0)) union() {
        for(i=[0:len(path)-2]) hull() {
            disc(path[i],t/2);
            disc(path[i+1],t/2);
        }
    }
}

module pipe_web() {
    color("DarkOrange") ribbon(lock_standing(lip_x,nose_end,nose_z));
    color("DarkOrange") ribbon(concat(
        [[lip_x-bar_r-1.5*t,nose_z]],
        arc([0,0],r+1.5*t,180,360+(touches_tip ? pipe_normal : load_normal)),
        touches_tip ? arc([fair_x,land_z],deck_r+1.5*t,pipe_normal,load_normal) : [],
        [polar(demo_center-[station_x,0],demo_r+t/2,load_normal)]));
    // Bring the tail back around the pipe, between tube and standing web,
    // so it can be pulled at the deck edge once the pipe is installed.
    color("SeaGreen") ribbon(concat(lock_return(lip_x,nose_end,nose_z),
        arc([0,0],r+t/2,180,360+pipe_normal),
        arc([fair_x,land_z],deck_r+t/2,pipe_normal,90),
        [[fair_x-tail_on_deck,land_z+deck_r+t/2]]));
}

module webbing() {
    stations() pipe_web();
    color("DarkOrange") ribbon(arc(demo_center,demo_r+t/2,load_normal,left_normal));
    if(single) {
        color("SeaGreen") ribbon(concat(
            [for(p=lock_return(0,0,0)) [anchor_x+p[0],anchor_z-p[1]]],
            arc([left_tip,land_z],deck_r+t/2,180,90),
            [[left_tip+tail_on_deck,land_z+deck_r+t/2]]));
        color("DarkOrange") ribbon([for(p=lock_standing(0,0,0))
                                    [anchor_x+p[0],anchor_z-p[1]]]);
        color("DarkOrange") ribbon(concat([[anchor_x-bar_r-1.5*t,anchor_z]],
            arc([left_tip,land_z],deck_r+1.5*t,180,left_normal),
            [polar(demo_center,demo_r+t/2,left_normal)]));
    }
}

module threading() {
    // Cut at the first strap centre so its brake, pipe and two webbing
    // layers can all be read looking along Y.
    extent = 4*(width + abs(left_tip) + right_tip + abs(land_z) + demo_r);
    intersection() {
        color("SlateGray") body();
        translate([-extent,lane_y(0),-extent]) cube([2*extent,extent,2*extent]);
    }
    stations() {
        color("DimGray") across(webbing_width+1,lane_y(0)) circle(r=r);
        color("FireBrick") across(lane-0.4,lane_y(0)) liner_section();
    }
    color("Silver") across(webbing_width-2,lane_y(0)) disc(demo_center,demo_r);
    webbing();
}

if(view=="print") translate([0,0,width/2]) rotate([90,0,0]) body();
else if(view=="mounted") body();
else if(view=="brake") linear_extrude(lane-0.4) liner_section();
else threading();
