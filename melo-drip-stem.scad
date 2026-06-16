include <BOSL2/std.scad>

/* [Main Dimensions] */
main_inner_dia_top = 55;
main_inner_dia_bottom = 53.2;
main_ring_thickness = 3;
eye_inner_dia = 12.6;
eye_ring_thickness = 3;
arm_width = 5.0;
left_neck_len = 35.2;
right_neck_len = 29.5;

/* [Thickness] */
base_thickness = 12.0;
eye_top_boss = 3.0;
eye_boss_profile = 0; // 0=dome 1=linear 2=concave

/* [Edge Roundover] */
edge_chamfer = 0.8;

/* [Joint Radius] */
joint_outer_r = 8.0;

/* [Color] */
body_color = "#241815";

/* [Hidden] */
BOSS_DOME = 0;
BOSS_LINEAR = 1;
BOSS_CONCAVE = 2;
$fn = 180;
eye_boss_samples = 48;
slice_eps = 0.01;
roundover_steps = 12;

main_inner_dia_max = max(main_inner_dia_top, main_inner_dia_bottom);
main_outer_dia = main_inner_dia_max + 2 * main_ring_thickness;
eye_outer_dia = eye_inner_dia + 2 * eye_ring_thickness;

main_outer_r = main_outer_dia / 2;
eye_outer_r = eye_outer_dia / 2;
eye_inner_r = eye_inner_dia / 2;
right_end_r = arm_width / 2;

eye_center_x = -(main_outer_r + left_neck_len + eye_outer_r);
right_end_center_x = main_outer_r + right_neck_len + right_end_r;

overall_length = abs(eye_center_x) + right_end_center_x + right_end_r;
ring_center_distance = abs(eye_center_x);
eye_boss_span_r = max(0.001, eye_outer_r - eye_inner_r);
bar_half_w = arm_width / 2;
base_outer_chamfer = clamp(
    edge_chamfer,
    0,
    max(0, min(main_ring_thickness, eye_ring_thickness, arm_width / 2, base_thickness / 2) - slice_eps)
);
main_hole_chamfer = clamp(
    edge_chamfer,
    0,
    max(0, min(main_ring_thickness, base_thickness / 2) - slice_eps)
);

assert(main_inner_dia_top > 0, "main_inner_dia_top must be positive.");
assert(main_inner_dia_bottom > 0, "main_inner_dia_bottom must be positive.");
assert(main_ring_thickness > 0, "main_ring_thickness must be positive.");
assert(arm_width > 0, "arm_width must be positive.");
assert(eye_inner_dia > 0, "eye_inner_dia must be positive.");
assert(eye_ring_thickness > 0, "eye_ring_thickness must be positive.");
assert(base_thickness > 0, "base_thickness must be positive.");
assert(eye_top_boss >= 0, "eye_top_boss must be zero or positive.");
assert(eye_outer_r > eye_inner_r, "eye ring thickness must leave material outside the inner hole.");
assert(joint_outer_r >= 0, "joint_outer_r must be zero or positive.");

function clamp(v, lo, hi) = min(max(v, lo), hi);
function lerp(a, b, t) = a + (b - a) * t;
function roundover_offset(r, z) =
    r <= slice_eps
        ? 0
        : r - sqrt(max(0, r * r - pow(z - r, 2)));

module offset_slice_2d(z, delta, h = slice_eps) {
    translate([0, 0, z])
        linear_extrude(height = h)
            offset(delta = delta)
                outer_profile_2d();
}

module rounded_outer_body_3d(height, round_r, steps = roundover_steps) {
    if (round_r <= slice_eps || height <= 2 * round_r + slice_eps) {
        linear_extrude(height = height)
            outer_profile_2d();
    } else {
        step_h = round_r / steps;

        for (i = [0:steps - 1]) {
            z0 = step_h * i;
            z1 = step_h * (i + 1);
            zmid = (z0 + z1) / 2;
            dmid = -roundover_offset(round_r, zmid);
            offset_slice_2d(z0, dmid, z1 - z0);
        }

        translate([0, 0, round_r])
            linear_extrude(height = height - 2 * round_r)
                outer_profile_2d();

        for (i = [0:steps - 1]) {
            z0 = height - round_r + step_h * i;
            z1 = height - round_r + step_h * (i + 1);
            zmid = (z0 + z1) / 2;
            dmid = -roundover_offset(round_r, height - zmid);
            offset_slice_2d(z0, dmid, z1 - z0);
        }
    }
}

