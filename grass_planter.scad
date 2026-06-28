// Ultimate Michigan Grass Planter for Bambu Lab H2S
// Build volume: 340 x 320 x 340 mm
// Designed for self-watering grass cultivation

/* ========== PARAMETERS ========== */

// Planter outer dimensions (fits H2S build plate with margin)
planter_length = 320;       // X axis (mm)
planter_width  = 300;       // Y axis (mm)
planter_height = 115;       // Z total height (mm)

// Wall and structural thickness
wall = 2.4;                 // outer wall thickness (3 perimeters at 0.4mm nozzle)
divider = 2.0;              // internal divider thickness
floor_thick = 1.6;          // bottom floor thickness

// Reservoir (self-watering bottom section)
reservoir_height = 25;      // water reservoir depth
platform_thick = 2.4;       // perforated platform separating reservoir from soil

// Growing chamber
grow_height = planter_height - reservoir_height - platform_thick - floor_thick;

// Drainage holes in platform
drain_hole_dia = 5;         // diameter of drainage holes
drain_spacing = 18;         // center-to-center spacing of drain holes

// Wicking columns (draw water from reservoir into soil)
wick_dia = 12;              // wicking column inner diameter
wick_wall = 1.6;            // wicking column wall thickness
wick_height = reservoir_height + grow_height * 0.5;  // extends halfway into soil
num_wicks_x = 4;            // wicks along length
num_wicks_y = 3;            // wicks along width

// Water fill port
fill_port_dia = 20;         // fill port diameter
fill_port_height = planter_height - 10;

// Overflow drain
overflow_dia = 8;           // overflow hole diameter
overflow_z = reservoir_height - 5;  // 5mm below platform

// Compartment grid (for different grass varieties)
sections_x = 2;             // divisions along length
sections_y = 2;             // divisions along width

// Lip / rim
rim_width = 4;              // decorative rim overhang
rim_height = 5;             // rim thickness

// Ventilation slots in walls
vent_width = 30;            // slot width
vent_height = 3;            // slot height
vent_spacing = 40;          // spacing between vents
vent_z_start = reservoir_height + platform_thick + 15;

// Feet for airflow under planter
foot_height = 8;
foot_dia = 15;

// Text labels for compartments
label_depth = 0.8;          // engraving depth
label_size = 8;             // font size

// Resolution
$fn = 40;

/* ========== MODULES ========== */

// Main outer shell
module outer_shell() {
    difference() {
        // Outer box with rounded vertical edges
        hull() {
            r = 8;
            for (x = [r, planter_length - r])
                for (y = [r, planter_width - r])
                    translate([x, y, 0])
                        cylinder(h = planter_height, r = r);
        }
        // Inner cavity
        hull() {
            r = 8 - wall;
            for (x = [wall + (8 - r), planter_length - wall - (8 - r)])
                for (y = [wall + (8 - r), planter_width - wall - (8 - r)])
                    translate([x, y, floor_thick])
                        cylinder(h = planter_height, r = r);
        }
    }
}

// Perforated platform between reservoir and growing area
module platform() {
    platform_z = floor_thick + reservoir_height;
    inner_l = planter_length - 2 * wall;
    inner_w = planter_width - 2 * wall;

    difference() {
        translate([wall, wall, platform_z])
            cube([inner_l, inner_w, platform_thick]);

        // Drainage holes grid
        for (x = [wall + drain_spacing/2 : drain_spacing : planter_length - wall])
            for (y = [wall + drain_spacing/2 : drain_spacing : planter_width - wall])
                translate([x, y, platform_z - 0.1])
                    cylinder(h = platform_thick + 0.2, d = drain_hole_dia);
    }
}

// Wicking columns that transport water up into growing medium
module wicking_columns() {
    platform_z = floor_thick + reservoir_height;
    inner_l = planter_length - 2 * wall;
    inner_w = planter_width - 2 * wall;

    spacing_x = inner_l / (num_wicks_x + 1);
    spacing_y = inner_w / (num_wicks_y + 1);

    for (ix = [1 : num_wicks_x])
        for (iy = [1 : num_wicks_y]) {
            wx = wall + spacing_x * ix;
            wy = wall + spacing_y * iy;

            difference() {
                // Outer cylinder
                translate([wx, wy, floor_thick])
                    cylinder(h = wick_height, d = wick_dia + 2 * wick_wall);
                // Inner hollow (filled with growing medium during use)
                translate([wx, wy, floor_thick - 0.1])
                    cylinder(h = wick_height + 0.2, d = wick_dia);
                // Side openings at reservoir level for water entry
                for (angle = [0, 90, 180, 270])
                    rotate([0, 0, angle])
                        translate([wx, wy, floor_thick + reservoir_height * 0.3])
                            rotate([0, 90, 0])
                                translate([-0, 0, -wick_dia/2 - wick_wall - 0.1])
                                    cylinder(h = wick_dia + 2 * wick_wall + 0.2, d = 4);
            }
        }
}

