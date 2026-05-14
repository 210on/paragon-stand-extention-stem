# Paragon Stand Extention Stem

Parametric OpenSCAD model for a paragon stand extension stem.
<img width="742" height="608" alt="image" src="https://github.com/user-attachments/assets/a0ff62c0-0048-4838-a38d-3c8a99715417" />


This model depends on `BOSL2` and expects `include <BOSL2/std.scad>` to resolve in the OpenSCAD library path.

## Files

- `paragon_stand_extension_stem.scad`
  - Main model file.

## Key parameters

- `main_inner_dia_top`
  - Inner diameter of the main ring on the top face.
- `main_inner_dia_bottom`
  - Inner diameter of the main ring on the bottom face.
- `main_ring_thickness`
  - Radial wall thickness added around the larger of the top/bottom main-ring inner diameters.
- `eye_inner_dia`
  - Inner diameter of the left small ring.
- `eye_ring_thickness`
  - Radial wall thickness added to the left small ring inner diameter.
- `left_neck_len` / `right_neck_len`
  - Straight arm lengths on the left and right sides of the main ring.
- `arm_width`
  - Width of the straight arm and the right rounded end.
- `base_thickness`
  - Base thickness of the part.
- `eye_top_boss`
  - Extra thickness added upward only on the left ring.
- `eye_boss_profile`
  - Shape of the extra `4 mm` on the left ring. In every mode, the inner edge is highest and the outer edge falls away: `0=dome`, `1=straight slope`, `2=concave`.
- `edge_chamfer`
  - Global roundover size for the 3D body's outer perimeter and the main-ring hole edges.
- `joint_outer_r`
  - Local fillet radius used only to fill the re-entrant shoulder where the circles and the horizontal bar meet.

## Notes

- The left ring inner hole is left straight with no roundover.
- The added thickness above the left ring cancels the base roundover underneath that reinforced area.

## Usage

1. Open `paragon_stand_extension_stem.scad` in OpenSCAD.
2. Adjust parameters as needed.
3. Preview with `F5`.
4. Render/export with `F6`.
