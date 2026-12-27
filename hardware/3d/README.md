# StemVolt: 3D-printable parts

Logger box, electrode cups and soil electrode sleeve. The cup holds a gel bridge against the stem; wrap with breathable tape. Never clamp the stem tightly.

**Status:** CAD available: drafted in OpenSCAD and rendered to STL. Not sliced, printed or fit-checked.

Source: `stemvolt.scad` (OpenSCAD 2021.01 or later). Board and sensor sizes are nominal: measure yours and edit the source before printing.

| File | Size X × Y × Z (mm) | Solid volume, before (cm³) | Revision 3 (cm³) | Saved |
|---|---|---|---|---|
| `stl/box-base.stl` | 129.8 × 94.8 × 34.4 | 60.4 | 57.2 | 5% |
| `stl/box-lid.stl` | 129.8 × 94.8 × 5.35 | 25.9 | 25.7 | 1% |
| `stl/stem-cup.stl` | 40 × 18 × 9 | 1.7 | 1.7 | 1% |
| `stl/soil-sleeve.stl` | 30 × 30 × 73 | 16.8 | 14.0 | 17% |
| **All** | | 104.7 | 98.5 | 6% |

**Revision 3 (2026-12-18).** Logger box: the lid-post ears now end in a 55-degree corbel instead of running to the bed, with the shared revision 3 soft edges (rbox_soft, post_ear); lid softened. Stem cup: turned profile with chamfered foot and rounded rim, waisted wings, rounded tape slots. Soil sleeve: 2.5 mm tube (20 mm) with three ribs that keep the 22 mm soil contact diameter, a foot band, a 50-degree cone under the collar and a cone-topped bore instead of flat ceilings. Hole sizes and positions, seats, fits and overall sizes are unchanged (checked with `parts_check.json` and the shared checker); about 6% less plastic overall. Status is unchanged: CAD only, not sliced or printed.

## Printing

- Stage 1, bench and demo: PLA+, indoors only. It softens at about 55–60 °C: never outdoors or in a barn, and never left in a parked vehicle or closed trunk in a warm climate.
- Stage 2, field trial, once the geometry is settled: ASA for sun and barns, or PETG for shade. Set `material_profile` to `ASA_FIELD` or `PETG_FIELD` and export again; the STL files are `PLA_BENCH`.
- Guide: https://oasisagritech.org/designs/print-guide/

3D view: https://oasisagritech.org/designs/stemvolt/

Licence: CERN-OHL-P-2.0 (hardware).