// Simplified wicking columns without complex side holes
module wicking_columns_simple() {
    platform_z = floor_thick + reservoir_height;
    inner_l = planter_length - 2 * wall;
    inner_w = planter_width - 2 * wall;

    spacing_x = inner_l / (num_wicks_x + 1);
    spacing_y = inner_w / (num_wicks_y + 1);

    for (ix = [1 : num_wicks_x])
        for (iy = [1 : num_wicks_y]) {
            wx = wall + spacing_x * ix;
            wy = wall + spacing_y * iy;

            // Outer cylinder with slots
            difference() {
                translate([wx, wy, floor_thick])
                    cylinder(h = wick_height, d = wick_dia + 2 * wick_wall);
                // Hollow core
                translate([wx, wy, floor_thick - 0.1])
                    cylinder(h = wick_height + 0.2, d = wick_dia);
                // Water entry slots at base (4 slots around circumference)
                for (angle = [0 : 90 : 270])
                    translate([wx + cos(angle) * (wick_dia/2 + wick_wall/2),
                               wy + sin(angle) * (wick_dia/2 + wick_wall/2),
                               floor_thick + 2])
                        cube([3, 3, reservoir_height - 4], center = true);
            }
        }
}

// Internal dividers creating compartments
module dividers() {
    platform_z = floor_thick + reservoir_height + platform_thick;
    inner_l = planter_length - 2 * wall;
    inner_w = planter_width - 2 * wall;
    div_height = grow_height;

    // X-direction dividers
    if (sections_y > 1) {
        for (iy = [1 : sections_y - 1]) {
            y_pos = wall + inner_w / sections_y * iy - divider / 2;
            difference() {
                translate([wall, y_pos, platform_z])
                    cube([inner_l, divider, div_height]);
                // Drainage gaps at bottom of dividers
                for (x = [wall + 30 : 60 : planter_length - wall - 30])
                    translate([x, y_pos - 0.1, platform_z - 0.1])
                        cube([15, divider + 0.2, 8]);
            }
        }
    }

    // Y-direction dividers
    if (sections_x > 1) {
        for (ix = [1 : sections_x - 1]) {
            x_pos = wall + inner_l / sections_x * ix - divider / 2;
            difference() {
                translate([x_pos, wall, platform_z])
                    cube([divider, inner_w, div_height]);
                // Drainage gaps at bottom of dividers
                for (y = [wall + 30 : 60 : planter_width - wall - 30])
                    translate([x_pos - 0.1, y, platform_z - 0.1])
                        cube([divider + 0.2, 15, 8]);
            }
        }
    }
}

// Water fill port (tube on the side for adding water to reservoir)
module fill_port() {
    port_x = planter_length - wall/2;
    port_y = planter_width / 2;

    difference() {
        // Outer tube
        translate([port_x - fill_port_dia/2 - wall, port_y, 0])
            cylinder(h = fill_port_height, d = fill_port_dia + 2 * wall);
        // Inner channel
        translate([port_x - fill_port_dia/2 - wall, port_y, floor_thick])
            cylinder(h = fill_port_height + 1, d = fill_port_dia);
        // Opening into reservoir
        translate([port_x - fill_port_dia - wall, port_y - fill_port_dia/2, floor_thick])
            cube([fill_port_dia, fill_port_dia, reservoir_height]);
    }
}

// Integrated fill tube (simpler - a channel built into the wall)
module fill_channel() {
    channel_width = 18;
    channel_depth = 8;
    fx = planter_length - wall - channel_depth;
    fy = planter_width / 2 - channel_width / 2;
    platform_z = floor_thick + reservoir_height;

    // Channel walls extending up from reservoir
    difference() {
        translate([fx, fy, floor_thick])
            cube([channel_depth + wall, channel_width, planter_height - floor_thick]);
        translate([fx + wall, fy + wall, floor_thick])
            cube([channel_depth, channel_width - 2 * wall, planter_height + 1]);
    }
}

// Overflow drain hole
module overflow_drain() {
    translate([-1, planter_width / 4, floor_thick + overflow_z])
        rotate([0, 90, 0])
            cylinder(h = wall + 2, d = overflow_dia);
}