module raw_outer_profile_2d() {
    union() {
        circle(r = main_outer_r);

        translate([eye_center_x, 0])
            circle(r = eye_outer_r);

        translate([eye_center_x, -bar_half_w])
            square([-eye_center_x, arm_width]);

        translate([0, -bar_half_w])
            square([right_end_center_x, arm_width]);

        translate([right_end_center_x, 0])
            circle(r = right_end_r);
    }
}

module outer_profile_2d() {
    if (joint_outer_r <= slice_eps) {
        raw_outer_profile_2d();
    } else {
        round2d(ir = joint_outer_r)
            raw_outer_profile_2d();
    }
}

function boss_u_at_r(r) = (r - eye_inner_r) / eye_boss_span_r;
function eye_boss_height_at_u(u) =
    eye_boss_profile == BOSS_DOME
        ? eye_top_boss * sqrt(max(0, 1 - pow(clamp(u, 0, 1), 2)))
        : eye_boss_profile == BOSS_LINEAR
            ? eye_top_boss * (1 - clamp(u, 0, 1))
            : eye_top_boss * (1 - sqrt(max(0, 1 - pow(1 - clamp(u, 0, 1), 2))));
function eye_boss_height_at_r(r) = eye_boss_height_at_u(boss_u_at_r(r));

module eye_top_reinforcement() {
    if (eye_top_boss > 0.001) {
        translate([eye_center_x, 0, base_thickness])
            rotate_extrude()
                polygon(points = concat(
                    [[eye_inner_r, 0]],
                    [
                        for (i = [0:eye_boss_samples])
                            let(
                                u = i / eye_boss_samples,
                                r = eye_inner_r + eye_boss_span_r * u
                            )
                                [r, eye_boss_height_at_r(r)]
                    ],
                    [[eye_outer_r, 0]]
                ));
    }
}

module eye_boss_base_fill_3d(round_r) {
    if (round_r > slice_eps && eye_top_boss > 0.001) {
        fill_h = min(round_r, base_thickness) + slice_eps;

        translate([0, 0, base_thickness - min(round_r, base_thickness)])
            linear_extrude(height = fill_h)
                difference() {
                    translate([eye_center_x, 0])
                        circle(r = eye_outer_r);

                    translate([eye_center_x, 0])
                        circle(r = eye_inner_r);
                }
    }
}

module main_hole_3d() {
    hole_h = base_thickness;
    r = main_hole_chamfer;

    if (r <= slice_eps) {
        cylinder(h = hole_h, d1 = main_inner_dia_bottom, d2 = main_inner_dia_top);
    } else {
        step_count = roundover_steps * 2;
        step_h = hole_h / step_count;

        for (i = [0:step_count - 1]) {
            z0 = step_h * i;
            z1 = step_h * (i + 1);
            zmid = (z0 + z1) / 2;

            extra =
                zmid < r
                    ? roundover_offset(r, zmid)
                    : zmid > hole_h - r
                        ? roundover_offset(r, hole_h - zmid)
                        : 0;

            dmid = lerp(main_inner_dia_bottom, main_inner_dia_top, zmid / hole_h) + 2 * extra;

            translate([0, 0, z0])
                cylinder(h = z1 - z0 + slice_eps, d = dmid);
        }
    }
}

module eye_hole_3d(total_h) {
    translate([eye_center_x, 0, 0])
        cylinder(h = total_h, d = eye_inner_dia);
}

module body_render() {
    total_h = base_thickness + eye_top_boss;

    difference() {
        union() {
            rounded_outer_body_3d(base_thickness, base_outer_chamfer);
            eye_boss_base_fill_3d(base_outer_chamfer);
            eye_top_reinforcement();
        }

        main_hole_3d();
        eye_hole_3d(total_h);
    }
}

color(body_color)
    body_render();

echo(str("overall_length_mm = ", overall_length));
echo(str("ring_center_distance_mm = ", ring_center_distance));
echo(str("base_thickness_mm = ", base_thickness));
echo(str("eye_total_thickness_mm = ", base_thickness + eye_top_boss));
