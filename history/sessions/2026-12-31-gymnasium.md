# 2026-12-31: the gymnasium, outside and in, brought to the campus standard

**Who:** Sean, with Claude Code. On the branch `polish-gym`, waiting for Sean's review.

## What was asked

"Work on improving the whole inside and outside of the gymnasium next": step 7 of the graphics polish.

## Decisions

- **Kept as Sean set them in October:** the size, the twelve bays, both front doors, the stage at the south end, the low
  camera in three zones, every area walkable, no cars.
- **The side entrance is a ramp**, one slope with its sides let down to the lane, as in its photos. It was steps.
- **HOLY ANGEL / UNIVERSITY moved** to the strip behind the baseline at the stage end, as in the photos. The court's south
  baseline came in 1 m to make room (`COURT_S` 119.5), and a strip of bare floor lies between the court and the practice
  floor (`PRACTICE` 122).
- **The big screen is smaller,** about 3 x 2.3 m on its stand.
- **Inside, only the gym is drawn**, against the same dark as the other cutaways, framed a little wider (33 m from 30) and
  higher so the roof structure shows. Before, the campus outside showed round and under the hall.
- **Guesses, no photo of them:** the windows behind both stands (taken from the outside's grids), what stands in the
  closed rooms and corridors, and the exact colours of the ceiling's baffles.

## What changed

- `areas/gym.gd`: the outside is new, from the kit: the porch with its canopies, charcoal stone walls with fins and lamps,
  window grids with panes pushed open, raised lettering and the painted shield, both gables, the trees, tents, tyres, worn
  apron and lane. What only shows from outside is in `Outdoors...` groups.
- `areas/gym_interior.gd`: everything built is new: the courts' paint as flat geometry, the stands as open planks on a
  steel frame, the painted bands, stage with its banner and windows, lobby, corridors and rooms, trusses, baffles, lamps and
  fans. The walls and levels one walks by are the old ones but for the hoops, chairs and other new things in the way.
- `aps.gd`: the camera's layers inside and out (`_layer_gym`, `_update_indoors`), the melt at the doors, the raised frame
  (`arena_floor`).
- **A held key keeps its direction** through the doors and across the hall's middle line (`_control_turns`). Found by filming
  a walk: holding W at the left door ran the student sideways along the porch, since the camera swings half way round there.
  The code on `main` has no rule for this at the gym either, so it should do the same there.
- Kit: `pipe_rail`, `grille`, `scissor_gate`, `clad`, `box_canopy`, `awning_grid`, `mural`, `seal`, `plastic_chair`, more
  raised letters. Textures: `ashlar`, `cladding`, `epoxy`, `chipped`; `stripes` is gone.
- `gym` and `gym_interior` are off `BEFORE_STANDARD`.
- New checks: `gym_side_ramp` (it found that on the exact line of the gable wall the floor was the lane's, 0.5 m down),
  `gym_alone_inside`, `gym_views_framed`, `gym_keys_hold_straight`.

## Checked

- All 192 headless checks true, `npm run check` and `npm run build` pass.
- 12 views before and after at 8:00, 12:00, 16:30 and 21:00 (`builds/aps-godot-review/gymnasium/pairs/`, not in git), the
  front, side and hall in rain, and dawn, golden hour and dusk.
- Walking in and out at the left door, filmed with real key presses. The change of view costs one frame of 110 to 270 ms each
  time, inside the melt. One run showed a single 2.4 s stall on the first step outside, with two copies of the game running
  at once; three more walks each way, one copy running, did not repeat it.
- Milliseconds a frame on this PC, `main` and then this branch, one run each:

  | View | 16:30 `main` | 16:30 now | 21:00 `main` | 21:00 now |
  | --- | --- | --- | --- | --- |
  | Hall, facing the stage | 28.4 | 29.3 | 28.0 | 28.5 |
  | Hall, facing east | 25.1 | 26.5 | 25.6 | 26.5 |
  | Hall, facing west | 29.9 | 27.8 | 28.2 | 27.8 |
  | On the stage | 10.9 | 8.8 | 8.8 | 8.9 |
  | Front, whole building | 33.9 | 34.2 | 31.4 | 32.8 |
  | Side entrance | 25.9 | 27.4 | 28.2 | 30.6 |
  | Main Building front (not changed) | 32.6 | 31.3 | 32.9 | 33.3 |

  The last row, which nothing here touched, moved by 1.3 ms: differences that small say little.

## Left unfinished / known problems

- Only the left front door was filmed; the right one, the side entrance and the back doors are covered by the checks only.
- On the court, facing the stage, the south hoop stands before the banner's middle letters. It fades only once the student is
  on the stage.
- Near the front doors the stand over the student fades, as before, so they stay in sight.

## Next session: start here

Sean's review of the gymnasium on `polish-gym`. Nothing is pushed. PGN and MGN still have their old look and come after it.