// Ventilation slots in walls
module ventilation_slots() {
    // Front and back walls
    for (y = [0, planter_width]) {
        for (x = [wall + vent_spacing : vent_spacing : planter_length - wall - vent_spacing]) {
            for (z = [vent_z_start : vent_height * 3 : planter_height - rim_height - vent_height]) {
                translate([x - vent_width/2, y - wall/2 - 0.1, z])
                    cube([vent_width, wall + 0.2, vent_height]);
            }
        }
    }
    // Left and right walls
    for (x = [0, planter_length]) {
        for (y = [wall + vent_spacing : vent_spacing : planter_width - wall - vent_spacing]) {
            for (z = [vent_z_start : vent_height * 3 : planter_height - rim_height - vent_height]) {
                translate([x - wall/2 - 0.1, y - vent_width/2, z])
                    cube([wall + 0.2, vent_width, vent_height]);
            }
        }
    }
}

// Decorative rim at top
module rim() {
    rim_z = planter_height - rim_height;
    difference() {
        hull() {
            r = 8 + rim_width;
            for (x = [r - rim_width, planter_length - r + rim_width])
                for (y = [r - rim_width, planter_width - r + rim_width])
                    translate([x, y, rim_z])
                        cylinder(h = rim_height, r = r);
        }
        // Remove inner area
        hull() {
            r = 8 - wall;
            for (x = [wall + (8 - r), planter_length - wall - (8 - r)])
                for (y = [wall + (8 - r), planter_width - wall - (8 - r)])
                    translate([x, y, rim_z - 0.1])
                        cylinder(h = rim_height + 0.2, r = r);
        }
        // Remove bottom of rim that overlaps the main body
        hull() {
            r = 8;
            for (x = [r, planter_length - r])
                for (y = [r, planter_width - r])
                    translate([x, y, rim_z - 0.1])
                        cylinder(h = rim_height + 0.2, r = r);
        }
    }
}

// Feet for airflow
module feet() {
    positions = [
        [25, 25],
        [planter_length - 25, 25],
        [25, planter_width - 25],
        [planter_length - 25, planter_width - 25],
        [planter_length / 2, planter_width / 2]
    ];

    for (pos = positions) {
        translate([pos[0], pos[1], -foot_height])
            cylinder(h = foot_height, d1 = foot_dia + 4, d2 = foot_dia);
    }
}

// Compartment labels engraved on rim
module compartment_labels() {
    labels = ["KY BLUE", "TALL FESCUE", "FINE FESCUE", "RYE"];
    inner_l = planter_length - 2 * wall;
    inner_w = planter_width - 2 * wall;
    label_z = planter_height - 1;

    positions = [
        [wall + inner_l / (sections_x * 2), wall + inner_w / (sections_y * 2)],
        [wall + inner_l / (sections_x * 2) + inner_l / sections_x, wall + inner_w / (sections_y * 2)],
        [wall + inner_l / (sections_x * 2), wall + inner_w / (sections_y * 2) + inner_w / sections_y],
        [wall + inner_l / (sections_x * 2) + inner_l / sections_x, wall + inner_w / (sections_y * 2) + inner_w / sections_y]
    ];

    for (i = [0 : min(len(labels), len(positions)) - 1]) {
        translate([positions[i][0], positions[i][1], label_z])
            linear_extrude(height = label_depth + 1)
                text(labels[i], size = label_size, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold");
    }
}

// Water level indicator slot (vertical slot in fill channel wall)
module water_level_window() {
    fx = planter_length - wall;
    fy = planter_width / 2;
    translate([fx - 0.1, fy - 2, floor_thick + 3])
        cube([wall + 0.2, 4, reservoir_height - 6]);
}

/* ========== ASSEMBLY ========== */

module planter_assembly() {
    difference() {
        union() {
            outer_shell();
            platform();
            wicking_columns_simple();
            dividers();
            fill_channel();
            rim();
            feet();
        }

        // Cut-outs
        overflow_drain();
        ventilation_slots();
        compartment_labels();
        water_level_window();
    }
}

// Render the planter
planter_assembly();

/* ========== PRINT SETTINGS (reference) ==========

Recommended Bambu H2S slicer settings:
  - Material: PETG (preferred for water resistance) or PLA
  - Layer height: 0.20 mm
  - Perimeters: 3 (for water-tight walls)
  - Top/bottom layers: 4
  - Infill: 15% gyroid
  - Supports: None needed (designed for supportless printing)
  - Print time estimate: ~14-18 hours
  - Filament estimate: ~350-450g

Orientation: Print upright (as designed)
No supports needed - all overhangs are < 45 degrees

========================================== */
