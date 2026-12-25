# 2026-12-25: the Main Building's front and grounds brought to the campus standard

**Who:** Sean, with Claude Code. Sean had it pushed to `main` on 2026-12-26.

## What was asked

- "Push it to main then start the main building front": the boulevard went to `main`, then step 4 of the
  graphics polish.

## Decisions

- **The porch reaches 1.6 m further out**, as in the photos: the pavilion stands 2.5 m proud of the wings, with
  the columns and the steps in front of it. The walkable shape there changed.
- **No kerb between the drive and the bays or the forecourt**: their edge slopes up (`RAMP`).
- Only the outside was redone. The lobby, the courtyard and the galleries keep their old look and old plants, so
  `djdn` stays in `BEFORE_STANDARD`.
- **A guess, no photo of it:** the glass-block cross on the pavilion's south side, a mirror of the north one. The
  camera sees the south one edge-on and the north one not at all.
- Still no cars.
- In the front's view the side gate's colonnade, guardhouse and the fence by them fade, and the car gate once
  the student is as far south as it. Their cut-off halves used to stand in front of the south wing.

## What changed

- `areas/djdn.gd`: cornices with dentils, dark sash windows in pairs (a few lit at night), the pavilion's attic
  and iron rail, Ionic columns, the pediment with the seal, the doors' surrounds, hanging lanterns, terrazzo
  steps with pierced balustrades, urns and conifers; the brushed drive with its zebras; bays of grass pavers
  between dark setts with worn wheel stops; the forecourt; the garden (picket fence, benches, urns, clipped
  balls, ti plants, young palms, a small tree); swan-neck lamps, lantern posts, floodlights on the walls.
- `campus_kit.gd`: `mouldings`, `dentils`, `ionic`, `ionic_head`, `pierced_rail`, `vase_urn`, `lantern_post`,
  `lantern`, `picket_fence`, `cones`, `young_palms`. Textures `turfstone` and `setts`.
- Camera (`aps.gd`): the front's views end where the ground leaves the frame, with the 4096 shadow map.
- **The `lenox_visits` check could fail by chance**, on `main` too: it started his visits from wherever his two
  minutes of wandering ended, and he only sets off from home (42 of 100 random seeds failed). The check now
  puts him home first. The game was never affected.

## Checked

- All 185 headless checks true, `npm run check` and `npm run build` pass.
- Twelve views before and after at 8:00, 12:00, 16:30 and 21:00
  (`builds/aps-godot-review/main-building/pairs/`, not in git); the flag circle, the colonnade and the fountain
  looked at once at 16:30. Rain, dawn and dusk were not looked at.
- Milliseconds a frame on a Vega 8, `main` and this branch run in turn, twice each:

  | View | 16:30 `main` | 16:30 now | 21:00 `main` | 21:00 now |
  | --- | --- | --- | --- | --- |
  | Main Building front | 34.3 | **30.0** | 36.9 | **32.0** |
  | Student Center, west end | 29.2 | 30.8 | 32.0 | 31.4 |

## Left unfinished / known problems

- The Student Center's west end is 1.6 ms slower by day: it sees the whole new front. The cost is spread over
  many small parts, none worth taking out.
- The scattered cats and flocks have new spots all over the campus, because the walkable ground changed. The
  orange cat that sat by the steps is one of them.
- At the far south end of the bays the fence's pier can stand in front of the student.
- PGN, MGN, the Student Center and the Main Building's inside still have their old look.

## Next session: start here

**Ask Sean which area is next**; nothing is decided. The Main Building's inside, the Student Center, PGN and MGN
are the old areas beside the finished ones. The same way as before: a branch, photos, before pictures, part by part
from the kit, after pictures, frame rates, then stop for review.
