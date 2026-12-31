# 2026-12-31: the first real parked car, a Toyota Fortuner

**Who:** Sean, with Claude Code. On branch `parked-cars`, not pushed; waits for Sean's review.

## What was asked

- The parked cars look like boxes and do not match the campus. Replace them with cars common in the Philippines: Toyota
  Vios, Honda City, Honda Civic, Toyota Fortuner, Toyota Innova and others, in great detail.
- Test it first: one Toyota Fortuner, in place of one parked car.
- After the first version: finish the Fortuner's details first; Sean checks it and gives the word for the other cars.

## Decisions

- **Second generation (from 2016), white,** 4.795 m long and 1.855 m wide, from published figures and photos.
- **It replaces the white box car at x 13.2 in the front row before SJH.** It is longer than the box, so it stands
  0.22 m further out from the kerb and still fits its bay.
- **The number plate is invented** ("HAU 1933"). The car carries the maker's sign and name like the real one.
- **Door gaps are wider than real** and shade into the paint, or they break up into dots at the game's pixel size.
- **Invented small things:** "HOLY ANGEL" on the tyres, a maroon and gold campus pass on the windscreen, a rosary at the mirror.
- Lamps are off: it is parked. The box cars' lamps still glow, day and night.

## What changed

- `tools/blender/car_kit.py` (shared by all the cars to come), `fortuner.py`, `preview_car.py`; the model and its .blend.
- Second version of the car: see-through glass with seats, dashboard and wheel behind it; head, fog and rear lamps in
  pockets with lenses and light strips; grille bars that swell towards their ends; the real wheel's spokes, nuts, brakes
  and tyre lettering; sharper lines along the body; soft door gaps; dust and shade on the paint.
- `cars.gd`: sizes, materials, `park()`. `areas/sjh.gd`: `model_of()` picks the bay, `half_of()` the size to walk round.
- `aps.gd`: the `parked_cars_modelled` check.
- Style guide: "Cars from Blender".

## Checked

- All 212 headless checks true, `npm run check` and `npm run build` pass.
- No face inside out where one can see it: the first tyres, spokes and spoiler were, and looked see-through in the game only.
- Views in the game by day, at night and in rain, turned both ways, and from all sides.
- Milliseconds a frame on this PC with the second version (118,000 triangles), second of two rounds:

  | View | No Fortuner | One | One at each of the 42 places (forecast) |
  | --- | --- | --- | --- |
  | Front row, 16:30 | 26.7 | 27.3 | 32.0 |
  | Wide, 16:30 | 27.4 | 27.5 | 32.9 |
  | Wide, 21:00 | 27.9 | 28.1 | 34.2 |

  34 ms is near the limit (31 to 35), so the other cars must not be heavier than this one.

## Next session: start here

- Wait for Sean's word on the Fortuner. Then the Vios, City, Civic and Innova on the same builder, others he names, and
  colours for each; then the vans and pickups behind SJH.
- When all are done: from the lane by the chapel (student at -10, 103) the near cut slices the chapel-side row in half, as
  it did before. Make that row fade as a whole.
