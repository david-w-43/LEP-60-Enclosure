// Configuration variables
// Author: David Way

// Wall thickness (mm)
wall_thickness = 2;

// Module size (mm)
width = 53;
length = 108.5;
height = 22;

cover_length = 78;
cover_width = 43;
shoulder_height = 13.8;

terminal_height = 11;

// Enclosure size (mm)
e_width = 55;
e_length = 135;
e_height = 22;

// Module mounting slots
slot_diameter = 4.5; // mm
post_height = 2;
slot_loc = [3, 6.3]; // x- and y-pos wrt corner

// Tolerance (mm)
tol = 0.1;

// Segments for circle, improves model quality at cost of render time
$fn = 50;

// =====================================================================================================

// Creates the case
case();

// Show the position of the module in the case
% translate([0, 0, wall_thickness])
     color("white", 0.2)
         lep60();

// =====================================================================================================

// Top-level component
module case()
{
    union()
    {    
        difference()
        {
            // Positive space
            translate([(length - e_length)/2, -(wall_thickness + tol/2)])
                cube([e_length, width + tol + 2*wall_thickness, height + 2*wall_thickness]);

            // Negative space
            translate([0, 0, wall_thickness])
                negative();
        }

        // Add the mounting plate
        mounting_plate();

        // Add the mains guard
        mains_guard();
    }

}

// Holds wires in place 
module mains_guard()
{
    guard_width = width + 2*wall_thickness;

    translate([(length - e_length)/2, -wall_thickness, 0])
    difference(){
        cube([wall_thickness, guard_width, terminal_height]);

        // Notches for wires
        translate([0, 0, terminal_height])
        union()
        {
            for (i = [guard_width / 2 - 8,
                      guard_width / 2,
                      guard_width / 2 + 8])
            {
                translate([0, i, 0])
                rotate([0, 90, 0])
                    cylinder(d=4, h=wall_thickness);
            }
            
        }
    }
}

// Negative space, provides ventilation and gives space to slide module inside
module negative()
{
    union()
    {
        lep60();

        // Hole for wires
        translate([(length - cover_length)/2, (width - cover_width)/2])
            minkowski() {
                sphere(r = wall_thickness);
                cube([cover_length, cover_width, height + wall_thickness]);
            }
            

        // Ventilation
        translate([(length - e_length)/2, 0, tol])
        minkowski() {
            sphere(r = tol);
            cube([e_length, width, height]);
        }
    }

} 

// Show the location of the module
module lep60()
{
    hull()
    {
        translate([(length - cover_length)/2, (width-cover_width)/2, shoulder_height])
            cube([cover_length, cover_width, (height - shoulder_height)]);

        cube([length, width, shoulder_height]);
    }
    
}

// Rectangle with mounting posts
module mounting_plate()
{
    // Base
    linear_extrude(wall_thickness)
        square([length, width]);

    translate([0, 0, wall_thickness])
    {
        // Mounting pin (bottom-left)
        mounting_post(slot_loc);

        // top-right
        mounting_post([length, width] - slot_loc);
    }

}

// Creates a mounting post at the specified location
module mounting_post(loc)
{
    translate(loc)
        linear_extrude(post_height)
            circle(d = slot_diameter - tol);
}
